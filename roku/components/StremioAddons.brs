' Stremio-compatible addon client for RokuAddons v1.0.
' Supports public manifest.json and stream/{type}/{id}.json endpoints.
' Only HTTPS addon endpoints are accepted.

function StremioNormalizeBaseUrl(value as String) as String
    url = value.Trim()
    if Left(LCase(url), 8) <> "https://" then return ""
    while Right(url, 1) = "/"
        url = Left(url, Len(url) - 1)
    end while
    if Instr(1, url, " ") > 0 then return ""
    return url
end function

function StremioHttpGet(url as String) as Object
    result = { ok: false, status: 0, body: "", error: "" }
    if Left(LCase(url), 8) <> "https://" then
        result.error = "HTTPS_REQUIRED"
        return result
    end if
    transfer = CreateObject("roUrlTransfer")
    transfer.SetCertificatesFile("common:/certs/ca-bundle.crt")
    transfer.InitClientCertificates()
    transfer.SetUrl(url)
    transfer.AddHeader("User-Agent", "RokuAddons/1.0")
    response = transfer.GetToString()
    if response = invalid or response = "" then
        result.error = "NETWORK_ERROR"
        return result
    end if
    result.status = transfer.GetResponseCode()
    result.body = response
    result.ok = (result.status >= 200 and result.status < 300)
    if not result.ok then result.error = "HTTP_" + Str(result.status).Trim()
    return result
end function

function StremioReadManifest(baseUrl as String) as Object
    result = { ok: false, error: "", manifest: invalid, baseUrl: "" }
    base = StremioNormalizeBaseUrl(baseUrl)
    if base = "" then
        result.error = "INVALID_URL"
        return result
    end if
    response = StremioHttpGet(base + "/manifest.json")
    if not response.ok then
        result.error = response.error
        return result
    end if
    manifest = ParseJson(response.body)
    if manifest = invalid or manifest.id = invalid or manifest.name = invalid then
        result.error = "INVALID_MANIFEST"
        return result
    end if
    result.ok = true
    result.manifest = manifest
    result.baseUrl = base
    return result
end function

function StremioInstallAddon(baseUrl as String) as Object
    checked = StremioReadManifest(baseUrl)
    if not checked.ok then return checked
    manifest = checked.manifest
    entry = {
        id: manifest.id
        name: manifest.name
        version: ""
        baseUrl: checked.baseUrl
        enabled: true
        catalogs: []
        installedAt: CreateObject("roDateTime").AsSeconds().ToStr()
    }
    if manifest.version <> invalid then entry.version = manifest.version
    if manifest.catalogs <> invalid then entry.catalogs = manifest.catalogs
    if StremioIsAdultAddon(manifest) then
        return { ok: false, error: "ADDON_NOT_ALLOWED", addon: invalid }
    end if
    addons = StremioLoadInstalledAddons()
    for each current in addons
        if LCase(current.id) = LCase(entry.id) or LCase(current.baseUrl) = LCase(entry.baseUrl)
            current.name = entry.name
            current.version = entry.version
            current.baseUrl = entry.baseUrl
            current.catalogs = entry.catalogs
            current.enabled = true
            StremioSaveInstalledAddons(addons)
            return { ok: true, addon: current, updated: true }
        end if
    end for
    addons.Push(entry)
    StremioSaveInstalledAddons(addons)
    return { ok: true, addon: entry, updated: false }
end function

function StremioIsAdultAddon(manifest as Object) as Boolean
    haystack = LCase(manifest.name + " " + manifest.id)
    blocked = ["adult", "porn", "xxx", "hentai", "erotic"]
    for each term in blocked
        if Instr(1, haystack, term) > 0 then return true
    end for
    if manifest.catalogs <> invalid
        for each catalog in manifest.catalogs
            genres = catalog.extra
            if genres <> invalid
                for each item in genres
                    if LCase(item.name) = "genre" and item.options <> invalid
                        for each genre in item.options
                            if LCase(genre) = "adult" then return true
                        end for
                    end if
                end for
            end if
        end for
    end if
    return false
end function

function StremioGetStreams(addon as Object, mediaType as String, mediaId as String) as Object
    result = { ok: false, streams: [], error: "" }
    if addon = invalid or addon.baseUrl = invalid then
        result.error = "ADDON_NOT_FOUND"
        return result
    end if
    if mediaType <> "movie" and mediaType <> "series"
        result.error = "UNSUPPORTED_TYPE"
        return result
    end if
    resolvedId = mediaId
    if mediaType = "series" and Instr(1, resolvedId, ":") = 0 then resolvedId = resolvedId + ":1:1"
    safeId = CreateObject("roUrlTransfer").Escape(resolvedId)
    url = addon.baseUrl + "/stream/" + mediaType + "/" + safeId + ".json"
    response = StremioHttpGet(url)
    if not response.ok then
        result.error = response.error
        return result
    end if
    payload = ParseJson(response.body)
    if payload = invalid or payload.streams = invalid then
        result.error = "INVALID_STREAM_RESPONSE"
        return result
    end if
    for each stream in payload.streams
        if stream.url <> invalid and Left(LCase(stream.url), 8) = "https://"
            if stream.name = invalid then stream.name = addon.name
            stream.addonId = addon.id
            stream.addonName = addon.name
            stream.detectedFormat = ""
            lowerUrl = LCase(stream.url)
            if Instr(1, lowerUrl, ".m3u8") > 0 then stream.detectedFormat = "hls"
            if Instr(1, lowerUrl, ".mpd") > 0 then stream.detectedFormat = "dash"
            if Instr(1, lowerUrl, ".mp4") > 0 then stream.detectedFormat = "mp4"
            if stream.behaviorHints <> invalid
                if stream.behaviorHints.filename <> invalid
                    fileName = LCase(stream.behaviorHints.filename)
                    if Instr(1, fileName, ".m3u8") > 0 then stream.detectedFormat = "hls"
                    if Instr(1, fileName, ".mpd") > 0 then stream.detectedFormat = "dash"
                    if Instr(1, fileName, ".mp4") > 0 then stream.detectedFormat = "mp4"
                end if
            end if
            result.streams.Push(stream)
        end if
    end for
    result.ok = true
    return result
end function

function StremioLoadInstalledAddons() as Object
    section = CreateObject("roRegistrySection", "RokuAddons")
    raw = ""
    if section.Exists("installedAddonsJson") then raw = section.Read("installedAddonsJson")
    if raw = "" then return []
    parsed = ParseJson(raw)
    if parsed = invalid then return []
    return parsed
end function

sub StremioSaveInstalledAddons(addons as Object)
    section = CreateObject("roRegistrySection", "RokuAddons")
    section.Write("installedAddonsJson", FormatJson(addons))
    section.Flush()
end sub

function StremioResolveStreams(mediaType as String, mediaId as String) as Object
    combined = []
    addons = StremioLoadInstalledAddons()
    for each addon in addons
        if addon.enabled = invalid or addon.enabled
            response = StremioGetStreams(addon, mediaType, mediaId)
            if response.ok
                for each stream in response.streams
                    stream.addonId = addon.id
                    stream.addonName = addon.name
                    combined.Push(stream)
                end for
            end if
        end if
    end for
    return combined
end function

function StremioGetCatalogItems(mediaType as String) as Object
    results = []
    addons = StremioLoadInstalledAddons()
    for each addon in addons
        if addon.enabled = invalid or addon.enabled
            catalogCount = 0
            if addon.catalogs <> invalid
                for each catalog in addon.catalogs
                    if catalogCount >= 12 then exit for
                    if catalog.type = mediaType and catalog.id <> invalid
                        catalogCount = catalogCount + 1
                        catalogId = CreateObject("roUrlTransfer").Escape(catalog.id)
                        url = addon.baseUrl + "/catalog/" + mediaType + "/" + catalogId + ".json"
                        response = StremioHttpGet(url)
                        if response.ok
                            payload = ParseJson(response.body)
                            if payload <> invalid and payload.metas <> invalid
                                for each meta in payload.metas
                                    if meta.id <> invalid and meta.name <> invalid and meta.poster <> invalid
                                        adultItem = false
                                        if meta.isAdult = true then adultItem = true
                                        if meta.adult = true then adultItem = true
                                        if meta.genre <> invalid
                                            if LCase(meta.genre.ToStr()) = "adult" or LCase(meta.genre.ToStr()) = "hentai" then adultItem = true
                                        end if
                                        if not adultItem
                                            found = false
                                            for each existing in results
                                                if existing.id = meta.id and existing.mediaType = mediaType then found = true
                                            end for
                                            if not found
                                                meta.addonName = addon.name
                                                meta.catalogId = catalog.id
                                                meta.catalogName = ""
                                                if catalog.name <> invalid then meta.catalogName = catalog.name
                                                meta.mediaType = mediaType
                                                results.Push(meta)
                                            end if
                                        end if
                                    end if
                                end for
                            end if
                        end if
                    end if
                end for
            end if
        end if
    end for
    return results
end function

sub StremioRemoveInstalledAddon(addonId as String)
    addons = StremioLoadInstalledAddons()
    remaining = []
    for each addon in addons
        if LCase(addon.id) <> LCase(addonId) then remaining.Push(addon)
    end for
    StremioSaveInstalledAddons(remaining)
end sub
