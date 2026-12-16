#!/bin/bash
# 第三方 LuCI 主题：只安装主题包本身，不引入附带的应用/插件
#   luci-theme-bootstrap 为 LuCI 官方内置主题（feeds/luci/themes），无需克隆
# 用法：clone_theme <包目录名> <仓库地址> <分支> [仓库内的包子目录]
clone_theme() {
	local name="$1" repo="$2" branch="$3" subdir="$4" tmp i
	tmp="$(mktemp -d)"
	for i in 1 2 3; do
		if git clone --depth 1 --single-branch -b "$branch" "$repo" "$tmp/src"; then
			break
		fi
		rm -rf "$tmp/src"
		if [ "$i" = 3 ]; then
			echo "clone theme failed: $repo" >&2
			rm -rf "$tmp"
			exit 1
		fi
		sleep 3
	done
	rm -rf "package/$name"
	if [ -n "$subdir" ]; then
		cp -a "$tmp/src/$subdir" "package/$name"
	else
		cp -a "$tmp/src" "package/$name"
	fi
	rm -rf "package/$name/.git" "$tmp"
}

clone_theme luci-theme-footstrap https://github.com/VizzleTF/luci-theme-footstrap main luci-theme-footstrap
clone_theme luci-theme-7dollar   https://github.com/itsmaiGe/luci-theme-7dollar main
# OpenWrt master 的 luci.mk 会用宿主 ucode 预编译 .ut 模板（ucode -T -c），
# 7dollar 的模板 import 了主题自带的 ucode 模块 luci.7dollar，编译期找不到该模块会直接报错。
# 像 luci.mk 对 luci.core 那样把它声明为运行时动态链接即可（luci.mk 里是 ?=，这里覆盖生效）。
if ! grep -q 'dynlink=luci\.7dollar' package/luci-theme-7dollar/Makefile; then
	sed -i 's|^include \$(TOPDIR)/feeds/luci/luci\.mk|LUCI_UT_CFLAGS?=no-interp,dynlink=luci.core,dynlink=luci.7dollar,dynlink=digest,dynlink=log,dynlink=nl80211,dynlink=resolv,dynlink=rtnl,dynlink=ubus,dynlink=uci,dynlink=uloop\n&|' package/luci-theme-7dollar/Makefile
fi
clone_theme luci-theme-aurora    https://github.com/eamonxg/luci-theme-aurora master
clone_theme luci-theme-maofan    https://github.com/huladabang/luci-theme-maofan main packages/luci-theme-maofan
clone_theme luci-theme-vantage   https://github.com/anothaDev/luci-theme-vantage main luci-theme-vantage
