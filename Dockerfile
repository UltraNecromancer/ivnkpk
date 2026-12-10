# 📡 free trading signals — daily picks: https://194-242-56-10.sslip.io/m/gh
# ============================================================
# Dockerfile  telegram-store-bot-v1 (Vhee Store Bot)
# Node.js 20 Alpine (ringan, ~50MB vs ~200MB versi full)
# ============================================================

FROM node:20-alpine AS deps
WORKDIR /app

# Copy package files dulu (memanfaatkan Docker layer cache)
COPY package*.json ./
RUN npm install --omit=dev

FROM node:20-alpine AS runner
WORKDIR /app

# Install dependency sistem yang dibutuhkan oleh 'sharp' (image processing)
RUN apk add --no-cache \
    libc6-compat \
    vips-dev \
    fftw-dev \
    build-base \
    python3

COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Jalankan sebagai user non-root (lebih aman)
RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 botuser && \
    chown -R botuser:nodejs /app
USER botuser

ENV NODE_ENV=production

CMD ["node", "src/bot.js"]
