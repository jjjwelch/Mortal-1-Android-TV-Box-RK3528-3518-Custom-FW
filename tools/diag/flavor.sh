#!/system/bin/sh
pm disable dev.mortal1.launcher/.SettingsPartner
am force-stop com.android.tv.settings
echo "flavor: $(cmd overlay lookup com.android.tv.settings com.android.tv.settings:string/config_tvSettingsFlavor 2>&1)"
cmd overlay list com.android.tv.settings 2>&1
