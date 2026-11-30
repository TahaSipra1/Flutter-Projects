import { NextRequest, NextResponse } from 'next/server';
import { prisma } from '@/lib/prisma';
import { getAuthenticatedUser } from '@/lib/auth';

export const dynamic = 'force-dynamic';

export async function GET(req: NextRequest) {
  let user;
  try {
    user = await getAuthenticatedUser();
  } catch (authErr) {
    console.error('[Campaigns List Route] Auth session resolution failed:', authErr);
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

  const { searchParams } = new URL(req.url);
  const pageParam = searchParams.get('page');
  const limitParam = searchParams.get('limit');
  const allParam = searchParams.get('all');

  const page = Math.max(1, parseInt(pageParam || '1', 10) || 1);
  const limit = Math.min(100, Math.max(1, parseInt(limitParam || '20', 10) || 20));
  const skip = (page - 1) * limit;

  try {
    const isUnbounded = allParam === 'true';

    const [campaigns, total] = await Promise.all([
      prisma.campaign.findMany({
        where: { userId: user.id },
        orderBy: { createdAt: 'desc' },
        include: {
          cards: {
            orderBy: { createdAt: 'asc' },
          },
        },
        ...(isUnbounded ? {} : { skip, take: limit }),
      }),
      prisma.campaign.count({
        where: { userId: user.id },
      }),
    ]);

    return NextResponse.json({
      campaigns,
      meta: {
        total,
        page: isUnbounded ? 1 : page,
        limit: isUnbounded ? total : limit,
        totalPages: isUnbounded ? 1 : Math.ceil(total / limit),
      },
    });
  } catch (dbErr) {
    console.error('[Campaigns List Route] Database query failed:', dbErr);
    return NextResponse.json(
      {
        error: {
          code: 'database_error',
          message: 'Failed to retrieve campaigns',
        },
      },
      { status: 500 }
    );
  }
}
