import { NextResponse } from 'next/server';
import { extractBearerTokenFromHeaders } from '@/lib/auth';
import { prisma } from '@/lib/prisma';

export const dynamic = 'force-dynamic';

export async function POST() {
  const token = extractBearerTokenFromHeaders();
  if (token && !token.startsWith('dev-session-')) {
    await prisma.session.deleteMany({
      where: { sessionToken: token },
    });
  }
  return NextResponse.json({ success: true });
}
