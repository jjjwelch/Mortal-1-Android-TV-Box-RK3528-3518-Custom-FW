#!/system/bin/sh
# Read-only investigation. Runs on the box as root.
echo "=== IOMEM ==="; grep -i 'system ram\|reserved' /proc/iomem
echo "=== KERNEL MEMORY LINE ==="; dmesg | grep -iE 'Memory:|Zone ranges|HighMem|Normal +\[|totalpages|Kernel command line' | head -12
echo "=== MEMINFO MOUNT CHECK ==="; mount | grep -iE 'meminfo|/proc ' ; ls -la /proc/meminfo
echo "=== MEMINFO vs SYSINFO ==="; grep -E 'MemTotal|LowTotal|HighTotal' /proc/meminfo; cat /sys/kernel/mm/transparent_hugepage/enabled 2>/dev/null
echo "=== KERNEL SYMBOLS (fake/meminfo) ==="; grep -iE 'fake|meminfo|mem_hack|virt_ram|show_mem' /proc/kallsyms | grep -v ' \[' | head -30
echo "=== MODULES ==="; lsmod | awk '{print $1}' | tr '\n' ' '; echo
echo "=== HOME ACTIVITY ==="; cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME
echo "=== DISABLED PKGS ==="; pm list packages -d
echo "=== LAUNCH: Settings ==="; am force-stop com.android.tv.settings; am start -W -a android.settings.SETTINGS | grep -E 'TotalTime|WaitTime|Activity'
echo "=== LAUNCH: Play Store ==="; am force-stop com.android.vending; monkey -p com.android.vending -c android.intent.category.LEANBACK_LAUNCHER 1 >/dev/null 2>&1; sleep 4; dumpsys activity activities | grep -m1 -E 'mResumedActivity|topResumedActivity'
echo "=== LAUNCH: Home (cold) ==="; input keyevent KEYCODE_HOME; sleep 2; am force-stop com.google.android.apps.tv.launcherx; sleep 1; am start -W -a android.intent.action.MAIN -c android.intent.category.HOME | grep -E 'TotalTime|WaitTime|Activity'
echo "=== PSS BY PROCESS ==="; dumpsys meminfo | sed -n '/Total PSS by process/,/Total PSS by OOM/p' | head -45
echo "=== LAUNCHER JANK ==="; dumpsys gfxinfo com.google.android.apps.tv.launcherx | grep -E 'Total frames|Janky|percentile'
echo "=== DONE ==="
