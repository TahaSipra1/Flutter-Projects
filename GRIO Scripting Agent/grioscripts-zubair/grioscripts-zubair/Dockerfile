# GRIO Production Container (Next.js 14 + Prisma + Python 3.11 AI Engine)
FROM node:20-bookworm-slim AS base

# Install Python 3, pip, OpenSSL (for Prisma), and create `python` symlink
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-venv \
    openssl \
    ca-certificates \
    && ln -sf /usr/bin/python3 /usr/bin/python \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install Python AI dependencies
COPY agents/requirements.txt ./agents/requirements.txt
RUN pip3 install --no-cache-dir --break-system-packages -r agents/requirements.txt

# Install Node.js dependencies and generate Prisma Client
COPY package.json package-lock.json ./
COPY prisma ./prisma/
RUN npm ci && npx prisma generate

# Copy application source, AI agents, personas, and skills
COPY tsconfig.json tailwind.config.ts postcss.config.js next-env.d.ts ./
COPY src ./src/
COPY agents ./agents/
COPY agentsGRIO ./agentsGRIO/
COPY ["SKILLS grio", "./SKILLS grio/"]

# Build Next.js production bundle
ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
RUN npm run build

# Runtime environment defaults
ENV PORT=3000
ENV HOSTNAME=0.0.0.0
ENV PYTHON_PATH=python3
ENV PYTHONUNBUFFERED=1

EXPOSE 3000

CMD ["sh", "-c", "npx prisma db push --skip-generate && npm run start -- -H 0.0.0.0 -p ${PORT:-3000}"]
