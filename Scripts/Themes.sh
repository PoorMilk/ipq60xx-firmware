#!/bin/bash
# LuCI 主题：只保留 design（其余主题全部移除）
#   - bootstrap 自带 bootstrap / bootstrap-dark / bootstrap-light 三个主题包，太臃肿，已移除
#   - footstrap / 7dollar / aurora / maofan / vantage / argon 全部移除，不再克隆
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

clone_theme luci-theme-design    https://github.com/0x676e67/luci-theme-design js
# design 是 Lua 模板主题（luasrc/view/themes/design/*.htm），需要 Lua 运行时桥接才能渲染
sed -i 's|^LUCI_DEPENDS:=.*|LUCI_DEPENDS:=+luci-lua-runtime +luci-compat|' package/luci-theme-design/Makefile
