#Requires AutoHotkey v2.0
#Include ..\utils\Task.ahk
#Include ..\utils\Debug.ahk
#Include ..\utils\Config.ahk
#Include ..\utils\EventBus.ahk

class LockScreenMonitor {
    eventBus := ""

    __new() {
        Config.EnsureFile()
        period := Config.GetDuration("LockScreenMonitor", "MonitorPeriod", 10000)
        this.monitorTask := Task(ObjBindMethod(this, 'MonitorTaskRoutine'), period)
        this.isLocked := false
        this.running := false
    }

    SetEventBus(bus) {
        this.eventBus := bus
    }

    Start() {
        this.monitorTask.Start()
        this.running := true
        DebugLog A_ThisFunc, "开始运行锁屏检测服务", "INFO"
    }

    Stop() {
        if this.running {
            this.monitorTask.Stop()
            this.running := false
            DebugLog A_ThisFunc, "停止运行锁屏检测服务", "INFO"
        }
    }

    MonitorTaskRoutine() {
        currentlyLocked := this.CheckLockScreen()
        if (currentlyLocked != this.isLocked) {
            this.isLocked := currentlyLocked
            if currentlyLocked && this.eventBus != "" {
                DebugLog A_ThisFunc, "检测到锁屏，发布 ScreenLocked 事件", "INFO"
                this.eventBus.Publish("ScreenLocked", "")
            }
        }
    }

    CheckLockScreen() {
        h := DllCall("User32\OpenInputDesktop", "int", 0, "int", 0, "int", 1, "ptr")
        if h {
            DllCall("User32\CloseDesktop", "ptr", h)
            return false
        }
        err := A_LastError
        if (err == 5 || err == 0)
            return true
        DebugLog A_ThisFunc, "OpenInputDesktop 失败，LastError=" err "，按未锁屏处理", "WARN"
        return false
    }
}