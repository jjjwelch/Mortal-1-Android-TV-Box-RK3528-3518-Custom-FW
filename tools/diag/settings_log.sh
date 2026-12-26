#!/system/bin/sh
logcat -b crash -d -t 300
echo "==== main"
logcat -d -t 6000 | grep -iE "slice|partner|AndroidRuntime|mortal1|TwoPanel|SettingsPreference|IrRemote|ActivityTaskManager: START" | tail -n 300
echo "==== slice permissions"
dumpsys slice 2>&1 | head -60
