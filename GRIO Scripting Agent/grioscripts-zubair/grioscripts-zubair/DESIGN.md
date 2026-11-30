---
name: RIO Distribution Design System
description: Apple-grade Dark UI Design System for RIO (Founder Distribution Platform). Built with Next.js 14, TailwindCSS, and Radix UI primitives.
colors:
  dark:
    canvas-background: '#121212'
    sidebar-surface: '#1C1C1C'
    card-surface: '#1C1C1C'
    card-elevated: '#242424'
    border-subtle: '#303031'
    border-hover: '#454546'
    text-primary: '#F5F5F7'
    text-secondary: '#86868B'
    text-tertiary: '#515154'
    accent-blue: '#1D8CD8'
    accent-blue-hover: '#1877B8'
    accent-blue-subtle: 'rgba(29, 140, 216, 0.15)'
  light:
    canvas-background: '#F5F5F7'
    sidebar-surface: '#FFFFFF'
    card-surface: '#FFFFFF'
    card-elevated: '#FFFFFF'
    border-subtle: '#E5E5EA'
    border-hover: '#D1D1D6'
    text-primary: '#1D1D1F'
    text-secondary: '#86868B'
    text-tertiary: '#8E8E93'
    accent-blue: '#0071E3'
    accent-blue-hover: '#0077ED'
    accent-blue-subtle: 'rgba(0, 113, 227, 0.1)'
  status-success: '#30D158'
  status-warning: '#FFD60A'
  status-danger: '#FF453A'
  platforms:
    reddit: '#FF4500'
    x-twitter: '#000000'
    instagram: '#E1306C'
    quora: '#B92B27'
    youtube: '#FF0000'
    tiktok: '#00F2FE'
typography:
  fontFamily: "Inter, -apple-system, BlinkMacSystemFont, 'SF Pro Text', sans-serif"
  hero-title:
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.025em
  page-title:
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.02em
  section-title:
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
    letterSpacing: -0.01em
  body-regular:
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  caption-small:
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
rounded:
  card: '14px'
  button: '10px'
  input: '10px'
  chip: '6px'
  pill: '9999px'
---

# RIO Design System (Apple-Grade Dark UI)

The RIO design system is engineered specifically for solo founders navigating multi-channel AI distribution. It prioritizes **visual restraint, high contrast readability, tactile micro-interactions, and dark-theme elegance**.

---

## 1. Color Palette & Surface Tokens

RIO strictly enforces an **Apple-inspired dark palette** to eliminate visual fatigue:

- **Canvas Background**: `#121212` (Deep Obsidian Canvas).
- **Sidebar & Card Surfaces**: `#1C1C1C` (Layer 1 Surface with 1px border of `#303031`).
- **Elevated Modals & Popovers**: `#242424` (Layer 2 Surface with 1px border of `#454546`).
- **Primary Brand Accent**: `#1D8CD8` (Electric Focus Blue) — Used for primary buttons, active tab indicators, and high-converting CTA focus states.
- **Text Contrast**:
  - `Primary Text`: `#F5F5F7` (High-contrast bright white for titles and copy).
  - `Secondary Text`: `#86868B` (Muted silver for metadata and timestamps).
  - `Tertiary Text`: `#515154` (Darker grey for secondary labels and breadcrumbs).

---

## 2. The 6-Platform Visual Identity Chips

Every platform has a dedicated identity token used for tags, tabs, and filter pills:

| Platform | Accent Color | Badge Styling | Supported Post Formats |
| :--- | :---: | :--- | :--- |
| **Reddit** | `#FF4500` | Orange pill with Alien icon | Discussion Posts & Case Studies |
| **X (Twitter)** | `#FFFFFF` | Bright White with X icon | Single Tweets & Numbered Threads |
| **Instagram** | `#E1306C` | Pink/Purple gradient badge | 4–8 Slide Carousel Blueprints |
| **Quora** | `#B92B27` | Deep Crimson badge | Educational Long-Form Answers |
| **YouTube** | `#FF0000` | Red badge with Play icon | 60s Shorts Scripts & SEO Metadata |
| **TikTok** | `#00F2FE` | Cyan/Neon badge with Music icon | Viral Founder Scripts + B-Roll Cues |

---

## 3. Core Component Guidelines

### A. Opportunity Rank Card (`OpportunityCard.tsx`)
- **Container**: `#1C1C1C` background, 14px rounded corners, 1px `#303031` border.
- **Hover Effect**: Border transitions to `#454546`, slight 1px vertical translation.
- **TOPSIS Score Badge**: Pill badge in top right (`rgba(29, 140, 216, 0.15)` background with `#1D8CD8` text, displaying e.g. `94% Opportunity`).
- **Metrics Bar**: Minimal badges for Recency (e.g. `2h ago`), Upvotes, and Velocity.
- **Primary Action**: "1-Click Generate Reply" button in `#1D8CD8`.

### B. Content Studio Multi-Platform Tabs
- **Tab Bar**: Horizontal row of 6 platform tabs with channel logos.
- **Active Tab State**: Background `#242424`, 1px `#1D8CD8` bottom accent indicator.
- **Character / Word Counter**: Dynamic pill displaying remaining characters (e.g., `214 / 280 chars` for X with warning state when exceeding limit).

### C. "1-Click Copy & Open" Assisted Publishing Modal
- **Container**: Radix Dialog primitive with `#242424` background and 40% backdrop blur overlay.
- **Action Button**: Large "Copy & Open External URL" button.
- **Feedback**: Triggers visual feedback banner: `"Copied formatted Markdown to clipboard! Opening target community..."` with a 2-second checkmark animation.

### D. Unified Engagement Inbox Cards (`InboxCommentsPage.tsx`)
- **Unread Card**: Subtle `#1D8CD8` left border stripe indicating new interaction.
- **AI Suggested Reply Box**: `#161616` inner container displaying the pre-drafted response with 1-click **"Approve & Reply"** and **"Edit"** buttons.

---

## 4. Typography Hierarchy (Inter)

- **Hero Title**: `32px` | Semibold (`600`) | `-0.025em` tracking.
- **Page Header**: `24px` | Semibold (`600`) | `-0.02em` tracking.
- **Card Section Header**: `18px` | Semibold (`600`) | `-0.01em` tracking.
- **Body Text**: `14px` | Regular (`400`) | `1.5x` line-height for clean readability.
- **Labels & Chips**: `12px` | Medium (`500`) | `0.02em` uppercase tracking.

---

## 5. Micro-Interactions & Animation Rules

- **Transitions**: Fast, natural easing (`cubic-bezier(0.16, 1, 0.3, 1)` with `150ms` duration).
- **Zero Heavy Shadows**: Avoid muddy drop shadows; achieve elevation through clean 1px border contrast (`#303031` $\to$ `#454546`).
- **Feedback Feedback**: Use clean, non-blocking notification banners pinned to bottom-right.
- **STRICT BAN ON THIRD-PARTY TOASTS**: Do not use `sonner` or any external toast library. UI feedback must use native inline elements using our Apple Dark tokens.