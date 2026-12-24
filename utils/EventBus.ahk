#Requires AutoHotkey v2.0
#Include Debug.ahk

class EventBus {
    __new() {
        this.subscribers := Map()
    }

    Subscribe(event, callback) {
        if !this.subscribers.Has(event)
            this.subscribers[event] := []
        this.subscribers[event].Push(callback)
        DebugLog("EventBus.Subscribe", "已订阅事件: " event, "DEBUG")
    }

    Publish(event, payload := "") {
        if !this.subscribers.Has(event)
            return
        DebugLog("EventBus.Publish", "发布事件: " event, "DEBUG")
        for _, cb in this.subscribers[event] {
            try cb(payload)
            catch as e
                DebugLog("EventBus.Publish", "事件 " event " 回调异常: " e.Message, "ERROR")
        }
    }
}