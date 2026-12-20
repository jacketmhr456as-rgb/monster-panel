# ========================================================
# Stage 1: Build React UI Frontend
# ========================================================
FROM --platform=$BUILDPLATFORM node:22-alpine AS frontend
WORKDIR /src/frontend
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci
COPY frontend/ ./
COPY internal/web/translation /src/internal/web/translation
RUN npm run build

# ========================================================
# Stage 2: Build Go Core & Download Xray Assets
# ========================================================
FROM golang:1.26-alpine AS builder
WORKDIR /app
ARG TARGETARCH

RUN apk add --no-cache \
    build-base \
    gcc \
    curl \
    unzip

COPY . .
COPY --from=frontend /src/internal/web/dist ./internal/web/dist

ENV CGO_ENABLED=1
ENV CGO_CFLAGS="-D_LARGEFILE64_SOURCE"
RUN go build -ldflags "-w -s" -o build/monster-panel main.go
RUN chmod +x ./DockerInit.sh && ./DockerInit.sh "$TARGETARCH"

# ========================================================
# Stage 3: Final Lightweight Camouflage Runtime Image
# ========================================================
FROM alpine:3.21
ENV TZ=Asia/Tehran
WORKDIR /app

RUN apk add --no-cache \
    ca-certificates \
    tzdata \
    bash \
    curl \
    nginx \
    gettext \
    openssl

# Copy binaries, translations, Nginx template, scripts, and decoy assets
COPY --from=builder /app/build/ /app/
COPY --from=builder /app/internal/web/translation /app/internal/web/translation
COPY nginx.conf.template /app/nginx.conf.template
COPY entrypoint.sh /app/entrypoint.sh
COPY decoy/ /app/decoy/
COPY presets/ /app/presets/
COPY blocklist.txt /app/blocklist.txt
COPY blocklist.txt /etc/monster-panel/blocklist.txt

RUN chmod +x /app/entrypoint.sh /app/monster-panel

ENV MONSTER_IN_DOCKER="true"
ENV MONSTER_MAIN_FOLDER="/app"
ENV MONSTER_ENABLE_FAIL2BAN="false"

# admin login: override MONSTER_ADMIN_USER / MONSTER_ADMIN_PASS in the Variables tab
# (entrypoint.sh seeds the panel with them on first boot, so admin/admin is not the real login)
ENV MONSTER_ADMIN_USER="admin"
ENV MONSTER_ADMIN_PASS="admin"

# traffic-shaping knobs (all optional; sane defaults in entrypoint.sh)
ENV MODE="normal"
ENV USER_RATE="5m"
ENV EGRESS_DAILY_LIMIT="53687091200"
ENV EGRESS_CRITICAL_LIMIT="107374182400"

EXPOSE 8080

ENTRYPOINT [ "/app/entrypoint.sh" ]
