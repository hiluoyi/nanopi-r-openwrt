#!/bin/bash
#
# 用 vendor/zashboard/dist 里固定版本的 zashboard 面板，
# 替换 OpenClash 软件包自带的那一份。
# 在 OpenWrt 源码根目录执行，feeds install 之后、make 之前（由 customize.sh 调用）。
#
set -euo pipefail
export LC_ALL=C

VENDOR="$(cd "$(dirname "$0")/.." && pwd)/vendor/zashboard"
SRC="$VENDOR/dist"

# ---------------------------------------------------------------
# 1. 核对：dist/ 里的文件必须与 SHA256SUMS 完全一致
#    多一个、少一个、改一个、出现链接等特殊文件，都中止编译
# ---------------------------------------------------------------
[ -d "$SRC" ] && [ ! -L "$SRC" ] || { echo "::error::$SRC 不存在或是链接"; exit 1; }
other=$(find "$SRC" -mindepth 1 ! -type d ! -type f -print -quit) \
  || { echo "::error::检查 vendor/zashboard/dist 失败"; exit 1; }
[ -z "$other" ] || { echo "::error::vendor/zashboard/dist 里有链接或特殊文件，已中止"; exit 1; }
# 以 NUL 分隔逐个计算，任何一个文件算不出校验值就整体失败（文件名含换行也不会被拆开）
actual=$(cd "$SRC" && find . -type f -print0 \
           | while IFS= read -r -d '' f; do sha256sum -- "${f#./}" || exit 1; done | sort -k2) \
  || { echo "::error::计算 vendor/zashboard 校验值失败"; exit 1; }
expected=$(sort -k2 "$VENDOR/SHA256SUMS")
if [ "$actual" != "$expected" ]; then
  echo "::error::vendor/zashboard 文件集合或内容与 SHA256SUMS 不符，已中止"
  diff <(echo "$expected") <(echo "$actual") || true
  exit 1
fi
echo "    zashboard    -> 已核对 $(echo "$expected" | wc -l | tr -d ' ') 个文件"

# ---------------------------------------------------------------
# 2. 找 OpenClash 软件包源码（ImmortalWrt 和 LEDE 都在 feeds/luci/applications 下）
#    搜索本身出错时中止，不当成“没找到”
# ---------------------------------------------------------------
matches=$(find feeds package -type d -name luci-app-openclash) \
  || { echo "::error::搜索 OpenClash 软件包目录失败"; exit 1; }

replaced=0
while IFS= read -r pkg; do
  [ -n "$pkg" ] || continue
  ui="$pkg/root/usr/share/openclash/ui"
  [ -d "$ui" ] || continue
  rm -rf "$ui/zashboard"
  cp -R "$SRC" "$ui/zashboard"
  echo "    zashboard    -> 已替换 $ui/zashboard"
  replaced=1
done <<< "$matches"

# 上游哪天把面板目录从软件包里删了，就改为通过 files/ 直接放进固件
if [ "$replaced" = 0 ]; then
  echo "::warning::未在 OpenClash 软件包里找到面板目录，改为通过 files/ 放入固件"
  mkdir -p files/usr/share/openclash/ui
  rm -rf files/usr/share/openclash/ui/zashboard
  cp -R "$SRC" files/usr/share/openclash/ui/zashboard
fi
