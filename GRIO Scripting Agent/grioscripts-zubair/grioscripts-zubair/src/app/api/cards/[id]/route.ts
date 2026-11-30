import { NextRequest, NextResponse } from 'next/server';
import { z } from 'zod';
import { prisma } from '@/lib/prisma';
import { getAuthenticatedUser } from '@/lib/auth';

export const dynamic = 'force-dynamic';

const updateCardSchema = z.object({
  contentEdited: z.string({
    required_error: 'contentEdited is required',
    invalid_type_error: 'contentEdited must be a string',
  }),
});

interface RouteParams {
  params: {
    id: string;
  };
}

export async function PUT(req: NextRequest, { params }: RouteParams) {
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

  const parsed = updateCardSchema.safeParse(body);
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
    console.error('[Card PUT Route] Auth session resolution failed:', authErr);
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
    // Multitenant scoping: verify card belongs to campaign owned by authenticated user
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

    const { contentEdited } = parsed.data;
    const updatedCard = await prisma.campaignCard.update({
      where: { id: existingCard.id },
      data: {
        contentEdited,
        charCount: contentEdited.length,
      },
    });

    return NextResponse.json(updatedCard);
  } catch (dbErr) {
    console.error('[Card PUT Route] Database update failed:', dbErr);
    return NextResponse.json(
      {
        error: {
          code: 'database_error',
          message: 'Failed to update campaign card',
        },
      },
      { status: 500 }
    );
  }
}
