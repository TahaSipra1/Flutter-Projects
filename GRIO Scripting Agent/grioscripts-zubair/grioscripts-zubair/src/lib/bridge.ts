import { spawn } from 'child_process';
import path from 'path';
import fs from 'fs';
import { runNodeOrchestrator } from './ai-engine';

export interface BridgeInput {
  topic: string;
  angleStyle: string;
  targetAudience?: string;
  platforms: Array<{
    platform: string;
    subOptions?: Record<string, unknown>;
  }>;
}

export interface BridgeCardPayload {
  type: 'card';
  platform: string;
  formatType: string;
  content: string;
  auditStatus: 'PASSED' | 'WARN' | 'REMEDIATED';
  charCount?: number;
  auditLogs?: string;
}

export interface BridgeErrorPayload {
  type: 'card_error';
  platform: string;
  error: string;
  retryable?: boolean;
}

/**
 * Executes multi-platform generation via pure TypeScript/Node when running in
 * serverless environments (e.g. Vercel) or when Python runtime is unavailable,
 * and uses the Python orchestrator locally / in Docker containers when present.
 */
export function runAgentOrchestrator(
  input: BridgeInput,
  onCard: (card: BridgeCardPayload) => Promise<void>,
  onError: (err: BridgeErrorPayload) => void | Promise<void>
): Promise<void> {
  const pythonScript =
    process.env.PYTHON_SCRIPT_PATH ||
    path.join(process.cwd(), 'agents', 'orchestrator.py');

  const preferNode =
    process.env.VERCEL === '1' ||
    process.env.USE_NODE_ORCHESTRATOR === 'true' ||
    !fs.existsSync(pythonScript);

  if (preferNode) {
    return runNodeOrchestrator(input, onCard, onError);
  }

  return new Promise((resolve, reject) => {
    const pythonExecutable = process.env.PYTHON_PATH || 'python';
    const child = spawn(pythonExecutable, [pythonScript], {
      env: {
        ...process.env,
        PYTHONUNBUFFERED: '1',
      },
      stdio: ['pipe', 'pipe', 'pipe'],
    });

    let buffer = '';
    const pendingWrites: Promise<void>[] = [];
    let fellBackToNode = false;

    child.stdin.write(JSON.stringify(input));
    child.stdin.end();

    const handleLine = (line: string) => {
      const trimmed = line.trim();
      if (!trimmed) return;
      try {
        const parsed = JSON.parse(trimmed);
        if (parsed.type === 'card') {
          pendingWrites.push(Promise.resolve(onCard(parsed)));
        } else if (parsed.type === 'card_error') {
          const errPayload: BridgeErrorPayload = {
            type: 'card_error',
            platform: parsed.platform || 'unknown',
            error: parsed.error || 'Agent execution error',
            retryable: parsed.retryable ?? true,
          };
          try {
            const errResult = onError(errPayload);
            if (errResult && typeof errResult.then === 'function') {
              pendingWrites.push(Promise.resolve(errResult));
            }
          } catch (callErr) {
            console.error('[Bridge] Error in onError callback:', callErr);
          }
        }
      } catch (parseErr) {
        console.error('[Bridge] Failed to parse NDJSON line:', trimmed, parseErr);
      }
    };

    child.stdout.on('data', (chunk: Buffer) => {
      buffer += chunk.toString();
      const lines = buffer.split('\n');
      buffer = lines.pop() || '';
      for (const line of lines) {
        handleLine(line);
      }
    });

    child.stderr.on('data', (data: Buffer) => {
      console.warn(`[Python Agent Trace]: ${data.toString()}`);
    });

    const timeout = setTimeout(() => {
      child.kill('SIGTERM');
      setTimeout(() => {
        try {
          if (!child.killed) child.kill('SIGKILL');
        } catch {
          // ignore
        }
      }, 2000);
      reject(new Error('Agent orchestrator exceeded 60s execution limit'));
    }, 60000);

    child.on('error', () => {
      clearTimeout(timeout);
      if (fellBackToNode) return;
      fellBackToNode = true;
      runNodeOrchestrator(input, onCard, onError).then(resolve, reject);
    });

    child.on('close', async (code) => {
      clearTimeout(timeout);
      if (fellBackToNode) return;

      if (buffer.trim()) {
        handleLine(buffer);
        buffer = '';
      }

      try {
        await Promise.all(pendingWrites);
        if (code === 0) {
          resolve();
        } else {
          // Gracefully degrade to Node orchestrator if Python runtime exited non-zero
          await runNodeOrchestrator(input, onCard, onError);
          resolve();
        }
      } catch (err) {
        reject(err);
      }
    });
  });
}
