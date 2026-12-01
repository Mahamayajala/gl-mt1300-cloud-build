# GL-MT1300 去云固件（镜像级，原厂 4.3.25 基础）

原厂 GL.iNet 4.3.25 固件（OpenWrt 22.03.4 / 内核 5.10.176），镜像内物理移除云组件后重打包，**烧录即天然干净**。

## 文件
| 文件 | 大小 | 说明 |
|---|---|---|
| `gl-mt1300-4.3.25-decloud-ddns.bin` | 16.8MB | **去云 + 保留动态域名**（推荐，已刷入验证）|
| `gl-mt1300-4.3.25-decloud.bin` | 16.8MB | 完全去云（含动态域名一并移除，备选）|

## 去云范围（镜像级，非运行时）
- **移除**：GoodCloud / gl-cloud / rtty / 云 UI（gl-sdk4-ui-cloud.common.js.gz + i18n）/ cloud menu / cloud.lua validator / oui-httpd rpc cloud.so+rtty / 云 init.d+rc.d / 云 uci-defaults / 云 opkg 元数据
- **保留**：本地 GL UI（nginx/www）、动态域名（gl_ddns / ddns.so / DDNS UI，仅 ddns 版本）

## 构建方法
1. 解包原厂 squashfs：`unsquashfs -d rootfs rootfs.squashfs`
2. 删云组件（见 `clean-cloud.sh` 清单，保留 DDNS 则跳过 gl_ddns/ddns.so）
3. 重打包：`mksquashfs rootfs new.squashfs -comp xz -b 262144 -no-xattrs -noappend -all-root`
4. 重组：`cat kernel.bin new.squashfs meta-seg.bin > 固件.bin`（meta-seg = 原厂尾部 metadata+签名）
5. 刷入：`sysupgrade -F -n -v 固件.bin`（metadata 校验用 -F 绕过）

## 注意
- 固件尾部必须附原厂 metadata+签名段，否则 `sysupgrade` 报 "Image metadata not present"（用 `-F` 强制绕过）
- overlay 旧 whiteout（`/overlay/upper` 下的 `c---` 项）会遮住新固件 `/rom` 组件，重刷后需清理对应 whiteout 再重启
