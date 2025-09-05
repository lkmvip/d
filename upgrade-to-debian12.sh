#!/bin/bash
set -e

echo "============================================"
echo "   Debian 11 → Debian 12 升级脚本 (含第三方源) "
echo "============================================"
echo ""

# Step 0: 检查 root
if [ "$EUID" -ne 0 ]; then
  echo "请以 root 或 sudo 运行此脚本"
  exit 1
fi

# Step 1: 查看当前系统版本
echo ">>> 当前系统版本："
cat /etc/debian_version || true
echo ""

# Step 2: 备份 sources.list 和 sources.list.d
echo ">>> 备份 sources.list 和 sources.list.d ..."
mkdir -p /root/backup_apt_sources
cp /etc/apt/sources.list /root/backup_apt_sources/sources.list.bak
cp -r /etc/apt/sources.list.d /root/backup_apt_sources/sources.list.d.bak
echo "备份完成，存放在 /root/backup_apt_sources/"
echo ""

# Step 3: 更新 Debian 11 系统到最新
echo ">>> 更新现有 Debian 11 系统 ..."
apt update
apt upgrade -y
apt full-upgrade -y
apt --purge autoremove -y
echo ""

# Step 4: 替换 sources.list 为 Debian 12 官方源
echo ">>> 替换 sources.list 为 Debian 12 官方源 ..."
cat >/etc/apt/sources.list <<EOL
# Debian 12 官方稳定主仓库
deb http://deb.debian.org/debian bookworm main contrib non-free
deb-src http://deb.debian.org/debian bookworm main contrib non-free

# 安全更新仓库
deb http://security.debian.org/debian-security bookworm-security main contrib non-free
deb-src http://security.debian.org/debian-security bookworm-security main contrib non-free

# 稳定更新仓库
deb http://deb.debian.org/debian bookworm-updates main contrib non-free
deb-src http://deb.debian.org/debian bookworm-updates main contrib non-free

# Backports 仓库 (可选)
deb http://deb.debian.org/debian bookworm-backports main contrib non-free
deb-src http://deb.debian.org/debian bookworm-backports main contrib non-free
EOL
echo "sources.list 已更新为 Debian 12 官方源"
echo ""

# Step 4b: 自动更新 sources.list.d 下的第三方源
echo ">>> 更新 sources.list.d 下第三方源 bullseye → bookworm ..."
for f in /etc/apt/sources.list.d/*.list; do
  if [ -f "$f" ]; then
    sed -i 's/bullseye/bookworm/g' "$f"
    echo "更新 $f"
  fi
done
echo ""

# Step 5: 更新软件源
echo ">>> 更新软件包索引 ..."
apt update
echo ""

# Step 6: 最小升级
echo ">>> 执行最小升级 (保留当前软件包) ..."
apt upgrade --without-new-pkgs -y
echo ""

# Step 7: 完整升级到 Debian 12
echo ">>> 执行完整升级 ..."
apt full-upgrade -y
echo ""

# Step 8: 清理系统
echo ">>> 清理系统 ..."
apt --purge autoremove -y
apt clean
echo ""

echo ">>> 升级完成！建议现在重启系统: reboot"
echo ">>> 升级完成后检查系统版本：lsb_release -a"
