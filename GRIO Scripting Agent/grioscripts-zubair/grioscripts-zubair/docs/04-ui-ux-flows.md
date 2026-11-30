# UI/UX Flow Documentation

# Product Name: GRIO (Platform-Native Anti-Slop Content Engine)

**Document Version:** 1.0.0  
**Status:** Approved (Phase 4 Baseline)  
**Date:** October 13, 2026  
**Document Owner:** Senior Product Management & UX Architecture  
**Target Delivery Phase:** MVP (Phase 1)

---

## Table of Contents
1. [Design Philosophy & Token Foundations](#1-design-philosophy--token-foundations)
2. [Information Architecture & Navigation Sitemap](#2-information-architecture--navigation-sitemap)
3. [Screen Inventory & Layout Specifications](#3-screen-inventory--layout-specifications)
4. [Platform Category Selectors & Interactive Chips](#4-platform-category-selectors--interactive-chips)
5. [Progressive Card Lifecycle & State Machine](#5-progressive-card-lifecycle--state-machine)
6. [Campaign History & Slide-Over Inspection Drawer](#6-campaign-history--slide-over-inspection-drawer)
7. [Tactile Micro-Interactions & Feedback Guidelines](#7-tactile-micro-interactions--feedback-guidelines)
8. [Responsive Breakpoints & Mobile Adaptations](#8-responsive-breakpoints--mobile-adaptations)

---

## 1. Design Philosophy & Token Foundations

GRIO implements the **Apple-Grade Dark UI Design System** established in [`DESIGN.md`](file:///e:/GRIOSCRIPT/DESIGN.md). The design emphasizes visual restraint, deep obsidian contrast, typography clarity, and fast tactile feedback without muddy drop-shadows or intrusive third-party popups.

### 1.1 Core Surface & Color Tokens
- **Canvas Background:** `#121212` (Deep Obsidian Canvas).
- **Surface Layer 1 (Cards & Sidebars):** `#1C1C1C` with 1px border `#303031` (transitions to `#454546` on hover).
- **Surface Layer 2 (Elevated Modals & Drawers):** `#242424` with 1px border `#454546`.
- **Primary Accent:** `#1D8CD8` (Electric Focus Blue) for primary actions, active tabs, and focus outlines.
- **Status Accents:**
  - Success: `#30D158`
  - Warning: `#FFD60A`
  - Danger / Error: `#FF453A`
- **Text Hierarchy:**
  - Primary Copy: `#F5F5F7`
  - Secondary Metadata: `#86868B`
  - Tertiary / Disabled: `#515154`

### 1.2 Corner Radii & Typography Standards
- **Radii:** Card containers `14px`, Buttons `10px`, Form Inputs `10px`, Filter Chips `6px`, Identity Pills `9999px`.
- **Typography:** Inter / SF Pro Text family with tight tracking on headings (`-0.025em`) and relaxed `1.5x` line-height on script text.

---

## 2. Information Architecture & Navigation Sitemap

```mermaid
flowchart TD
    Login["/login (Auth Screen: Google & GitHub OAuth)"]
    Studio["/ (Split-Screen Studio: Input Panel + Live Card Canvas)"]
    History["/history (Campaign Library Grid)"]
    Drawer["[Slide-Over Drawer] Campaign Inspection & Quick-Copy"]

    Login -->|Authenticated| Studio
    Studio <-->|Top Nav Bar| History
    History -->|Click Campaign Card| Drawer
    Drawer -->|'Open in Studio' CTA| Studio
```

### Route & Screen Specifications
1. **`/login` (Authentication):** Minimalist modal card with Google and GitHub OAuth sign-in.
2. **`/` (Studio Workspace):** Flagship split-screen generation canvas with real-time SSE card delivery.
3. **`/history` (Campaign Library):** Filterable, searchable archive of historical runs with slide-over inspection drawers.

---

## 3. Screen Inventory & Layout Specifications

### 3.1 Split-Screen Studio (`/`)
The primary studio utilizes a **2-Panel Split-Screen** layout:

```text
┌────────────────────────────────────────────────────────────────────────────────────────┐
│  GRIO LOGO      [⚡ Studio]    [📁 History]                       [User Profile ▾]      │
├──────────────────────────────────────┬─────────────────────────────────────────────────┤
│  LEFT PANEL: Input Studio (380px)    │  RIGHT CANVAS: Progressive Cards Canvas (Flex)   │
│                                      │                                                 │
│  Topic / Idea:                       │  [Campaign Header: "Bootstrapping to $10k"]     │
│  ┌────────────────────────────────┐  │  [Status: 4/5 Generated]  [Export Campaign ▾]   │
│  │ Enter your product topic...    │  │                                                 │
│  └────────────────────────────────┘  │  ┌──────────────────────┐ ┌───────────────────┐ │
│  Angle / Style: [Founder Story ▾]    │  │ [Reddit r/SaaS]      │ │ [X (Twitter)]     │ │
│  Audience: [Bootstrapped Founders]   │  │ Narrative Post       │ │ Thread (1/6)      │ │
│                                      │  │                      │ │                   │ │
│  Platform Categories:                │  │ [Editable Text...]   │ │ [Editable Text..] │ │
│  [All] [Video] [Forums] [Micro]      │  │                      │ │                   │ │
│                                      │  │ (Hook) (Shorten)     │ │ (Hook) (Shorten)  │ │
│  Platform Chips (Multi-Select):      │  │ [Copy]               │ │ [Copy]            │ │
│  [● Reddit] [● X] [● YouTube] ...    │  └──────────────────────┘ └───────────────────┘ │
│                                      │  ┌──────────────────────┐ ┌───────────────────┐ │
│  Platform Sub-Options:               │  │ [YouTube Shorts]     │ │ [TikTok]          │ │
│  - Reddit: (•) Subreddit: [r/SaaS]   │  │ 🌀 Generating...     │ │ ⏳ Waiting...     │ │
│  - X: (•) Thread                     │  │ (Skeleton Pulse)     │ │ (Skeleton Pulse)  │ │
│                                      │  └──────────────────────┘ └───────────────────┘ │
│  [ ⚡ Generate 5 Platforms ]          │                                                 │
└──────────────────────────────────────┴─────────────────────────────────────────────────┘
```

#### Left Input Panel (380px Fixed Width):
- **Topic Input:** Multiline textarea (max 2,000 characters) with clear character countdown.
- **Angle / Style Selector:** Dropdown offering *Founder Story / Raw Journey*, *Educational / How-To*, *Contrarian / Hot Take*, *Product Launch*, and *Analytical Case Study*.
- **Target Audience:** Optional text input (max 250 characters).
- **Category Filter Pills:** Horizontal pill bar (*All*, *Video*, *Communities*, *Micro*, *Launch*).
- **Platform Multi-Select Grid:** Interactive chips representing the 14 platforms.
- **Dynamic Sub-Options Drawer:** Surfaces contextual options for active selections (e.g., target subreddit input for Reddit, Single vs. Thread toggle for X, Shorts vs. Long-form for YouTube).
- **Primary CTA:** Prominent `[ ⚡ Generate X Platforms ]` button in `#1D8CD8`.

#### Right Canvas (Dynamic Multi-Column Grid):
- **Campaign Top Bar:** Displays active campaign title, progress counter (e.g., `4 of 5 Platforms Ready`), and a dropdown button `[ Export Campaign ▾ ]` (`.md` or `.txt`).
- **Progressive Card Grid:** 2-column or 3-column masonry grid populated by live streaming cards and skeleton loaders.

---

## 4. Platform Category Selectors & Interactive Chips

### 4.1 Quick-Filter Categories
| Category Pill | Platforms Included | Primary Archetype |
| :--- | :--- | :--- |
| **`[ All ]`** | All 14 Platforms | Mixed |
| **`[ Video ]`** | YouTube, TikTok, Instagram Reels | Spoken Scripts + Visual Cues |
| **`[ Communities ]`**| Reddit, Hacker News, Indie Hackers, Quora, Medium | Long-Form Narrative / Essays |
| **`[ Micro ]`** | X (Twitter), Threads, LinkedIn, Facebook | High-Density Micro-Posts & Threads |
| **`[ Launch ]`** | Product Hunt, BetaList | Taglines, Maker Notes, Pitches |

### 4.2 Platform Chip Visual Tokens (from `DESIGN.md`)
Each platform chip incorporates a dedicated brand color token, 6px corner radius, and subtle border:
- **Reddit:** Orange accent (`#FF4500`) with community alien icon.
- **X (Twitter):** Bright white accent (`#FFFFFF`) with X glyph.
- **YouTube:** Crimson accent (`#FF0000`) with video play icon.
- **TikTok:** Cyan neon accent (`#00F2FE`) with music note icon.
- **Instagram:** Pink/gradient accent (`#E1306C`) with camera icon.
- **Hacker News:** Warm orange accent (`#FF6600`) with 'Y' glyph.
- **Indie Hackers:** Dark slate accent (`#0E2439`) with double-chevron icon.
- **LinkedIn:** Professional blue accent (`#0A66C2`) with 'in' glyph.
- **Quora:** Deep crimson accent (`#B92B27`) with 'Q' glyph.
- **Product Hunt:** Vibrant orange accent (`#DA552F`) with 'P' badge.

---

## 5. Progressive Card Lifecycle & State Machine

Every card in the workspace transitions through a deterministic state machine:

```mermaid
stateDiagram-v2
    [*] --> EmptyState: Initial Page Load
    EmptyState --> SkeletonGenerating: Click 'Generate'
    SkeletonGenerating --> RenderedCard: SSE Event 'card_ready'
    SkeletonGenerating --> ErrorState: SSE Event 'card_error'
    
    RenderedCard --> EditingState: User clicks in text area
    EditingState --> RenderedCard: Auto-saved (debounced blur)
    
    RenderedCard --> RefiningState: User clicks 'Punchier Hook'
    RefiningState --> RenderedCard: Refinement complete (2s)
    
    ErrorState --> SkeletonGenerating: User clicks 'Retry'
```

### 5.1 Comprehensive State Matrix

| State | Visual Treatment | Available User Controls | Data Synchronization |
| :--- | :--- | :--- | :--- |
| **1. Empty State** | Minimalist slate container with subtle icon and guide text. | None (guided by Left Input Panel). | None. |
| **2. Skeleton State** | `#242424` card with shimmering gradient animation and platform badge. | Cancel button. | Awaiting SSE `card_ready`. |
| **3. Rendered Card** | Layer 1 surface (`#1C1C1C`) with 1px `#303031` border, format badge, and character count. | Click-to-edit, 1-Click Copy, AI Quick Actions (*Hook, Shorter, Casual, Regenerate*). | Loaded from PostgreSQL via SSE. |
| **4. In-Line Editing** | Textarea enters active focus state with subtle `#1D8CD8` border. | Direct typing, Markdown formatting. | Local state $\to$ debounced `PUT /api/cards/[id]`. |
| **5. AI Refinement** | Textarea displays subtle pulse overlay with message: *"Refining hook..."*. | Controls temporarily disabled. | Fast single-card `POST /api/cards/[id]/refine`. |
| **6. Error State** | Card border turns `#FF453A` (subtle red) with error description. | **"Retry Card"** button. | None (retry triggers single platform re-run). |

---

## 6. Campaign History & Slide-Over Inspection Drawer

```mermaid
sequenceDiagram
    autonumber
    actor User as Creator
    participant HistUI as /history Grid Page
    participant Drawer as Slide-Over Inspection Drawer
    participant StudioUI as / (Studio Canvas)

    User->>HistUI: Clicks past campaign card ("How I got 100 beta users")
    HistUI->>Drawer: Slides open from right edge (480px width)
    Note over Drawer: Displays Topic, Timestamp, Angle, and all generated cards
    User->>Drawer: Can click "Copy" on any card directly from drawer
    User->>Drawer: Clicks "Load into Studio Workspace"
    Drawer->>StudioUI: Navigates to / and populates left inputs + right canvas
    StudioUI-->>User: Campaign ready for active editing & export
```

### 6.1 History Screen Layout (`/history`)
- **Search & Filter Header:** Search by topic keywords; filter by date range or platform badges.
- **Campaign Cards (3-Column Grid):**
  - Card Title: Truncated topic heading.
  - Metadata: Date created, content angle badge, count of generated platforms.
  - Platform Badges: Row of small colored platform icons included in the campaign.
  - Actions: Delete button (`Trash` icon with confirmation popover).

### 6.2 Slide-Over Inspection Drawer (480px Width)
- Slides smoothly from the right edge with a 40% backdrop blur over `#121212`.
- Displays the complete original prompt, audience context, and all generated cards in a scrollable vertical feed.
- **Immediate Utility:** Users can click **"Copy"** on any script directly inside the drawer without leaving `/history`.
- **Primary CTA:** **"Open in Studio Workspace"** loads the full campaign state into `/` for active editing and re-exporting.

---

## 7. Tactile Micro-Interactions & Feedback Guidelines

In strict accordance with Section 5 of [`DESIGN.md`](file:///e:/GRIOSCRIPT/DESIGN.md), GRIO **strictly bans third-party toast libraries** (e.g. `sonner`). All feedback occurs via inline element state transitions:

1. **1-Click Copy Feedback:**
   - **Default:** Blue button labeled `"Copy Script"` with clipboard icon.
   - **On Click:** Instantly transitions to green background (`#30D158`), white text labeled `"Copied to Clipboard!"` with checkmark icon.
   - **Reset:** Automatically returns to default state after exactly `2,000ms`.
2. **Auto-Save Status Indicator:**
   - Positioned in the card header next to the character counter.
   - Displays a subtle pulsing dot and label: `Saving...` $\to$ transitions to a quiet silver checkmark `Saved` upon HTTP 200 response.
3. **Card Hover Elevations:**
   - Subtle border transition from `#303031` to `#454546` over `150ms` using `cubic-bezier(0.16, 1, 0.3, 1)`. No heavy drop shadows.

---

## 8. Responsive Breakpoints & Mobile Adaptations

| Viewport | Screen Width | Layout Arrangement | Interaction Optimizations |
| :--- | :--- | :--- | :--- |
| **Desktop** | $\ge 1200\text{px}$ | Split-Screen: 380px fixed left panel + 2/3 column dynamic right canvas. | Full keyboard shortcuts (`Cmd+Enter` to generate, `Cmd+C` on cards). |
| **Tablet** | $768\text{px} - 1199\text{px}$ | Split-Screen: 320px left panel + 2-column right canvas. | Touch-friendly chip targets ($\ge 44\text{px}$ height). |
| **Mobile** | $< 768\text{px}$ | Single Column Stack: Top Tab switcher toggles between `[ Configure ]` and `[ Workspace (X) ]`. | Floating Bottom Action Bar with `Generate` CTA; full-width scrollable cards. |
