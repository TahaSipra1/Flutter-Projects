import { NextResponse } from 'next/server';
import { execFile } from 'child_process';
import { promisify } from 'util';
import { prisma } from '@/lib/prisma';

export const dynamic = 'force-dynamic';

const execFileAsync = promisify(execFile);

export async function GET() {
  const startedAt = Date.now();
  let dbStatus = 'disconnected';
  let pythonStatus = 'unavailable';

  try {
    await prisma.$queryRaw`SELECT 1`;
    dbStatus = 'connected';
  } catch (err) {
    console.error('[Health Check] Database error:', err);
  }

  const pythonExec = process.env.PYTHON_PATH || 'python';
  try {
    const { stdout } = await execFileAsync(pythonExec, ['--version'], {
      timeout: 3000,
    });
    pythonStatus = stdout.trim() || 'available';
  } catch {
    try {
      const { stdout } = await execFileAsync('python3', ['--version'], {
        timeout: 3000,
      });
      pythonStatus = stdout.trim() || 'available';
    } catch {
      pythonStatus = 'unavailable';
    }
  }

  const healthy = dbStatus === 'connected';
  return NextResponse.json(
    {
      ok: healthy,
      service: 'grio-backend',
      database: dbStatus,
      python: pythonStatus,
      networks: 14,
      latencyMs: Date.now() - startedAt,
      timestamp: new Date().toISOString(),
    },
    { status: healthy ? 200 : 503 }
  );
}
