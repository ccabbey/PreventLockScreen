#Requires AutoHotkey v2.0
#Include ..\utils\Debug.ahk
#Include ..\utils\Config.ahk
#Include ..\utils\Lang.ahk
#Include ModuleBase.ahk

class BlackoutModule extends ModuleBase {
    __new() {
        this.name := "Blackout"
        this.configSection := "Blackout"
        this.cloaks := []
        this.enabled := false
        this.targetMonitor := Config.Get("Blackout", "TargetMonitor", 0)
        this.LoadConfig()
    }

    Enable() {
        if this.enabled
            return
        try {
            this.createCloaks()
            this.SetEnabled(true)
            DebugLog A_ThisFunc, "黑屏遮罩已启用，目标显示器: " this.targetMonitor, "INFO"
        }
        catch as e {
            DebugLog A_ThisFunc, "启用黑屏失败: " e.Message, "ERROR"
            this.removeCloaks()
        }
    }

    Disable() {
        if !this.enabled
            return
        this.removeCloaks()
        this.SetEnabled(false)
        DebugLog A_ThisFunc, "黑屏遮罩已禁用", "INFO"
    }

    GetMenuItems() {
        return [
            {type: "toggle", text: Lang.T("menu_blackout_toggle"), module: "Blackout"},
            {type: "action", text: Lang.T("menu_blackout_target"), callback: ObjBindMethod(this, "SetTargetMonitor")},
        ]
    }

    createCloaks() {
        if this.targetMonitor == 0 {
            loop MonitorGetCount()
                this.setMonitorCloak(A_Index)
        }
        else {
            this.setMonitorCloak(this.targetMonitor)
        }
    }

    removeCloaks() {
        for _, cloak in this.cloaks
            try cloak.Destroy()
        this.cloaks := []
    }

    makeCloak(l, t, r, b) {
        x := l, y := t, w := r - l, h := b - t
        cloak := Gui('+AlwaysOnTop -Caption -DPIScale')
        cloak.BackColor := 0x0
        cloak.Show()
        cloak.Move(x, y, w, h)
        return cloak
    }

    setMonitorCloak(index) {
        MonitorGet(index, &l, &t, &r, &b)
        this.cloaks.Push(this.makeCloak(l, t, r, b))
    }

    SetTargetMonitor(*) {
        prompt := Lang.T("blackout_input_prompt", MonitorGetCount())
        loop {
            ib := InputBox(prompt, Lang.T("blackout_input_title"), 'w350 h150', this.targetMonitor)
            if (ib.Result != 'OK')
                return
            v := Trim(ib.Value)
            if !IsInteger(v) {
                MsgBox(Lang.T("blackout_input_error"))
                continue
            }
            v := Integer(v)
            if (v >= 0 && v <= MonitorGetCount()) {
                this.targetMonitor := v
                Config.Set("Blackout", "TargetMonitor", v)
                DebugLog A_ThisFunc, "目标显示器已设为 " v, "INFO"
                if this.enabled {
                    this.removeCloaks()
                    try this.createCloaks()
                    catch as e {
                        DebugLog A_ThisFunc, "切换目标显示器后重建遮罩失败: " e.Message, "ERROR"
                        this.SetEnabled(false)
                    }
                }
                break
            }
            MsgBox(Lang.T("blackout_monitor_not_exist", v, MonitorGetCount()))
        }
    }
}