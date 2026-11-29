#!/system/bin/sh
echo "=== KERNEL ==="; cat /proc/version
echo "=== MEMINFO ==="; grep -E 'MemTotal|MemFree|MemAvailable|LowTotal|HighTotal|SwapTotal' /proc/meminfo
echo "=== ZONE MANAGED PAGES (x4 KB) ==="; awk '/^Node/{z=$4} /managed/{print z, $2, $2*4 " KB"}' /proc/zoneinfo
echo "=== IOMEM ==="; grep -i 'system ram' /proc/iomem
echo "=== ANDROID VIEW ==="; dumpsys meminfo | grep -E 'Total RAM|Free RAM|Used RAM|Lost RAM|ZRAM|Tuning'
