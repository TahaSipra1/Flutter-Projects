import type { BridgeCardPayload, BridgeErrorPayload, BridgeInput } from './bridge';

const SLOP_REPLACEMENTS: Array<[RegExp, string]> = [
  [/\bdelve into\b/gi, 'break down'],
  [/\bleverage\b/gi, 'use'],
  [/\bsynergy\b/gi, 'alignment'],
  [/\bgame[- ]?changer\b/gi, 'turning point'],
  [/\brevolutionize\b/gi, 'rebuild'],
  [/\bunlock the power of\b/gi, 'apply'],
  [/\bin today'?s fast-paced world\b/gi, 'right now'],
  [/\bat the end of the day\b/gi, 'ultimately'],
  [/\bseamlessly integrate\b/gi, 'connect'],
  [/\brobust solution\b/gi, 'reliable setup'],
  [/\bstate-of-the-art\b/gi, 'modern'],
];

const CHAR_LIMITS: Record<string, number> = {
  x: 280,
  threads: 500,
  instagram: 2200,
  linkedin: 3000,
};

function normalizePlatform(raw: string): string {
  return raw.trim().toLowerCase().replace(/-/g, '_');
}

function resolveFormatType(
  platform: string,
  subOptions?: Record<string, unknown>
): string {
  const key = normalizePlatform(platform);
  switch (key) {
    case 'x':
      return subOptions?.isThread === false ? 'single_tweet' : 'thread';
    case 'threads':
      return subOptions?.isThread === false ? 'post' : 'thread';
    case 'youtube':
      return subOptions?.isShort === false ? 'long_form_script' : 'video_script';
    case 'tiktok':
      return 'video_script';
    case 'instagram':
      return subOptions?.mode === 'carousel' ? 'carousel' : 'video_script';
    case 'hacker_news':
      return subOptions?.mode === 'standard' ? 'technical_post' : 'show_hn';
    case 'indie_hackers':
      return typeof subOptions?.mode === 'string'
        ? subOptions.mode
        : 'milestone';
    case 'product_hunt':
      return 'launch_kit';
    default:
      return 'narrative';
  }
}

export function scrubAntiSlop(text: string): {
  content: string;
  remediated: boolean;
  logs: string[];
} {
  let cleaned = text.trim();
  const logs: string[] = [];
  let remediated = false;

  for (const [pattern, replacement] of SLOP_REPLACEMENTS) {
    if (pattern.test(cleaned)) {
      cleaned = cleaned.replace(pattern, replacement);
      remediated = true;
      logs.push(`Replaced banned phrase (${pattern.source}) -> "${replacement}"`);
    }
  }

  // Collapse excess whitespace while keeping markdown paragraphs intact
  cleaned = cleaned.replace(/\n{3,}/g, '\n\n').trim();
  return { content: cleaned, remediated, logs };
}

function enforceCharBudget(
  platform: string,
  content: string,
  subOptions?: Record<string, unknown>
): { content: string; trimmed: boolean } {
  const key = normalizePlatform(platform);
  const limit = CHAR_LIMITS[key];
  // Threads on X/Threads split across posts cleanly; enforce strict limit on single posts
  if (!limit || (key === 'x' && subOptions?.isThread !== false)) {
    return { content, trimmed: false };
  }
  if (content.length <= limit) {
    return { content, trimmed: false };
  }
  const clipped = `${content.slice(0, Math.max(0, limit - 3)).trimEnd()}...`;
  return { content: clipped, trimmed: true };
}

function hasUsableOpenAiKey(): boolean {
  const key = (process.env.OPENAI_API_KEY || '').trim();
  return key.length > 10 && !key.startsWith('sk-dummy');
}

async function callOpenAiCompletion(
  systemPrompt: string,
  userPrompt: string
): Promise<string> {
  const apiKey = (process.env.OPENAI_API_KEY || '').trim();
  const baseUrl = (
    process.env.OPENAI_BASE_URL || 'https://api.openai.com/v1'
  )
    .trim()
    .replace(/\/+$/, '');
  const model = (process.env.MODEL_NAME || 'gpt-4o').trim();

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 35000);
  try {
    const res = await fetch(`${baseUrl}/chat/completions`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${apiKey}`,
      },
      body: JSON.stringify({
        model,
        temperature: 0.7,
        messages: [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: userPrompt },
        ],
      }),
      signal: controller.signal,
    });

    if (!res.ok) {
      const errText = await res.text().catch(() => '');
      throw new Error(`LLM HTTP ${res.status}: ${errText.slice(0, 180)}`);
    }

    const json = (await res.json()) as {
      choices?: Array<{ message?: { content?: string } }>;
    };
    const content = json.choices?.[0]?.message?.content?.trim();
    if (!content) {
      throw new Error('Empty response content from model');
    }
    return content;
  } finally {
    clearTimeout(timer);
  }
}

function buildDeterministicCardContent(
  platform: string,
  input: BridgeInput,
  subOptions?: Record<string, unknown>
): string {
  const key = normalizePlatform(platform);
  const topic = input.topic.trim();
  const audience = input.targetAudience?.trim() || 'builders and founders';
  const angle = input.angleStyle.replace(/_/g, ' ');

  switch (key) {
    case 'reddit': {
      const subreddit =
        typeof subOptions?.subreddit === 'string' && subOptions.subreddit.trim()
          ? subOptions.subreddit.trim()
          : 'r/SaaS';
      return `Hey ${subreddit} — sharing raw notes on ${topic}.\n\nAngle: ${angle} for ${audience}.\n\n1. What broke first: assuming one generic message converts everywhere.\n2. What worked instead: stripping filler claims, leading with real constraints, and showing concrete tradeoffs.\n3. Current focus: tightening onboarding speed and collecting candid feedback from early users.\n\nCurious how others here handle this in production?`;
    }
    case 'x':
      if (subOptions?.isThread === false) {
        return `${topic} — built for ${audience}. Zero hype, just measurable output and faster shipping cycles.`;
      }
      return `1/3 Why ${topic} matters right now for ${audience}:\n\nMost teams waste hours rewriting the same core story poorly.\n\n---\n\n2/3 Focusing on ${angle} fixes two things immediately: sharper hooks and zero fluff.\n\n---\n\n3/3 Next step: ship small, measure what resonates, and iterate in public.`;
    case 'youtube':
    case 'tiktok':
      return `[0:00 - 0:03] HOOK\nVisual: Close-up terminal / workflow screen.\nLine: Here is the honest breakdown behind ${topic}.\n\n[0:03 - 0:25] CORE INSIGHT\nFor ${audience}, the real bottleneck is clarity—not volume. Using a ${angle} lens keeps viewers watching.\n\n[0:25 - 0:45] TAKEAWAY\nFocus on one measurable win and show proof before pitching.`;
    case 'hacker_news': {
      const prefix = subOptions?.mode === 'standard' ? 'Technical Notes:' : 'Show HN:';
      return `${prefix} ${topic}\n\nBuilt for ${audience} with a focus on ${angle}.\n\nArchitecture notes:\n- Keeps strict separation between generation, policy checks, and user edits.\n- Avoids inflated marketing claims in favor of concrete trade-offs and reproducible workflows.\n\nHappy to share benchmarks and implementation details in the comments.`;
    }
    case 'linkedin':
      return `Hard lesson from working on ${topic}:\n\nFor ${audience}, credibility comes from specificity—never buzzwords.\n\nThree things that changed our results (${angle}):\n1. Lead with the exact problem you solved.\n2. Replace vague promises with observable numbers.\n3. Match the tone of the platform instead of copy-pasting.\n\nWhat worked best for your team lately?`;
    case 'product_hunt':
      return `Maker Comment — ${topic}\n\nHey Product Hunt! We built this for ${audience} who want practical results without filler.\n\nWhat makes it different (${angle}):\n- Purpose-built outputs per channel\n- Direct inline editing and fast iteration\n\nWould love your honest feedback on what we should prioritize next!`;
    default:
      return `# ${topic}\n\nWritten for ${audience} (${angle}).\n\n- Clear problem statement grounded in real usage.\n- Practical workflow without hype or filler.\n- Direct next step tailored to ${key.replace(/_/g, ' ')}.`;
  }
}

export async function runNodeOrchestrator(
  input: BridgeInput,
  onCard: (card: BridgeCardPayload) => Promise<void>,
  onError: (err: BridgeErrorPayload) => void | Promise<void>
): Promise<void> {
  const useOpenAi = hasUsableOpenAiKey();
  const queue = [...input.platforms];
  const concurrency = 6;

  async function worker() {
    while (queue.length > 0) {
      const next = queue.shift();
      if (!next) return;
      const platform = next.platform;
      const subOptions = next.subOptions;
      const formatType = resolveFormatType(platform, subOptions);

      try {
        let draft: string;
        if (useOpenAi) {
          const systemPrompt =
            'You are GRIO, a platform-native anti-slop content strategist. Write crisp, concrete, authentic copy tailored strictly to the requested social network and sub-options. Never use AI clichés or filler.';
          const userPrompt = [
            `Platform: ${platform} (format: ${formatType})`,
            `Topic: ${input.topic}`,
            `Angle/Tone: ${input.angleStyle}`,
            input.targetAudience
              ? `Target Audience: ${input.targetAudience}`
              : null,
            subOptions ? `Platform Options: ${JSON.stringify(subOptions)}` : null,
            'Output ONLY the final post text.',
          ]
            .filter(Boolean)
            .join('\n');

          try {
            draft = await callOpenAiCompletion(systemPrompt, userPrompt);
          } catch (llmErr) {
            console.warn(
              `[Node AI Engine] Falling back cleanly for ${platform}:`,
              llmErr
            );
            draft = buildDeterministicCardContent(platform, input, subOptions);
          }
        } else {
          draft = buildDeterministicCardContent(platform, input, subOptions);
        }

        const scrubbed = scrubAntiSlop(draft);
        const budgeted = enforceCharBudget(
          platform,
          scrubbed.content,
          subOptions
        );

        await onCard({
          type: 'card',
          platform,
          formatType,
          content: budgeted.content,
          auditStatus:
            scrubbed.remediated || budgeted.trimmed ? 'REMEDIATED' : 'PASSED',
          charCount: budgeted.content.length,
          auditLogs: scrubbed.logs.length > 0 ? scrubbed.logs.join('\n') : undefined,
        });
      } catch (err) {
        await onError({
          type: 'card_error',
          platform,
          error:
            err instanceof Error ? err.message : 'Platform generation failed',
          retryable: true,
        });
      }
    }
  }

  const workers = Array.from(
    { length: Math.min(concurrency, Math.max(1, input.platforms.length)) },
    () => worker()
  );
  await Promise.all(workers);
}

const REFINE_PROMPTS: Record<string, string> = {
  punchier_hook:
    'Rewrite ONLY the opening 1-2 sentences to create a scroll-stopping concrete hook. Output ONLY the refined post.',
  shorter:
    'Condense this post by roughly 30% while keeping concrete details and removing filler. Output ONLY the condensed post.',
  casual:
    'Rewrite this post in a natural, conversational peer-to-peer tone without corporate wording. Output ONLY the rewritten post.',
  regenerate:
    'Write a fresh version with the same core insight and platform fit. Output ONLY the new post.',
};

export async function refineCardInNode(payload: {
  platform: string;
  action: 'punchier_hook' | 'shorter' | 'casual' | 'regenerate' | 'deslop';
  currentContent: string;
}): Promise<{ contentEdited: string; auditStatus: string; auditLogs?: string }> {
  const { platform, action, currentContent } = payload;

  if (action !== 'deslop' && hasUsableOpenAiKey()) {
    try {
      const instruction =
        REFINE_PROMPTS[action] || REFINE_PROMPTS.regenerate;
      const aiText = await callOpenAiCompletion(
        `You refine social posts for ${platform}. Avoid clichés, filler, and buzzwords.`,
        `${instruction}\n\nCurrent post:\n${currentContent}`
      );
      const scrubbed = scrubAntiSlop(aiText);
      const budgeted = enforceCharBudget(platform, scrubbed.content);
      return {
        contentEdited: budgeted.content,
        auditStatus: scrubbed.remediated ? 'REMEDIATED' : 'PASSED',
        auditLogs:
          scrubbed.logs.length > 0 ? scrubbed.logs.join('\n') : undefined,
      };
    } catch (err) {
      console.warn('[Node Refine] Falling back cleanly:', err);
    }
  }

  let transformed = currentContent.trim();
  const logs: string[] = [];

  if (action === 'punchier_hook') {
    const lines = transformed.split('\n');
    const idx = lines[0]?.startsWith('#') && lines.length > 1 ? 1 : 0;
    const first = (lines[idx] || '').trim();
    if (first && !first.startsWith('Real talk:')) {
      lines[idx] = `Real talk: ${first.charAt(0).toLowerCase()}${first.slice(1)}`;
      logs.push('Sharpened opening line.');
    }
    transformed = lines.join('\n');
  } else if (action === 'shorter') {
    const sentences = transformed
      .split(/(?<=[.!?])\s+/)
      .filter((s) => s.trim().length > 0);
    if (sentences.length > 2) {
      const keepCount = Math.max(2, Math.ceil(sentences.length * 0.7));
      transformed = sentences.slice(0, keepCount).join(' ');
      logs.push('Condensed copy by ~30%.');
    }
  } else if (action === 'casual') {
    transformed = transformed
      .replace(/\bTherefore,?\s*/gi, 'So ')
      .replace(/\bFurthermore,?\s*/gi, 'Also, ')
      .replace(/\bAdditionally,?\s*/gi, 'Plus, ');
    logs.push('Shifted phrasing to conversational tone.');
  } else if (action === 'regenerate') {
    transformed = buildDeterministicCardContent(platform, {
      topic: transformed.split('\n')[0]?.replace(/^#\s*/, '').slice(0, 120) || 'Product Update',
      angleStyle: 'founder_story',
      platforms: [{ platform }],
    });
    logs.push('Regenerated fresh draft.');
  }

  const scrubbed = scrubAntiSlop(transformed);
  const allLogs = [...logs, ...scrubbed.logs];
  const budgeted = enforceCharBudget(platform, scrubbed.content);

  return {
    contentEdited: budgeted.content,
    auditStatus:
      scrubbed.remediated || allLogs.length > 0 ? 'REMEDIATED' : 'PASSED',
    auditLogs: allLogs.length > 0 ? allLogs.join('\n') : undefined,
  };
}
