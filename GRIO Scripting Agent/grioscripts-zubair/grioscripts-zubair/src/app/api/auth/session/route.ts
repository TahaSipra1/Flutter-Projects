import { NextResponse } from 'next/server';
import { getAuthenticatedUser } from '@/lib/auth';

export const dynamic = 'force-dynamic';

export async function GET() {
  try {
    const user = await getAuthenticatedUser();
    return NextResponse.json({
      authenticated: true,
      user,
    });
  } catch (err) {
    return NextResponse.json(
      {
        authenticated: false,
        error: {
          code: 'unauthorized',
          message: err instanceof Error ? err.message : 'Unauthorized',
        },
      },
      { status: 401 }
    );
  }
}
