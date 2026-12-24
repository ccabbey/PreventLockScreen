#Requires AutoHotkey v2.0
#Include ..\utils\Task.ahk
#Include ..\utils\Debug.ahk
#Include ..\utils\Config.ahk
#Include ..\utils\EventBus.ahk

class IdleTimeMonitor {
    eventBus := ""

    __new() {
        Config.EnsureFile()
        period := Config.GetDuration("IdleTimeMonitor", "MonitorPeriod", 60000)
        this.monitorTask := Task(ObjBindMethod(this, 'MonitorTaskRoutine'), period)
        this.running := false
        this.CurrentIdleTime := 0
        this.CurrentIdleTimeMs := 0
        this.CachedTimeStamp := 0
        this.LastMousePosX := unset
        this.LastMousePosY := unset

        OnMessage(0x007E, ObjBindMethod(this, 'OnDisplayChange'))
    }

    SetEventBus(bus) {
        this.eventBus := bus
    }

    OnDisplayChange(wParam, lParam, msg, hwnd) {
        if this.running {
            this.RefreshMouseBaseline()
            DebugLog A_ThisFunc, "检测到显示拓扑变化，已刷新鼠标坐标基线", "INFO"
        }
    }

    RefreshMouseBaseline() {
        MouseGetPos(&X, &Y)
        this.LastMousePosX := X
        this.LastMousePosY := Y
        this.CachedTimeStamp := A_TickCount
    }

    Start() {
        this.RefreshMouseBaseline()
        this.CurrentIdleTime := 0
        this.CurrentIdleTimeMs := 0

        this.monitorTask.Start()
        this.running := true
        DebugLog A_ThisFunc, "开始运行闲置检测服务", "INFO"
        DebugLog A_ThisFunc, "StartingTimeStamp: " this.CachedTimeStamp, "DEBUG"
    }

    Stop() {
        if this.running {
            this.monitorTask.Stop()
            this.running := false
            DebugLog A_ThisFunc, "停止运行闲置检测服务", "INFO"
        }
    }

    MonitorTaskRoutine() {
        DebugLog A_ThisFunc, "检查当前闲置状态...", "DEBUG"
        X := Y := 0
        MouseGetPos(&X, &Y)
        DebugLog A_ThisFunc, "原始坐标: " this.LastMousePosX ", " this.LastMousePosY, "DEBUG"
        DebugLog A_ThisFunc, "当前坐标: " X ", " Y, "DEBUG"

        elapsedMs := A_TickCount - this.CachedTimeStamp
        this.CurrentIdleTimeMs := elapsedMs
        this.CurrentIdleTime := Round(elapsedMs / 60000, 1)

        if (this.LastMousePosX != X or this.LastMousePosY != Y) {
            this.LastMousePosX := X
            this.LastMousePosY := Y
            this.CachedTimeStamp := A_TickCount
            this.CurrentIdleTimeMs := 0
            this.CurrentIdleTime := 0
            DebugLog A_ThisFunc, "检测到鼠标坐标更新，重置闲置时间", "DEBUG"
        }

        if this.eventBus != ""
            this.eventBus.Publish("IdleTick", this.CurrentIdleTimeMs)
    }
}