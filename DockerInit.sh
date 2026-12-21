#!/bin/sh
# DockerInit: fetch the runtime binaries for the target architecture.
# Every download is best-effort: a failed optional fetch must never fail the build.
case $1 in
    amd64)          ARCH="64";  FNAME="amd64" ;;
    i386)           ARCH="32";  FNAME="i386" ;;
    armv8|arm64|aarch64) ARCH="arm64-v8a"; FNAME="arm64" ;;
    armv7|arm|arm32)     ARCH="arm32-v7a"; FNAME="arm32" ;;
    armv6)          ARCH="64";  FNAME="arm32" ;;
    *)              ARCH="64";  FNAME="amd64" ;;
esac

mkdir -p build/bin
cd build/bin

# --- xray core (pinned release) ---
curl -sfLRO "https://github.com/XTLS/Xray-core/releases/download/v26.7.28/Xray-linux-${ARCH}.zip" \
  && unzip -oq "Xray-linux-${ARCH}.zip" \
  && rm -f "Xray-linux-${ARCH}.zip" geoip.dat geosite.dat \
  && mv xray "xray-linux-${FNAME}" \
  || echo "DockerInit: xray download skipped (build continues)"

# --- mtg-multi MTProto sidecar (optional; real upstream repo) ---
MTG_MULTI_VER=$(curl -sfL "https://api.github.com/repos/mhsanaei/mtg-multi/releases/latest" \
  | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n 1)
case $FNAME in
    i386) MTGARCH="386" ;;
    arm32) MTGARCH="armv7" ;;
    *)   MTGARCH="$FNAME" ;;
esac
if [ -n "$MTG_MULTI_VER" ]; then
    MTG_PKG="mtg-multi-${MTG_MULTI_VER#v}-linux-${MTGARCH}"
    curl -sfLRO "https://github.com/mhsanaei/mtg-multi/releases/download/${MTG_MULTI_VER}/${MTG_PKG}.tar.gz" \
      && tar -xzf "${MTG_PKG}.tar.gz" \
      && mv "${MTG_PKG}/mtg-multi" "mtg-linux-${FNAME}" \
      && rm -rf "${MTG_PKG}" "${MTG_PKG}.tar.gz" \
      && chmod +x "mtg-linux-${FNAME}" \
      || echo "DockerInit: mtg-multi download skipped (build continues)"
else
    echo "DockerInit: mtg-multi tag not resolved (build continues without it)"
fi

# --- geo rule sets (optional) ---
curl -sfLRO https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat   || true
curl -sfLRO https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat || true
curl -sfLRO https://github.com/chocolate4u/Iran-v2ray-rules/releases/latest/download/geoip.dat   || true
curl -sfLRO https://github.com/chocolate4u/Iran-v2ray-rules/releases/latest/download/geosite.dat || true
curl -sfLRO https://github.com/runetfreedom/russia-v2ray-rules-dat/releases/latest/download/geoip.dat || true
curl -sfLRO https://github.com/runetfreedom/russia-v2ray-rules-dat/releases/latest/download/geosite.dat || true

cd ../../
echo "DockerInit: done"
