#Requires AutoHotkey v2.0
#Include ..\utils\Debug.ahk
#Include ..\utils\Config.ahk
#Include ..\utils\EventBus.ahk
#Include ..\utils\Lang.ahk
#Include ModuleBase.ahk

class PreventLockModule extends ModuleBase {
    eventBus := ""
    IdleThresholdMs := 300000
    MaxIdleTimeMs := 7200000
    EnabledTimeStamp := 0

    __new() {
        this.name := "PreventLock"
        this.configSection := "PreventLock"
        this.enabled := false
        this.IdleThresholdMs := Config.GetDuration("PreventLock", "IdleThreshold", 300000)
        this.MaxIdleTimeMs := Config.GetDuration("PreventLock", "MaxIdleTime", 7200000)
        this.LoadConfig()
    }

    /** 注入事件总线并订阅 IdleTick / ScreenLocked */
    SetEventBus(bus) {
        this.eventBus := bus
        this.eventBus.Subscribe("IdleTick", ObjBindMethod(this, "OnIdleTick"))
        this.eventBus.Subscribe("ScreenLocked", ObjBindMethod(this, "OnScreenLocked"))
    }

    Enable() {
        if this.enabled
            return
        this.EnabledTimeStamp := A_TickCount
        this.SetEnabled(true)
        DebugLog A_ThisFunc, "防锁屏功能已启用", "INFO"
        TrayTip(Lang.T("preventlock_enabled"), Lang.T("traytip_notice"), 1)
        SetTimer(() => TrayTip(), -2000)
    }

    Disable() {
        if !this.enabled
            return
        this.SetEnabled(false)
        DebugLog A_ThisFunc, "防锁屏功能已禁用", "INFO"
    }

    GetMenuItems() {
        return [{type: "toggle", text: Lang.T("menu_prevent_lock"), module: "PreventLock"}]
    }

    /** 闲置检测周期事件：达到上限自停，达到阈值刷新系统空闲计时 */
    OnIdleTick(idleMs) {
        if !this.enabled
            return

        this.IdleThresholdMs := Config.GetDuration("PreventLock", "IdleThreshold", 300000)
        this.MaxIdleTimeMs := Config.GetDuration("PreventLock", "MaxIdleTime", 7200000)
        runningMs := A_TickCount - this.EnabledTimeStamp

        DebugLog A_ThisFunc, "当前闲置 " Round(idleMs / 60000, 1) " mins，抖动阈值 " Round(this.IdleThresholdMs / 60000, 1) " mins，已运行 " Round(runningMs / 60000, 1) " mins，上限 " Round(this.MaxIdleTimeMs / 60000, 1) " mins", "DEBUG"

        if (runningMs > this.MaxIdleTimeMs) {
            this.Disable()
            DebugLog A_ThisFunc, "防锁屏运行时长达到上限，已自动取消", "WARN"
            MsgBox(Lang.T("preventlock_maxidle"))
            return
        }

        if (idleMs < this.IdleThresholdMs)
            return

        ; 空鼠标移动事件：刷新 GetLastInputInfo，不移动光标
        DllCall("User32\mouse_event", "uint", 0x0001, "int", 0, "int", 0, "uint", 0, "ptr", 0)
        DebugLog A_ThisFunc, "已执行光标抖动动作", "INFO"
    }

    /** 锁屏事件：防锁屏功能自停 */
    OnScreenLocked(*) {
        if this.enabled {
            DebugLog A_ThisFunc, "收到锁屏事件，自动取消防锁屏功能", "INFO"
            this.Disable()
        }
    }
}