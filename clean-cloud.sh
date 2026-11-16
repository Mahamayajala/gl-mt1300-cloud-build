#!/usr/bin/env bash
# clean-cloud.sh —— 移除 GL.iNet 原厂云组件 (GoodCloud / rtty / 云UI)，保留本地 UI
# 用法: clean-cloud.sh <files_dir>
# 被 build.yml Inject 步骤在 GL_BUILD_VARIANT=standard + CLEAN_CLOUD=on 时调用:
#   bash "$GITHUB_WORKSPACE/clean-cloud.sh" openwrt/files

FILES="${1:-openwrt/files}"
[ -d "$FILES" ] || { echo "[clean-cloud] ✗ 目录不存在: $FILES"; exit 1; }

echo "[clean-cloud] 移除原厂云组件 (gl-cloud/rtty/goodcloud)..."

# ---- 1. 云二进制/脚本 ----
rm -f "$FILES/usr/bin/gl-cloud" \
      "$FILES/usr/sbin/rtty" \
      "$FILES/usr/bin/goodcloud" \
      "$FILES/usr/bin/gl-goodcloud" \
      "$FILES/usr/sbin/goodcloud" 2>/dev/null

# ---- 2. 云 init 服务 ----
rm -f "$FILES/etc/init.d/gl-cloud" \
      "$FILES/etc/init.d/rtty" \
      "$FILES/etc/init.d/goodcloud" \
      "$FILES/etc/init.d/gl-goodcloud" 2>/dev/null
# 清理 rc.d 链接
rm -f "$FILES/etc/rc.d/"*cloud* "$FILES/etc/rc.d/"*rtty* "$FILES/etc/rc.d/"*goodcloud* 2>/dev/null

# ---- 3. 云配置 ----
rm -f "$FILES/etc/config/gl-cloud" \
      "$FILES/etc/config/rtty" \
      "$FILES/etc/config/goodcloud" \
      "$FILES/etc/config/gl-goodcloud" 2>/dev/null

# ---- 4. 云网页 UI (移除云页面, 保留本地 UI) ----
rm -rf "$FILES/www/goodcloud" \
       "$FILES/www/gl-cloud" \
       "$FILES/www/cgi-bin/gl-cloud" \
       "$FILES/www/views/goodcloud" 2>/dev/null

# ---- 5. 云 uci-defaults (启动时禁用云) ----
rm -f "$FILES/etc/uci-defaults/"*cloud* \
      "$FILES/etc/uci-defaults/"*rtty* \
      "$FILES/etc/uci-defaults/"*goodcloud* 2>/dev/null

# ---- 6. 云 crontab / 定时任务 ----
rm -f "$FILES/etc/gl_crontabs/"*cloud* "$FILES/etc/gl_crontabs/"*rtty* 2>/dev/null

# ---- 7. 云相关 lua 模块 (若随层注入) ----
rm -rf "$FILES/usr/lib/lua/goodcloud" "$FILES/usr/lib/lua/gl-cloud" 2>/dev/null

echo "[clean-cloud] ✓ 已移除 gl-cloud/rtty/goodcloud (本地 UI 保留)"
# 验证
echo "[clean-cloud] 剩余云组件:"
find "$FILES" -iname "*gl-cloud*" -o -iname "*rtty*" -o -iname "*goodcloud*" 2>/dev/null | head -5 || true
echo "[clean-cloud] (空=完全去云)"
