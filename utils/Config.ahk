#Requires AutoHotkey v2.0
#Include Debug.ahk

class Config {
    static DirPath := A_ScriptDir
    static FilePath := A_ScriptDir '\PLSHpr.ini'

    static EnsureFile() {
        if !FileExist(Config.FilePath) {
            content := "[General]`n"
            content .= "LogLevel=INFO`n"
            content .= "Language=zh`n`n"
            content .= "[LockScreenMonitor]`n"
            content .= "MonitorPeriod=10s`n`n"
            content .= "[IdleTimeMonitor]`n"
            content .= "MonitorPeriod=60s`n`n"
            content .= "[PreventLock]`n"
            content .= "IdleThreshold=5m`n"
            content .= "MaxIdleTime=120m`n"
            FileAppend(content, Config.FilePath)
        }
    }

    static Get(section, key, default := "") {
        Config.EnsureFile()
        try return IniRead(Config.FilePath, section, key, default)
        catch as e {
            DebugLog("Config.Get", "读取失败 [" section "]." key ": " e.Message, "WARN")
            return default
        }
    }

    static Set(section, key, value) {
        Config.EnsureFile()
        try {
            IniWrite(value, Config.FilePath, section, key)
            DebugLog("Config.Set", "[" section "]." key " = " value, "DEBUG")
        }
        catch as e {
            DebugLog("Config.Set", "写入失败 [" section "]." key ": " e.Message, "WARN")
        }
    }

    static GetBool(section, key, default := false) {
        v := Config.Get(section, key, default ? "1" : "0")
        return (v == "1" || v == "true" || v == "True")
    }

    static SetBool(section, key, value) {
        Config.Set(section, key, value ? "1" : "0")
    }

    static ParseDuration(str, defaultMs := 0) {
        s := Trim(str)
        if (s == "")
            return defaultMs
        if RegExMatch(s, "i)^(\d+(?:\.\d+)?)\s*(ms|s|m|h)$", &m) {
            n := m[1] + 0
            unit := StrLower(m[2])
            switch unit {
                case "ms": return Round(n)
                case "s":  return Round(n * 1000)
                case "m":  return Round(n * 60000)
                case "h":  return Round(n * 3600000)
            }
        }
        if IsInteger(s)
            return Integer(s)
        return defaultMs
    }

    static GetDuration(section, key, defaultMs := 0) {
        raw := Config.Get(section, key, "")
        if (raw == "")
            return defaultMs
        return Config.ParseDuration(raw, defaultMs)
    }
}