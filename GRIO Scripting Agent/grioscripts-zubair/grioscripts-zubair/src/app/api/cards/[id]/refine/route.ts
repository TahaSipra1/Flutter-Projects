import { NextRequest, NextResponse } from 'next/server';
import { z } from 'zod';
import { spawn } from 'child_process';
import path from 'path';
import { prisma } from '@/lib/prisma';
import { getAuthenticatedUser } from '@/lib/auth';
import { refineCardInNode } from '@/lib/ai-engine';
import { AuditStatus } from '@prisma/client';

export const dynamic = 'force-dynamic';
export const maxDuration = 60;

const refineCardSchema = z.object({
  action: z.enum(['punchier_hook', 'shorter', 'casual', 'regenerate', 'deslop'], {
    required_error: 'action is required',
    invalid_type_error:
      'action must be one of: punchier_hook, shorter, casual, regenerate, deslop',
  }),
  currentContent: z
    .string({ required_error: 'currentContent is required' })
    .min(1, 'currentContent cannot be empty'),
  platform: z
    .string({ required_error: 'platform is required' })
    .min(1, 'platform is required'),
});

interface RouteParams {
  params: {
    id: string;
  };
}

interface RefineBridgeResult {
  contentEdited: string;
  auditStatus: string;
  auditLogs?: string;
}

function runRefineScript(payload: {
  platform: string;
  action: string;
  currentContent: string;
}): Promise<RefineBridgeResult> {
  return new Promise((resolve, reject) => {
    const pythonScript =
      process.env.PYTHON_REFINE_SCRIPT_PATH ||
      path.join(process.cwd(), 'agents', 'refine.py');
    const pythonExecutable = process.env.PYTHON_PATH || 'python';

    // If action is "deslop", pass empty OPENAI_API_KEY so refine.py executes
    // deterministic lexical scrub (scrub_text) and policy checks without LLM rewrite
    const env: NodeJS.ProcessEnv = {
      ...process.env,
      PYTHONUNBUFFERED: '1',
      ...(payload.action === 'deslop' ? { OPENAI_API_KEY: '' } : {}),
    };

    const child = spawn(pythonExecutable, [pythonScript], {
      env,
      stdio: ['pipe', 'pipe', 'pipe'],
    });

    let stdoutBuffer = '';
    let stderrBuffer = '';

    child.stdin.write(JSON.stringify(payload));
    child.stdin.end();

    child.stdout.on('data', (chunk: Buffer) => {
      stdoutBuffer += chunk.toString();
    });

    child.stderr.on('data', (chunk: Buffer) => {
      stderrBuffer += chunk.toString();
    });

    const timeout = setTimeout(() => {
      try {
        child.kill('SIGTERM');
        setTimeout(() => {
          try {
            if (!child.killed) child.kill('SIGKILL');
          } catch {
            // ignore
          }
        }, 1500);
      } catch {
        // ignore
      }
      reject(new Error('Refinement agent execution exceeded 15s limit'));
    }, 15000);

    child.on('error', (err) => {
      clearTimeout(timeout);
      reject(err);
    });

    child.on('close', (code) => {
      clearTimeout(timeout);
      if (code !== 0) {
        return reject(
          new Error(
            `Refinement process exited with code ${code}. Diagnostics: ${stderrBuffer.trim()}`
          )
        );
      }

      const lines = stdoutBuffer
        .split('\n')
        .map((l) => l.trim())
        .filter(Boolean);

      let parsed: unknown = null;
      for (let i = lines.length - 1; i >= 0; i--) {
        try {
          parsed = JSON.parse(lines[i]);
          break;
        } catch {
          // ignore lines that are not JSON
        }
      }

      if (!parsed || typeof parsed !== 'object') {
        return reject(
          new Error(
            `Failed to parse RefineOutput from stdout. Raw: ${stdoutBuffer}`
          )
        );
      }

      const res = parsed as Record<string, unknown>;
      if (typeof res.contentEdited !== 'string') {
        return reject(
          new Error(
            `Missing or invalid contentEdited field in RefineOutput: ${JSON.stringify(res)}`
          )
        );
      }

      resolve({
        contentEdited: res.contentEdited,
        auditStatus:
          typeof res.auditStatus === 'string' ? res.auditStatus : 'PASSED',
        auditLogs:
          typeof res.auditLogs === 'string' ? res.auditLogs : undefined,
      });
    });
  });
}

export async function POST(req: NextRequest, { params }: RouteParams) {
  const cardId = params.id;
  if (!cardId) {
    return NextResponse.json(
      {
        error: {
          code: 'bad_request',
          message: 'Card ID parameter is required',
        },
      },
      { status: 400 }
    );
  }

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

  const parsed = refineCardSchema.safeParse(body);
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

  let user;
  try {
    user = await getAuthenticatedUser();
  } catch (authErr) {
    console.error('[Card Refine Route] Auth session resolution failed:', authErr);
    return NextResponse.json(
      {
        error: {
          code: 'unauthorized',
          message: 'Authentication session resolution failed',
        },
      },
      { status: 401 }
    );
  }

  try {
    // Multitenant scoping: verify card exists and belongs to user's campaign
    const existingCard = await prisma.campaignCard.findFirst({
      where: {
        id: cardId,
        campaign: {
          userId: user.id,
        },
      },
    });

    if (!existingCard) {
      return NextResponse.json(
        {
          error: {
            code: 'not_found',
            message: 'Campaign card not found or access denied',
          },
        },
        { status: 404 }
      );
    }

    const { action, currentContent, platform } = parsed.data;

    // Execute refinement in Node on serverless (Vercel) or via Python locally with Node fallback
    const preferNode =
      process.env.VERCEL === '1' ||
      process.env.USE_NODE_ORCHESTRATOR === 'true';

    let refineResult: RefineBridgeResult;
    if (preferNode) {
      refineResult = await refineCardInNode({
        action,
        currentContent,
        platform,
      });
    } else {
      try {
        refineResult = await runRefineScript({
          action,
          currentContent,
          platform,
        });
      } catch {
        refineResult = await refineCardInNode({
          action,
          currentContent,
          platform,
        });
      }
    }

    const auditStatusEnum: AuditStatus =
      refineResult.auditStatus in AuditStatus
        ? (refineResult.auditStatus as AuditStatus)
        : AuditStatus.PASSED;

    // Update CampaignCard in Prisma with updated content, audit status, and char count
    const updatedCard = await prisma.campaignCard.update({
      where: { id: existingCard.id },
      data: {
        contentEdited: refineResult.contentEdited,
        auditStatus: auditStatusEnum,
        auditLogs: refineResult.auditLogs ?? null,
        charCount: refineResult.contentEdited.length,
      },
    });

    return NextResponse.json({
      success: true,
      card: updatedCard,
      contentEdited: updatedCard.contentEdited,
      auditStatus: updatedCard.auditStatus,
      auditLogs: updatedCard.auditLogs,
    });
  } catch (err: unknown) {
    console.error('[Card Refine Route] Execution failed:', err);

    const errorMessage =
      err instanceof Error ? err.message : 'Refinement execution failed';

    if (errorMessage.includes('exceeded 15s limit')) {
      return NextResponse.json(
        {
          error: {
            code: 'timeout_error',
            message: errorMessage,
          },
        },
        { status: 504 }
      );
    }

    return NextResponse.json(
      {
        error: {
          code: 'internal_error',
          message: errorMessage,
        },
      },
      { status: 500 }
    );
  }
}
