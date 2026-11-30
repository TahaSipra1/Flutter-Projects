import { NextRequest, NextResponse } from 'next/server';
import { prisma } from '@/lib/prisma';
import { getAuthenticatedUser } from '@/lib/auth';

export const dynamic = 'force-dynamic';

interface RouteParams {
  params: {
    id: string;
  };
}

export async function GET(req: NextRequest, { params }: RouteParams) {
  const campaignId = params.id;
  if (!campaignId) {
    return NextResponse.json(
      {
        error: {
          code: 'bad_request',
          message: 'Campaign ID parameter is required',
        },
      },
      { status: 400 }
    );
  }

  let user;
  try {
    user = await getAuthenticatedUser();
  } catch (authErr) {
    console.error('[Campaign GET Route] Auth session resolution failed:', authErr);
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
    const campaign = await prisma.campaign.findFirst({
      where: {
        id: campaignId,
        userId: user.id,
      },
      include: {
        cards: {
          orderBy: { createdAt: 'asc' },
        },
      },
    });

    if (!campaign) {
      return NextResponse.json(
        {
          error: {
            code: 'not_found',
            message: 'Campaign not found or access denied',
          },
        },
        { status: 404 }
      );
    }

    return NextResponse.json({
      campaign,
      ...campaign,
    });
  } catch (dbErr) {
    console.error('[Campaign GET Route] Database query failed:', dbErr);
    return NextResponse.json(
      {
        error: {
          code: 'database_error',
          message: 'Failed to retrieve campaign',
        },
      },
      { status: 500 }
    );
  }
}

export async function DELETE(req: NextRequest, { params }: RouteParams) {
  const campaignId = params.id;
  if (!campaignId) {
    return NextResponse.json(
      {
        error: {
          code: 'bad_request',
          message: 'Campaign ID parameter is required',
        },
      },
      { status: 400 }
    );
  }

  let user;
  try {
    user = await getAuthenticatedUser();
  } catch (authErr) {
    console.error('[Campaign DELETE Route] Auth session resolution failed:', authErr);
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
    // Multitenancy: verify campaign belongs to user before deletion
    const existing = await prisma.campaign.findFirst({
      where: {
        id: campaignId,
        userId: user.id,
      },
    });

    if (!existing) {
      return NextResponse.json(
        {
          error: {
            code: 'not_found',
            message: 'Campaign not found or access denied',
          },
        },
        { status: 404 }
      );
    }

    // Cascade deletion: Campaign deletion cascades to all associated CampaignCards via schema foreign key
    await prisma.campaign.delete({
      where: {
        id: existing.id,
      },
    });

    return NextResponse.json({
      success: true,
      deletedId: existing.id,
    });
  } catch (dbErr) {
    console.error('[Campaign DELETE Route] Deletion failed:', dbErr);
    return NextResponse.json(
      {
        error: {
          code: 'database_error',
          message: 'Failed to delete campaign',
        },
      },
      { status: 500 }
    );
  }
}
