' Persistent storage for RokuAddons.
' Registry data survives app closure and device restarts.
' Roku removes the app's private data when the app is uninstalled.

function RokuReadSetting(key as String, fallback as String) as String
    section = CreateObject("roRegistrySection", "RokuAddons")
    if section.Exists(key) then
        return section.Read(key)
    end if
    return fallback
end function

sub RokuWriteSetting(key as String, value as String)
    section = CreateObject("roRegistrySection", "RokuAddons")
    section.Write(key, value)
    section.Flush()
end sub

function RokuLoadProfile() as Integer
    value = RokuReadSetting("activeProfile", "0")
    if value = "1" or value = "2" then
        return Val(value)
    end if
    return 0
end function

sub RokuSaveProfile(profileIndex as Integer)
    RokuWriteSetting("activeProfile", Str(profileIndex).Trim())
end sub

function RokuLoadPlatform() as Integer
    value = Val(RokuReadSetting("activePlatform", "0"))
    if value < 0 or value > 9 then return 0
    return value
end function

sub RokuSavePlatform(platformIndex as Integer)
    RokuWriteSetting("activePlatform", Str(platformIndex).Trim())
end sub

sub RokuLoadAddonPreferences(addons as Object, enabled as Object)
    section = CreateObject("roRegistrySection", "RokuAddons")
    for i = 0 to addons.Count() - 1
        key = "addonEnabled_" + Str(i).Trim()
        if section.Exists(key) then
            enabled[i] = (section.Read(key) = "1")
        end if
    end for
end sub

sub RokuSaveAddonPreferences(addons as Object, enabled as Object)
    section = CreateObject("roRegistrySection", "RokuAddons")
    section.Write("addonCount", Str(addons.Count()).Trim())
    for i = 0 to addons.Count() - 1
        section.Write("addonName_" + Str(i).Trim(), addons[i])
        if enabled[i] then
            section.Write("addonEnabled_" + Str(i).Trim(), "1")
        else
            section.Write("addonEnabled_" + Str(i).Trim(), "0")
        end if
    end for
    section.Flush()
end sub

sub RokuLoadPosterReferences(posters as Object)
    section = CreateObject("roRegistrySection", "RokuAddons")
    for i = 0 to posters.Count() - 1
        key = "posterReference_" + Str(i).Trim()
        if section.Exists(key) then
            posters[i] = section.Read(key)
        end if
    end for
end sub

sub RokuSavePosterReference(index as Integer, uri as String)
    RokuWriteSetting("posterReference_" + Str(index).Trim(), uri)
end sub

function RokuLoadInstalledAddons() as Object
    section = CreateObject("roRegistrySection", "RokuAddons")
    raw = ""
    if section.Exists("installedAddonsJson") then raw = section.Read("installedAddonsJson")
    if raw = "" then return []
    parsed = ParseJson(raw)
    if parsed = invalid then return []
    return parsed
end function

sub RokuSaveInstalledAddons(addons as Object)
    section = CreateObject("roRegistrySection", "RokuAddons")
    section.Write("installedAddonsJson", FormatJson(addons))
    section.Flush()
end sub

sub RokuRemoveInstalledAddon(addonId as String)
    addons = RokuLoadInstalledAddons()
    remaining = []
    for each addon in addons
        if LCase(addon.id) <> LCase(addonId) then remaining.Push(addon)
    end for
    RokuSaveInstalledAddons(remaining)
end sub

function RokuLoadProfileName(profileIndex as Integer) as String
    return RokuReadSetting("profileName_" + Str(profileIndex).Trim(), "PERFIL " + Str(profileIndex + 1).Trim())
end function

sub RokuSaveProfileName(profileIndex as Integer, profileName as String)
    RokuWriteSetting("profileName_" + Str(profileIndex).Trim(), profileName)
end sub

function RokuLoadCatalogCache() as Object
    raw = RokuReadSetting("catalogCacheJson", "")
    if raw = "" then return []
    savedAt = Val(RokuReadSetting("catalogCacheSavedAt", "0"))
    now = CreateObject("roDateTime").AsSeconds()
    if savedAt <= 0 or now - savedAt > 259200 then return []
    parsed = ParseJson(raw)
    if parsed = invalid then return []
    return parsed
end function

sub RokuSaveCatalogCache(items as Object)
    section = CreateObject("roRegistrySection", "RokuAddons")
    section.Write("catalogCacheJson", FormatJson(items))
    section.Write("catalogCacheSavedAt", CreateObject("roDateTime").AsSeconds().ToStr())
    section.Flush()
end sub
