export type PlatformId =
  | 'reddit'
  | 'x'
  | 'youtube'
  | 'tiktok'
  | 'instagram'
  | 'hacker_news'
  | 'indie_hackers'
  | 'linkedin'
  | 'quora'
  | 'product_hunt'
  | 'betalist'
  | 'medium'
  | 'threads'
  | 'facebook';

export type PlatformCategory =
  | 'all'
  | 'video'
  | 'communities'
  | 'micro'
  | 'launch';

export interface PlatformConfig {
  id: PlatformId;
  name: string;
  category: 'video' | 'communities' | 'micro' | 'launch';
  brandColor: string;
  badgeBg: string;
  badgeText: string;
  badgeBorder: string;
  defaultFormat: string;
  charLimit?: number;
}

export interface AngleOption {
  id: string;
  label: string;
  description: string;
}

export interface SubOptionsState {
  redditSubreddit: string;
  xIsThread: boolean;
  youtubeIsShort: boolean;
  instagramMode: 'reel' | 'carousel';
  tiktokIsShort: boolean;
  threadsIsThread: boolean;
}

export interface CardState {
  cardId?: string;
  platform: PlatformId;
  formatType: string;
  content: string;
  auditStatus: 'PASSED' | 'WARN' | 'REMEDIATED';
  charCount: number;
  status: 'skeleton' | 'ready' | 'error';
  error?: string;
  isRefining?: boolean;
  lastActionFeedback?: string;
}

export const ANGLE_OPTIONS: AngleOption[] = [
  {
    id: 'founder_story',
    label: 'Founder Story / Raw Journey',
    description: 'Vulnerable, transparent lessons learned building in the trenches',
  },
  {
    id: 'educational_howto',
    label: 'Educational / How-To',
    description: 'Actionable step-by-step framework with concrete takeaways',
  },
  {
    id: 'contrarian_hottake',
    label: 'Contrarian / Hot Take',
    description: 'Pattern-interrupt perspective challenging conventional industry wisdom',
  },
  {
    id: 'product_launch',
    label: 'Product Launch',
    description: 'High-signal announcement highlighting solved pain points',
  },
  {
    id: 'analytical_case_study',
    label: 'Analytical Case Study',
    description: 'Data-driven breakdown of teardowns, architecture, or metrics',
  },
];

export const CATEGORIES: { id: PlatformCategory; label: string }[] = [
  { id: 'all', label: 'All' },
  { id: 'video', label: 'Video' },
  { id: 'communities', label: 'Communities' },
  { id: 'micro', label: 'Micro' },
  { id: 'launch', label: 'Launch' },
];

export const PLATFORMS_CONFIG: Record<PlatformId, PlatformConfig> = {
  reddit: {
    id: 'reddit',
    name: 'Reddit',
    category: 'communities',
    brandColor: '#FF4500',
    badgeBg: 'bg-[#FF4500]/10',
    badgeText: 'text-[#FF4500]',
    badgeBorder: 'border-[#FF4500]/30',
    defaultFormat: 'Discussion Post',
  },
  x: {
    id: 'x',
    name: 'X (Twitter)',
    category: 'micro',
    brandColor: '#FFFFFF',
    badgeBg: 'bg-white/10',
    badgeText: 'text-white',
    badgeBorder: 'border-white/30',
    defaultFormat: 'Single Tweet / Thread',
    charLimit: 280,
  },
  youtube: {
    id: 'youtube',
    name: 'YouTube',
    category: 'video',
    brandColor: '#FF0000',
    badgeBg: 'bg-[#FF0000]/10',
    badgeText: 'text-[#FF0000]',
    badgeBorder: 'border-[#FF0000]/30',
    defaultFormat: 'Shorts Script (<60s)',
  },
  tiktok: {
    id: 'tiktok',
    name: 'TikTok',
    category: 'video',
    brandColor: '#00F2FE',
    badgeBg: 'bg-[#00F2FE]/10',
    badgeText: 'text-[#00F2FE]',
    badgeBorder: 'border-[#00F2FE]/30',
    defaultFormat: 'Spoken Video Script',
  },
  instagram: {
    id: 'instagram',
    name: 'Instagram',
    category: 'video',
    brandColor: '#E1306C',
    badgeBg: 'bg-[#E1306C]/10',
    badgeText: 'text-[#E1306C]',
    badgeBorder: 'border-[#E1306C]/30',
    defaultFormat: 'Reel Script / Carousel',
    charLimit: 2200,
  },
  hacker_news: {
    id: 'hacker_news',
    name: 'Hacker News',
    category: 'communities',
    brandColor: '#FF6600',
    badgeBg: 'bg-[#FF6600]/10',
    badgeText: 'text-[#FF6600]',
    badgeBorder: 'border-[#FF6600]/30',
    defaultFormat: 'Show HN / Text Post',
  },
  indie_hackers: {
    id: 'indie_hackers',
    name: 'Indie Hackers',
    category: 'communities',
    brandColor: '#4E88B4',
    badgeBg: 'bg-[#0E2439]/60',
    badgeText: 'text-[#4E88B4]',
    badgeBorder: 'border-[#4E88B4]/40',
    defaultFormat: 'Founder Milestone',
  },
  linkedin: {
    id: 'linkedin',
    name: 'LinkedIn',
    category: 'micro',
    brandColor: '#0A66C2',
    badgeBg: 'bg-[#0A66C2]/10',
    badgeText: 'text-[#0A66C2]',
    badgeBorder: 'border-[#0A66C2]/30',
    defaultFormat: 'Professional Insight',
    charLimit: 3000,
  },
  quora: {
    id: 'quora',
    name: 'Quora',
    category: 'communities',
    brandColor: '#B92B27',
    badgeBg: 'bg-[#B92B27]/10',
    badgeText: 'text-[#B92B27]',
    badgeBorder: 'border-[#B92B27]/30',
    defaultFormat: 'Authoritative Answer',
  },
  product_hunt: {
    id: 'product_hunt',
    name: 'Product Hunt',
    category: 'launch',
    brandColor: '#DA552F',
    badgeBg: 'bg-[#DA552F]/10',
    badgeText: 'text-[#DA552F]',
    badgeBorder: 'border-[#DA552F]/30',
    defaultFormat: 'Maker Comment & Pitch',
  },
  betalist: {
    id: 'betalist',
    name: 'BetaList',
    category: 'launch',
    brandColor: '#86868B',
    badgeBg: 'bg-white/10',
    badgeText: 'text-[#86868B]',
    badgeBorder: 'border-white/20',
    defaultFormat: 'Early-Access Teaser',
  },
  medium: {
    id: 'medium',
    name: 'Medium',
    category: 'communities',
    brandColor: '#00AB6C',
    badgeBg: 'bg-[#00AB6C]/10',
    badgeText: 'text-[#00AB6C]',
    badgeBorder: 'border-[#00AB6C]/30',
    defaultFormat: 'Long-Form Publication',
  },
  threads: {
    id: 'threads',
    name: 'Threads',
    category: 'micro',
    brandColor: '#FFFFFF',
    badgeBg: 'bg-white/10',
    badgeText: 'text-white',
    badgeBorder: 'border-white/30',
    defaultFormat: 'Micro-Blogging Thread',
    charLimit: 500,
  },
  facebook: {
    id: 'facebook',
    name: 'Facebook',
    category: 'micro',
    brandColor: '#1877F2',
    badgeBg: 'bg-[#1877F2]/10',
    badgeText: 'text-[#1877F2]',
    badgeBorder: 'border-[#1877F2]/30',
    defaultFormat: 'Group Discussion',
  },
};

export const ALL_PLATFORM_IDS: PlatformId[] = Object.keys(
  PLATFORMS_CONFIG
) as PlatformId[];
