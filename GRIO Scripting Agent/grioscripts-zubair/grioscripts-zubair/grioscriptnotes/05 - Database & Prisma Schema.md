# 🗄️ Database & Prisma Schema

## 1. Schema Invariants
- **Database:** PostgreSQL accessed via Prisma Client singleton at src/lib/prisma.ts.
- **Multitenancy:** Strict scoping of Campaign to userId.
- **Compound Keys:** CampaignCard uses @@unique([campaignId, platform]) for idempotent upserts.

## 2. Core Models
- User: NextAuth user profile.
- Account: OAuth provider linking (Google, GitHub).
- Session: NextAuth session store.
- Campaign: Campaign entity tracking topic, angleStyle, targetAudience, status, and createdAt.
- CampaignCard: Individual platform card with content, contentEdited, auditStatus (PASSED, WARN, REMEDIATED), auditLogs, and charCount.
