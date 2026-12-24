#requires AutoHotkey v2.0+

#Include core\LockScreenMonitor.ahk
#Include core\IdleTimeMonitor.ahk
#Include mods\BlackoutModule.ahk
#Include mods\PreventLockModule.ahk
#Include mods\TopmostModule.ahk
#Include mods\ModuleBase.ahk
#Include utils\Task.ahk
#Include utils\Debug.ahk
#Include utils\Config.ahk
#Include utils\Lang.ahk
#Include utils\EventBus.ahk

CoordMode "Mouse", "Screen"
try DllCall("SetProcessDpiAwarenessContext", "ptr", -4)
catch
    try DllCall("SetProcessDPIAware")

Lang.Init()

VERSION := Lang.T("version")
A_IconTip := VERSION

Persistent
#SingleInstance Force

app := AppController()
app.InitTrayMenu()

+ESC:: app.ToggleBlackout()
^+!A:: app.AddTopmost()
^+!Z:: app.CancelTopmost()

class AppController {
    __new() {
        this.bus := EventBus()

        this.services := {}
        this.services.lockscreenMonitor := LockScreenMonitor()
        this.services.lockscreenMonitor.SetEventBus(this.bus)
        this.services.idleMonitor := IdleTimeMonitor()
        this.services.idleMonitor.SetEventBus(this.bus)

        this.mods := {}
        this.mods.PreventLock := PreventLockModule()
        this.mods.PreventLock.SetEventBus(this.bus)
        this.mods.Blackout := BlackoutModule()
        this.mods.Topmost := TopmostModule()

        ; 统一注入状态变更回调
        for _, m in this.mods.OwnProps()
            m.OnStateChanged := ObjBindMethod(this, "OnModuleStateChanged")

        ; Topmost 维持属性回调
        this.mods.Topmost.OnSetTopmostCallback := ObjBindMethod(this, "OnSetTopmost")
        this.mods.Topmost.OnCancelTopmostCallback := ObjBindMethod(this, "OnCancelTopmost")

        this.tray := ""
        this.menuItems := []

        ; 服务常驻
        this.services.lockscreenMonitor.Start()
        this.services.idleMonitor.Start()
    }

    InitTrayMenu() {
        this.tray := A_TrayMenu
        this.tray.Delete

        spec := []
        spec.Push({type: "header", text: VERSION})
        spec.Push({type: "separator"})
        for _, it in this.mods.PreventLock.GetMenuItems()
            spec.Push(it)
        spec.Push({type: "submenu", text: Lang.T("menu_blackout"), items: this.mods.Blackout.GetMenuItems()})
        spec.Push({type: "separator"})
        spec.Push({type: "submenu", text: Lang.T("menu_topmost"), menuRef: "topmostMenu"})
        spec.Push({type: "separator"})
        spec.Push({type: "toggle", text: Lang.T("menu_suspend_hotkeys"), callback: (*) => this.ToggleSuspend()})
        spec.Push({type: "action", text: Lang.T("menu_exit"), callback: (*) => ExitApp()})

        this.BuildMenu(spec, this.tray)
        this.RefreshMenuState()
        TrayTip Lang.T("traytip_ready"), Lang.T("traytip_title"), 1
        DebugLog A_ThisFunc, "托盘功能初始化完成...", "INFO"
    }

    BuildMenu(items, parentMenu) {
        for _, item in items {
            switch item.type {
                case "header":
                    parentMenu.Add(item.text, (*) => {})
                    parentMenu.Disable(item.text)
                case "separator":
                    parentMenu.Add()
                case "toggle":
                    if item.HasProp("module") {
                        modName := item.module
                        parentMenu.Add(item.text, (*) => this.ToggleModule(modName))
                        this.menuItems.Push({menu: parentMenu, text: item.text, module: modName})
                    }
                    else {
                        cb := item.callback
                        parentMenu.Add(item.text, cb)
                        this.menuItems.Push({menu: parentMenu, text: item.text, module: ""})
                    }
                case "action":
                    cb := item.callback
                    parentMenu.Add(item.text, cb)
                case "submenu":
                    sub := Menu()
                    if item.HasProp("menuRef")
                        this.%item.menuRef% := sub
                    if item.HasProp("items")
                        this.BuildMenu(item.items, sub)
                    parentMenu.Add(item.text, sub)
            }
        }
    }

    ToggleModule(name) {
        mod := this.mods.%name%
        if mod.enabled
            mod.Disable()
        else
            mod.Enable()
    }

    OnModuleStateChanged(mod, name, enabled) {
        DebugLog A_ThisFunc, "模块状态变更: " name " => " (enabled ? "启用" : "禁用"), "DEBUG"
        this.RefreshMenuState()
    }

    RefreshMenuState() {
        for _, item in this.menuItems {
            if (item.module != "") {
                if this.mods.%item.module%.enabled
                    item.menu.Check(item.text)
                else
                    item.menu.Uncheck(item.text)
            }
        }
    }

    ToggleBlackout(*) {
        this.ToggleModule("Blackout")
    }

    ToggleSuspend(*) {
        TraySetIcon(, , 1)
        Suspend(-1)
        this.tray.ToggleCheck(Lang.T("menu_suspend_hotkeys"))
        DebugLog A_ThisFunc, "热键已停用/恢复", "INFO"
    }

    AddTopmost() {
        this.mods.Topmost.SetTopmost('A')
    }

    CancelTopmost() {
        this.mods.Topmost.CancelTopmost()
    }

    OnSetTopmost(winTitle) {
        this.topmostMenu.add(winTitle, ObjBindMethod(this.mods.Topmost, "CancelTopMost", winTitle))
        TrayTip(Lang.T("topmost_set", winTitle), Lang.T("traytip_tip"), 1)
        SetTimer(() => TrayTip(), -2000)
    }

    OnCancelTopmost(winTitle) {
        this.topmostMenu.delete(winTitle)
    }
}