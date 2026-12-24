#Requires AutoHotkey v2.0
#Include Config.ahk

/** @class 语言切换：启动时从 [General] Language 读取一次，运行中不切换 */
class Lang {
    static current := "zh"
    static dict := Map()

    static Init() {
        Lang.current := Config.Get("General", "Language", "zh")
        if (Lang.current != "en")
            Lang.current := "zh"
        Lang.dict := (Lang.current == "en") ? Lang.en() : Lang.zh()
    }

    /** 取翻译文本，支持 {1} {2} 占位替换 */
    static T(key, args*) {
        text := Lang.dict.Has(key) ? Lang.dict[key] : key
        for i, a in args
            text := StrReplace(text, "{" i "}", a)
        return text
    }

    static zh() {
        return Map(
            "version", "锁屏助手 v1.7.1",
            "traytip_title", "锁屏助手",
            "traytip_notice", "注意",
            "traytip_tip", "提示",
            "traytip_ready", "后台待命中`r`n使用托盘菜单右键操作",
            "menu_prevent_lock", "防止自动锁屏",
            "menu_blackout", "黑屏",
            "menu_blackout_toggle", "启用黑屏 (Shift+ESC)",
            "menu_blackout_target", "设置目标显示器",
            "menu_topmost", "置顶窗口 Ctrl+Shift+Alt+A/Z",
            "menu_suspend_hotkeys", "停用热键",
            "menu_exit", "退出",
            "preventlock_enabled", "防锁屏功能已启用",
            "preventlock_maxidle", "由于达到了最大闲置时间限制，已自动取消防止锁屏功能和检测服务",
            "blackout_input_title", "黑屏功能设置",
            "blackout_input_prompt", "当前显示器数: {1}`r`n设置目标显示器: ( 0 = 所有显示器, X = 仅 X 号显示器) ",
            "blackout_input_error", "请输入整数：0 = 所有显示器，X = 仅 X 号显示器",
            "blackout_monitor_not_exist", "{1} 号显示器不存在，当前只有 {2} 个显示器！",
            "topmost_set", "{1} 已置顶"
        )
    }

    static en() {
        return Map(
            "version", "PLSHpr v1.7.1",
            "traytip_title", "PLSHpr",
            "traytip_notice", "Notice",
            "traytip_tip", "Tip",
            "traytip_ready", "Standing by`r`nRight-click tray icon for menu",
            "menu_prevent_lock", "Prevent Auto Lock",
            "menu_blackout", "Blackout",
            "menu_blackout_toggle", "Enable Blackout (Shift+ESC)",
            "menu_blackout_target", "Set Target Monitor",
            "menu_topmost", "Topmost Window Ctrl+Shift+Alt+A/Z",
            "menu_suspend_hotkeys", "Suspend Hotkeys",
            "menu_exit", "Exit",
            "preventlock_enabled", "Prevent Lock enabled",
            "preventlock_maxidle", "Max idle time reached, Prevent Lock has been disabled",
            "blackout_input_title", "Blackout Settings",
            "blackout_input_prompt", "Monitor count: {1}`r`nTarget monitor: ( 0 = all, X = monitor X ) ",
            "blackout_input_error", "Please enter an integer: 0 = all monitors, X = monitor X",
            "blackout_monitor_not_exist", "Monitor {1} does not exist, only {2} monitors available!",
            "topmost_set", "{1} is now topmost"
        )
    }
}