#!/bin/bash
#
# 用 vendor/zashboard/dist 里固定版本的 zashboard 面板，
# 替换 OpenClash 软件包自带的那一份。
# 在 OpenWrt 源码根目录执行，feeds install 之后、make 之前（由 customize.sh 调用）。
#
set -e

VENDOR="$(cd "$(dirname "$0")/.." && pwd)/vendor/zashboard"
SRC="$VENDOR/dist"

# 先核对文件完整性，任何一个文件对不上就中止
( cd "$SRC" && sha256sum --quiet -c "$VENDOR/SHA256SUMS" ) \
  || { echo "::error::vendor/zashboard 校验失败，已中止"; exit 1; }

# 找 OpenClash 软件包源码（ImmortalWrt 和 LEDE 都在 feeds/luci/applications 下）
replaced=0
while IFS= read -r pkg; do
  ui="$pkg/root/usr/share/openclash/ui"
  [ -d "$ui" ] || continue
  rm -rf "$ui/zashboard"
  cp -R "$SRC" "$ui/zashboard"
  echo "    zashboard    -> 已替换 $ui/zashboard"
  replaced=1
done < <(find feeds package -maxdepth 4 -type d -name luci-app-openclash 2>/dev/null)

# 上游哪天把面板从软件包里删了，就改为直接放进固件文件系统
if [ "$replaced" = 0 ]; then
  echo "::warning::未在 OpenClash 软件包里找到面板目录，改为通过 files/ 放入固件"
  mkdir -p files/usr/share/openclash/ui
  rm -rf files/usr/share/openclash/ui/zashboard
  cp -R "$SRC" files/usr/share/openclash/ui/zashboard
fi
