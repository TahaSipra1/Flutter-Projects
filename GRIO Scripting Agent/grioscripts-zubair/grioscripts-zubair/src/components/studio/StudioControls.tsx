'use client';

import React, { useState, useCallback } from 'react';
import {
  ANGLE_OPTIONS,
  PlatformCategory,
  PlatformId,
  SubOptionsState,
} from './types';
import { CategoryFilter } from './CategoryFilter';
import { PlatformChips } from './PlatformChips';
import { cn } from '@/lib/utils';
import {
  Zap,
  Sliders,
  ChevronDown,
  Sparkles,
  Layers,
  MessageSquare,
  Twitter,
  Video,
  Camera,
  RotateCcw,
} from 'lucide-react';

interface StudioControlsProps {
  topic: string;
  onTopicChange: (topic: string) => void;
  angleStyle: string;
  onAngleStyleChange: (angle: string) => void;
  targetAudience: string;
  onTargetAudienceChange: (audience: string) => void;
  selectedPlatforms: PlatformId[];
  onTogglePlatform: (id: PlatformId) => void;
  onSelectAllVisible: (ids: PlatformId[]) => void;
  onDeselectAllVisible: (ids: PlatformId[]) => void;
  subOptions: SubOptionsState;
  onUpdateSubOptions: (updates: Partial<SubOptionsState>) => void;
  onGenerate: () => void;
  isGenerating: boolean;
  className?: string;
}

const SAMPLE_IDEAS = [
  'How we got our first 100 paying SaaS customers with $0 ad spend',
  'Why modern microservices architectures fail 90% of early-stage startups',
  'We open-sourced our core backend engine today - here is what broke',
];

export function StudioControls({
  topic,
  onTopicChange,
  angleStyle,
  onAngleStyleChange,
  targetAudience,
  onTargetAudienceChange,
  selectedPlatforms,
  onTogglePlatform,
  onSelectAllVisible,
  onDeselectAllVisible,
  subOptions,
  onUpdateSubOptions,
  onGenerate,
  isGenerating,
  className,
}: StudioControlsProps) {
  const [activeCategory, setActiveCategory] = useState<PlatformCategory>('all');
  const [isSubOptionsOpen, setIsSubOptionsOpen] = useState(true);

  const topicMax = 2000;
  const audienceMax = 250;
  const topicCharsLeft = topicMax - topic.length;
  const audienceCharsLeft = audienceMax - targetAudience.length;

  const canGenerate =
    topic.trim().length > 0 && selectedPlatforms.length > 0 && !isGenerating;

  // Keyboard shortcut: Cmd+Enter or Ctrl+Enter to trigger generation
  const handleKeyDown = useCallback(
    (e: React.KeyboardEvent<HTMLTextAreaElement>) => {
      if ((e.metaKey || e.ctrlKey) && e.key === 'Enter') {
        if (canGenerate) {
          e.preventDefault();
          onGenerate();
        }
      }
    },
    [canGenerate, onGenerate]
  );

  const handleApplySample = (sample: string) => {
    onTopicChange(sample);
  };

  const handleReset = () => {
    onTopicChange('');
    onTargetAudienceChange('');
  };

  // Check if any active sub-options platforms are selected
  const hasReddit = selectedPlatforms.includes('reddit');
  const hasX = selectedPlatforms.includes('x');
  const hasYouTube = selectedPlatforms.includes('youtube');
  const hasInstagram = selectedPlatforms.includes('instagram');
  const hasSubOptions = hasReddit || hasX || hasYouTube || hasInstagram;

  return (
    <aside
      className={cn(
        'w-full lg:w-[380px] shrink-0 bg-surface border border-borderSubtle rounded-card p-5 flex flex-col gap-5 shadow-sm',
        className
      )}
      aria-label="Studio Input Controls Panel"
    >
      {/* Header */}
      <div className="flex items-center justify-between border-b border-borderSubtle/60 pb-3">
        <div className="flex items-center gap-2">
          <div className="w-7 h-7 rounded-button bg-accentBlue/15 border border-accentBlue/30 flex items-center justify-center text-accentBlue">
            <Sliders className="w-3.5 h-3.5" />
          </div>
          <div>
            <h2 className="text-sm font-semibold text-textPrimary tracking-tight">
              Distribution Controls
            </h2>
            <p className="text-[11px] text-textSecondary">
              Configure parameters & channels
            </p>
          </div>
        </div>

        {topic && (
          <button
            type="button"
            onClick={handleReset}
            className="text-[11px] text-textTertiary hover:text-textPrimary flex items-center gap-1 transition-colors"
            title="Clear inputs"
          >
            <RotateCcw className="w-3 h-3" />
            <span>Clear</span>
          </button>
        )}
      </div>

      {/* 1. TOPIC / IDEA TEXTAREA */}
      <div className="flex flex-col gap-1.5">
        <div className="flex items-center justify-between">
          <label
            htmlFor="studio-topic-input"
            className="text-xs font-semibold text-textPrimary uppercase tracking-wider"
          >
            Topic / Core Idea <span className="text-accentBlue">*</span>
          </label>
          <span
            className={cn(
              'text-[10px] font-mono',
              topicCharsLeft < 100 ? 'text-statusWarning font-bold' : 'text-textTertiary'
            )}
          >
            {topic.length.toLocaleString()} / {topicMax.toLocaleString()}
          </span>
        </div>

        <textarea
          id="studio-topic-input"
          value={topic}
          onChange={(e) => onTopicChange(e.target.value.slice(0, topicMax))}
          onKeyDown={handleKeyDown}
          rows={4}
          placeholder="Enter product topic, launch narrative, engineering postmortem, or growth milestone..."
          className="w-full bg-elevated/70 border border-borderSubtle rounded-input p-3 text-xs md:text-sm text-textPrimary placeholder:text-textTertiary focus:border-accentBlue focus:ring-1 focus:ring-accentBlue focus:outline-none transition-colors resize-y leading-relaxed"
        />

        {/* Quick sample prompt chips */}
        {!topic && (
          <div className="flex flex-col gap-1 pt-0.5">
            <span className="text-[10px] text-textTertiary flex items-center gap-1">
              <Sparkles className="w-2.5 h-2.5 text-accentBlue" />
              <span>Quick inspiration:</span>
            </span>
            <div className="flex flex-col gap-1">
              {SAMPLE_IDEAS.map((idea, idx) => (
                <button
                  key={idx}
                  type="button"
                  onClick={() => handleApplySample(idea)}
                  className="text-left text-[11px] text-textSecondary hover:text-accentBlue bg-elevated/40 hover:bg-elevated border border-borderSubtle/60 rounded-button px-2 py-1 transition-colors truncate"
                >
                  "{idea}"
                </button>
              ))}
            </div>
          </div>
        )}
      </div>

      {/* 2. ANGLE / STYLE DROPDOWN */}
      <div className="flex flex-col gap-1.5">
        <label
          htmlFor="studio-angle-select"
          className="text-xs font-semibold text-textPrimary uppercase tracking-wider"
        >
          Angle / Tonology <span className="text-accentBlue">*</span>
        </label>

        <div className="relative">
          <select
            id="studio-angle-select"
            value={angleStyle}
            onChange={(e) => onAngleStyleChange(e.target.value)}
            className="w-full appearance-none bg-elevated/80 border border-borderSubtle rounded-input px-3 py-2 text-xs text-textPrimary focus:border-accentBlue focus:ring-1 focus:ring-accentBlue focus:outline-none transition-colors pr-8 font-medium cursor-pointer"
          >
            {ANGLE_OPTIONS.map((opt) => (
              <option key={opt.id} value={opt.id} className="bg-surface text-textPrimary">
                {opt.label}
              </option>
            ))}
          </select>
          <ChevronDown className="w-4 h-4 text-textSecondary absolute right-2.5 top-1/2 -translate-y-1/2 pointer-events-none" />
        </div>

        {/* Angle description helper */}
        <p className="text-[11px] text-textTertiary">
          {ANGLE_OPTIONS.find((a) => a.id === angleStyle)?.description}
        </p>
      </div>

      {/* 3. TARGET AUDIENCE INPUT */}
      <div className="flex flex-col gap-1.5">
        <div className="flex items-center justify-between">
          <label
            htmlFor="studio-audience-input"
            className="text-xs font-semibold text-textPrimary uppercase tracking-wider"
          >
            Target Audience <span className="text-textTertiary">(Optional)</span>
          </label>
          <span className="text-[10px] font-mono text-textTertiary">
            {targetAudience.length} / {audienceMax}
          </span>
        </div>

        <input
          id="studio-audience-input"
          type="text"
          value={targetAudience}
          onChange={(e) =>
            onTargetAudienceChange(e.target.value.slice(0, audienceMax))
          }
          placeholder="e.g. Bootstrapped SaaS founders, system architects"
          className="w-full bg-elevated/70 border border-borderSubtle rounded-input px-3 py-2 text-xs text-textPrimary placeholder:text-textTertiary focus:border-accentBlue focus:ring-1 focus:ring-accentBlue focus:outline-none transition-colors"
        />
      </div>

      {/* 4. CATEGORY FILTER PILLS */}
      <div className="flex flex-col gap-2 pt-1 border-t border-borderSubtle/60">
        <div className="flex items-center justify-between">
          <span className="text-xs font-semibold text-textPrimary uppercase tracking-wider">
            Platform Categories
          </span>
          <span className="text-[11px] text-textTertiary">Filter chips</span>
        </div>

        <CategoryFilter
          activeCategory={activeCategory}
          onSelectCategory={setActiveCategory}
          size="sm"
        />
      </div>

      {/* 5. PLATFORM MULTI-SELECT CHIPS */}
      <div className="flex flex-col gap-2">
        <PlatformChips
          selectedPlatforms={selectedPlatforms}
          onTogglePlatform={onTogglePlatform}
          onSelectAllVisible={onSelectAllVisible}
          onDeselectAllVisible={onDeselectAllVisible}
          activeCategory={activeCategory}
        />
      </div>

      {/* 6. CONTEXTUAL SUB-OPTIONS DRAWER */}
      {hasSubOptions && (
        <div className="border border-borderSubtle rounded-card bg-elevated/30 overflow-hidden transition-all">
          <button
            type="button"
            onClick={() => setIsSubOptionsOpen(!isSubOptionsOpen)}
            className="w-full px-3.5 py-2.5 flex items-center justify-between text-xs font-semibold text-textPrimary hover:bg-elevated/60 transition-colors"
          >
            <div className="flex items-center gap-2">
              <Layers className="w-3.5 h-3.5 text-accentBlue" />
              <span>Platform Contextual Options</span>
            </div>
            <ChevronDown
              className={cn(
                'w-3.5 h-3.5 text-textSecondary transition-transform duration-200',
                isSubOptionsOpen ? 'rotate-180' : ''
              )}
            />
          </button>

          {isSubOptionsOpen && (
            <div className="p-3.5 pt-1 border-t border-borderSubtle/60 flex flex-col gap-3">
              {/* Reddit: Subreddit input */}
              {hasReddit && (
                <div className="flex flex-col gap-1">
                  <label
                    htmlFor="sub-option-reddit"
                    className="text-[11px] font-medium text-textSecondary flex items-center gap-1.5"
                  >
                    <span className="w-2 h-2 rounded-full bg-[#FF4500]" />
                    <span>Reddit Subreddit</span>
                  </label>
                  <input
                    id="sub-option-reddit"
                    type="text"
                    value={subOptions.redditSubreddit}
                    onChange={(e) =>
                      onUpdateSubOptions({ redditSubreddit: e.target.value })
                    }
                    placeholder="e.g. r/SaaS, r/startups"
                    className="bg-elevated border border-borderSubtle rounded-input px-2.5 py-1.5 text-xs text-textPrimary focus:border-accentBlue focus:outline-none"
                  />
                </div>
              )}

              {/* X: Thread toggle */}
              {hasX && (
                <div className="flex items-center justify-between py-1">
                  <div className="flex items-center gap-1.5 text-[11px] text-textSecondary">
                    <span className="w-2 h-2 rounded-full bg-white" />
                    <span>X Format</span>
                  </div>
                  <button
                    type="button"
                    onClick={() =>
                      onUpdateSubOptions({ xIsThread: !subOptions.xIsThread })
                    }
                    className={cn(
                      'px-2.5 py-1 rounded-pill text-[11px] font-medium border transition-colors',
                      subOptions.xIsThread
                        ? 'bg-accentBlue/20 text-accentBlue border-accentBlue/40'
                        : 'bg-elevated text-textSecondary border-borderSubtle'
                    )}
                  >
                    {subOptions.xIsThread ? 'Multi-Post Thread' : 'Single Tweet'}
                  </button>
                </div>
              )}

              {/* YouTube: Shorts toggle */}
              {hasYouTube && (
                <div className="flex items-center justify-between py-1">
                  <div className="flex items-center gap-1.5 text-[11px] text-textSecondary">
                    <span className="w-2 h-2 rounded-full bg-[#FF0000]" />
                    <span>YouTube Script</span>
                  </div>
                  <button
                    type="button"
                    onClick={() =>
                      onUpdateSubOptions({
                        youtubeIsShort: !subOptions.youtubeIsShort,
                      })
                    }
                    className={cn(
                      'px-2.5 py-1 rounded-pill text-[11px] font-medium border transition-colors',
                      subOptions.youtubeIsShort
                        ? 'bg-accentBlue/20 text-accentBlue border-accentBlue/40'
                        : 'bg-elevated text-textSecondary border-borderSubtle'
                    )}
                  >
                    {subOptions.youtubeIsShort ? 'Shorts (<60s)' : 'Long-Form'}
                  </button>
                </div>
              )}

              {/* Instagram: Reel vs Carousel toggle */}
              {hasInstagram && (
                <div className="flex items-center justify-between py-1">
                  <div className="flex items-center gap-1.5 text-[11px] text-textSecondary">
                    <span className="w-2 h-2 rounded-full bg-[#E1306C]" />
                    <span>Instagram Style</span>
                  </div>
                  <button
                    type="button"
                    onClick={() =>
                      onUpdateSubOptions({
                        instagramMode:
                          subOptions.instagramMode === 'reel'
                            ? 'carousel'
                            : 'reel',
                      })
                    }
                    className={cn(
                      'px-2.5 py-1 rounded-pill text-[11px] font-medium border transition-colors',
                      subOptions.instagramMode === 'carousel'
                        ? 'bg-[#E1306C]/20 text-[#E1306C] border-[#E1306C]/40'
                        : 'bg-elevated text-textSecondary border-borderSubtle'
                    )}
                  >
                    {subOptions.instagramMode === 'carousel'
                      ? 'Carousel Blueprint'
                      : 'Reel Script'}
                  </button>
                </div>
              )}
            </div>
          )}
        </div>
      )}

      {/* 7. PRIMARY CTA: [ ⚡ Generate X Platforms ] */}
      <div className="pt-2 mt-auto flex flex-col gap-2">
        <button
          type="button"
          disabled={!canGenerate}
          onClick={onGenerate}
          className={cn(
            'w-full py-3 px-4 rounded-button font-semibold text-xs md:text-sm flex items-center justify-center gap-2 shadow-sm transition-all duration-150 min-h-[44px] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accentBlue active:scale-[0.98]',
            canGenerate
              ? 'bg-accentBlue text-white hover:bg-accentBlueHover'
              : 'bg-elevated text-textTertiary border border-borderSubtle cursor-not-allowed opacity-60'
          )}
        >
          {isGenerating ? (
            <>
              <div className="w-4 h-4 border-2 border-white/30 border-t-white rounded-full animate-spin" />
              <span>Generating {selectedPlatforms.length} Platforms...</span>
            </>
          ) : (
            <>
              <Zap className="w-4 h-4 fill-current text-white" />
              <span>
                ⚡ Generate {selectedPlatforms.length}{' '}
                {selectedPlatforms.length === 1 ? 'Platform' : 'Platforms'}
              </span>
            </>
          )}
        </button>

        <div className="flex items-center justify-between text-[11px] text-textTertiary px-1">
          <span>Press ⌘+Enter to execute</span>
          <span>Zero-slop verified</span>
        </div>
      </div>
    </aside>
  );
}
