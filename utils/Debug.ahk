#Requires AutoHotkey v2.0

class Log {
    static levels := Map("DEBUG", 0, "INFO", 1, "WARN", 2, "ERROR", 3)
    static threshold := 1
    static cached := false

    static EnsureLevel() {
        if Log.cached
            return
        try lv := Config.Get("General", "LogLevel", "INFO")
        catch
            lv := "INFO"
        Log.threshold := Log.levels.Has(lv) ? Log.levels[lv] : 1
        Log.cached := true
    }

    static ResetLevel() {
        Log.cached := false
    }
}

DebugLog(caller, message, level := "INFO") {
    Log.EnsureLevel()
    if Log.levels.Has(level) && Log.levels[level] < Log.threshold
        return
    OutputDebug A_ScriptName ' => ' StrReplace(caller, '.Prototype', '') ' => [' level '] ' message
}