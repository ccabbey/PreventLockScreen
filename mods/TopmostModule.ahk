#Requires AutoHotkey v2.0
#Include ..\utils\Debug.ahk
#Include ModuleBase.ahk

class TopmostModule extends ModuleBase {
    OnSetTopmostCallback := ""
    OnCancelTopmostCallback := ""

    __new() {
        this.name := "Topmost"
        this.configSection := "Topmost"
        this.activeWinHwnd := 0
        this.activeWinTitle := ""
        this.excludes := "Program Manager"
        this.enabled := false
    }

    Enable() {
        this.SetEnabled(true)
    }

    Disable() {
        this.SetEnabled(false)
    }

    SetTopmost(winTitle := 'A') {
        if this.activeWinHwnd != 0
            this.CancelTopMost()
        hwnd := WinGetID(winTitle)
        title := WinGetTitle(hwnd)
        if InStr(this.excludes, title) > 0
            return
        WinSetAlwaysOnTop(1, hwnd)
        this.activeWinHwnd := hwnd
        this.activeWinTitle := title
        DebugLog A_ThisFunc, "窗口已置顶: " title, "INFO"
        if (this.OnSetTopmostCallback != "")
            this.OnSetTopmostCallback(title)
    }

    CancelTopMost(*) {
        if this.activeWinHwnd != 0 {
            hwnd := this.activeWinHwnd
            title := this.activeWinTitle
            try {
                exStyle := WinGetExStyle(hwnd)
                if (exStyle & 0x8 != 0)
                    WinSetAlwaysOnTop(0, hwnd)
            }
            catch as e {
                DebugLog A_ThisFunc, "取消置顶时窗口可能已关闭: " e.Message, "WARN"
            }
            this.activeWinHwnd := 0
            this.activeWinTitle := ""
            DebugLog A_ThisFunc, "窗口已取消置顶: " title, "INFO"
            if (this.OnCancelTopmostCallback != "")
                this.OnCancelTopmostCallback(title)
        }
    }
}