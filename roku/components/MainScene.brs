sub init()
    m.screenGroup = m.top.findNode("screenGroup")
    m.splashTimer = m.top.findNode("splashTimer")

    m.splashTimer.observeField("fire", "onSplashFinished")

    m.screen = "splash"
    m.menuOpen = false
    m.menuIndex = 0
    m.profileIndex = 0
    m.activeProfile = 0

    m.profileRegistry = CreateObject("roRegistrySection", "RokuAddons")
    savedProfile = m.profileRegistry.Read("activeProfile")

    if savedProfile = "0" or savedProfile = "1" or savedProfile = "2"
        m.activeProfile = Val(savedProfile)
    end if

    m.profileIndex = m.activeProfile
    m.rowIndex = 0
    m.settingsIndex = 0
    m.addonIndex = 0
    m.profileOrigin = "startup"

    m.menuItems = [
        "INICIO",
        "BUSCAR",
        "PELICULAS",
        "SERIES",
        "TV EN VIVO",
        "COLECCION",
        "AJUSTES"
    ]

    m.settingsItems = [
        "ADDONS",
        "CONEXION CON CELULAR",
        "PERFILES",
        "CONFIGURACION DE APLICACION",
        "ACERCA DE ROKUADDONS"
    ]

    m.addonNames = [
        "TMDB",
        "CINEMETA",
        "STREAMING CATALOGS"
    ]

    m.addonEnabled = [true, true, true]

    m.platformNames = [
        "NETFLIX",
        "DISNEY+",
        "MAX",
        "PRIME VIDEO",
        "PARAMOUNT+",
        "APPLE TV"
    ]
    m.platformIndex = 0
    m.platformOrigin = "home"
    m.railIndex = 1
    m.railItems = ["BUSCAR", "INICIO", "PELICULAS", "SERIES", "TV EN VIVO", "COLECCION", "AJUSTES", "NETFLIX", "DISNEY+", "MAX", "PRIME VIDEO", "PARAMOUNT+", "APPLE TV"]

    m.top.setFocus(true)
    showSplash()
end sub

sub clearScreen()
    while m.screenGroup.getChildCount() > 0
        m.screenGroup.removeChild(m.screenGroup.getChild(0))
    end while
end sub

sub addRect(parent, x, y, w, h, color, opacity)
    item = CreateObject("roSGNode", "Rectangle")
    item.translation = [x, y]
    item.width = w
    item.height = h
    item.color = color
    item.opacity = opacity
    parent.appendChild(item)
end sub

sub addText(parent, value, x, y, w, h, size, color)
    item = CreateObject("roSGNode", "Label")
    item.translation = [x, y]
    item.width = w
    item.height = h
    item.text = value
    item.color = color
    item.vertAlign = "center"
    item.wrap = true

    fontNode = CreateObject("roSGNode", "Font")
    fontNode.uri = size
    item.font = fontNode

    parent.appendChild(item)
end sub

sub showSplash()
    clearScreen()
    m.screen = "splash"

    addText(m.screenGroup, "ROKU", 0, 230, 1280, 65, "font:LargeSystemFont", "0xFFFFFFFF")
    addText(m.screenGroup, "ADDONS", 0, 292, 1280, 75, "font:LargeSystemFont", "0xD6B56DFF")
    addText(m.screenGroup, "TU UNIVERSO DE ENTRETENIMIENTO", 0, 390, 1280, 35, "font:SmallSystemFont", "0x999999FF")

    m.splashTimer.control = "start"
end sub

sub onSplashFinished()
    if m.screen = "splash"
        m.profileIndex = m.activeProfile
        showProfiles()
    end if
end sub

sub showProfiles()
    clearScreen()
    m.screen = "profiles"

    addText(m.screenGroup, "ROKUADDONS", 60, 45, 400, 45, "font:LargeSystemFont", "0xD6B56DFF")
    addText(m.screenGroup, "¿QUIEN ESTA VIENDO?", 0, 155, 1280, 55, "font:LargeSystemFont", "0xFFFFFFFF")

    profiles = ["PERFIL 1", "PERFIL 2", "PERFIL 3"]
    colors = ["0x315A78FF", "0x76504FFF", "0x466A55FF"]

    for i = 0 to 2
        x = 300 + (i * 230)
        if i = m.profileIndex
            addRect(m.screenGroup, x - 8, 275, 176, 176, "0xD6B56DFF", 1)
            addRect(m.screenGroup, x, 283, 160, 160, colors[i], 1)
        else
            addRect(m.screenGroup, x, 283, 160, 160, colors[i], 0.75)
        end if

        addText(m.screenGroup, "●", x, 305, 160, 100, "font:LargeSystemFont", "0xFFFFFFFF")
        addText(m.screenGroup, profiles[i], x - 10, 465, 180, 40, "font:MediumSystemFont", "0xFFFFFFFF")
        if i = m.activeProfile
            addText(m.screenGroup, "PERFIL ACTIVO", x - 10, 505, 180, 28, "font:SmallSystemFont", "0xD6B56DFF")
        end if
    end for

    addText(m.screenGroup, "IZQUIERDA / DERECHA: ELEGIR PERFIL     OK: CONTINUAR", 0, 590, 1280, 35, "font:SmallSystemFont", "0x888888FF")
end sub

sub showHome()
    clearScreen()
    m.screen = "home"

    ' Arte principal y oscurecido para mantener legibles los textos.
    addPoster(m.screenGroup, "https://image.tmdb.org/t/p/w1280/56v2KjBlU4XaOv9rVYEQypROD7P.jpg", 78, 0, 1202, 405)
    addRect(m.screenGroup, 78, 0, 1202, 405, "0x000000FF", 0.48)
    addRect(m.screenGroup, 78, 0, 1202, 405, "0x000000FF", 0.22)

    addText(m.screenGroup, "ROKUADDONS", 125, 28, 300, 42, "font:LargeSystemFont", "0xD6B56DFF")
    addText(m.screenGroup, "SERIE DESTACADA", 125, 105, 450, 30, "font:SmallSystemFont", "0xE50914FF")
    addText(m.screenGroup, "STRANGER", 120, 145, 690, 72, "font:LargeSystemFont", "0xFFFFFFFF")
    addText(m.screenGroup, "THINGS", 120, 208, 690, 72, "font:LargeSystemFont", "0xFFFFFFFF")
    addText(m.screenGroup, "Un pueblo pequeño. Un misterio enorme. Una aventura extraordinaria.", 125, 295, 720, 55, "font:MediumSystemFont", "0xEEEEEEFF")
    addRect(m.screenGroup, 125, 355, 150, 42, "0xFFFFFFFF", 1)
    addText(m.screenGroup, "▶  REPRODUCIR", 135, 355, 140, 42, "font:SmallSystemFont", "0x111111FF")
    addRect(m.screenGroup, 290, 355, 155, 42, "0x555555FF", 0.92)
    addText(m.screenGroup, "MAS INFORMACION", 298, 355, 140, 42, "font:SmallSystemFont", "0xFFFFFFFF")

    addText(m.screenGroup, "TENDENCIAS AHORA", 122, 422, 520, 32, "font:MediumSystemFont", "0xFFFFFFFF")
    drawPosterRow()

    drawIconRail()
end sub

sub addPoster(parent, uri, x, y, w, h)
    poster = CreateObject("roSGNode", "Poster")
    poster.uri = uri
    poster.translation = [x, y]
    poster.width = w
    poster.height = h
    poster.loadDisplayMode = "scaleToFill"
    parent.appendChild(poster)
end sub

sub drawPosterRow()
    posterUrls = [
        "https://image.tmdb.org/t/p/w342/x2LSRK2Cm7MZhjluni1msVJ3wDF.jpg",
        "https://image.tmdb.org/t/p/w342/9PFonBhy4cQy7Jz20NpMygczOkv.jpg",
        "https://image.tmdb.org/t/p/w342/reEMJA1uzscCbkpeRJeTT2bjqUp.jpg",
        "https://image.tmdb.org/t/p/w342/jSziioSwPVrOy9Yow3XhWIBDjq1.jpg"
    ]
    posterNames = ["STRANGER THINGS", "WEDNESDAY", "LA CASA DE PAPEL", "FIGHT CLUB"]

    for i = 0 to 3
        x = 125 + (i * 205)
        addPoster(m.screenGroup, posterUrls[i], x, 460, 170, 225)
        addText(m.screenGroup, posterNames[i], x, 687, 175, 25, "font:SmallSystemFont", "0xDDDDDDFF")
    end for
end sub

sub drawIconRail()
    addRect(m.screenGroup, 0, 0, 78, 720, "0x050505FF", 1)
    addText(m.screenGroup, "R", 18, 12, 44, 40, "font:LargeSystemFont", "0xD6B56DFF")

    navMarks = ["⌕", "⌂", "▣", "▤", "▥", "▧", "⚙"]
    for i = 0 to 6
        y = 62 + (i * 52)
        if m.railIndex = i
            addRect(m.screenGroup, 9, y, 60, 46, "0x303030FF", 1)
            addRect(m.screenGroup, 9, y, 4, 46, "0xE50914FF", 1)
            iconColor = "0xFFFFFFFF"
        else
            iconColor = "0x999999FF"
        end if
        addText(m.screenGroup, navMarks[i], 17, y, 46, 46, "font:LargeSystemFont", iconColor)
    end for

    addRect(m.screenGroup, 17, 430, 44, 2, "0x555555FF", 1)
    platformMarks = ["N", "D+", "M", "P", "P+", "A"]
    for i = 0 to 5
        y = 442 + (i * 43)
        railItem = i + 7
        if m.railIndex = railItem
            addRect(m.screenGroup, 9, y, 60, 38, "0x303030FF", 1)
            addRect(m.screenGroup, 9, y, 4, 38, "0xD6B56DFF", 1)
            iconColor = "0xFFFFFFFF"
        else
            iconColor = "0x999999FF"
        end if
        addText(m.screenGroup, platformMarks[i], 13, y, 52, 38, "font:SmallSystemFont", iconColor)
    end for
end sub

sub showPlatformScreen(platformName as String)
    clearScreen()
    m.screen = "platform"
    m.currentPlatform = platformName

    addRect(m.screenGroup, 0, 0, 1280, 720, "0x050505FF", 1)
    accent = "0xE50914FF"
    if platformName = "DISNEY+" then accent = "0x183B78FF"
    if platformName = "MAX" then accent = "0x6A5ACDFF"
    if platformName = "PRIME VIDEO" then accent = "0x00A8E0FF"
    if platformName = "PARAMOUNT+" then accent = "0x2877BFFF"
    if platformName = "APPLE TV" then accent = "0x777777FF"
    addRect(m.screenGroup, 78, 0, 1202, 8, accent, 1)
    addText(m.screenGroup, platformName, 115, 55, 1000, 72, "font:LargeSystemFont", "0xFFFFFFFF")
    addText(m.screenGroup, "EXPLORAR " + platformName, 118, 145, 700, 34, "font:MediumSystemFont", accent)
    addPoster(m.screenGroup, "https://image.tmdb.org/t/p/w342/x2LSRK2Cm7MZhjluni1msVJ3wDF.jpg", 60, 250, 155, 225)
    addPoster(m.screenGroup, "https://image.tmdb.org/t/p/w342/9PFonBhy4cQy7Jz20NpMygczOkv.jpg", 235, 250, 155, 225)
    addPoster(m.screenGroup, "https://image.tmdb.org/t/p/w342/reEMJA1uzscCbkpeRJeTT2bjqUp.jpg", 410, 250, 155, 225)
    addText(m.screenGroup, "Muestras visuales: el catalogo real se conectara a los addons en la siguiente etapa.", 60, 520, 1050, 60, "font:SmallSystemFont", "0xAAAAAAFF")
    drawIconRail()
end sub

sub drawMenu()
    addRect(m.screenGroup, 0, 0, 350, 720, "0x050505FF", 0.98)
    addText(m.screenGroup, "ROKUADDONS", 35, 35, 280, 45, "font:LargeSystemFont", "0xD6B56DFF")

    for i = 0 to m.menuItems.count() - 1
        y = 125 + (i * 68)
        if i = m.menuIndex
            addRect(m.screenGroup, 20, y, 305, 52, "0x292929FF", 1)
            addRect(m.screenGroup, 20, y, 5, 52, "0xD6B56DFF", 1)
            addText(m.screenGroup, m.menuItems[i], 45, y, 265, 52, "font:MediumSystemFont", "0xFFFFFFFF")
        else
            addText(m.screenGroup, m.menuItems[i], 45, y, 265, 52, "font:MediumSystemFont", "0x999999FF")
        end if
    end for
end sub

sub showSettings()
    clearScreen()
    m.screen = "settings"

    addText(m.screenGroup, "AJUSTES", 55, 35, 500, 55, "font:LargeSystemFont", "0xD6B56DFF")
    addText(m.screenGroup, "PERSONALIZA TU EXPERIENCIA", 58, 92, 600, 35, "font:SmallSystemFont", "0x888888FF")

    for i = 0 to m.settingsItems.count() - 1
        y = 165 + (i * 83)
        if i = m.settingsIndex
            addRect(m.screenGroup, 55, y, 570, 62, "0x292929FF", 1)
            addRect(m.screenGroup, 55, y, 5, 62, "0xD6B56DFF", 1)
            addText(m.screenGroup, m.settingsItems[i], 82, y, 520, 62, "font:MediumSystemFont", "0xFFFFFFFF")
        else
            addText(m.screenGroup, m.settingsItems[i], 82, y, 520, 62, "font:MediumSystemFont", "0xAAAAAAFF")
        end if
    end for

    addText(m.screenGroup, "USA ARRIBA Y ABAJO PARA NAVEGAR. OK PARA ENTRAR.", 55, 630, 850, 35, "font:SmallSystemFont", "0x777777FF")
end sub

sub showAddons()
    clearScreen()
    m.screen = "addons"

    addText(m.screenGroup, "ADMINISTRAR ADDONS", 55, 35, 650, 55, "font:LargeSystemFont", "0xD6B56DFF")
    addText(m.screenGroup, "ADDONS PREDETERMINADOS DE ROKUADDONS", 58, 92, 700, 35, "font:SmallSystemFont", "0x888888FF")

    descriptions = [
        "Portadas e informacion de peliculas y series.",
        "Catalogos y metadatos de peliculas y series.",
        "Catalogos organizados por servicios y categorias."
    ]

    for i = 0 to 2
        y = 165 + (i * 125)

        if i = m.addonIndex
            addRect(m.screenGroup, 55, y, 850, 100, "0x292929FF", 1)
            addRect(m.screenGroup, 55, y, 5, 100, "0xD6B56DFF", 1)
        else
            addRect(m.screenGroup, 55, y, 850, 100, "0x111111FF", 1)
        end if

        addText(m.screenGroup, m.addonNames[i], 82, y + 12, 520, 35, "font:MediumSystemFont", "0xFFFFFFFF")
        addText(m.screenGroup, descriptions[i], 82, y + 52, 650, 30, "font:SmallSystemFont", "0xAAAAAAFF")

        if m.addonEnabled[i]
            addText(m.screenGroup, "ACTIVADO", 735, y + 30, 145, 35, "font:SmallSystemFont", "0x70D69AFF")
        else
            addText(m.screenGroup, "DESACTIVADO", 720, y + 30, 160, 35, "font:SmallSystemFont", "0x999999FF")
        end if
    end for

    if m.addonIndex = 0
        addText(m.screenGroup, "TMDB ES EL ADDON RECOMENDADO PARA LAS PORTADAS.", 55, 570, 850, 35, "font:SmallSystemFont", "0xD6B56DFF")
        addText(m.screenGroup, "SE RECOMIENDA NO ELIMINARLO.", 55, 610, 850, 35, "font:SmallSystemFont", "0x999999FF")
    end if

    addText(m.screenGroup, "OK: ACTIVAR / DESACTIVAR     BACK: VOLVER", 55, 665, 850, 30, "font:SmallSystemFont", "0x777777FF")
end sub

sub showConnection()
    clearScreen()
    m.screen = "connection"

    addText(m.screenGroup, "CONEXION CON CELULAR", 55, 45, 700, 55, "font:LargeSystemFont", "0xD6B56DFF")
    addRect(m.screenGroup, 440, 175, 300, 300, "0x151515FF", 1)
    addText(m.screenGroup, "QR", 440, 260, 300, 75, "font:LargeSystemFont", "0x777777FF")
    addText(m.screenGroup, "GENERADOR QR", 440, 350, 300, 40, "font:SmallSystemFont", "0xAAAAAAFF")

    addText(m.screenGroup, "CONECTA TU CELULAR A ROKUADDONS", 0, 520, 1280, 40, "font:MediumSystemFont", "0xFFFFFFFF")
    addText(m.screenGroup, "El servidor local y el codigo QR se habilitaran en una siguiente etapa.", 100, 565, 1080, 45, "font:SmallSystemFont", "0x888888FF")
end sub

sub showSection(sectionName)
    clearScreen()
    m.screen = "section"

    addText(m.screenGroup, sectionName, 55, 40, 700, 60, "font:LargeSystemFont", "0xD6B56DFF")
    addText(m.screenGroup, "ESTA SECCION SE CONECTARA A LOS CATALOGOS Y SERVICIOS.", 58, 125, 1000, 45, "font:MediumSystemFont", "0xCCCCCCFF")
    addText(m.screenGroup, "USA ARRIBA / ABAJO PARA NAVEGAR LOS ICONOS. OK PARA ABRIR.", 58, 650, 900, 35, "font:SmallSystemFont", "0x777777FF")
    drawIconRail()
end sub

sub showCurrentRailScreen()
    if m.railIndex >= 7
        showPlatformScreen(m.platformNames[m.railIndex - 7])
    else
        if m.railIndex = 1
            showHome()
        else
            showSection(m.railItems[m.railIndex])
        end if
    end if
end sub

sub openRailSelection()
    if m.railIndex >= 7
        m.platformIndex = m.railIndex - 7
        showPlatformScreen(m.platformNames[m.platformIndex])
    else if m.railIndex = 1
        showHome()
    else if m.railIndex = 6
        m.settingsIndex = 0
        showSettings()
    else
        showSection(m.railItems[m.railIndex])
    end if
end sub

sub openMenuItem()
    selected = m.menuItems[m.menuIndex]

    if selected = "AJUSTES"
        m.settingsIndex = 0
        showSettings()
    else if selected = "INICIO"
        m.menuOpen = false
        showHome()
    else
        m.menuOpen = false
        m.sectionOrigin = "home"
        showSection(selected)
    end if
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false

    if m.screen = "splash"
        if key = "OK"
            m.splashTimer.control = "stop"
            m.profileOrigin = "startup"
            m.profileIndex = m.activeProfile
            showProfiles()
            return true
        else if key = "back"
            return true
        end if
        return true
    end if

    if m.screen = "profiles"
        if key = "left"
            m.profileIndex = (m.profileIndex + 2) mod 3
            showProfiles()
            return true
        else if key = "right"
            m.profileIndex = (m.profileIndex + 1) mod 3
            showProfiles()
            return true
        else if key = "OK"
            m.activeProfile = m.profileIndex
            m.profileRegistry.Write("activeProfile", Str(m.activeProfile).Trim())
            m.profileRegistry.Flush()

            if m.profileOrigin = "settings"
                showSettings()
            else
                showHome()
            end if
            return true
        else if key = "back"
            m.profileIndex = m.activeProfile
            if m.profileOrigin = "settings"
                showSettings()
            else
                showSplash()
            end if
            return true
        end if
    end if

    if m.screen = "home" or m.screen = "platform" or m.screen = "section"
        if key = "up"
            m.railIndex = (m.railIndex + 12) mod 13
            if m.railIndex >= 7 then m.platformIndex = m.railIndex - 7
            showCurrentRailScreen()
            return true
        else if key = "down"
            m.railIndex = (m.railIndex + 1) mod 13
            if m.railIndex >= 7 then m.platformIndex = m.railIndex - 7
            showCurrentRailScreen()
            return true
        else if key = "OK"
            openRailSelection()
            return true
        else if key = "left" or key = "back"
            if m.screen = "platform"
                m.railIndex = 1
                showHome()
            else
                m.menuOpen = false
                showHome()
            end if
            return true
        end if
    end if

old platform key block    if m.screen = "settings"
        if key = "up"
            m.settingsIndex = (m.settingsIndex + 4) mod 5
            showSettings()
            return true
        else if key = "down"
            m.settingsIndex = (m.settingsIndex + 1) mod 5
            showSettings()
            return true
        else if key = "OK"
            if m.settingsIndex = 0
                m.addonIndex = 0
                showAddons()
            else if m.settingsIndex = 1
                showConnection()
            else if m.settingsIndex = 2
                m.profileOrigin = "settings"
                m.profileIndex = m.activeProfile
                showProfiles()
            else
                m.sectionOrigin = "settings"
                showSection(m.settingsItems[m.settingsIndex])
            end if
            return true
        else if key = "back"
            m.menuOpen = false
            showHome()
            return true
        end if
    end if

    if m.screen = "addons"
        if key = "up"
            m.addonIndex = (m.addonIndex + 2) mod 3
            showAddons()
            return true
        else if key = "down"
            m.addonIndex = (m.addonIndex + 1) mod 3
            showAddons()
            return true
        else if key = "OK"
            m.addonEnabled[m.addonIndex] = not m.addonEnabled[m.addonIndex]
            showAddons()
            return true
        else if key = "back"
            showSettings()
            return true
        end if
    end if

    if m.screen = "connection" or m.screen = "section"
        if key = "back"
            if m.screen = "connection"
                showSettings()
            else
                if m.sectionOrigin = "settings"
                    showSettings()
                else
                    m.menuOpen = true
                    showHome()
                end if
            end if
            return true
        end if
    end if

    return false
end function
