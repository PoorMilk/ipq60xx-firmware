#!/bin/bash
# 第三方 LuCI 主题：只安装主题包本身，不引入附带的应用/插件
#   luci-theme-bootstrap 为 LuCI 官方内置主题（feeds/luci/themes），无需克隆
#   argon 已彻底移除（不再克隆、不再启用）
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

# 7dollar 的 menu.d 会按“当前主题是 7dollar”条件注入 admin/home、admin/clients、admin/apps 三个菜单。
# LuCI 把菜单树缓存在浏览器 sessionStorage 里，切换主题不会刷新缓存，残留的 Home/设备/Apps 在别的主题里
# 点开就会 404（Request path "admin/home" is invalid）。这里只保留“外观”页，去掉这三个条件菜单。
strip_7dollar_ghost_menus() {
	local f="package/luci-theme-7dollar/root/usr/share/luci/menu.d/luci-theme-7dollar.json"
	[ -f "$f" ] || return 0
	cat > "$f" <<'EOF'
{
	"admin/system/appearance": {
		"title": "Appearance",
		"order": 3,
		"action": {
			"type": "view",
			"path": "7dollar/appearance"
		},
		"depends": {
			"acl": [ "luci-theme-7dollar" ]
		}
	}
}
EOF
}

clone_theme luci-theme-design    https://github.com/0x676e67/luci-theme-design js
# design 是 Lua 模板主题（luasrc/view/themes/design/*.htm），需要 Lua 运行时桥接才能渲染
sed -i 's|^LUCI_DEPENDS:=.*|LUCI_DEPENDS:=+luci-lua-runtime +luci-compat|' package/luci-theme-design/Makefile
clone_theme luci-theme-footstrap https://github.com/VizzleTF/luci-theme-footstrap main luci-theme-footstrap
clone_theme luci-theme-7dollar   https://github.com/itsmaiGe/luci-theme-7dollar main
# OpenWrt master 的 luci.mk 会用宿主 ucode 预编译 .ut 模板（ucode -T -c），
# 7dollar 的模板 import 了主题自带的 ucode 模块 luci.7dollar，编译期找不到该模块会直接报错。
# 像 luci.mk 对 luci.core 那样把它声明为运行时动态链接即可（luci.mk 里是 ?=，这里覆盖生效）。
if ! grep -q 'dynlink=luci\.7dollar' package/luci-theme-7dollar/Makefile; then
	sed -i 's|^include \$(TOPDIR)/feeds/luci/luci\.mk|LUCI_UT_CFLAGS?=no-interp,dynlink=luci.core,dynlink=luci.7dollar,dynlink=digest,dynlink=log,dynlink=nl80211,dynlink=resolv,dynlink=rtnl,dynlink=ubus,dynlink=uci,dynlink=uloop\n&|' package/luci-theme-7dollar/Makefile
fi
strip_7dollar_ghost_menus
clone_theme luci-theme-aurora    https://github.com/eamonxg/luci-theme-aurora master
clone_theme luci-theme-maofan    https://github.com/huladabang/luci-theme-maofan main packages/luci-theme-maofan
clone_theme luci-theme-vantage   https://github.com/anothaDev/luci-theme-vantage main luci-theme-vantage
