sub init()
    m.group = m.top.findNode("screenGroup")
    m.timer = m.top.findNode("splashTimer")
    m.timer.observeField("fire", "onSplashFinished")
    m.screen = "splash"
    m.activeProfile = 0
    m.profileIndex = 0
    m.railIndex = 1
    m.contentIndex = 0
    m.focusArea = "rail"
    m.searchQuery = ""
    m.searchInputFocused = true
    m.allItems = []
    m.visibleItems = []
    m.posterPlatforms = []
    m.activePlatform = 0
    m.platformIndex = 0
    m.settingsIndex = 0
    m.addonIndex = 0
    m.platforms = ["NETFLIX", "DISNEY+", "MAX", "PRIME VIDEO", "PARAMOUNT+", "APPLE TV+", "HULU", "CRUNCHYROLL", "STARZ", "VIX"]
    m.nav = ["BUSCAR", "INICIO", "PELICULAS", "SERIES", "TV EN VIVO", "COLECCION", "AJUSTES", "PLATAFORMAS"]
    m.settings = ["ADDONS PREDETERMINADOS", "INSTALAR ADDON POR URL", "ADDONS INSTALADOS", "CONEXION CON CELULAR", "PERFILES", "ACERCA DE ROKUADDONS"]
    m.addons = ["TMDB", "CINEMETA", "STREAMING CATALOGS"]
    m.addonEnabled = [true, true, true]
    m.posterUrls = [
        "https://image.tmdb.org/t/p/w500/x2LSRK2Cm7MZhjluni1msVJ3wDF.jpg",
        "https://image.tmdb.org/t/p/w500/9PFonBhy4cQy7Jz20NpMygczOkv.jpg",
        "https://image.tmdb.org/t/p/w500/reEMJA1uzscCbkpeRJeTT2bjqUp.jpg",
        "https://image.tmdb.org/t/p/w500/jSziioSwPVrOy9Yow3XhWIBDjq1.jpg",
        "https://image.tmdb.org/t/p/w500/1XS1oqL89opfnbLl8WnZY1O1uJx.jpg",
        "https://image.tmdb.org/t/p/w500/7WUHnWGx5OO145IRxPDUkQSh4C7.jpg"
    ]
    m.posterTitles = ["STRANGER THINGS", "WEDNESDAY", "LA CASA DE PAPEL", "FIGHT CLUB", "ONE PIECE", "GAME OF THRONES"]
    m.posterIds = ["tt4574334", "tt13443470", "tt6468322", "tt0137523", "tt0388629", "tt0944947"]
    m.posterTypes = ["series", "series", "series", "movie", "series", "series"]
    m.detailIndex = 0
    m.streamIndex = 0
    m.streams = []
    m.videoNode = invalid
    m.catalogsLoaded = false
    m.activeProfile = RokuLoadProfile()
    m.profileIndex = m.activeProfile
    m.profileNames = [RokuLoadProfileName(0), RokuLoadProfileName(1), RokuLoadProfileName(2)]
    m.activePlatform = RokuLoadPlatform()
    m.platformIndex = m.activePlatform
    RokuLoadAddonPreferences(m.addons, m.addonEnabled)
    m.installedAddons = StremioLoadInstalledAddons()
    RokuLoadPosterReferences(m.posterUrls)
    m.top.observeField("addonInstallUrl", "onAddonDeepLink")
    m.top.setFocus(true)
    showSplash()
end sub

sub clearScreen()
    while m.group.getChildCount() > 0
        m.group.removeChild(m.group.getChild(0))
    end while
end sub

sub rect(parent, x, y, w, h, color, opacity)
    n = CreateObject("roSGNode", "Rectangle")
    n.translation = [x, y]
    n.width = w
    n.height = h
    n.color = color
    n.opacity = opacity
    parent.appendChild(n)
end sub

sub txt(parent, value, x, y, w, h, fontUri, color)
    n = CreateObject("roSGNode", "Label")
    n.translation = [x, y]
    n.width = w
    n.height = h
    n.text = value
    n.color = color
    n.vertAlign = "center"
    n.wrap = true
    f = CreateObject("roSGNode", "Font")
    f.uri = fontUri
    n.font = f
    parent.appendChild(n)
end sub

sub addPoster(parent, uri, x, y, w, h)
    n = CreateObject("roSGNode", "Poster")
    n.uri = uri
    n.translation = [x, y]
    n.width = w
    n.height = h
    n.loadDisplayMode = "scaleToFit"
    parent.appendChild(n)
end sub

sub showSplash()
    clearScreen()
    m.screen = "splash"
    rect(m.group, 0, 0, 1280, 720, "0x030303FF", 1)
    txt(m.group, "ROKU", 0, 245, 1280, 65, "font:LargeSystemFont", "0xFFFFFFFF")
    txt(m.group, "ADDONS", 0, 310, 1280, 70, "font:LargeSystemFont", "0xD8B66AFF")
    txt(m.group, "TODO TU ENTRETENIMIENTO EN UN SOLO LUGAR", 0, 405, 1280, 32, "font:SmallSystemFont", "0x888888FF")
    m.timer.control = "start"
end sub

sub onSplashFinished()
    if m.screen = "splash" then showProfiles()
end sub

sub showProfiles()
    clearScreen()
    m.screen = "profiles"
    rect(m.group, 0, 0, 1280, 720, "0x050505FF", 1)
    txt(m.group, "ROKUADDONS", 72, 48, 420, 48, "font:LargeSystemFont", "0xD8B66AFF")
    txt(m.group, "¿QUIÉN ESTÁ VIENDO?", 0, 155, 1280, 58, "font:LargeSystemFont", "0xFFFFFFFF")
    colors = ["0x315A78FF", "0x76504FFF", "0x466A55FF"]
    for i = 0 to 2
        x = 310 + i * 225
        if i = m.profileIndex then rect(m.group, x - 8, 270, 176, 176, "0xD8B66AFF", 1)
        rect(m.group, x, 278, 160, 160, colors[i], 1)
        txt(m.group, "P" + Str(i + 1), x, 310, 160, 80, "font:LargeSystemFont", "0xFFFFFFFF")
        txt(m.group, m.profileNames[i], x - 10, 455, 180, 35, "font:MediumSystemFont", "0xFFFFFFFF")
    end for
    txt(m.group, "IZQUIERDA / DERECHA: ELEGIR     OK: ENTRAR     OPTIONS: CAMBIAR NOMBRE", 0, 610, 1280, 32, "font:SmallSystemFont", "0x888888FF")
end sub

function accentColor()
    if m.activePlatform = 1 then return "0x36A9EFFF"
    if m.activePlatform = 2 then return "0x9274F5FF"
    if m.activePlatform = 3 then return "0x00A8E0FF"
    if m.activePlatform = 4 then return "0x4A9BFFFF"
    if m.activePlatform = 5 then return "0xE5E5E5FF"
    if m.activePlatform = 6 then return "0x42B883FF"
    if m.activePlatform = 7 then return "0xF47521FF"
    if m.activePlatform = 8 then return "0xD7B66AFF"
    if m.activePlatform = 9 then return "0xE6C34AFF"
    return "0xE50914FF"
end function

sub drawRail()
    rect(m.group, 0, 0, 94, 720, "0x050505FF", 0.98)
    txt(m.group, "R", 25, 18, 44, 44, "font:LargeSystemFont", "0xD8B66AFF")
    marks = ["⌕", "⌂", "▣", "▤", "▥", "♡", "⚙", "◇"]
    for i = 0 to 7
        y = 88 + i * 72
        if i = m.railIndex
            rect(m.group, 10, y, 74, 54, "0x252525FF", 1)
            rect(m.group, 10, y, 4, 54, accentColor(), 1)
            txt(m.group, marks[i], 18, y, 58, 52, "font:LargeSystemFont", "0xFFFFFFFF")
            txt(m.group, m.nav[i], 98, y + 7, 240, 38, "font:SmallSystemFont", "0xFFFFFFFF")
        else
            txt(m.group, marks[i], 18, y, 58, 52, "font:LargeSystemFont", "0x777777FF")
        end if
    end for
end sub

sub drawPosterRow(titleText as String, y as Integer, selected as Integer, offset as Integer)
    txt(m.group, titleText, 125, y - 38, 850, 30, "font:MediumSystemFont", "0xF0F0F0FF")
    for i = 0 to 5
        itemIndex = offset + i
        if itemIndex < m.posterUrls.Count()
            x = 126 + i * 178
            if i = selected then rect(m.group, x - 5, y - 5, 150, 204, accentColor(), 1)
            addPoster(m.group, m.posterUrls[itemIndex], x, y, 140, 194)
            txt(m.group, m.posterTitles[itemIndex], x, y + 196, 150, 24, "font:SmallSystemFont", "0xCCCCCCFF")
        end if
    end for
end sub

sub showHome()
    if not m.catalogsLoaded then loadAddonCatalogs()
    setVisibleItems("", -1, "")
    clearScreen()
    m.screen = "home"
    rect(m.group, 0, 0, 1280, 720, "0x050505FF", 1)
    addPoster(m.group, "https://image.tmdb.org/t/p/w1280/56v2KjBlU4XaOv9rVYEQypROD7P.jpg", 94, 0, 1186, 355)
    rect(m.group, 94, 0, 1186, 355, "0x000000FF", 0.60)
    rect(m.group, 94, 300, 1186, 55, "0x050505FF", 0.90)
    txt(m.group, "ROKUADDONS  /  INICIO", 132, 28, 700, 34, "font:SmallSystemFont", "0xD8B66AFF")
    txt(m.group, "DESCUBRE QUÉ VER", 132, 105, 800, 62, "font:LargeSystemFont", "0xFFFFFFFF")
    txt(m.group, "Películas y series reunidas en tus catálogos instalados.", 134, 174, 800, 36, "font:MediumSystemFont", "0xE0E0E0FF")
    txt(m.group, m.platforms[m.activePlatform] + "  ·  EXPLORA SU CATÁLOGO", 134, 245, 700, 30, "font:SmallSystemFont", accentColor())
    drawPosterRow("TENDENCIAS EN TUS PLATAFORMAS", 405, m.contentIndex, 0)
    drawRail()
end sub

sub loadAddonCatalogs()
    m.catalogsLoaded = true
    if StremioLoadInstalledAddons().Count() = 0
        StremioInstallAddon("https://v3-cinemeta.strem.io")
    end if
    movieItems = StremioGetCatalogItems("movie")
    seriesItems = StremioGetCatalogItems("series")
    allItems = []
    for each item in movieItems
        item.platformIndex = RokuInferPlatform(item)
        allItems.Push(item)
    end for
    for each item in seriesItems
        item.platformIndex = RokuInferPlatform(item)
        allItems.Push(item)
    end for
    if allItems.Count() = 0 then allItems = RokuLoadCatalogCache()
    if allItems.Count() = 0 then return
    if movieItems.Count() > 0 or seriesItems.Count() > 0 then RokuSaveCatalogCache(allItems)
    m.allItems = allItems
    if m.contentIndex >= 6 then m.contentIndex = 0
end sub

function RokuInferPlatform(item as Object) as Integer
    source = ""
    if item.catalogName <> invalid then source = source + " " + LCase(item.catalogName.ToStr())
    if item.catalogId <> invalid then source = source + " " + LCase(item.catalogId.ToStr())
    if item.addonName <> invalid then source = source + " " + LCase(item.addonName.ToStr())
    if Instr(1, source, "netflix") > 0 then return 0
    if Instr(1, source, "disney") > 0 then return 1
    if Instr(1, source, "max") > 0 or Instr(1, source, "hbo") > 0 then return 2
    if Instr(1, source, "prime") > 0 or Instr(1, source, "amazon") > 0 then return 3
    if Instr(1, source, "paramount") > 0 then return 4
    if Instr(1, source, "apple") > 0 then return 5
    if Instr(1, source, "hulu") > 0 then return 6
    if Instr(1, source, "crunchyroll") > 0 then return 7
    if Instr(1, source, "starz") > 0 then return 8
    if Instr(1, source, "vix") > 0 then return 9
    return -1
end function

sub setVisibleItems(mediaType as String, platformIndex as Integer, query as String)
    m.visibleItems = []
    q = LCase(query.Trim())
    for each item in m.allItems
        typeOk = (mediaType = "" or item.mediaType = mediaType)
        platformOk = (platformIndex < 0 or item.platformIndex = platformIndex or (item.platformIndex = -1 and platformIndex <> 7))
        queryOk = true
        if q <> ""
            haystack = LCase(item.name)
            if item.description <> invalid then haystack = haystack + " " + LCase(item.description.ToStr())
            if Instr(1, haystack, q) = 0 then queryOk = false
        end if
        if typeOk and platformOk and queryOk then m.visibleItems.Push(item)
    end for
    m.posterUrls = []
    m.posterTitles = []
    m.posterIds = []
    m.posterTypes = []
    m.posterPlatforms = []
    for each item in m.visibleItems
        if m.posterUrls.Count() >= 60 then exit for
        m.posterUrls.Push(item.poster)
        m.posterTitles.Push(item.name)
        m.posterIds.Push(item.id)
        m.posterTypes.Push(item.mediaType)
        m.posterPlatforms.Push(item.platformIndex)
    end for
    if m.contentIndex >= m.posterUrls.Count() then m.contentIndex = 0
end sub

sub showCatalog(sectionName as String)
    mediaType = ""
    if sectionName = "PELICULAS" then mediaType = "movie"
    if sectionName = "SERIES" then mediaType = "series"
    setVisibleItems(mediaType, m.activePlatform, "")
    clearScreen()
    m.screen = "catalog"
    m.currentSection = sectionName
    rect(m.group, 0, 0, 1280, 720, "0x050505FF", 1)
    txt(m.group, m.platforms[m.activePlatform], 130, 34, 700, 54, "font:LargeSystemFont", accentColor())
    txt(m.group, sectionName + " DE " + m.platforms[m.activePlatform], 132, 100, 950, 34, "font:MediumSystemFont", "0xFFFFFFFF")
    if m.posterUrls.Count() = 0
        txt(m.group, "NO HAY TÍTULOS EN LOS CATÁLOGOS INSTALADOS PARA ESTA SECCIÓN.", 132, 210, 1000, 42, "font:MediumSystemFont", "0xAAAAAAFF")
    else if sectionName = "PELICULAS"
        drawPosterRow("TOP 10  ·  PELÍCULAS DESTACADAS", 245, m.contentIndex, 0)
        drawPosterRow("MÁS PELÍCULAS", 535, -1, 6)
    else if sectionName = "SERIES"
        drawPosterRow("SERIES DESTACADAS", 245, m.contentIndex, 0)
        drawPosterRow("MÁS SERIES", 535, -1, 6)
    else
        drawPosterRow("RECOMENDADOS", 245, m.contentIndex, 0)
    end if
    drawRail()
end sub

sub showSearch()
    setVisibleItems("", -1, m.searchQuery)
    clearScreen()
    m.screen = "search"
    m.focusArea = "content"
    rect(m.group, 0, 0, 1280, 720, "0x050505FF", 1)
    txt(m.group, "BUSCAR EN ROKUADDONS", 132, 55, 850, 60, "font:LargeSystemFont", "0xFFFFFFFF")
    rect(m.group, 132, 150, 950, 70, "0x202020FF", 1)
    label = "PULSA OK PARA ESCRIBIR UNA BÚSQUEDA"
    if m.searchQuery <> "" then label = m.searchQuery
    txt(m.group, label, 160, 150, 900, 70, "font:MediumSystemFont", "0xFFFFFFFF")
    txt(m.group, "RESULTADOS DE TODOS LOS CATÁLOGOS", 132, 270, 850, 34, "font:SmallSystemFont", "0xD8B66AFF")
    if m.posterUrls.Count() = 0
        txt(m.group, "ESCRIBE UN TÍTULO PARA BUSCAR EN LOS CATÁLOGOS CARGADOS.", 132, 325, 900, 34, "font:SmallSystemFont", "0x888888FF")
    else
        drawPosterRow("RESULTADOS", 390, m.contentIndex, 0)
    end if
    drawRail()
end sub

sub showSearchKeyboard()
    dialog = CreateObject("roSGNode", "KeyboardDialog")
    dialog.title = "BUSCAR PELÍCULAS Y SERIES"
    dialog.text = m.searchQuery
    dialog.buttons = ["BUSCAR", "CANCELAR"]
    dialog.observeField("buttonSelected", "onSearchKeyboardButton")
    m.top.dialog = dialog
end sub

sub onSearchKeyboardButton()
    dialog = m.top.dialog
    if dialog = invalid then return
    selected = dialog.buttonSelected
    value = dialog.text.Trim()
    m.top.dialog = invalid
    if selected = 0 then m.searchQuery = value
    m.contentIndex = 0
    showSearch()
end sub

sub showSettings()
    clearScreen()
    m.screen = "settings"
    rect(m.group, 0, 0, 1280, 720, "0x050505FF", 1)
    txt(m.group, "AJUSTES", 132, 52, 700, 60, "font:LargeSystemFont", "0xD8B66AFF")
    txt(m.group, "PERSONALIZA TU EXPERIENCIA", 134, 115, 700, 30, "font:SmallSystemFont", "0x888888FF")
    for i = 0 to m.settings.count() - 1
        y = 158 + i * 78
        if i = m.settingsIndex then rect(m.group, 132, y, 760, 68, "0x292929FF", 1)
        txt(m.group, m.settings[i], 165, y, 700, 68, "font:MediumSystemFont", "0xFFFFFFFF")
    end for
    drawRail()
end sub

sub showAddons()
    clearScreen()
    m.screen = "addons"
    rect(m.group, 0, 0, 1280, 720, "0x050505FF", 1)
    txt(m.group, "ADDONS", 132, 52, 700, 60, "font:LargeSystemFont", "0xD8B66AFF")
    for i = 0 to 2
        y = 160 + i * 125
        if i = m.addonIndex then rect(m.group, 132, y, 820, 92, "0x292929FF", 1) else rect(m.group, 132, y, 820, 92, "0x111111FF", 1)
        txt(m.group, m.addons[i], 160, y + 8, 500, 38, "font:MediumSystemFont", "0xFFFFFFFF")
        if m.addonEnabled[i] then state = "ACTIVADO" else state = "DESACTIVADO"
        txt(m.group, state, 700, y + 22, 220, 38, "font:SmallSystemFont", "0xD8B66AFF")
    end for
    txt(m.group, "TMDB SE RECOMIENDA PARA PORTADAS Y METADATOS.", 132, 540, 800, 28, "font:SmallSystemFont", "0xD8B66AFF")
    txt(m.group, "ADDONS COMPATIBLES CON STREMIO INSTALADOS: " + Str(m.installedAddons.Count()).Trim(), 132, 580, 900, 28, "font:SmallSystemFont", "0xFFFFFFFF")
    if m.installedAddons.Count() = 0
        txt(m.group, "AÚN NO HAY ADDONS EXTERNOS INSTALADOS.", 132, 615, 800, 24, "font:SmallSystemFont", "0x888888FF")
    else
        shown = m.installedAddons.Count()
        if shown > 2 then shown = 2
        for i = 0 to shown - 1
            txt(m.group, m.installedAddons[i].name, 132 + i * 430, 615, 400, 24, "font:SmallSystemFont", "0xD8B66AFF")
        end for
    end if
    drawRail()
end sub

sub showPlatforms()
    clearScreen()
    m.screen = "platforms"
    rect(m.group, 0, 0, 1280, 720, "0x050505FF", 1)
    txt(m.group, "PLATAFORMAS", 132, 38, 800, 60, "font:LargeSystemFont", "0xD8B66AFF")
    txt(m.group, "CARRUSEL VERTICAL · ELIGE EL UNIVERSO DE CONTENIDO", 134, 100, 950, 30, "font:SmallSystemFont", "0x888888FF")
    start = m.platformIndex - 2
    if start < 0 then start = 0
    if start > 5 then start = 5
    for row = 0 to 4
        i = start + row
        y = 160 + row * 94
        if i = m.platformIndex
            rect(m.group, 132, y, 900, 78, accentColor(), 1)
            txt(m.group, "●", 158, y + 8, 48, 58, "font:LargeSystemFont", "0xFFFFFFFF")
        else
            rect(m.group, 132, y, 900, 78, "0x151515FF", 1)
            txt(m.group, "○", 158, y + 8, 48, 58, "font:LargeSystemFont", "0x777777FF")
        end if
        txt(m.group, m.platforms[i], 225, y + 6, 700, 62, "font:MediumSystemFont", "0xFFFFFFFF")
    end for
    txt(m.group, "ARRIBA / ABAJO: RECORRER · OK: SELECCIONAR · ATRÁS: VOLVER", 132, 650, 950, 30, "font:SmallSystemFont", "0x888888FF")
    drawRail()
end sub

sub showAbout()
    clearScreen()
    m.screen = "about"
    rect(m.group, 0, 0, 1280, 720, "0x050505FF", 1)
    txt(m.group, "ROKUADDONS", 132, 70, 800, 60, "font:LargeSystemFont", "0xD8B66AFF")
    txt(m.group, "VERSIÓN 1.0 · COMPATIBILIDAD STREMIO EN DESARROLLO", 134, 155, 1000, 34, "font:MediumSystemFont", "0xFFFFFFFF")
    txt(m.group, "Esta compilación es una versión de desarrollo. Algunas funciones todavía no están terminadas ni verificadas en un dispositivo Roku.", 134, 220, 950, 72, "font:SmallSystemFont", "0xAAAAAAFF")
    txt(m.group, "ATRÁS PARA VOLVER A AJUSTES", 134, 620, 800, 30, "font:SmallSystemFont", "0x888888FF")
end sub

sub showInstalledAddons()
    m.installedAddons = StremioLoadInstalledAddons()
    clearScreen()
    m.screen = "installedAddons"
    rect(m.group, 0, 0, 1280, 720, "0x050505FF", 1)
    txt(m.group, "ADDONS INSTALADOS", 132, 48, 850, 60, "font:LargeSystemFont", "0xD8B66AFF")
    if m.installedAddons.Count() = 0
        txt(m.group, "NO HAY ADDONS EXTERNOS INSTALADOS.", 132, 170, 900, 42, "font:MediumSystemFont", "0xFFFFFFFF")
        txt(m.group, "USA INSTALAR ADDON POR URL PARA AGREGAR UNO.", 132, 225, 900, 32, "font:SmallSystemFont", "0x888888FF")
    else
        if m.installedIndex = invalid then m.installedIndex = 0
        if m.installedIndex >= m.installedAddons.Count() then m.installedIndex = 0
        for i = 0 to m.installedAddons.Count() - 1
            y = 140 + i * 76
            if i = m.installedIndex then rect(m.group, 132, y, 970, 62, "0x292929FF", 1)
            state = "ACTIVO"
            if m.installedAddons[i].enabled = false then state = "DESACTIVADO"
            txt(m.group, m.installedAddons[i].name, 160, y, 600, 62, "font:MediumSystemFont", "0xFFFFFFFF")
            txt(m.group, state, 790, y, 270, 62, "font:SmallSystemFont", "0xD8B66AFF")
        end for
        txt(m.group, "OK: ACTIVAR/DESACTIVAR     OPTIONS: DESINSTALAR", 132, 635, 1000, 30, "font:SmallSystemFont", "0x888888FF")
    end if
end sub

sub showConnection()
    clearScreen()
    m.screen = "connection"
    rect(m.group, 0, 0, 1280, 720, "0x050505FF", 1)
    txt(m.group, "INSTALAR ADDONS DESDE EL TELÉFONO", 132, 42, 1000, 60, "font:LargeSystemFont", "0xD8B66AFF")
    ip = RokuLocalIp()
    if ip <> ""
        page = "https://raw.githack.com/alxmetal/RokuAddons/ui-redesign-2026/docs/pair.html?ip=" + ip
        qr = "https://quickchart.io/qr?size=320&text=" + CreateObject("roUrlTransfer").Escape(page)
        addPoster(m.group, qr, 160, 160, 300, 300)
        txt(m.group, "1. ESCANEA EL QR CON TU TELÉFONO.", 510, 180, 650, 36, "font:MediumSystemFont", "0xFFFFFFFF")
        txt(m.group, "2. PEGA LA URL DEL MANIFIESTO HTTPS.", 510, 245, 650, 36, "font:MediumSystemFont", "0xFFFFFFFF")
        txt(m.group, "3. PULSA ENVIAR A ROKUADDONS.", 510, 310, 650, 36, "font:MediumSystemFont", "0xFFFFFFFF")
        txt(m.group, "ROKU EN RED LOCAL: " + ip, 510, 390, 650, 32, "font:SmallSystemFont", "0xD8B66AFF")
    else
        txt(m.group, "NO SE PUDO DETECTAR LA DIRECCIÓN IP DEL ROKU.", 160, 200, 900, 42, "font:MediumSystemFont", "0xFFFFFFFF")
    end if
    txt(m.group, "EL TELÉFONO Y EL ROKU DEBEN ESTAR EN LA MISMA RED WI-FI.", 132, 570, 1000, 32, "font:SmallSystemFont", "0x888888FF")
    drawRail()
end sub


function RokuLocalIp() as String
    device = CreateObject("roDeviceInfo")
    addresses = device.GetIPAddrs()
    if addresses <> invalid
        for each key in addresses
            value = addresses[key]
            if value <> invalid and value <> "" and Left(value, 4) <> "127."
                return value
            end if
        end for
    end if
    return ""
end function

sub onAddonDeepLink()
    url = m.top.addonInstallUrl
    if url = invalid or url = "" then return
    result = StremioInstallAddon(url)
    if result.ok
        m.installedAddons = StremioLoadInstalledAddons()
        showInstalledAddons()
    else
        m.installError = result.error
        showAddonInstallError()
    end if
end sub

sub showProfileNameKeyboard()
    dialog = CreateObject("roSGNode", "KeyboardDialog")
    dialog.title = "NOMBRE DEL PERFIL"
    dialog.text = m.profileNames[m.profileIndex]
    dialog.buttons = ["GUARDAR", "CANCELAR"]
    dialog.observeField("buttonSelected", "onProfileNameButton")
    m.top.dialog = dialog
end sub

sub onProfileNameButton()
    dialog = m.top.dialog
    if dialog = invalid then return
    selected = dialog.buttonSelected
    value = dialog.text.Trim()
    m.top.dialog = invalid
    if selected = 0 and value <> ""
        m.profileNames[m.profileIndex] = value
        RokuSaveProfileName(m.profileIndex, value)
    end if
    showProfiles()
end sub

sub showAddonUrlKeyboard()
    dialog = CreateObject("roSGNode", "KeyboardDialog")
    dialog.title = "INSTALAR ADDON COMPATIBLE CON STREMIO"
    dialog.text = "https://"
    dialog.buttons = ["INSTALAR", "CANCELAR"]
    dialog.observeField("buttonSelected", "onAddonKeyboardButton")
    m.top.dialog = dialog
end sub

sub onAddonKeyboardButton()
    dialog = m.top.dialog
    if dialog = invalid then return
    selected = dialog.buttonSelected
    entered = dialog.text
    m.top.dialog = invalid
    if selected = 0
        result = StremioInstallAddon(entered)
        if result.ok
            m.installedAddons = StremioLoadInstalledAddons()
            m.installedIndex = 0
            showInstalledAddons()
        else
            m.installError = result.error
            showAddonInstallError()
        end if
    else
        showSettings()
    end if
end sub

sub showAddonInstallError()
    clearScreen()
    m.screen = "installError"
    rect(m.group, 0, 0, 1280, 720, "0x050505FF", 1)
    txt(m.group, "NO SE PUDO INSTALAR EL ADDON", 132, 100, 950, 60, "font:LargeSystemFont", "0xD8B66AFF")
    txt(m.group, m.installError, 132, 190, 900, 42, "font:MediumSystemFont", "0xFFFFFFFF")
    txt(m.group, "VERIFICA LA DIRECCIÓN HTTPS Y EL MANIFIESTO DEL ADDON.", 132, 255, 950, 34, "font:SmallSystemFont", "0x888888FF")
    txt(m.group, "OK O ATRÁS PARA VOLVER", 132, 600, 800, 30, "font:SmallSystemFont", "0x888888FF")
end sub

sub showDetails(index as Integer)
    if index < 0 or index >= m.posterUrls.Count() then return
    m.detailOrigin = m.screen
    m.detailIndex = index
    clearScreen()
    m.screen = "details"
    rect(m.group, 0, 0, 1280, 720, "0x050505FF", 1)
    addPoster(m.group, m.posterUrls[index], 130, 72, 300, 450)
    txt(m.group, m.posterTitles[index], 475, 100, 700, 70, "font:LargeSystemFont", "0xFFFFFFFF")
    txt(m.group, "PLATAFORMA: " + m.platforms[m.activePlatform], 480, 190, 650, 36, "font:MediumSystemFont", accentColor())
    txt(m.group, "ID DE CATÁLOGO: " + m.posterIds[index], 480, 245, 650, 30, "font:SmallSystemFont", "0xAAAAAAFF")
    if m.visibleItems[index].description <> invalid
        txt(m.group, m.visibleItems[index].description, 480, 285, 650, 62, "font:SmallSystemFont", "0xCCCCCCFF")
    end if
    txt(m.group, "OK  ·  BUSCAR FUENTES EN ADDONS INSTALADOS", 480, 390, 700, 42, "font:MediumSystemFont", "0xD8B66AFF")
    txt(m.group, "ATRÁS  ·  REGRESAR AL CATÁLOGO", 480, 450, 700, 32, "font:SmallSystemFont", "0x888888FF")
end sub

sub showStreams()
    clearScreen()
    m.screen = "streams"
    rect(m.group, 0, 0, 1280, 720, "0x050505FF", 1)
    txt(m.group, "FUENTES DISPONIBLES", 132, 55, 900, 58, "font:LargeSystemFont", "0xD8B66AFF")
    if m.streams.Count() = 0
        txt(m.group, "NINGÚN ADDON DEVOLVIÓ FUENTES PARA ESTE TÍTULO.", 132, 180, 1000, 42, "font:MediumSystemFont", "0xFFFFFFFF")
        txt(m.group, "INSTALA ADDONS COMPATIBLES Y VUELVE A INTENTARLO.", 132, 240, 1000, 32, "font:SmallSystemFont", "0x888888FF")
    else
        for i = 0 to m.streams.Count() - 1
            y = 145 + i * 72
            if i = m.streamIndex then rect(m.group, 132, y, 930, 58, "0x292929FF", 1)
            label = m.streams[i].name
            if m.streams[i].addonName <> invalid then label = label + "  ·  " + m.streams[i].addonName
            txt(m.group, label, 160, y, 880, 58, "font:MediumSystemFont", "0xFFFFFFFF")
        end for
        txt(m.group, "OK PARA REPRODUCIR LA FUENTE SELECCIONADA", 132, 620, 900, 30, "font:SmallSystemFont", "0xD8B66AFF")
    end if
end sub

sub startPlayback(index as Integer)
    if index < 0 or index >= m.streams.Count() then return
    stream = m.streams[index]
    if stream.url = invalid then return
    clearScreen()
    m.screen = "player"
    rect(m.group, 0, 0, 1280, 720, "0x000000FF", 1)
    video = CreateObject("roSGNode", "Video")
    content = CreateObject("roSGNode", "ContentNode")
    content.url = stream.url
    content.title = m.posterTitles[m.detailIndex]
    if stream.detectedFormat <> invalid and stream.detectedFormat <> ""
        content.streamFormat = stream.detectedFormat
    end if
    video.content = content
    video.width = 1280
    video.height = 720
    video.translation = [0, 0]
    video.observeField("state", "onVideoStateChanged")
    m.group.appendChild(video)
    m.videoNode = video
    video.control = "play"
end sub

sub onVideoStateChanged()
    if m.videoNode = invalid then return
    state = m.videoNode.state
    if state = "error"
        m.playbackError = "ERROR AL REPRODUCIR LA FUENTE"
    end if
end sub

sub openRail()
    m.focusArea = "rail"
    if m.railIndex = 0
        showSearch()
    else if m.railIndex = 1
        showHome()
    else if m.railIndex = 2
        showCatalog("PELICULAS")
    else if m.railIndex = 3
        showCatalog("SERIES")
    else if m.railIndex = 4
        showCatalog("TV EN VIVO")
    else if m.railIndex = 5
        showCatalog("COLECCION")
    else if m.railIndex = 6
        m.settingsIndex = 0
        showSettings()
    else
        m.platformIndex = m.activePlatform
        showPlatforms()
    end if
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false
    if m.screen = "splash"
        if key = "OK"
            m.timer.control = "stop"
            showProfiles()
        end if
        return true
    end if
    if m.screen = "profiles"
        if key = "options"
            showProfileNameKeyboard()
            return true
        end if
        if key = "left" then m.profileIndex = (m.profileIndex + 2) mod 3
        if key = "right" then m.profileIndex = (m.profileIndex + 1) mod 3
        if key = "OK"
            m.activeProfile = m.profileIndex
            RokuSaveProfile(m.activeProfile)
            showHome()
        else
            showProfiles()
        end if
        return true
    end if
    if m.screen = "platforms"
        if key = "left" then m.platformIndex = (m.platformIndex + 9) mod 10
        if key = "right" then m.platformIndex = (m.platformIndex + 1) mod 10
        if key = "up" then m.platformIndex = (m.platformIndex + 7) mod 10
        if key = "down" then m.platformIndex = (m.platformIndex + 3) mod 10
        if key = "OK"
            m.activePlatform = m.platformIndex
            RokuSavePlatform(m.activePlatform)
            showHome()
        else if key = "back"
            showHome()
        else
            showPlatforms()
        end if
        return true
    end if
    if m.screen = "settings"
        if key = "up" then m.settingsIndex = (m.settingsIndex + 5) mod 6
        if key = "down" then m.settingsIndex = (m.settingsIndex + 1) mod 6
        if key = "OK"
            if m.settingsIndex = 0
                m.addonIndex = 0
                showAddons()
            else if m.settingsIndex = 1
                showAddonUrlKeyboard()
            else if m.settingsIndex = 2
                m.installedIndex = 0
                showInstalledAddons()
            else if m.settingsIndex = 3
                showConnection()
            else if m.settingsIndex = 4
                showProfiles()
            else
                showAbout()
            end if
        else if key = "back"
            showHome()
        else
            showSettings()
        end if
        return true
    end if
    if m.screen = "addons"
        if key = "up" then m.addonIndex = (m.addonIndex + 2) mod 3
        if key = "down" then m.addonIndex = (m.addonIndex + 1) mod 3
        if key = "OK"
            m.addonEnabled[m.addonIndex] = not m.addonEnabled[m.addonIndex]
            RokuSaveAddonPreferences(m.addons, m.addonEnabled)
        end if
        if key = "back" then showSettings() else showAddons()
        return true
    end if
    if m.screen = "installedAddons"
        if m.installedAddons.Count() > 0
            if key = "up" then m.installedIndex = (m.installedIndex + m.installedAddons.Count() - 1) mod m.installedAddons.Count()
            if key = "down" then m.installedIndex = (m.installedIndex + 1) mod m.installedAddons.Count()
            if key = "OK"
                m.installedAddons[m.installedIndex].enabled = not m.installedAddons[m.installedIndex].enabled
                StremioSaveInstalledAddons(m.installedAddons)
            end if
            if key = "options"
                StremioRemoveInstalledAddon(m.installedAddons[m.installedIndex].id)
                m.installedIndex = 0
            end if
        end if
        if key = "back" then showSettings() else showInstalledAddons()
        return true
    end if
    if m.screen = "installError"
        if key = "OK" or key = "back" then showSettings()
        return true
    end if
    if m.screen = "about"
        if key = "OK" or key = "back" then showSettings()
        return true
    end if
    if m.screen = "connection"
        if key = "back" then showSettings()
        return true
    end if
    if m.screen = "details"
        if key = "back"
            if m.detailOrigin = "search" then showSearch() else if m.detailOrigin = "catalog" then showCatalog(m.currentSection) else showHome()
        else if key = "OK"
            m.streams = StremioResolveStreams(m.posterTypes[m.detailIndex], m.posterIds[m.detailIndex])
            m.streamIndex = 0
            showStreams()
        end if
        return true
    end if
    if m.screen = "streams"
        if m.streams.Count() > 0
            if key = "up" then m.streamIndex = (m.streamIndex + m.streams.Count() - 1) mod m.streams.Count()
            if key = "down" then m.streamIndex = (m.streamIndex + 1) mod m.streams.Count()
            if key = "OK" then startPlayback(m.streamIndex)
        end if
        if key = "back" then showDetails(m.detailIndex) else if m.screen = "streams" then showStreams()
        return true
    end if
    if m.screen = "player"
        if key = "back"
            if m.videoNode <> invalid then m.videoNode.control = "stop"
            m.videoNode = invalid
            showDetails(m.detailIndex)
        end if
        return true
    end if
    if m.screen = "search"
        if key = "up"
            if not m.searchInputFocused
                m.searchInputFocused = true
                showSearch()
            else
                m.railIndex = (m.railIndex + 7) mod 8
                openRail()
            end if
            return true
        else if key = "down"
            if m.searchInputFocused
                m.searchInputFocused = false
                showSearch()
            else
                m.railIndex = (m.railIndex + 1) mod 8
                openRail()
            end if
            return true
        else if key = "OK"
            if m.searchInputFocused
                showSearchKeyboard()
            else if m.posterUrls.Count() > 0
                showDetails(m.contentIndex)
            end if
            return true
        else if key = "left"
            if m.searchInputFocused
                showSearchKeyboard()
            else if m.posterUrls.Count() > 0
                m.contentIndex = (m.contentIndex + m.posterUrls.Count() - 1) mod m.posterUrls.Count()
                showSearch()
            end if
            return true
        else if key = "right"
            if m.searchInputFocused
                showSearchKeyboard()
            else if m.posterUrls.Count() > 0
                m.contentIndex = (m.contentIndex + 1) mod m.posterUrls.Count()
                showSearch()
            end if
            return true
        else if key = "back"
            m.searchQuery = ""
            showHome()
            return true
        end if
    end if
    if m.screen = "home" or m.screen = "catalog"
        if key = "up" or key = "down"
            if m.focusArea = "content"
                m.focusArea = "rail"
            else
                if key = "up" then m.railIndex = (m.railIndex + 7) mod 8 else m.railIndex = (m.railIndex + 1) mod 8
            end if
            if m.screen = "home" then showHome() else showCatalog(m.currentSection)
            return true
        else if key = "left"
            m.focusArea = "content"
            if m.posterUrls.Count() > 0 then m.contentIndex = (m.contentIndex + m.posterUrls.Count() - 1) mod m.posterUrls.Count()
            if m.screen = "home" then showHome() else showCatalog(m.currentSection)
            return true
        else if key = "right"
            m.focusArea = "content"
            if m.posterUrls.Count() > 0 then m.contentIndex = (m.contentIndex + 1) mod m.posterUrls.Count()
            if m.screen = "home" then showHome() else showCatalog(m.currentSection)
            return true
        else if key = "OK"
            if m.focusArea = "content" and m.posterUrls.Count() > 0
                showDetails(m.contentIndex)
            else
                openRail()
            end if
            return true
        else if key = "back"
            showHome()
            return true
        end if
    end if
    return false
end function
