'use client';

import React, { useState, useEffect, useMemo, useCallback, useRef } from 'react';
import Link from 'next/link';
import {
  PLATFORMS_CONFIG,
  PlatformId,
} from '@/components/studio/types';
import { cn } from '@/lib/utils';
import {
  Zap,
  FolderArchive,
  User,
  Search,
  X,
  Trash2,
  Copy,
  Check,
  ShieldCheck,
  CheckCircle2,
  AlertTriangle,
  ArrowRight,
  Sparkles,
  Calendar,
  Layers,
  Filter,
} from 'lucide-react';

interface HistoryCard {
  id: string;
  campaignId: string;
  platform: string;
  formatType: string;
  subOptions?: Record<string, unknown> | null;
  contentRaw: string;
  contentEdited: string;
  auditStatus: 'PASSED' | 'WARN' | 'REMEDIATED';
  auditLogs?: string | null;
  charCount: number;
  createdAt: string;
  updatedAt: string;
}

interface HistoryCampaign {
  id: string;
  userId: string;
  topic: string;
  targetAudience?: string | null;
  angleStyle: string;
  status: 'GENERATING' | 'COMPLETED' | 'PARTIALLY_FAILED' | 'FAILED';
  cards: HistoryCard[];
  createdAt: string;
  updatedAt: string;
}

const ANGLE_LABELS: Record<string, string> = {
  founder_story: 'Founder Story',
  educational_howto: 'Educational',
  contrarian_hottake: 'Contrarian Hot Take',
  product_launch: 'Product Launch',
  analytical_case_study: 'Case Study',
};

function formatRelativeTime(dateString: string): string {
  try {
    const date = new Date(dateString);
    const now = new Date();
    const diffMs = now.getTime() - date.getTime();
    const diffSec = Math.floor(diffMs / 1000);
    const diffMin = Math.floor(diffSec / 60);
    const diffHours = Math.floor(diffMin / 60);
    const diffDays = Math.floor(diffHours / 24);

    if (diffDays > 7) {
      return date.toLocaleDateString('en-US', {
        month: 'short',
        day: 'numeric',
        year: 'numeric',
      });
    }
    if (diffDays > 0) return `${diffDays}d ago`;
    if (diffHours > 0) return `${diffHours}h ago`;
    if (diffMin > 0) return `${diffMin}m ago`;
    return 'Just now';
  } catch {
    return dateString;
  }
}

function formatFullDate(dateString: string): string {
  try {
    const date = new Date(dateString);
    return date.toLocaleDateString('en-US', {
      month: 'short',
      day: 'numeric',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
    });
  } catch {
    return dateString;
  }
}

export default function HistoryPage() {
  const [campaigns, setCampaigns] = useState<HistoryCampaign[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedPlatformFilter, setSelectedPlatformFilter] = useState<string>('all');
  const [selectedCampaign, setSelectedCampaign] = useState<HistoryCampaign | null>(null);
  const [deleteConfirmId, setDeleteConfirmId] = useState<string | null>(null);
  const [isDeleting, setIsDeleting] = useState(false);
  const [copiedCardId, setCopiedCardId] = useState<string | null>(null);
  const [noticeMessage, setNoticeMessage] = useState<string | null>(null);

  const copyTimerRef = useRef<NodeJS.Timeout | null>(null);
  const noticeTimerRef = useRef<NodeJS.Timeout | null>(null);

  // Clean up timers on unmount
  useEffect(() => {
    return () => {
      if (copyTimerRef.current) clearTimeout(copyTimerRef.current);
      if (noticeTimerRef.current) clearTimeout(noticeTimerRef.current);
    };
  }, []);

  // Fetch campaigns from GET /api/campaigns
  const fetchCampaigns = useCallback(async () => {
    setIsLoading(true);
    try {
      const res = await fetch('/api/campaigns?all=true');
      if (!res.ok) throw new Error(`HTTP status ${res.status}`);
      const data = await res.json();
      setCampaigns(data.campaigns || []);
    } catch (err) {
      console.error('Failed to load campaigns:', err);
    } finally {
      setIsLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchCampaigns();
  }, [fetchCampaigns]);

  // Escape key listener for Slide-Over Drawer
  useEffect(() => {
    if (!selectedCampaign) return;

    function handleKeyDown(e: KeyboardEvent) {
      if (e.key === 'Escape') {
        setSelectedCampaign(null);
      }
    }

    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [selectedCampaign]);

  // Lock body scroll when drawer is open
  useEffect(() => {
    if (selectedCampaign) {
      const prevOverflow = document.body.style.overflow;
      document.body.style.overflow = 'hidden';
      return () => {
        document.body.style.overflow = prevOverflow;
      };
    }
  }, [selectedCampaign]);

  // 1-Click Copy in Drawer with native animated transition
  const handleCopyCard = useCallback(async (cardId: string, content: string) => {
    if (!content) return;
    try {
      await navigator.clipboard.writeText(content);
      setCopiedCardId(cardId);
      if (copyTimerRef.current) clearTimeout(copyTimerRef.current);
      copyTimerRef.current = setTimeout(() => {
        setCopiedCardId(null);
      }, 2000);
    } catch (err) {
      console.error('Failed to copy card script:', err);
    }
  }, []);

  // Delete Campaign action
  const handleDeleteCampaign = useCallback(
    async (id: string, e?: React.MouseEvent) => {
      if (e) e.stopPropagation();
      setIsDeleting(true);

      try {
        const res = await fetch(`/api/campaigns/${id}`, {
          method: 'DELETE',
        });

        if (!res.ok) {
          throw new Error(`Delete failed with status ${res.status}`);
        }

        setCampaigns((prev) => prev.filter((c) => c.id !== id));
        if (selectedCampaign?.id === id) {
          setSelectedCampaign(null);
        }
        setDeleteConfirmId(null);

        setNoticeMessage('Campaign successfully removed from archive.');
        if (noticeTimerRef.current) clearTimeout(noticeTimerRef.current);
        noticeTimerRef.current = setTimeout(() => setNoticeMessage(null), 2500);
      } catch (err) {
        console.error('Failed to delete campaign:', err);
      } finally {
        setIsDeleting(false);
      }
    },
    [selectedCampaign]
  );

  // Filter campaigns by search query & platform filter
  const filteredCampaigns = useMemo(() => {
    return campaigns.filter((c) => {
      const matchesSearch =
        !searchQuery.trim() ||
        c.topic.toLowerCase().includes(searchQuery.toLowerCase()) ||
        (c.targetAudience && c.targetAudience.toLowerCase().includes(searchQuery.toLowerCase()));

      const matchesPlatform =
        selectedPlatformFilter === 'all' ||
        c.cards.some(
          (card) =>
            card.platform.toLowerCase().replace('-', '_') === selectedPlatformFilter.toLowerCase()
        );

      return matchesSearch && matchesPlatform;
    });
  }, [campaigns, searchQuery, selectedPlatformFilter]);

  // Unique platforms represented across all campaigns
  const availablePlatforms = useMemo(() => {
    const platformSet = new Set<string>();
    campaigns.forEach((c) => {
      c.cards.forEach((card) => {
        const norm = card.platform.toLowerCase().replace('-', '_');
        platformSet.add(norm);
      });
    });
    return Array.from(platformSet);
  }, [campaigns]);

  return (
    <div className="min-h-screen bg-canvas text-textPrimary flex flex-col font-sans">
      {/* 1. TOP NAVIGATION BAR */}
      <header className="sticky top-0 z-40 bg-surface/90 backdrop-blur-md border-b border-borderSubtle px-4 md:px-8 py-3.5 flex items-center justify-between gap-4">
        {/* Brand identity */}
        <div className="flex items-center gap-3">
          <Link href="/" className="flex items-center gap-3 group">
            <div className="w-9 h-9 rounded-button bg-accentBlue/15 border border-accentBlue/30 flex items-center justify-center text-accentBlue font-bold text-base tracking-wider shadow-sm group-hover:border-accentBlue transition-colors">
              G
            </div>
            <div className="flex flex-col">
              <div className="flex items-center gap-2">
                <span className="text-base font-semibold tracking-tight text-textPrimary">
                  GRIO
                </span>
                <span className="text-[10px] font-mono px-1.5 py-0.2 rounded-chip bg-elevated border border-borderSubtle text-accentBlue font-medium">
                  v1.0 HISTORY
                </span>
              </div>
              <span className="text-[11px] text-textSecondary hidden sm:inline">
                Platform-Native Anti-Slop Distribution Engine
              </span>
            </div>
          </Link>
        </div>

        {/* Center navigation links */}
        <nav
          aria-label="Main Navigation"
          className="hidden md:flex items-center gap-1 bg-elevated/70 p-1 rounded-pill border border-borderSubtle"
        >
          <Link
            href="/"
            className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-pill text-xs font-medium text-textSecondary hover:text-textPrimary hover:bg-surface/50 transition-colors"
          >
            <Zap className="w-3.5 h-3.5 text-accentBlue" />
            <span>Studio</span>
          </Link>
          <Link
            href="/history"
            className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-pill text-xs font-semibold bg-surface text-textPrimary border border-borderSubtle shadow-sm"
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

      {/* Notice Banner */}
      {noticeMessage && (
        <div
          role="status"
          aria-live="polite"
          className="bg-accentBlue/10 border-b border-accentBlue/30 px-4 py-2 text-xs text-accentBlue flex items-center justify-center gap-2 font-medium"
        >
          <Sparkles className="w-3.5 h-3.5" />
          <span>{noticeMessage}</span>
        </div>
      )}

      {/* 2. MAIN HISTORY CONTENT */}
      <main className="flex-1 p-4 md:p-6 lg:p-8 max-w-[1720px] mx-auto w-full flex flex-col gap-6">
        {/* Page Title & Stats Bar */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div className="flex flex-col gap-1">
            <h1 className="text-2xl font-semibold text-textPrimary tracking-tight">
              Campaign Library
            </h1>
            <p className="text-xs md:text-sm text-textSecondary">
              Inspect historical distribution campaigns, copy generated scripts, or load any campaign directly back into Studio.
            </p>
          </div>

          <div className="flex items-center gap-2">
            <Link
              href="/"
              className="inline-flex items-center gap-1.5 px-4 py-2 rounded-button bg-accentBlue text-white text-xs font-semibold hover:bg-accentBlueHover active:scale-[0.98] transition-all shadow-sm focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accentBlue"
            >
              <Zap className="w-3.5 h-3.5" />
              <span>Create New Campaign</span>
            </Link>
          </div>
        </div>

        {/* Search & Filter Toolbar */}
        <section
          aria-label="Campaign filters"
          className="bg-surface border border-borderSubtle rounded-card p-4 flex flex-col md:flex-row items-stretch md:items-center justify-between gap-3 shadow-sm"
        >
          {/* Search Input */}
          <div className="relative flex-1 max-w-md">
            <Search className="w-4 h-4 text-textSecondary absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
            <input
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Search campaigns by topic or audience..."
              className="w-full bg-elevated/70 border border-borderSubtle rounded-input pl-9 pr-8 py-2 text-xs md:text-sm text-textPrimary placeholder:text-textTertiary focus:border-accentBlue focus:outline-none transition-colors"
            />
            {searchQuery && (
              <button
                type="button"
                onClick={() => setSearchQuery('')}
                className="absolute right-2.5 top-1/2 -translate-y-1/2 text-textTertiary hover:text-textPrimary p-0.5"
                aria-label="Clear search"
              >
                <X className="w-3.5 h-3.5" />
              </button>
            )}
          </div>

          {/* Platform Filter Chips & Total Counter */}
          <div className="flex flex-wrap items-center gap-2">
            <div className="flex items-center gap-1.5 text-xs text-textSecondary mr-1">
              <Filter className="w-3.5 h-3.5" />
              <span className="hidden sm:inline">Platform:</span>
            </div>

            <button
              type="button"
              onClick={() => setSelectedPlatformFilter('all')}
              className={cn(
                'px-2.5 py-1 rounded-pill text-[11px] font-medium border transition-all active:scale-[0.97]',
                selectedPlatformFilter === 'all'
                  ? 'bg-accentBlue text-white border-accentBlue shadow-sm'
                  : 'bg-elevated text-textSecondary border-borderSubtle hover:text-textPrimary hover:border-borderHover'
              )}
            >
              All ({campaigns.length})
            </button>

            {availablePlatforms.map((plat) => {
              const cfg = PLATFORMS_CONFIG[plat as PlatformId];
              const isSelected = selectedPlatformFilter === plat;
              return (
                <button
                  key={plat}
                  type="button"
                  onClick={() => setSelectedPlatformFilter(isSelected ? 'all' : plat)}
                  className={cn(
                    'px-2.5 py-1 rounded-pill text-[11px] font-medium border flex items-center gap-1.5 transition-all active:scale-[0.97]',
                    isSelected
                      ? 'bg-elevated border-accentBlue text-textPrimary ring-1 ring-accentBlue'
                      : 'bg-elevated text-textSecondary border-borderSubtle hover:text-textPrimary hover:border-borderHover'
                  )}
                >
                  <span
                    className="w-2 h-2 rounded-full shrink-0"
                    style={{ backgroundColor: cfg?.brandColor || '#FFFFFF' }}
                  />
                  <span>{cfg?.name || plat}</span>
                </button>
              );
            })}

            {/* Total Counter Badge */}
            <div className="ml-auto pl-2 text-xs font-mono text-textTertiary">
              Showing {filteredCampaigns.length} of {campaigns.length}
            </div>
          </div>
        </section>

        {/* 3. CAMPAIGN GRID OR EMPTY / SKELETON STATES */}
        {isLoading ? (
          /* Loading Skeletons */
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
            {[1, 2, 3, 4, 5, 6].map((idx) => (
              <div
                key={idx}
                className="bg-surface border border-borderSubtle rounded-card p-5 flex flex-col gap-4 shadow-sm"
              >
                <div className="flex items-center justify-between">
                  <div className="h-4 w-24 rounded-chip skeleton-shimmer" />
                  <div className="h-4 w-16 rounded-chip skeleton-shimmer" />
                </div>
                <div className="h-5 w-4/5 rounded skeleton-shimmer mt-1" />
                <div className="h-4 w-3/5 rounded skeleton-shimmer" />
                <div className="flex items-center gap-2 mt-4">
                  <div className="h-5 w-16 rounded-chip skeleton-shimmer" />
                  <div className="h-5 w-16 rounded-chip skeleton-shimmer" />
                  <div className="h-5 w-16 rounded-chip skeleton-shimmer" />
                </div>
                <div className="flex items-center justify-between pt-3 border-t border-borderSubtle/50 mt-auto">
                  <div className="h-7 w-28 rounded-button skeleton-shimmer" />
                  <div className="h-7 w-7 rounded-button skeleton-shimmer" />
                </div>
              </div>
            ))}
          </div>
        ) : campaigns.length === 0 ? (
          /* Empty State: No campaigns in database */
          <section
            aria-label="No campaigns saved"
            className="bg-surface/50 border border-dashed border-borderSubtle rounded-card p-12 md:p-16 flex flex-col items-center justify-center text-center gap-5 my-8"
          >
            <div className="w-16 h-16 rounded-2xl bg-elevated border border-borderSubtle flex items-center justify-center text-accentBlue shadow-sm">
              <FolderArchive className="w-8 h-8" />
            </div>
            <div className="flex flex-col gap-1.5 max-w-md">
              <h2 className="text-xl font-semibold text-textPrimary tracking-tight">
                No Campaigns Saved Yet
              </h2>
              <p className="text-xs md:text-sm text-textSecondary leading-relaxed">
                Run your first multi-platform generation in the Studio workspace. Every campaign and its platform script cards will be automatically archived here.
              </p>
            </div>
            <Link
              href="/"
              className="inline-flex items-center gap-2 px-5 py-2.5 rounded-button bg-accentBlue text-white text-xs font-semibold hover:bg-accentBlueHover active:scale-[0.98] transition-all shadow-sm"
            >
              <Zap className="w-3.5 h-3.5" />
              <span>Launch Studio Generator</span>
            </Link>
          </section>
        ) : filteredCampaigns.length === 0 ? (
          /* Empty State: Filter matched nothing */
          <div className="bg-surface/50 border border-borderSubtle rounded-card p-12 flex flex-col items-center justify-center text-center gap-3 my-8">
            <Search className="w-8 h-8 text-textTertiary" />
            <h3 className="text-base font-semibold text-textPrimary">No matching campaigns found</h3>
            <p className="text-xs text-textSecondary">
              No campaigns match your search query &quot;{searchQuery}&quot; or active platform filter.
            </p>
            <button
              type="button"
              onClick={() => {
                setSearchQuery('');
                setSelectedPlatformFilter('all');
              }}
              className="mt-2 px-4 py-2 rounded-button bg-elevated border border-borderSubtle text-xs text-textPrimary hover:border-borderHover"
            >
              Clear Filters
            </button>
          </div>
        ) : (
          /* 3-Column Campaign Grid */
          <div
            className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5"
            role="feed"
            aria-label="Saved Campaigns Grid"
          >
            {filteredCampaigns.map((camp) => {
              const platformCards = camp.cards || [];
              const platformCount = platformCards.length;
              const angleLabel = ANGLE_LABELS[camp.angleStyle] || camp.angleStyle;
              const isConfirmingDelete = deleteConfirmId === camp.id;

              return (
                <article
                  key={camp.id}
                  onClick={() => setSelectedCampaign(camp)}
                  tabIndex={0}
                  role="button"
                  onKeyDown={(e) => {
                    if (e.key === 'Enter' || e.key === ' ') {
                      e.preventDefault();
                      setSelectedCampaign(camp);
                    }
                  }}
                  className="bg-surface border border-borderSubtle rounded-card p-5 flex flex-col justify-between gap-4 hover:border-borderHover transition-all duration-150 cursor-pointer shadow-sm group active:scale-[0.99] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accentBlue"
                  aria-label={`Inspect campaign: ${camp.topic}`}
                >
                  {/* Card Top: Angle badge & Timestamp */}
                  <div className="flex items-center justify-between gap-2 border-b border-borderSubtle/60 pb-3">
                    <span className="px-2 py-0.5 rounded-chip text-[11px] font-medium bg-elevated border border-borderSubtle text-textSecondary">
                      {angleLabel}
                    </span>
                    <span
                      className="text-[11px] text-textSecondary font-mono flex items-center gap-1"
                      title={formatFullDate(camp.createdAt)}
                    >
                      <Calendar className="w-3 h-3 text-textTertiary" />
                      <span>{formatRelativeTime(camp.createdAt)}</span>
                    </span>
                  </div>

                  {/* Card Body: Truncated Topic & Audience */}
                  <div className="flex flex-col gap-1.5 flex-1">
                    <h3 className="text-base font-semibold text-textPrimary group-hover:text-accentBlue transition-colors line-clamp-2 leading-snug">
                      {camp.topic}
                    </h3>
                    {camp.targetAudience && (
                      <p className="text-xs text-textTertiary line-clamp-1">
                        Audience: <span className="text-textSecondary">{camp.targetAudience}</span>
                      </p>
                    )}
                  </div>

                  {/* Platform Badges Row */}
                  <div className="flex flex-col gap-2 pt-2 border-t border-borderSubtle/50">
                    <div className="flex items-center justify-between text-xs">
                      <div className="flex items-center gap-1.5 flex-wrap">
                        {platformCards.slice(0, 6).map((card) => {
                          const norm = card.platform.toLowerCase().replace('-', '_') as PlatformId;
                          const cfg = PLATFORMS_CONFIG[norm];
                          return (
                            <span
                              key={card.id}
                              className="w-2.5 h-2.5 rounded-full shrink-0"
                              style={{ backgroundColor: cfg?.brandColor || '#FFFFFF' }}
                              title={cfg?.name || card.platform}
                            />
                          );
                        })}
                        {platformCards.length > 6 && (
                          <span className="text-[10px] text-textTertiary font-mono">
                            +{platformCards.length - 6}
                          </span>
                        )}
                      </div>

                      <span className="text-[11px] font-medium text-textSecondary">
                        {platformCount} {platformCount === 1 ? 'Platform' : 'Platforms'}
                      </span>
                    </div>

                    {/* Card Actions: Open in Studio + Delete */}
                    <div className="flex items-center justify-between pt-2">
                      <Link
                        href={`/?campaignId=${camp.id}`}
                        onClick={(e) => e.stopPropagation()}
                        className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-button text-xs font-semibold bg-elevated border border-borderSubtle text-textPrimary hover:border-accentBlue hover:text-accentBlue transition-all active:scale-[0.97]"
                        title="Load this campaign into Studio workspace"
                      >
                        <Zap className="w-3 h-3 text-accentBlue" />
                        <span>Open in Studio</span>
                      </Link>

                      {/* Delete with inline confirmation */}
                      {isConfirmingDelete ? (
                        <div
                          className="flex items-center gap-1 bg-elevated p-1 rounded-button border border-statusDanger/40 animate-fadeIn"
                          onClick={(e) => e.stopPropagation()}
                        >
                          <span className="text-[10px] text-statusDanger font-medium px-1">
                            Delete?
                          </span>
                          <button
                            type="button"
                            disabled={isDeleting}
                            onClick={(e) => handleDeleteCampaign(camp.id, e)}
                            className="px-2 py-0.5 rounded-chip text-[10px] font-semibold bg-statusDanger text-white hover:bg-statusDanger/90"
                          >
                            Yes
                          </button>
                          <button
                            type="button"
                            onClick={(e) => {
                              e.stopPropagation();
                              setDeleteConfirmId(null);
                            }}
                            className="px-1.5 py-0.5 rounded-chip text-[10px] text-textSecondary hover:text-textPrimary"
                          >
                            No
                          </button>
                        </div>
                      ) : (
                        <button
                          type="button"
                          onClick={(e) => {
                            e.stopPropagation();
                            setDeleteConfirmId(camp.id);
                          }}
                          className="p-1.5 rounded-button text-textTertiary hover:text-statusDanger hover:bg-statusDanger/10 transition-colors"
                          title="Delete campaign"
                          aria-label={`Delete campaign ${camp.topic}`}
                        >
                          <Trash2 className="w-3.5 h-3.5" />
                        </button>
                      )}
                    </div>
                  </div>
                </article>
              );
            })}
          </div>
        )}
      </main>

      {/* 4. 480PX SLIDE-OVER INSPECTION DRAWER */}
      {selectedCampaign && (
        <div
          role="dialog"
          aria-modal="true"
          aria-labelledby="drawer-topic"
          className="fixed inset-0 z-50 flex justify-end"
        >
          {/* Backdrop with 40% blur over obsidian canvas */}
          <div
            onClick={() => setSelectedCampaign(null)}
            className="fixed inset-0 bg-black/60 backdrop-blur-sm transition-opacity animate-fadeIn"
            aria-hidden="true"
          />

          {/* Drawer container (480px width) */}
          <div className="relative w-full max-w-[480px] h-full bg-elevated border-l border-borderHover shadow-2xl flex flex-col z-10 animate-slideInRight overflow-hidden">
            {/* Drawer Header */}
            <div className="p-5 border-b border-borderSubtle/80 flex flex-col gap-3 bg-surface/60">
              <div className="flex items-start justify-between gap-3">
                <span className="px-2 py-0.5 rounded-chip text-[11px] font-medium bg-elevated border border-borderSubtle text-textSecondary">
                  {ANGLE_LABELS[selectedCampaign.angleStyle] || selectedCampaign.angleStyle}
                </span>

                <button
                  type="button"
                  onClick={() => setSelectedCampaign(null)}
                  className="w-7 h-7 rounded-full bg-surface border border-borderSubtle hover:border-borderHover hover:text-textPrimary flex items-center justify-center text-textSecondary transition-colors"
                  aria-label="Close inspection drawer"
                >
                  <X className="w-4 h-4" />
                </button>
              </div>

              <h2
                id="drawer-topic"
                className="text-base md:text-lg font-semibold text-textPrimary tracking-tight leading-snug"
              >
                {selectedCampaign.topic}
              </h2>

              <div className="flex flex-wrap items-center gap-2 text-xs text-textSecondary">
                <span className="flex items-center gap-1 font-mono text-[11px]">
                  <Calendar className="w-3 h-3 text-textTertiary" />
                  <span>{formatFullDate(selectedCampaign.createdAt)}</span>
                </span>
                <span>•</span>
                <span className="flex items-center gap-1 font-mono text-[11px]">
                  <Layers className="w-3 h-3 text-textTertiary" />
                  <span>{selectedCampaign.cards.length} Platforms</span>
                </span>
              </div>

              {selectedCampaign.targetAudience && (
                <div className="p-2.5 rounded-chip bg-surface border border-borderSubtle text-xs text-textSecondary">
                  <span className="font-semibold text-textPrimary">Target Audience: </span>
                  <span>{selectedCampaign.targetAudience}</span>
                </div>
              )}

              {/* Primary CTA: Open in Studio */}
              <Link
                href={`/?campaignId=${selectedCampaign.id}`}
                className="inline-flex items-center justify-center gap-2 w-full py-2.5 px-4 rounded-button bg-accentBlue text-white text-xs font-semibold hover:bg-accentBlueHover active:scale-[0.98] transition-all shadow-sm mt-1 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accentBlue"
              >
                <Zap className="w-3.5 h-3.5" />
                <span>Open in Studio Workspace</span>
                <ArrowRight className="w-3.5 h-3.5" />
              </Link>
            </div>

            {/* Scrollable List of Platform Cards */}
            <div className="flex-1 overflow-y-auto p-4 md:p-5 flex flex-col gap-4">
              <div className="flex items-center justify-between text-xs text-textSecondary font-medium px-1">
                <span>Generated Script Cards ({selectedCampaign.cards.length})</span>
                <span className="text-[11px] text-textTertiary">1-Click Copy Ready</span>
              </div>

              {selectedCampaign.cards.map((card) => {
                const norm = card.platform.toLowerCase().replace('-', '_') as PlatformId;
                const cfg = PLATFORMS_CONFIG[norm];
                const content = card.contentEdited || card.contentRaw || '';
                const isCopied = copiedCardId === card.id;

                return (
                  <div
                    key={card.id}
                    className="bg-surface border border-borderSubtle rounded-card p-4 flex flex-col gap-3 shadow-sm hover:border-borderHover transition-colors"
                  >
                    {/* Card Mini Header */}
                    <div className="flex items-center justify-between gap-2 border-b border-borderSubtle/60 pb-2.5">
                      <div className="flex items-center gap-2 min-w-0">
                        <span
                          className="w-2.5 h-2.5 rounded-full shrink-0"
                          style={{ backgroundColor: cfg?.brandColor || '#FFFFFF' }}
                        />
                        <span className="text-xs font-semibold text-textPrimary truncate">
                          {cfg?.name || card.platform}
                        </span>
                        <span className="text-[10px] px-1.5 py-0.5 rounded-chip bg-elevated border border-borderSubtle text-textSecondary truncate">
                          {card.formatType}
                        </span>
                      </div>

                      {/* Character Count & Audit Status Badge */}
                      <div className="flex items-center gap-1.5 shrink-0 text-xs">
                        <span className="text-[10px] font-mono text-textTertiary px-1.5 py-0.5 rounded-chip bg-elevated border border-borderSubtle">
                          {card.charCount || content.length} chars
                        </span>

                        {card.auditStatus === 'PASSED' && (
                          <span
                            className="inline-flex items-center gap-0.5 px-1.5 py-0.5 rounded-chip text-[9px] font-medium bg-[#30D158]/10 text-statusSuccess border border-[#30D158]/30"
                            title="Audit Passed"
                          >
                            <ShieldCheck className="w-2.5 h-2.5" />
                            <span>PASSED</span>
                          </span>
                        )}
                        {card.auditStatus === 'REMEDIATED' && (
                          <span
                            className="inline-flex items-center gap-0.5 px-1.5 py-0.5 rounded-chip text-[9px] font-medium bg-accentBlue/10 text-accentBlue border border-accentBlue/30"
                            title="Cleaned Slop"
                          >
                            <CheckCircle2 className="w-2.5 h-2.5" />
                            <span>CLEANSED</span>
                          </span>
                        )}
                        {card.auditStatus === 'WARN' && (
                          <span
                            className="inline-flex items-center gap-0.5 px-1.5 py-0.5 rounded-chip text-[9px] font-medium bg-statusWarning/10 text-statusWarning border border-statusWarning/30"
                            title="Audit Warning"
                          >
                            <AlertTriangle className="w-2.5 h-2.5" />
                            <span>WARN</span>
                          </span>
                        )}
                      </div>
                    </div>

                    {/* Content Preview Box */}
                    <div className="bg-elevated/70 border border-borderSubtle rounded-input p-3 text-xs text-textPrimary font-sans leading-relaxed whitespace-pre-wrap select-text max-h-[220px] overflow-y-auto">
                      {content}
                    </div>

                    {/* Card Actions: 1-Click Copy */}
                    <div className="flex items-center justify-end pt-1">
                      <button
                        type="button"
                        onClick={() => handleCopyCard(card.id, content)}
                        aria-live="polite"
                        className={cn(
                          'inline-flex items-center gap-1.5 px-3 py-1.5 rounded-button text-xs font-semibold border transition-all duration-150 active:scale-[0.97] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accentBlue',
                          isCopied
                            ? 'bg-[#30D158] text-black border-[#30D158] shadow-sm'
                            : 'bg-elevated border-borderSubtle text-textPrimary hover:bg-elevated/80 hover:border-borderHover'
                        )}
                      >
                        {isCopied ? (
                          <>
                            <Check className="w-3.5 h-3.5 stroke-[2.5]" />
                            <span>Copied to Clipboard!</span>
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
              })}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
