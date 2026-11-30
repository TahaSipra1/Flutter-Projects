'use client';

import React, { useState, useEffect, useCallback, useRef } from 'react';
import {
  CardState,
  PLATFORMS_CONFIG,
  PlatformId,
} from './types';
import { cn } from '@/lib/utils';
import {
  Copy,
  Check,
  ShieldCheck,
  AlertTriangle,
  CheckCircle2,
  RefreshCw,
  Sparkles,
  Scissors,
  Shield,
  AlertCircle,
} from 'lucide-react';

interface CampaignCardProps {
  card: CardState;
  onUpdateContent: (platform: PlatformId, newContent: string) => void;
  onRetry?: (platform: PlatformId) => void;
  className?: string;
}

// Deterministic transforms for offline fallback or cards without cardId
function getDeterministicHook(content: string, platform: PlatformId): string {
  const lines = content.split('\n');
  let newHook = '';

  switch (platform) {
    case 'x':
    case 'threads':
      newHook = 'I spent 12 months making this mistake so you don’t have to waste time:';
      break;
    case 'reddit':
    case 'hacker_news':
    case 'indie_hackers':
      newHook = 'Nobody talks about this publicly, but here is what actually happens behind the scenes:';
      break;
    case 'youtube':
    case 'tiktok':
      newHook = '[HOOK | 0:00]: If you are still doing this in 2026, you are leaving 80% of your growth on the table.';
      break;
    case 'linkedin':
      newHook = 'Unpopular opinion after analyzing 100+ production systems:';
      break;
    default:
      newHook = 'Here is the critical lesson most teams discover way too late:';
  }

  if (lines.length > 0 && lines[0].trim().length > 0) {
    lines[0] = newHook;
    return lines.join('\n');
  }
  return `${newHook}\n\n${content}`;
}

function getDeterministicShorter(content: string): string {
  const paragraphs = content.split('\n\n').filter((p) => p.trim());
  if (paragraphs.length <= 1) {
    const words = content.split(' ');
    return words.slice(0, Math.max(10, Math.floor(words.length * 0.7))).join(' ') + '...';
  }
  return [
    paragraphs[0],
    paragraphs[Math.floor(paragraphs.length / 2)],
    paragraphs[paragraphs.length - 1],
  ].join('\n\n');
}

function getDeterministicDeSlop(content: string): { deslopped: string; replacementCount: number } {
  const slopDictionary: [RegExp, string][] = [
    [/\bdelve into\b/gi, 'examine'],
    [/\bgame-changer\b/gi, 'major leap'],
    [/\btestament to\b/gi, 'proof of'],
    [/\btapestry of\b/gi, 'mix of'],
    [/\bin today['’]s fast-paced world\b/gi, 'today'],
    [/\bleverage\b/gi, 'use'],
    [/\bseamlessly\b/gi, 'smoothly'],
    [/\bunleash\b/gi, 'release'],
    [/\bsupercharge\b/gi, 'accelerate'],
    [/\brevolutionary\b/gi, 'effective'],
    [/\bfurthermore\b/gi, 'also'],
    [/\bit is important to note that\b/gi, 'note that'],
    [/\bholistic approach\b/gi, 'complete solution'],
    [/\bparadigm shift\b/gi, 'fundamental change'],
  ];

  let deslopped = content;
  let replacementCount = 0;
  for (const [pattern, replacement] of slopDictionary) {
    if (pattern.test(deslopped)) {
      deslopped = deslopped.replace(pattern, replacement);
      replacementCount++;
    }
  }
  return { deslopped, replacementCount };
}

export function CampaignCard({
  card,
  onUpdateContent,
  onRetry,
  className,
}: CampaignCardProps) {
  const config = PLATFORMS_CONFIG[card.platform];
  const [localContent, setLocalContent] = useState(card.content);
  const [isCopied, setIsCopied] = useState(false);
  const [saveStatus, setSaveStatus] = useState<'idle' | 'saving' | 'saved' | 'error'>('idle');
  const [isRefining, setIsRefining] = useState(false);
  const [refiningAction, setRefiningAction] = useState<'punchier_hook' | 'shorter' | 'deslop' | null>(null);
  const [actionFeedback, setActionFeedback] = useState<string | null>(null);

  const copyTimeoutRef = useRef<NodeJS.Timeout | null>(null);
  const feedbackTimeoutRef = useRef<NodeJS.Timeout | null>(null);
  const debounceSaveTimerRef = useRef<NodeJS.Timeout | null>(null);
  const saveIndicatorTimerRef = useRef<NodeJS.Timeout | null>(null);
  const lastSavedContentRef = useRef<string>(card.content);

  // Sync incoming content changes if updated from parent
  useEffect(() => {
    setLocalContent(card.content);
    lastSavedContentRef.current = card.content;
  }, [card.content]);

  // Clean up timers on unmount
  useEffect(() => {
    return () => {
      if (copyTimeoutRef.current) clearTimeout(copyTimeoutRef.current);
      if (feedbackTimeoutRef.current) clearTimeout(feedbackTimeoutRef.current);
      if (debounceSaveTimerRef.current) clearTimeout(debounceSaveTimerRef.current);
      if (saveIndicatorTimerRef.current) clearTimeout(saveIndicatorTimerRef.current);
    };
  }, []);

  // Persist edits to database via PUT /api/cards/${cardId}
  const persistContent = useCallback(
    async (contentToSave: string) => {
      if (!card.cardId || contentToSave === lastSavedContentRef.current) {
        return;
      }

      setSaveStatus('saving');
      try {
        const res = await fetch(`/api/cards/${card.cardId}`, {
          method: 'PUT',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ contentEdited: contentToSave }),
        });

        if (!res.ok) {
          throw new Error(`Auto-save returned status ${res.status}`);
        }

        lastSavedContentRef.current = contentToSave;
        setSaveStatus('saved');

        if (saveIndicatorTimerRef.current) {
          clearTimeout(saveIndicatorTimerRef.current);
        }
        saveIndicatorTimerRef.current = setTimeout(() => {
          setSaveStatus('idle');
        }, 3000);
      } catch (err) {
        console.error('Failed to auto-save card edits:', err);
        setSaveStatus('error');
      }
    },
    [card.cardId]
  );

  // 1-Click Copy with native animated transition (strictly 0 third-party toasts)
  const handleCopy = useCallback(async () => {
    if (!localContent) return;
    try {
      await navigator.clipboard.writeText(localContent);
      setIsCopied(true);
      if (copyTimeoutRef.current) clearTimeout(copyTimeoutRef.current);
      copyTimeoutRef.current = setTimeout(() => {
        setIsCopied(false);
      }, 2000);
    } catch (err) {
      console.error('Failed to copy to clipboard:', err);
    }
  }, [localContent]);

  // Textarea change handler with immediate state sync and debounced auto-save
  const handleContentChange = useCallback(
    (e: React.ChangeEvent<HTMLTextAreaElement>) => {
      const updated = e.target.value;
      setLocalContent(updated);
      onUpdateContent(card.platform, updated);

      if (card.cardId) {
        if (debounceSaveTimerRef.current) {
          clearTimeout(debounceSaveTimerRef.current);
        }
        debounceSaveTimerRef.current = setTimeout(() => {
          persistContent(updated);
        }, 1200);
      }
    },
    [card.platform, card.cardId, onUpdateContent, persistContent]
  );

  // Immediate save on blur
  const handleBlur = useCallback(() => {
    if (debounceSaveTimerRef.current) {
      clearTimeout(debounceSaveTimerRef.current);
    }
    if (card.cardId && localContent !== lastSavedContentRef.current) {
      persistContent(localContent);
    }
  }, [card.cardId, localContent, persistContent]);

  // Unified AI Refinement Dispatcher with graceful deterministic fallback
  const handleRefine = useCallback(
    async (action: 'punchier_hook' | 'shorter' | 'deslop') => {
      if (!localContent || isRefining) return;

      setIsRefining(true);
      setRefiningAction(action);

      // 1. Try server AI refinement endpoint if card.cardId is available
      if (card.cardId) {
        try {
          const res = await fetch(`/api/cards/${card.cardId}/refine`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
              action,
              platform: card.platform,
              currentContent: localContent,
            }),
          });

          if (res.ok) {
            const data = await res.json();
            const refined = data.contentEdited || data.card?.contentEdited;
            if (refined) {
              setLocalContent(refined);
              lastSavedContentRef.current = refined;
              setSaveStatus('saved');
              onUpdateContent(card.platform, refined);

              const feedbackMsg =
                action === 'punchier_hook'
                  ? 'Hook sharpened with AI!'
                  : action === 'shorter'
                  ? 'Condensed with AI!'
                  : 'Scrubbed clichés with AI!';
              setActionFeedback(feedbackMsg);

              if (feedbackTimeoutRef.current) clearTimeout(feedbackTimeoutRef.current);
              feedbackTimeoutRef.current = setTimeout(() => setActionFeedback(null), 2500);

              if (saveIndicatorTimerRef.current) clearTimeout(saveIndicatorTimerRef.current);
              saveIndicatorTimerRef.current = setTimeout(() => setSaveStatus('idle'), 3000);

              setIsRefining(false);
              setRefiningAction(null);
              return;
            }
          }
        } catch (apiErr) {
          console.warn('AI Refinement failed or offline; using deterministic transform:', apiErr);
        }
      }

      // 2. Fallback to client-side deterministic transform
      let resultText = localContent;
      let feedbackMsg = '';

      if (action === 'punchier_hook') {
        resultText = getDeterministicHook(localContent, card.platform);
        feedbackMsg = 'Hook sharpened!';
      } else if (action === 'shorter') {
        resultText = getDeterministicShorter(localContent);
        feedbackMsg = 'Condensed ~30%!';
      } else if (action === 'deslop') {
        const { deslopped, replacementCount } = getDeterministicDeSlop(localContent);
        resultText = deslopped;
        feedbackMsg =
          replacementCount > 0
            ? `Scrubbed ${replacementCount} clichés!`
            : 'Zero slop detected!';
      }

      setLocalContent(resultText);
      onUpdateContent(card.platform, resultText);
      setActionFeedback(feedbackMsg);

      if (card.cardId && resultText !== lastSavedContentRef.current) {
        persistContent(resultText);
      }

      if (feedbackTimeoutRef.current) clearTimeout(feedbackTimeoutRef.current);
      feedbackTimeoutRef.current = setTimeout(() => setActionFeedback(null), 2500);

      setIsRefining(false);
      setRefiningAction(null);
    },
    [localContent, isRefining, card.cardId, card.platform, onUpdateContent, persistContent]
  );

  // 1. SKELETON GENERATING STATE
  if (card.status === 'skeleton') {
    return (
      <div
        className={cn(
          'bg-surface border border-borderSubtle rounded-card p-5 flex flex-col gap-4 shadow-sm relative overflow-hidden transition-all',
          className
        )}
        aria-label={`Generating script for ${config?.name || card.platform}`}
      >
        {/* Shimmer overlay */}
        <div className="flex items-center justify-between border-b border-borderSubtle/60 pb-3">
          <div className="flex items-center gap-2.5">
            <span
              className="w-3 h-3 rounded-full animate-pulse"
              style={{ backgroundColor: config?.brandColor || '#1D8CD8' }}
              aria-hidden="true"
            />
            <span className="text-sm font-semibold text-textPrimary">
              {config?.name || card.platform}
            </span>
            <div className="h-4 w-20 rounded-chip skeleton-shimmer" />
          </div>

          <div className="flex items-center gap-1.5 px-2.5 py-1 rounded-pill bg-elevated border border-borderSubtle text-[11px] text-accentBlue font-medium">
            <RefreshCw className="w-3 h-3 animate-spin text-accentBlue" />
            <span>Streaming...</span>
          </div>
        </div>

        {/* Skeleton content lines */}
        <div className="flex flex-col gap-2.5 py-2">
          <div className="h-3.5 w-11/12 rounded skeleton-shimmer" />
          <div className="h-3.5 w-full rounded skeleton-shimmer" />
          <div className="h-3.5 w-4/5 rounded skeleton-shimmer" />
          <div className="h-3.5 w-9/12 rounded skeleton-shimmer" />
          <div className="h-3.5 w-2/3 rounded skeleton-shimmer" />
        </div>

        {/* Skeleton footer */}
        <div className="flex items-center justify-between pt-3 border-t border-borderSubtle/50 mt-auto">
          <div className="flex gap-2">
            <div className="h-7 w-20 rounded-button skeleton-shimmer" />
            <div className="h-7 w-20 rounded-button skeleton-shimmer" />
          </div>
          <div className="h-7 w-24 rounded-button skeleton-shimmer" />
        </div>
      </div>
    );
  }

  // 2. ERROR STATE WITH RETRY
  if (card.status === 'error') {
    return (
      <div
        className={cn(
          'bg-surface border-2 border-statusDanger/80 rounded-card p-5 flex flex-col gap-4 shadow-sm transition-all',
          className
        )}
        role="alert"
        aria-label={`Generation error for ${config?.name || card.platform}`}
      >
        <div className="flex items-center justify-between border-b border-borderSubtle/60 pb-3">
          <div className="flex items-center gap-2">
            <span
              className="w-2.5 h-2.5 rounded-full"
              style={{ backgroundColor: config?.brandColor || '#FF453A' }}
            />
            <span className="text-sm font-semibold text-textPrimary">
              {config?.name || card.platform}
            </span>
          </div>
          <span className="px-2 py-0.5 rounded-chip text-[11px] font-medium bg-statusDanger/15 text-statusDanger border border-statusDanger/30">
            Generation Failed
          </span>
        </div>

        <div className="p-3.5 rounded-input bg-statusDanger/10 border border-statusDanger/30 text-xs text-statusDanger flex items-start gap-2.5 leading-relaxed">
          <AlertCircle className="w-4 h-4 shrink-0 mt-0.5" />
          <div className="flex flex-col gap-1">
            <span className="font-semibold">Generation encountered an issue:</span>
            <span>{card.error || 'The platform generator timed out or rejected parameters.'}</span>
          </div>
        </div>

        <div className="flex items-center justify-end pt-2 mt-auto">
          {onRetry && (
            <button
              type="button"
              onClick={() => onRetry(card.platform)}
              className="inline-flex items-center gap-1.5 px-4 py-2 rounded-button bg-elevated border border-borderSubtle text-textPrimary text-xs font-medium hover:border-accentBlue hover:text-accentBlue active:scale-[0.97] transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accentBlue"
            >
              <RefreshCw className="w-3.5 h-3.5" />
              <span>Retry Platform</span>
            </button>
          )}
        </div>
      </div>
    );
  }

  // 3. RENDERED READY STATE
  const charCount = localContent.length;
  const isOverLimit = config?.charLimit ? charCount > config.charLimit : false;

  return (
    <div
      className={cn(
        'bg-surface border border-borderSubtle rounded-card p-5 flex flex-col gap-3.5 shadow-sm hover:border-borderHover transition-all duration-150',
        className
      )}
      aria-label={`Generated post for ${config?.name || card.platform}`}
    >
      {/* Top Header */}
      <div className="flex items-center justify-between border-b border-borderSubtle/60 pb-3 gap-2">
        {/* Left: Platform badge & formatType */}
        <div className="flex items-center gap-2 min-w-0">
          <span
            className="w-2.5 h-2.5 rounded-full shrink-0"
            style={{ backgroundColor: config?.brandColor || '#FFFFFF' }}
            aria-hidden="true"
          />
          <h3 className="text-sm font-semibold text-textPrimary truncate">
            {config?.name || card.platform}
          </h3>
          <span className="px-2 py-0.5 rounded-chip text-[10px] font-medium bg-elevated border border-borderSubtle text-textSecondary truncate">
            {card.formatType || config?.defaultFormat || 'Platform Native'}
          </span>
        </div>

        {/* Right: Auto-Save status, Character count & Audit badge */}
        <div className="flex items-center gap-2 shrink-0 text-xs">
          {/* Inline Auto-Save Indicator */}
          {saveStatus === 'saving' && (
            <span
              role="status"
              aria-live="polite"
              className="inline-flex items-center gap-1 px-2 py-0.5 rounded-chip text-[10px] font-medium text-textSecondary bg-elevated border border-borderSubtle animate-fadeIn"
            >
              <RefreshCw className="w-2.5 h-2.5 animate-spin text-accentBlue" />
              <span>Saving...</span>
            </span>
          )}
          {saveStatus === 'saved' && (
            <span
              role="status"
              aria-live="polite"
              className="inline-flex items-center gap-1 px-2 py-0.5 rounded-chip text-[10px] font-medium text-textSecondary bg-elevated border border-borderSubtle animate-fadeIn"
            >
              <Check className="w-2.5 h-2.5 text-textSecondary" />
              <span>Saved</span>
            </span>
          )}

          {/* Real-time character count */}
          <span
            className={cn(
              'px-2 py-0.5 rounded-chip font-mono text-[11px] border',
              isOverLimit
                ? 'bg-statusDanger/15 text-statusDanger border-statusDanger/40 font-semibold'
                : 'bg-elevated text-textSecondary border-borderSubtle'
            )}
            title={config?.charLimit ? `Limit: ${config.charLimit}` : 'Characters'}
          >
            {charCount.toLocaleString()} chars
          </span>

          {/* Audit Status Badge */}
          {card.auditStatus === 'PASSED' && (
            <span
              className="inline-flex items-center gap-1 px-2 py-0.5 rounded-chip text-[10px] font-medium bg-[#30D158]/10 text-statusSuccess border border-[#30D158]/30"
              title="Verified by Anti-Slop Critic & Policy Rules"
            >
              <ShieldCheck className="w-3 h-3" />
              <span>PASSED</span>
            </span>
          )}
          {card.auditStatus === 'REMEDIATED' && (
            <span
              className="inline-flex items-center gap-1 px-2 py-0.5 rounded-chip text-[10px] font-medium bg-accentBlue/10 text-accentBlue border border-accentBlue/30"
              title="Refined and cleansed by anti-slop engine"
            >
              <CheckCircle2 className="w-3 h-3" />
              <span>CLEANSED</span>
            </span>
          )}
          {card.auditStatus === 'WARN' && (
            <span
              className="inline-flex items-center gap-1 px-2 py-0.5 rounded-chip text-[10px] font-medium bg-statusWarning/10 text-statusWarning border border-statusWarning/30"
              title="Potential policy friction detected"
            >
              <AlertTriangle className="w-3 h-3" />
              <span>WARN</span>
            </span>
          )}
        </div>
      </div>

      {/* Action feedback banner if triggered */}
      {actionFeedback && (
        <div
          role="status"
          aria-live="polite"
          className="text-[11px] font-medium text-accentBlue bg-accentBlue/10 border border-accentBlue/25 rounded-button px-3 py-1.5 flex items-center gap-1.5 animate-fadeIn"
        >
          <Sparkles className="w-3 h-3" />
          <span>{actionFeedback}</span>
        </div>
      )}

      {/* In-place Editable Textarea with AI Refinement Pulse Overlay */}
      <div className="relative flex flex-col gap-1">
        <label htmlFor={`card-text-${card.platform}`} className="sr-only">
          Edit script for {config?.name || card.platform}
        </label>
        <textarea
          id={`card-text-${card.platform}`}
          value={localContent}
          onChange={handleContentChange}
          onBlur={handleBlur}
          rows={7}
          disabled={isRefining}
          spellCheck={false}
          className={cn(
            'w-full bg-elevated/70 border border-borderSubtle rounded-input p-3.5 text-textPrimary text-xs md:text-sm font-sans leading-relaxed focus:border-accentBlue focus:ring-1 focus:ring-accentBlue focus:outline-none transition-colors resize-y min-h-[170px]',
            isRefining && 'opacity-60 pointer-events-none'
          )}
          placeholder="Platform script content..."
        />

        {/* Inline pulse / loading indicator during AI refinement */}
        {isRefining && (
          <div
            role="status"
            aria-live="polite"
            className="absolute inset-0 bg-surface/85 backdrop-blur-[2px] rounded-input flex flex-col items-center justify-center gap-2 z-10 border border-accentBlue/40 animate-pulse p-4 text-center"
          >
            <div className="inline-flex items-center gap-2 px-3 py-1.5 rounded-pill bg-elevated border border-accentBlue/30 text-xs font-medium text-accentBlue shadow-sm">
              <Sparkles className="w-3.5 h-3.5 animate-spin text-accentBlue" />
              <span>
                {refiningAction === 'punchier_hook'
                  ? 'Refining hook with AI...'
                  : refiningAction === 'shorter'
                  ? 'Condensing length with AI...'
                  : 'Scrubbing slop clichés with AI...'}
              </span>
            </div>
            <span className="text-[10px] text-textSecondary">
              Applying platform constraints and anti-slop rules
            </span>
          </div>
        )}

        <div className="flex items-center justify-between text-[10px] text-textTertiary px-1">
          <span>Markdown supported</span>
          <span className="flex items-center gap-1">
            {saveStatus === 'saving' ? (
              <>
                <RefreshCw className="w-2.5 h-2.5 animate-spin text-accentBlue" />
                <span className="text-accentBlue">Saving changes...</span>
              </>
            ) : saveStatus === 'saved' ? (
              <>
                <Check className="w-2.5 h-2.5 text-textSecondary" />
                <span>All edits saved</span>
              </>
            ) : saveStatus === 'error' ? (
              <span className="text-statusDanger">Auto-save failed (retry on blur)</span>
            ) : (
              <span>All edits preserved</span>
            )}
          </span>
        </div>
      </div>

      {/* Card Footer: Quick AI Action Buttons & 1-Click Copy */}
      <div className="flex flex-wrap items-center justify-between gap-2 pt-2 border-t border-borderSubtle/60 mt-auto">
        {/* Left: Quick AI Action Buttons */}
        <div className="flex flex-wrap items-center gap-1.5">
          <button
            type="button"
            disabled={isRefining}
            onClick={() => handleRefine('punchier_hook')}
            title="Sharpen the opening sentence with a pattern-interrupt hook"
            className={cn(
              'inline-flex items-center gap-1 px-2.5 py-1.5 rounded-button text-[11px] bg-elevated border border-borderSubtle text-textSecondary hover:text-textPrimary hover:border-borderHover active:scale-[0.97] transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accentBlue',
              isRefining && refiningAction === 'punchier_hook' && 'border-accentBlue text-accentBlue',
              isRefining && 'opacity-60 cursor-not-allowed'
            )}
          >
            <Sparkles
              className={cn(
                'w-3 h-3 text-accentBlue',
                isRefining && refiningAction === 'punchier_hook' && 'animate-spin'
              )}
            />
            <span>Punchier Hook</span>
          </button>

          <button
            type="button"
            disabled={isRefining}
            onClick={() => handleRefine('shorter')}
            title="Condense length by ~30% eliminating intro warm-ups"
            className={cn(
              'inline-flex items-center gap-1 px-2.5 py-1.5 rounded-button text-[11px] bg-elevated border border-borderSubtle text-textSecondary hover:text-textPrimary hover:border-borderHover active:scale-[0.97] transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accentBlue',
              isRefining && refiningAction === 'shorter' && 'border-statusWarning text-statusWarning',
              isRefining && 'opacity-60 cursor-not-allowed'
            )}
          >
            <Scissors
              className={cn(
                'w-3 h-3 text-statusWarning',
                isRefining && refiningAction === 'shorter' && 'animate-spin'
              )}
            />
            <span>Make Shorter</span>
          </button>

          <button
            type="button"
            disabled={isRefining}
            onClick={() => handleRefine('deslop')}
            title="Scan and cleanse generic AI clichés into authentic founder voice"
            className={cn(
              'inline-flex items-center gap-1 px-2.5 py-1.5 rounded-button text-[11px] bg-elevated border border-borderSubtle text-textSecondary hover:text-textPrimary hover:border-borderHover active:scale-[0.97] transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accentBlue',
              isRefining && refiningAction === 'deslop' && 'border-statusSuccess text-statusSuccess',
              isRefining && 'opacity-60 cursor-not-allowed'
            )}
          >
            <Shield
              className={cn(
                'w-3 h-3 text-statusSuccess',
                isRefining && refiningAction === 'deslop' && 'animate-spin'
              )}
            />
            <span>De-Slop</span>
          </button>
        </div>

        {/* Right: 1-Click Copy with Native Green Checkmark Transition */}
        <button
          type="button"
          onClick={handleCopy}
          aria-live="polite"
          className={cn(
            'inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-button text-xs font-semibold border transition-all duration-150 active:scale-[0.97] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accentBlue ml-auto',
            isCopied
              ? 'bg-[#30D158] text-black border-[#30D158] shadow-sm'
              : 'bg-elevated border-borderSubtle text-textPrimary hover:bg-elevated/80 hover:border-borderHover'
          )}
        >
          {isCopied ? (
            <>
              <Check className="w-3.5 h-3.5 stroke-[2.5]" />
              <span>Copied!</span>
            </>
          ) : (
            <>
              <Copy className="w-3.5 h-3.5" />
              <span>Copy Script</span>
            </>
          )}
        </button>
      </div>
    </div>
  );
}
