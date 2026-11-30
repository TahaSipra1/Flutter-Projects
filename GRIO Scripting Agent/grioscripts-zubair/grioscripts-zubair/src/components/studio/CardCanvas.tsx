'use client';

import React, { useState, useMemo, useCallback, useRef, useEffect } from 'react';
import {
  CardState,
  CATEGORIES,
  PLATFORMS_CONFIG,
  PlatformCategory,
  PlatformId,
} from './types';
import { CampaignCard } from './CampaignCard';
import { cn } from '@/lib/utils';
import {
  Download,
  Copy,
  Check,
  ChevronDown,
  Sparkles,
  Layers,
  FileText,
  FileCode,
  Zap,
  Terminal,
} from 'lucide-react';

interface CardCanvasProps {
  topic: string;
  angleStyle: string;
  targetAudience: string;
  cards: Record<PlatformId, CardState>;
  orderedPlatformIds: PlatformId[];
  isGenerating: boolean;
  onUpdateContent: (platform: PlatformId, newContent: string) => void;
  onRetryCard?: (platform: PlatformId) => void;
  className?: string;
}

export function CardCanvas({
  topic,
  angleStyle,
  targetAudience,
  cards,
  orderedPlatformIds,
  isGenerating,
  onUpdateContent,
  onRetryCard,
  className,
}: CardCanvasProps) {
  const [activeCategory, setActiveCategory] = useState<PlatformCategory>('all');
  const [isExportOpen, setIsExportOpen] = useState(false);
  const [isCopyAllSuccess, setIsCopyAllSuccess] = useState(false);
  const [exportNotice, setExportNotice] = useState<string | null>(null);

  const exportMenuRef = useRef<HTMLDivElement>(null);
  const copyAllTimerRef = useRef<NodeJS.Timeout | null>(null);
  const noticeTimerRef = useRef<NodeJS.Timeout | null>(null);

  useEffect(() => {
    return () => {
      if (copyAllTimerRef.current) clearTimeout(copyAllTimerRef.current);
      if (noticeTimerRef.current) clearTimeout(noticeTimerRef.current);
    };
  }, []);

  // Close dropdown on outside click
  useEffect(() => {
    function handleClickOutside(event: MouseEvent) {
      if (
        exportMenuRef.current &&
        !exportMenuRef.current.contains(event.target as Node)
      ) {
        setIsExportOpen(false);
      }
    }
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  // Compute stats across ordered active cards
  const totalCardsCount = orderedPlatformIds.length;
  const readyCards = useMemo(() => {
    return orderedPlatformIds
      .map((id) => cards[id])
      .filter((c) => c && c.status === 'ready');
  }, [orderedPlatformIds, cards]);

  const readyCount = readyCards.length;
  const errorCount = orderedPlatformIds
    .map((id) => cards[id])
    .filter((c) => c && c.status === 'error').length;

  // Filter visible cards by right-side category filter tabs
  const filteredPlatformIds = useMemo(() => {
    if (activeCategory === 'all') return orderedPlatformIds;
    return orderedPlatformIds.filter(
      (id) => PLATFORMS_CONFIG[id].category === activeCategory
    );
  }, [orderedPlatformIds, activeCategory]);

  // Generate compiled markdown string
  const compileMarkdown = useCallback(() => {
    let md = `# GRIO Distribution Campaign\n`;
    md += `**Topic:** ${topic || 'Untitled'}\n`;
    md += `**Angle:** ${angleStyle}\n`;
    if (targetAudience) md += `**Target Audience:** ${targetAudience}\n`;
    md += `**Generated:** ${new Date().toLocaleDateString()} - ${readyCount} Native Platforms Ready\n\n`;
    md += `---\n\n`;

    readyCards.forEach((c) => {
      const cfg = PLATFORMS_CONFIG[c.platform];
      md += `## [${cfg.name}] - ${c.formatType}\n`;
      md += `${c.content}\n\n`;
      md += `---\n\n`;
    });

    return md;
  }, [topic, angleStyle, targetAudience, readyCount, readyCards]);

  // Export handlers
  const handleDownloadMarkdown = useCallback(() => {
    const md = compileMarkdown();
    const blob = new Blob([md], { type: 'text/markdown;charset=utf-8' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `grio-campaign-${Date.now()}.md`;
    a.click();
    URL.revokeObjectURL(url);
    setIsExportOpen(false);
    setExportNotice('Campaign downloaded as Markdown (.md)!');
    if (noticeTimerRef.current) clearTimeout(noticeTimerRef.current);
    noticeTimerRef.current = setTimeout(() => setExportNotice(null), 2500);
  }, [compileMarkdown]);

  const handleDownloadText = useCallback(() => {
    const md = compileMarkdown();
    const blob = new Blob([md], { type: 'text/plain;charset=utf-8' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `grio-campaign-${Date.now()}.txt`;
    a.click();
    URL.revokeObjectURL(url);
    setIsExportOpen(false);
    setExportNotice('Campaign downloaded as Plain Text (.txt)!');
    if (noticeTimerRef.current) clearTimeout(noticeTimerRef.current);
    noticeTimerRef.current = setTimeout(() => setExportNotice(null), 2500);
  }, [compileMarkdown]);

  const handleCopyAll = useCallback(async () => {
    const md = compileMarkdown();
    try {
      await navigator.clipboard.writeText(md);
      setIsCopyAllSuccess(true);
      setIsExportOpen(false);
      setExportNotice('All ready cards copied to clipboard!');
      if (copyAllTimerRef.current) clearTimeout(copyAllTimerRef.current);
      copyAllTimerRef.current = setTimeout(() => {
        setIsCopyAllSuccess(false);
      }, 2000);
      if (noticeTimerRef.current) clearTimeout(noticeTimerRef.current);
      noticeTimerRef.current = setTimeout(() => setExportNotice(null), 2500);
    } catch (err) {
      console.error('Failed to copy all to clipboard:', err);
    }
  }, [compileMarkdown]);

  // EMPTY STATE: When no generation has been launched
  if (totalCardsCount === 0) {
    return (
      <section
        className={cn(
          'flex-1 bg-surface/40 border border-dashed border-borderSubtle rounded-card p-8 md:p-14 flex flex-col items-center justify-center text-center gap-6 min-h-[560px]',
          className
        )}
        aria-label="Empty Canvas"
      >
        <div className="w-16 h-16 rounded-2xl bg-elevated border border-borderSubtle flex items-center justify-center text-accentBlue shadow-sm">
          <Sparkles className="w-8 h-8" />
        </div>

        <div className="flex flex-col gap-2 max-w-lg">
          <h2 className="text-xl md:text-2xl font-semibold tracking-tight text-textPrimary">
            Studio Canvas Ready
          </h2>
          <p className="text-xs md:text-sm text-textSecondary leading-relaxed">
            Select your target channels on the left, enter your core launch narrative, and execute{' '}
            <strong className="text-textPrimary">Generate</strong> to stream live, anti-slop distribution cards in parallel.
          </p>
        </div>

        {/* Feature Highlights Pills */}
        <div className="flex flex-wrap items-center justify-center gap-2 max-w-md pt-2">
          <div className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-pill bg-elevated border border-borderSubtle text-xs text-textSecondary">
            <Zap className="w-3.5 h-3.5 text-accentBlue" />
            <span>Real-time SSE Streaming</span>
          </div>
          <div className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-pill bg-elevated border border-borderSubtle text-xs text-textSecondary">
            <Layers className="w-3.5 h-3.5 text-statusSuccess" />
            <span>14 Native Format Archetypes</span>
          </div>
          <div className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-pill bg-elevated border border-borderSubtle text-xs text-textSecondary">
            <Terminal className="w-3.5 h-3.5 text-statusWarning" />
            <span>Zero Third-Party Toast Bloat</span>
          </div>
        </div>
      </section>
    );
  }

  // ACTIVE CANVAS STATE
  return (
    <section
      className={cn('flex-1 flex flex-col gap-5 min-w-0', className)}
      aria-label="Progressive Card Canvas"
    >
      {/* Canvas Top Bar */}
      <header className="bg-surface border border-borderSubtle rounded-card p-4 md:px-6 flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 shadow-sm">
        {/* Left: Active campaign title & progress indicator */}
        <div className="flex flex-col gap-1 min-w-0">
          <div className="flex items-center gap-2">
            <h2 className="text-base font-semibold text-textPrimary tracking-tight truncate max-w-md">
              {topic ? `Campaign: ${topic}` : 'Distribution Campaign'}
            </h2>
          </div>

          <div className="flex items-center gap-2 text-xs text-textSecondary">
            {/* Progress counter badge */}
            <span className="inline-flex items-center gap-1.5 font-medium text-textPrimary">
              <span className="relative flex h-2 w-2">
                {isGenerating ? (
                  <>
                    <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-accentBlue opacity-75"></span>
                    <span className="relative inline-flex rounded-full h-2 w-2 bg-accentBlue"></span>
                  </>
                ) : (
                  <span className="relative inline-flex rounded-full h-2 w-2 bg-statusSuccess"></span>
                )}
              </span>
              <span>
                {readyCount} of {totalCardsCount} Platforms Ready
              </span>
            </span>

            {errorCount > 0 && (
              <span className="text-statusDanger font-medium">
                ({errorCount} failed)
              </span>
            )}
          </div>
        </div>

        {/* Right: Category filter tabs & Export dropdown */}
        <div className="flex flex-wrap items-center gap-2.5 ml-auto">
          {/* Category Tabs for right-hand view */}
          <div
            role="tablist"
            aria-label="Filter canvas cards"
            className="flex items-center gap-1 bg-elevated/70 p-1 rounded-pill border border-borderSubtle"
          >
            {CATEGORIES.map((cat) => {
              const isSelected = activeCategory === cat.id;
              return (
                <button
                  key={cat.id}
                  type="button"
                  role="tab"
                  aria-selected={isSelected}
                  onClick={() => setActiveCategory(cat.id)}
                  className={cn(
                    'px-2.5 py-1 rounded-pill text-[11px] font-medium transition-all active:scale-[0.97] focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-accentBlue',
                    isSelected
                      ? 'bg-accentBlue text-white shadow-sm'
                      : 'text-textSecondary hover:text-textPrimary'
                  )}
                >
                  {cat.label}
                </button>
              );
            })}
          </div>

          {/* Export Campaign Dropdown Button */}
          <div className="relative" ref={exportMenuRef}>
            <button
              type="button"
              disabled={readyCount === 0}
              onClick={() => setIsExportOpen(!isExportOpen)}
              className={cn(
                'inline-flex items-center gap-1.5 px-3.5 py-2 rounded-button text-xs font-semibold border transition-all active:scale-[0.97] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accentBlue',
                readyCount > 0
                  ? 'bg-elevated border-borderSubtle text-textPrimary hover:border-borderHover hover:bg-elevated/80'
                  : 'bg-elevated/40 border-borderSubtle text-textTertiary cursor-not-allowed opacity-50'
              )}
            >
              {isCopyAllSuccess ? (
                <>
                  <Check className="w-3.5 h-3.5 text-statusSuccess" />
                  <span className="text-statusSuccess">All Copied!</span>
                </>
              ) : (
                <>
                  <Download className="w-3.5 h-3.5 text-accentBlue" />
                  <span>Export Campaign</span>
                  <ChevronDown className="w-3 h-3 text-textSecondary" />
                </>
              )}
            </button>

            {/* Dropdown Menu */}
            {isExportOpen && (
              <div
                role="menu"
                className="absolute right-0 top-full mt-1.5 w-56 rounded-card bg-elevated border border-borderHover shadow-xl p-1.5 z-50 flex flex-col gap-0.5 animate-fadeIn"
              >
                <button
                  type="button"
                  role="menuitem"
                  onClick={handleDownloadMarkdown}
                  className="w-full text-left px-3 py-2 rounded-button text-xs text-textPrimary hover:bg-surface flex items-center gap-2.5 transition-colors"
                >
                  <FileCode className="w-3.5 h-3.5 text-accentBlue" />
                  <span>Download Markdown (.md)</span>
                </button>

                <button
                  type="button"
                  role="menuitem"
                  onClick={handleDownloadText}
                  className="w-full text-left px-3 py-2 rounded-button text-xs text-textPrimary hover:bg-surface flex items-center gap-2.5 transition-colors"
                >
                  <FileText className="w-3.5 h-3.5 text-statusWarning" />
                  <span>Download Plain Text (.txt)</span>
                </button>

                <div className="h-px bg-borderSubtle my-1" />

                <button
                  type="button"
                  role="menuitem"
                  onClick={handleCopyAll}
                  className="w-full text-left px-3 py-2 rounded-button text-xs text-textPrimary hover:bg-surface flex items-center gap-2.5 transition-colors"
                >
                  <Copy className="w-3.5 h-3.5 text-statusSuccess" />
                  <span>Copy All to Clipboard</span>
                </button>
              </div>
            )}
          </div>
        </div>
      </header>

      {/* Export notification banner with inline feedback */}
      {exportNotice && (
        <div
          role="status"
          aria-live="polite"
          className="bg-accentBlue/10 border border-accentBlue/30 text-accentBlue rounded-card px-4 py-2.5 text-xs font-medium flex items-center gap-2 shadow-sm animate-fadeIn"
        >
          <Sparkles className="w-4 h-4 text-accentBlue" />
          <span>{exportNotice}</span>
        </div>
      )}

      {/* Multi-Column Progressive Card Grid */}
      <div
        className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-2 2xl:grid-cols-3 gap-5"
        role="feed"
        aria-label="Distribution cards feed"
      >
        {filteredPlatformIds.map((platformId) => {
          const card = cards[platformId];
          if (!card) return null;

          return (
            <CampaignCard
              key={platformId}
              card={card}
              onUpdateContent={onUpdateContent}
              onRetry={onRetryCard}
            />
          );
        })}
      </div>

      {filteredPlatformIds.length === 0 && (
        <div className="bg-surface/50 border border-borderSubtle rounded-card p-10 text-center text-xs text-textSecondary">
          No cards generated in the{' '}
          <strong className="text-textPrimary capitalize">{activeCategory}</strong>{' '}
          category. Select [All] to view all generated cards.
        </div>
      )}
    </section>
  );
}
