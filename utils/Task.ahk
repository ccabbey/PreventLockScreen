#Requires AutoHotkey v2.0
#Include Debug.ahk

class Task {
    __new(callback, period) {
        this.task := callback
        this.period := period
        this.running := false
        this.timerId := 0
    }

    Start() {
        this.timerId := SetTimer(this.task, this.period)
        this.running := true
        DebugLog A_ThisFunc, "定时任务已启动，周期 " this.period "ms", "DEBUG"
    }

    Stop() {
        if this.timerId
            SetTimer(this.timerId, 0)
        else
            SetTimer(this.task, 0)
        this.timerId := 0
        this.running := false
        DebugLog A_ThisFunc, "定时任务已停止", "DEBUG"
    }

    Restart() {
        this.Stop()
        this.Start()
    }

    ChangePeriod(newPeriod) {
        this.period := newPeriod
        this.Stop()
        this.Start()
    }

    __Delete() {
        this.Stop()
    }
}