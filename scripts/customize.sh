#!/bin/bash
#
# 在 OpenWrt 源码根目录执行，make defconfig 之前
# 这里只做"改源码模板"的事；开机后才生效的设置放在 files/etc/uci-defaults/
#
set -e

echo ">>> 应用自定义修改..."

# ---------------------------------------------------------------
# 默认 LAN IP：192.168.1.1 -> 192.168.2.1
# 改的是出厂模板，所以「恢复出厂设置」之后依然是 192.168.2.1
# ---------------------------------------------------------------
sed -i 's/192\.168\.1\.1/192.168.2.1/g' package/base-files/files/bin/config_generate
echo "    默认 LAN IP  -> 192.168.2.1"

# ---------------------------------------------------------------
# 默认主机名
# ---------------------------------------------------------------
sed -i -E "s/hostname='(ImmortalWrt|LEDE|OpenWrt)'/hostname='NanoPi'/g" package/base-files/files/bin/config_generate
echo "    默认主机名   -> NanoPi"

# ---------------------------------------------------------------
# 安全：确保不会把任何固定的 SSH 主机密钥打进固件
# 原 stupidloud/nanopi-openwrt 预置了静态 dropbear 密钥，
# 导致所有用户设备共用同一套密钥。这里显式清掉。
# ---------------------------------------------------------------
rm -rf files/etc/dropbear
echo "    已确认不预置 SSH 主机密钥"

# ---------------------------------------------------------------
# 写入构建信息，刷机后 cat /etc/nanopi-release 就知道是哪一版
# ---------------------------------------------------------------
mkdir -p files/etc
cat > files/etc/nanopi-release <<-INFO
	BUILD_DATE="${BUILD_DATE:-unknown}"
	SOURCE_REPO="${REPO_URL:-immortalwrt}"
	SOURCE_BRANCH="${REPO_BRANCH:-openwrt-25.12}"
	BUILDER="${GITHUB_REPOSITORY:-local}"
	RUN_ID="${GITHUB_RUN_ID:-local}"
INFO
echo "    已写入 /etc/nanopi-release"

# ---------------------------------------------------------------
# rust：不从 Rust 官方 CI 下载预编译 LLVM，改为本地编译
# ImmortalWrt packages 仍设为 true，而 Rust CI 会定期删除旧版本的构建产物，
# 2026-12 起 rust 1.96.0 对应的文件已 404，导致编译失败。
# OpenWrt 官方 2026-03 已改为 false（openwrt/packages 47cadedca），这里与之一致。
# 代价是首次编译多出约一小时。ImmortalWrt 改过来后这段自动不起作用。
# ---------------------------------------------------------------
RUST_MK=feeds/packages/lang/rust/Makefile
LLVM_TRUE='^[[:space:]]*--set=llvm[.]download-ci-llvm=true([[:space:]]|$)'
LLVM_FALSE='^[[:space:]]*--set=llvm[.]download-ci-llvm=false([[:space:]]|$)'
if [ -f "$RUST_MK" ]; then
	if grep -Eq "$LLVM_TRUE" "$RUST_MK"; then
		sed -i -E 's/^([[:space:]]*--set=llvm[.]download-ci-llvm=)true([[:space:]]|$)/\1false\2/' "$RUST_MK"
		# 改完回读确认，不靠 sed 的退出码
		if grep -Eq "$LLVM_TRUE" "$RUST_MK" || ! grep -Eq "$LLVM_FALSE" "$RUST_MK"; then
			echo "::error::rust 的 LLVM 设置修改失败"; exit 1
		fi
		echo "    rust         -> 本地编译 LLVM"
	elif ! grep -Eq "$LLVM_FALSE" "$RUST_MK" \
	     && ! grep -Eq '^[[:space:]]*--download-ci-llvm[[:space:]].*CONFIG_RUST_DOWNLOAD_CI_LLVM' "$RUST_MK"; then
		# 已知两种写法：ImmortalWrt 的 --set=…=false，LEDE 的 CONFIG_RUST_DOWNLOAD_CI_LLVM 开关（默认关闭）
		echo "::warning::rust Makefile 里的 download-ci-llvm 写法不认识，请检查是否会去下载预编译 LLVM"
	fi
fi

# ---------------------------------------------------------------
# OpenClash 面板 zashboard 改用本仓库固定保存的版本（原项目已停更）
# 详见 vendor/zashboard/README.md
# ---------------------------------------------------------------
bash "$(dirname "$0")/zashboard.sh"

echo ">>> 自定义修改完成"
