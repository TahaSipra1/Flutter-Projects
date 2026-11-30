'use client';

import React, { useState, useCallback, useRef, useEffect, Suspense } from 'react';
import Link from 'next/link';
import { useSearchParams } from 'next/navigation';
import {
  ALL_PLATFORM_IDS,
  CardState,
  PLATFORMS_CONFIG,
  PlatformId,
  SubOptionsState,
} from '@/components/studio/types';
import { StudioControls } from '@/components/studio/StudioControls';
import { CardCanvas } from '@/components/studio/CardCanvas';
import { cn } from '@/lib/utils';
import {
  Zap,
  FolderArchive,
  User,
  Sliders,
  LayoutGrid,
  RefreshCw,
  AlertCircle,
} from 'lucide-react';

function StudioContent() {
  const searchParams = useSearchParams();
  const campaignIdParam = searchParams.get('campaignId');

  // Campaign input state
  const [topic, setTopic] = useState('');
  const [angleStyle, setAngleStyle] = useState('founder_story');
  const [targetAudience, setTargetAudience] = useState('');
  const [selectedPlatforms, setSelectedPlatforms] = useState<PlatformId[]>(ALL_PLATFORM_IDS);

  // Dynamic contextual sub-options
  const [subOptions, setSubOptions] = useState<SubOptionsState>({
    redditSubreddit: 'r/SaaS',
    xIsThread: true,
    youtubeIsShort: true,
    instagramMode: 'reel',
    tiktokIsShort: true,
    threadsIsThread: true,
  });

  // Canvas card state
  const [cards, setCards] = useState<Record<PlatformId, CardState>>({} as Record<PlatformId, CardState>);
  const [orderedPlatformIds, setOrderedPlatformIds] = useState<PlatformId[]>([]);
  const [isGenerating, setIsGenerating] = useState(false);
  const [isLoadingCampaign, setIsLoadingCampaign] = useState(false);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [mobileTab, setMobileTab] = useState<'controls' | 'canvas'>('controls');
  const abortControllerRef = useRef<AbortController | null>(null);

  // Hydrate campaign from ?campaignId= URL query param
  useEffect(() => {
    if (!campaignIdParam) return;

    let isMounted = true;
    async function loadCampaign() {
      setIsLoadingCampaign(true);
      setLoadError(null);

      try {
        const res = await fetch(`/api/campaigns/${campaignIdParam}`);
        if (!res.ok) {
          throw new Error(`Failed to load campaign: status ${res.status}`);
        }

        const data = await res.json();
        const campaign = data.campaign || data;
        if (!isMounted || !campaign) return;

        // Hydrate form inputs
        setTopic(campaign.topic || '');
        setAngleStyle(campaign.angleStyle || 'founder_story');
        setTargetAudience(campaign.targetAudience || '');

        // Hydrate cards if present
        if (Array.isArray(campaign.cards) && campaign.cards.length > 0) {
          const loadedCards: Record<PlatformId, CardState> = {} as Record<PlatformId, CardState>;
          const loadedPlatforms: PlatformId[] = [];

          campaign.cards.forEach((c: {
            id?: string;
            platform?: string;
            formatType?: string;
            contentEdited?: string;
            contentRaw?: string;
            auditStatus?: 'PASSED' | 'WARN' | 'REMEDIATED';
            charCount?: number;
          }) => {
            const normPlatform = (c.platform || '').toLowerCase().replace('-', '_') as PlatformId;
            if (normPlatform && PLATFORMS_CONFIG[normPlatform]) {
              loadedPlatforms.push(normPlatform);
              const scriptContent = c.contentEdited || c.contentRaw || '';
              loadedCards[normPlatform] = {
                cardId: c.id,
                platform: normPlatform,
                formatType: c.formatType || PLATFORMS_CONFIG[normPlatform].defaultFormat,
                content: scriptContent,
                auditStatus: c.auditStatus || 'PASSED',
                charCount: c.charCount ?? scriptContent.length,
                status: 'ready',
              };
            }
          });

          if (loadedPlatforms.length > 0) {
            setSelectedPlatforms(loadedPlatforms);
            setOrderedPlatformIds(loadedPlatforms);
            setCards(loadedCards);
            setMobileTab('canvas');
          }
        }
      } catch (err: unknown) {
        if (isMounted) {
          console.error('Failed to hydrate campaign from URL param:', err);
          setLoadError((err as Error)?.message || 'Failed to retrieve campaign');
        }
      } finally {
        if (isMounted) {
          setIsLoadingCampaign(false);
        }
      }
    }

    loadCampaign();
    return () => {
      isMounted = false;
    };
  }, [campaignIdParam]);

  // Toggle single platform selection
  const handleTogglePlatform = useCallback((id: PlatformId) => {
    setSelectedPlatforms((prev) =>
      prev.includes(id) ? prev.filter((p) => p !== id) : [...prev, id]
    );
  }, []);

  // Select all visible platforms
  const handleSelectAllVisible = useCallback((ids: PlatformId[]) => {
    setSelectedPlatforms((prev) => {
      const set = new Set([...prev, ...ids]);
      return Array.from(set);
    });
  }, []);

  // Deselect all visible platforms
  const handleDeselectAllVisible = useCallback((ids: PlatformId[]) => {
    setSelectedPlatforms((prev) => prev.filter((p) => !ids.includes(p)));
  }, []);

  // Sub-options updates
  const handleUpdateSubOptions = useCallback((updates: Partial<SubOptionsState>) => {
    setSubOptions((prev) => ({ ...prev, ...updates }));
  }, []);

  // Update card content (in-place inline edits)
  const handleUpdateCardContent = useCallback(
    (platform: PlatformId, newContent: string) => {
      setCards((prev) => {
        const existing = prev[platform];
        if (!existing) return prev;
        return {
          ...prev,
          [platform]: {
            ...existing,
            content: newContent,
            charCount: newContent.length,
          },
        };
      });
    },
    []
  );

  // Main SSE Generation Dispatcher
  const handleGenerate = useCallback(async () => {
    if (!topic.trim() || selectedPlatforms.length === 0 || isGenerating) return;

    // Switch mobile view to canvas immediately
    setMobileTab('canvas');
    setIsGenerating(true);

    // Initialize ordered list and skeleton states for all chosen platforms
    setOrderedPlatformIds(selectedPlatforms);
    const initialCards: Record<PlatformId, CardState> = {} as Record<PlatformId, CardState>;

    selectedPlatforms.forEach((p) => {
      initialCards[p] = {
        platform: p,
        formatType: PLATFORMS_CONFIG[p].defaultFormat,
        content: '',
        auditStatus: 'PASSED',
        charCount: 0,
        status: 'skeleton',
      };
    });

    setCards(initialCards);

    // Build payload conforming to POST /api/campaigns/generate schema
    const platformPayloads = selectedPlatforms.map((p) => {
      const subOpts: Record<string, unknown> = {};
      if (p === 'reddit') subOpts.subreddit = subOptions.redditSubreddit;
      if (p === 'x') subOpts.isThread = subOptions.xIsThread;
      if (p === 'youtube') subOpts.isShort = subOptions.youtubeIsShort;
      if (p === 'instagram') subOpts.mode = subOptions.instagramMode;
      if (p === 'tiktok') subOpts.isShort = subOptions.tiktokIsShort;
      if (p === 'threads') subOpts.isThread = subOptions.threadsIsThread;

      return {
        platform: p,
        subOptions: Object.keys(subOpts).length > 0 ? subOpts : undefined,
      };
    });

    const requestBody = {
      topic: topic.trim(),
      angleStyle,
      targetAudience: targetAudience.trim() || undefined,
      platforms: platformPayloads,
    };

    if (abortControllerRef.current) {
      abortControllerRef.current.abort();
    }
    const abortController = new AbortController();
    abortControllerRef.current = abortController;

    try {
      const res = await fetch('/api/campaigns/generate', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(requestBody),
        signal: abortController.signal,
      });

      if (!res.ok) {
        let errorMsg = `Server returned status ${res.status}`;
        try {
          const errJson = await res.json();
          if (errJson?.error?.message) {
            errorMsg = errJson.error.message;
          }
        } catch {
          // ignore json parse error
        }
        throw new Error(errorMsg);
      }

      if (!res.body) {
        throw new Error('No readable stream returned by generation endpoint');
      }

      const reader = res.body.getReader();
      const decoder = new TextDecoder();
      let buffer = '';

      while (true) {
        const { done, value } = await reader.read();
        if (done) break;

        buffer += decoder.decode(value, { stream: true });
        const blocks = buffer.split('\n\n');
        buffer = blocks.pop() || '';

        for (const block of blocks) {
          const lines = block.split('\n');
          let eventType = '';
          let dataStr = '';

          for (const line of lines) {
            if (line.startsWith('event: ')) {
              eventType = line.slice(7).trim();
            } else if (line.startsWith('data: ')) {
              dataStr = line.slice(6).trim();
            }
          }

          if (eventType && dataStr) {
            try {
              const payload = JSON.parse(dataStr);

              if (eventType === 'card_ready') {
                const normPlatform = (payload.platform || '').toLowerCase().replace('-', '_') as PlatformId;
                if (normPlatform && PLATFORMS_CONFIG[normPlatform]) {
                  setCards((prev) => ({
                    ...prev,
                    [normPlatform]: {
                      cardId: payload.cardId,
                      platform: normPlatform,
                      formatType: payload.formatType || PLATFORMS_CONFIG[normPlatform].defaultFormat,
                      content: payload.content || '',
                      auditStatus: payload.auditStatus || 'PASSED',
                      charCount: payload.charCount ?? (payload.content || '').length,
                      status: 'ready',
                    },
                  }));
                }
              } else if (eventType === 'card_error') {
                const errPlatform = (payload.platform || '').toLowerCase().replace('-', '_') as PlatformId;
                if (errPlatform && PLATFORMS_CONFIG[errPlatform]) {
                  setCards((prev) => ({
                    ...prev,
                    [errPlatform]: {
                      platform: errPlatform,
                      formatType: PLATFORMS_CONFIG[errPlatform].defaultFormat,
                      content: '',
                      auditStatus: 'PASSED',
                      charCount: 0,
                      status: 'error',
                      error: payload.error || 'Generation failed for this platform',
                    },
                  }));
                }
              } else if (eventType === 'complete') {
                setIsGenerating(false);
              }
            } catch (parseErr) {
              console.error('Failed to parse SSE payload:', parseErr, dataStr);
            }
          }
        }
      }

      // Check trailing buffer
      if (buffer.trim()) {
        const lines = buffer.split('\n');
        let eventType = '';
        let dataStr = '';
        for (const line of lines) {
          if (line.startsWith('event: ')) eventType = line.slice(7).trim();
          else if (line.startsWith('data: ')) dataStr = line.slice(6).trim();
        }
        if (eventType === 'card_ready' && dataStr) {
          try {
            const payload = JSON.parse(dataStr);
            const normPlatform = (payload.platform || '').toLowerCase().replace('-', '_') as PlatformId;
            if (normPlatform && PLATFORMS_CONFIG[normPlatform]) {
              setCards((prev) => ({
                ...prev,
                [normPlatform]: {
                  cardId: payload.cardId,
                  platform: normPlatform,
                  formatType: payload.formatType || PLATFORMS_CONFIG[normPlatform].defaultFormat,
                  content: payload.content || '',
                  auditStatus: payload.auditStatus || 'PASSED',
                  charCount: payload.charCount ?? (payload.content || '').length,
                  status: 'ready',
                },
              }));
            }
          } catch (parseErr) {
            console.warn('Failed to parse trailing SSE payload:', parseErr, dataStr);
          }
        }
      }
    } catch (err: unknown) {
      if ((err as Error)?.name === 'AbortError') return;
      console.error('SSE Generation stream error:', err);

      // Mark any remaining skeletons as errors
      setCards((prev) => {
        const updated = { ...prev };
        selectedPlatforms.forEach((p) => {
          if (updated[p]?.status === 'skeleton') {
            updated[p] = {
              ...updated[p],
              status: 'error',
              error: (err as Error)?.message || 'Generation stream disconnected.',
            };
          }
        });
        return updated;
      });
    } finally {
      setIsGenerating(false);
    }
  }, [
    topic,
    angleStyle,
    targetAudience,
    selectedPlatforms,
    subOptions,
    isGenerating,
  ]);

  // Single-card retry handler
  const handleRetryCard = useCallback(
    async (platform: PlatformId) => {
      setCards((prev) => ({
        ...prev,
        [platform]: {
          ...prev[platform],
          status: 'skeleton',
          error: undefined,
        },
      }));

      const subOpts: Record<string, unknown> = {};
      if (platform === 'reddit') subOpts.subreddit = subOptions.redditSubreddit;
      if (platform === 'x') subOpts.isThread = subOptions.xIsThread;
      if (platform === 'youtube') subOpts.isShort = subOptions.youtubeIsShort;
      if (platform === 'instagram') subOpts.mode = subOptions.instagramMode;
      if (platform === 'tiktok') subOpts.isShort = subOptions.tiktokIsShort;
      if (platform === 'threads') subOpts.isThread = subOptions.threadsIsThread;

      const singlePayload = {
        topic: topic.trim() || 'Distribution Update',
        angleStyle,
        targetAudience: targetAudience.trim() || undefined,
        platforms: [{ platform, subOptions: subOpts }],
      };

      try {
        const res = await fetch('/api/campaigns/generate', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(singlePayload),
        });

        if (!res.ok) throw new Error(`Retry failed with status ${res.status}`);
        if (!res.body) throw new Error('No stream available on retry');

        const reader = res.body.getReader();
        const decoder = new TextDecoder();
        let buffer = '';

        while (true) {
          const { done, value } = await reader.read();
          if (done) break;
          buffer += decoder.decode(value, { stream: true });
          const blocks = buffer.split('\n\n');
          buffer = blocks.pop() || '';

          for (const block of blocks) {
            const lines = block.split('\n');
            let eventType = '';
            let dataStr = '';
            for (const line of lines) {
              if (line.startsWith('event: ')) eventType = line.slice(7).trim();
              else if (line.startsWith('data: ')) dataStr = line.slice(6).trim();
            }

            if (eventType === 'card_ready' && dataStr) {
              const payload = JSON.parse(dataStr);
              setCards((prev) => ({
                ...prev,
                [platform]: {
                  cardId: payload.cardId,
                  platform,
                  formatType: payload.formatType || PLATFORMS_CONFIG[platform].defaultFormat,
                  content: payload.content || '',
                  auditStatus: payload.auditStatus || 'PASSED',
                  charCount: payload.charCount ?? (payload.content || '').length,
                  status: 'ready',
                },
              }));
            } else if (eventType === 'card_error' && dataStr) {
              const payload = JSON.parse(dataStr);
              setCards((prev) => ({
                ...prev,
                [platform]: {
                  ...prev[platform],
                  status: 'error',
                  error: payload.error || 'Retry attempt failed',
                },
              }));
            }
          }
        }
      } catch (err: unknown) {
        setCards((prev) => ({
          ...prev,
          [platform]: {
            ...prev[platform],
            status: 'error',
            error: (err as Error)?.message || 'Retry failed',
          },
        }));
      }
    },
    [topic, angleStyle, targetAudience, subOptions]
  );

  const readyCardsCount = orderedPlatformIds.filter(
    (id) => cards[id]?.status === 'ready'
  ).length;

  return (
    <div className="min-h-screen bg-canvas text-textPrimary flex flex-col font-sans">
      {/* 1. TOP NAVIGATION BAR */}
      <header className="sticky top-0 z-40 bg-surface/90 backdrop-blur-md border-b border-borderSubtle px-4 md:px-8 py-3.5 flex items-center justify-between gap-4">
        {/* Brand identity */}
        <div className="flex items-center gap-3">
          <div className="w-9 h-9 rounded-button bg-accentBlue/15 border border-accentBlue/30 flex items-center justify-center text-accentBlue font-bold text-base tracking-wider shadow-sm">
            G
          </div>
          <div className="flex flex-col">
            <div className="flex items-center gap-2">
              <span className="text-base font-semibold tracking-tight text-textPrimary">
                GRIO
              </span>
              <span className="text-[10px] font-mono px-1.5 py-0.2 rounded-chip bg-elevated border border-borderSubtle text-accentBlue font-medium">
                v1.0 STUDIO
              </span>
            </div>
            <span className="text-[11px] text-textSecondary hidden sm:inline">
              Platform-Native Anti-Slop Distribution Engine
            </span>
          </div>
        </div>

        {/* Center navigation links */}
        <nav
          aria-label="Main Navigation"
          className="hidden md:flex items-center gap-1 bg-elevated/70 p-1 rounded-pill border border-borderSubtle"
        >
          <Link
            href="/"
            className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-pill text-xs font-semibold bg-surface text-textPrimary border border-borderSubtle shadow-sm"
          >
            <Zap className="w-3.5 h-3.5 text-accentBlue" />
            <span>Studio</span>
          </Link>
          <Link
            href="/history"
            className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-pill text-xs font-medium text-textSecondary hover:text-textPrimary hover:bg-surface/50 transition-colors"
          >
            <FolderArchive className="w-3.5 h-3.5" />
            <span>History</span>
          </Link>
        </nav>

        {/* Right status indicator & profile */}
        <div className="flex items-center gap-3">
          {/* Active channels live badge */}
          <div className="hidden sm:inline-flex items-center gap-2 px-3 py-1 rounded-pill bg-elevated border border-borderSubtle text-xs font-medium text-textSecondary">
            <span className="relative flex h-2 w-2">
              <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-statusSuccess opacity-75"></span>
              <span className="relative inline-flex rounded-full h-2 w-2 bg-statusSuccess"></span>
            </span>
            <span>14 Networks Active</span>
          </div>

          {/* User profile avatar */}
          <div className="flex items-center gap-2 pl-2 border-l border-borderSubtle">
            <div className="w-8 h-8 rounded-full bg-elevated border border-borderSubtle flex items-center justify-center text-textSecondary text-xs font-medium">
              <User className="w-4 h-4 text-textTertiary" />
            </div>
          </div>
        </div>
      </header>

      {/* Campaign Loading Banner */}
      {isLoadingCampaign && (
        <div
          role="status"
          aria-live="polite"
          className="bg-accentBlue/10 border-b border-accentBlue/30 px-4 py-2 text-xs text-accentBlue flex items-center justify-center gap-2 font-medium"
        >
          <RefreshCw className="w-3.5 h-3.5 animate-spin text-accentBlue" />
          <span>Hydrating campaign from database into Studio workspace...</span>
        </div>
      )}

      {/* Campaign Loading Error */}
      {loadError && (
        <div
          role="alert"
          className="bg-statusDanger/10 border-b border-statusDanger/30 px-4 py-2 text-xs text-statusDanger flex items-center justify-center gap-2 font-medium"
        >
          <AlertCircle className="w-3.5 h-3.5" />
          <span>{loadError}</span>
        </div>
      )}

      {/* MOBILE TAB SWITCHER (< 1024px) */}
      <div className="lg:hidden bg-surface border-b border-borderSubtle px-4 py-2 flex items-center justify-center gap-2">
        <button
          type="button"
          onClick={() => setMobileTab('controls')}
          className={cn(
            'flex-1 py-1.5 px-3 rounded-button text-xs font-medium flex items-center justify-center gap-2 transition-all',
            mobileTab === 'controls'
              ? 'bg-elevated text-textPrimary border border-borderHover font-semibold'
              : 'text-textSecondary hover:text-textPrimary'
          )}
        >
          <Sliders className="w-3.5 h-3.5" />
          <span>Configure</span>
        </button>
        <button
          type="button"
          onClick={() => setMobileTab('canvas')}
          className={cn(
            'flex-1 py-1.5 px-3 rounded-button text-xs font-medium flex items-center justify-center gap-2 transition-all',
            mobileTab === 'canvas'
              ? 'bg-elevated text-textPrimary border border-borderHover font-semibold'
              : 'text-textSecondary hover:text-textPrimary'
          )}
        >
          <LayoutGrid className="w-3.5 h-3.5" />
          <span>Canvas ({readyCardsCount} Ready)</span>
        </button>
      </div>

      {/* 2. MAIN SPLIT-SCREEN WORKSPACE */}
      <main className="flex-1 p-4 md:p-6 lg:p-8 max-w-[1720px] mx-auto w-full flex flex-col lg:flex-row gap-6 items-start">
        {/* Left Panel: StudioControls (380px fixed on desktop) */}
        <div
          className={cn(
            'w-full lg:w-[380px] shrink-0',
            mobileTab === 'canvas' ? 'hidden lg:block' : 'block'
          )}
        >
          <StudioControls
            topic={topic}
            onTopicChange={setTopic}
            angleStyle={angleStyle}
            onAngleStyleChange={setAngleStyle}
            targetAudience={targetAudience}
            onTargetAudienceChange={setTargetAudience}
            selectedPlatforms={selectedPlatforms}
            onTogglePlatform={handleTogglePlatform}
            onSelectAllVisible={handleSelectAllVisible}
            onDeselectAllVisible={handleDeselectAllVisible}
            subOptions={subOptions}
            onUpdateSubOptions={handleUpdateSubOptions}
            onGenerate={handleGenerate}
            isGenerating={isGenerating}
          />
        </div>

        {/* Right Panel: Progressive CardCanvas */}
        <div
          className={cn(
            'flex-1 min-w-0 w-full',
            mobileTab === 'controls' ? 'hidden lg:block' : 'block'
          )}
        >
          <CardCanvas
            topic={topic}
            angleStyle={angleStyle}
            targetAudience={targetAudience}
            cards={cards}
            orderedPlatformIds={orderedPlatformIds}
            isGenerating={isGenerating}
            onUpdateContent={handleUpdateCardContent}
            onRetryCard={handleRetryCard}
          />
        </div>
      </main>
    </div>
  );
}

// Fallback skeleton while Suspense resolves URL search params during SSR / static optimization
function StudioLoadingFallback() {
  return (
    <div className="min-h-screen bg-canvas text-textPrimary flex flex-col font-sans">
      <header className="sticky top-0 z-40 bg-surface/90 border-b border-borderSubtle px-4 md:px-8 py-3.5 flex items-center justify-between">
        <div className="flex items-center gap-3">
          <div className="w-9 h-9 rounded-button bg-accentBlue/15 border border-accentBlue/30 flex items-center justify-center text-accentBlue font-bold">
            G
          </div>
          <div className="h-5 w-24 rounded-chip skeleton-shimmer" />
        </div>
        <div className="h-7 w-40 rounded-pill skeleton-shimmer hidden md:block" />
        <div className="h-8 w-28 rounded-pill skeleton-shimmer" />
      </header>
      <main className="flex-1 p-4 md:p-6 lg:p-8 max-w-[1720px] mx-auto w-full flex flex-col lg:flex-row gap-6 items-start">
        <div className="w-full lg:w-[380px] h-[640px] rounded-card skeleton-shimmer" />
        <div className="flex-1 w-full h-[640px] rounded-card skeleton-shimmer" />
      </main>
    </div>
  );
}

export default function StudioPage() {
  return (
    <Suspense fallback={<StudioLoadingFallback />}>
      <StudioContent />
    </Suspense>
  );
}
