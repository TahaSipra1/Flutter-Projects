import { NextRequest, NextResponse } from 'next/server';
import { z } from 'zod';
import { prisma } from '@/lib/prisma';
import { getAuthenticatedUser } from '@/lib/auth';
import {
  runAgentOrchestrator,
  BridgeInput,
  BridgeCardPayload,
  BridgeErrorPayload,
} from '@/lib/bridge';
import { AuditStatus, CampaignStatus, Prisma } from '@prisma/client';

export const dynamic = 'force-dynamic';
export const maxDuration = 60;

const generateCampaignSchema = z.object({
  topic: z
    .string({ required_error: 'Topic is required' })
    .min(1, 'Topic cannot be empty')
    .max(2000, 'Topic must not exceed 2000 characters'),
  angleStyle: z
    .string({ required_error: 'Angle style is required' })
    .min(1, 'Angle style cannot be empty')
    .max(50, 'Angle style must not exceed 50 characters'),
  targetAudience: z
    .string()
    .max(250, 'Target audience must not exceed 250 characters')
    .optional(),
  platforms: z
    .array(
      z.object({
        platform: z.string().min(1, 'Platform name is required'),
        subOptions: z.record(z.unknown()).optional(),
      })
    )
    .min(1, 'At least one platform is required'),
});

function formatSSE(event: string, data: unknown): string {
  return `event: ${event}\ndata: ${JSON.stringify(data)}\n\n`;
}

export async function POST(req: NextRequest) {
  let body: unknown;
  try {
    body = await req.json();
  } catch {
    return NextResponse.json(
      {
        error: {
          code: 'bad_request',
          message: 'Invalid JSON payload in request body',
        },
      },
      { status: 400 }
    );
  }

  const parsed = generateCampaignSchema.safeParse(body);
  if (!parsed.success) {
    return NextResponse.json(
      {
        error: {
          code: 'validation_error',
          message: 'Request payload validation failed',
          details: parsed.error.issues.map((issue) => ({
            field: issue.path.join('.'),
            message: issue.message,
            code: issue.code,
          })),
        },
      },
      { status: 400 }
    );
  }

  const data = parsed.data;

  // Resolve authenticated user session with dev fallback
  let user;
  try {
    user = await getAuthenticatedUser();
  } catch (authErr) {
    console.error('[Generate Route] Failed to resolve user session:', authErr);
    return NextResponse.json(
      {
        error: {
          code: 'internal_error',
          message: 'Failed to resolve user session',
        },
      },
      { status: 500 }
    );
  }

  // Create Campaign in PostgreSQL with GENERATING status
  let campaign;
  try {
    campaign = await prisma.campaign.create({
      data: {
        userId: user.id,
        topic: data.topic,
        angleStyle: data.angleStyle,
        targetAudience: data.targetAudience,
        status: CampaignStatus.GENERATING,
      },
    });
  } catch (dbErr) {
    console.error('[Generate Route] Failed to create campaign in DB:', dbErr);
    return NextResponse.json(
      {
        error: {
          code: 'database_error',
          message: 'Failed to initialize campaign record',
        },
      },
      { status: 500 }
    );
  }

  const expectedCards = data.platforms.length;
  const encoder = new TextEncoder();

  const stream = new ReadableStream({
    async start(controller) {
      const sendEvent = (event: string, payload: unknown) => {
        try {
          controller.enqueue(encoder.encode(formatSSE(event, payload)));
        } catch (enqueueErr) {
          // Client may have disconnected; log and allow background persistence to continue
          console.warn(`[Generate Route] Client disconnected or failed to enqueue '${event}':`, enqueueErr);
        }
      };

      // 1. Emit init event immediately
      sendEvent('init', {
        campaignId: campaign.id,
        expectedCards,
      });

      let cardsDelivered = 0;
      let hasCardErrors = false;

      try {
        const bridgeInput: BridgeInput = {
          topic: data.topic,
          angleStyle: data.angleStyle,
          targetAudience: data.targetAudience,
          platforms: data.platforms,
        };

        await runAgentOrchestrator(
          bridgeInput,
          async (card: BridgeCardPayload) => {
            const platformConfig = data.platforms.find(
              (p) => p.platform.toLowerCase() === card.platform.toLowerCase()
            );

            const auditStatusEnum: AuditStatus =
              card.auditStatus in AuditStatus
                ? (card.auditStatus as AuditStatus)
                : AuditStatus.PASSED;

            const charCount = card.charCount ?? card.content.length;

            // Atomic Prisma persistence before emitting SSE
            const savedCard = await prisma.campaignCard.upsert({
              where: {
                campaignId_platform: {
                  campaignId: campaign.id,
                  platform: card.platform,
                },
              },
              update: {
                formatType: card.formatType,
                subOptions: platformConfig?.subOptions
                  ? (platformConfig.subOptions as Prisma.InputJsonValue)
                  : Prisma.JsonNull,
                contentRaw: card.content,
                contentEdited: card.content,
                auditStatus: auditStatusEnum,
                auditLogs: card.auditLogs,
                charCount,
              },
              create: {
                campaignId: campaign.id,
                platform: card.platform,
                formatType: card.formatType,
                subOptions: platformConfig?.subOptions
                  ? (platformConfig.subOptions as Prisma.InputJsonValue)
                  : Prisma.JsonNull,
                contentRaw: card.content,
                contentEdited: card.content,
                auditStatus: auditStatusEnum,
                auditLogs: card.auditLogs,
                charCount,
              },
            });

            cardsDelivered++;

            // Emit card_ready event with persisted card details
            sendEvent('card_ready', {
              cardId: savedCard.id,
              platform: savedCard.platform,
              formatType: savedCard.formatType,
              content: savedCard.contentEdited,
              auditStatus: savedCard.auditStatus,
              charCount: savedCard.charCount,
            });
          },
          (errorPayload: BridgeErrorPayload) => {
            hasCardErrors = true;
            sendEvent('card_error', {
              platform: errorPayload.platform,
              error: errorPayload.error,
              retryable: errorPayload.retryable ?? true,
            });
          }
        );

        const finalStatus: CampaignStatus =
          hasCardErrors || cardsDelivered < expectedCards
            ? cardsDelivered > 0
              ? CampaignStatus.PARTIALLY_FAILED
              : CampaignStatus.FAILED
            : CampaignStatus.COMPLETED;

        await prisma.campaign.update({
          where: { id: campaign.id },
          data: { status: finalStatus },
        });

        sendEvent('complete', {
          status: finalStatus,
          cardsDelivered,
        });
      } catch (err: unknown) {
        console.error('[Generate Route] Orchestrator execution error:', err);

        const finalStatus: CampaignStatus =
          cardsDelivered > 0
            ? CampaignStatus.PARTIALLY_FAILED
            : CampaignStatus.FAILED;

        try {
          await prisma.campaign.update({
            where: { id: campaign.id },
            data: { status: finalStatus },
          });
        } catch (updateErr) {
          console.error('[Generate Route] Failed to update campaign status on error:', updateErr);
        }

        const errorMessage = err instanceof Error ? err.message : 'Generation aborted';

        sendEvent('complete', {
          status: finalStatus,
          cardsDelivered,
          error: errorMessage,
        });
      } finally {
        try {
          controller.close();
        } catch {
          // ignore if already closed
        }
      }
    },
  });

  return new Response(stream, {
    headers: {
      'Content-Type': 'text/event-stream',
      'Cache-Control': 'no-cache, no-transform',
      'Connection': 'keep-alive',
      'X-Accel-Buffering': 'no',
    },
  });
}
