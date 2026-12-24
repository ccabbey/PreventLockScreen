#Requires AutoHotkey v2.0
#Include ..\utils\Config.ahk
#Include ..\utils\Debug.ahk

class ModuleBase {
    enabled := false
    name := ""
    configSection := ""
    OnStateChanged := ""

    Enable() {
        throw Error("ModuleBase.Enable 未实现: " this.__Class)
    }

    Disable() {
        throw Error("ModuleBase.Disable 未实现: " this.__Class)
    }

    Toggle() {
        if this.enabled
            this.Disable()
        else
            this.Enable()
    }

    /** 统一状态切换入口：更新状态、保存配置、通知控制器 */
    SetEnabled(v) {
        if (this.enabled == v)
            return
        this.enabled := v
        this.SaveConfig()
        if (this.OnStateChanged != "")
            this.OnStateChanged(this.name, v)
    }

    /** 模块自描述菜单项，默认无 */
    GetMenuItems() {
        return []
    }

    /** 启动时不恢复上次启用状态 */
    LoadConfig() {
    }

    SaveConfig() {
        section := this.configSection != "" ? this.configSection : this.name
        Config.SetBool(section, "Enabled", this.enabled)
    }
}