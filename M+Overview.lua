local ADDON_NAME = ...

MPlusOverviewDB = MPlusOverviewDB or {}

local LEFT_W  = 0

-- Réglages d'apparence (modifiables dans /mpo config, aperçu en direct)
local DEFAULTS = { iconSize = 46, levelSize = 20, yOffset = -34, bgAlpha = 0.85, showAbbr = true, showScore = true }

local function Get(key)
    local v = MPlusOverviewDB[key]
    if v == nil then return DEFAULTS[key] end
    return v
end

-- Localisation : suit automatiquement la langue du client de jeu
local LOCALES = {
    enUS = { best = "Best key", score = "Score", time = "Time", timed = "Timed", overtime = "Depleted", none = "No key completed", autoOn = "Auto-accept invites: ON", autoOff = "Auto-accept invites: OFF", signOn = "Auto-sign: ON", signOff = "Auto-sign: OFF", queueOn = "Auto-accept queue pops: ON", queueOff = "Auto-accept queue pops: OFF" },
    frFR = { best = "Meilleure clé", score = "Score", time = "Temps", timed = "Dans les temps", overtime = "Hors délai", none = "Aucune clé terminée", autoOn = "Auto-accept des invitations : ACTIVÉ", autoOff = "Auto-accept des invitations : DÉSACTIVÉ", signOn = "Auto-inscription : ACTIVÉE", signOff = "Auto-inscription : DÉSACTIVÉE", queueOn = "Auto-accept des files : ACTIVÉ", queueOff = "Auto-accept des files : DÉSACTIVÉ" },
    deDE = { best = "Beste Stufe", score = "Wertung", time = "Zeit", timed = "In der Zeit", overtime = "Zeit überschritten", none = "Kein Schlüssel abgeschlossen", autoOn = "Einladungen automatisch annehmen: AN", autoOff = "Einladungen automatisch annehmen: AUS", signOn = "Auto-Anmeldung: AN", signOff = "Auto-Anmeldung: AUS" },
    esES = { best = "Mejor piedra", score = "Puntuación", time = "Tiempo", timed = "A tiempo", overtime = "Fuera de tiempo", none = "Ninguna piedra completada", autoOn = "Aceptar invitaciones automáticamente: SÍ", autoOff = "Aceptar invitaciones automáticamente: NO", signOn = "Auto-inscripción: SÍ", signOff = "Auto-inscripción: NO" },
    esMX = { best = "Mejor piedra", score = "Puntuación", time = "Tiempo", timed = "A tiempo", overtime = "Fuera de tiempo", none = "Ninguna piedra completada", autoOn = "Aceptar invitaciones automáticamente: SÍ", autoOff = "Aceptar invitaciones automáticamente: NO", signOn = "Auto-inscripción: SÍ", signOff = "Auto-inscripción: NO" },
    itIT = { best = "Miglior chiave", score = "Punteggio", time = "Tempo", timed = "Nei tempi", overtime = "Fuori tempo", none = "Nessuna chiave completata", autoOn = "Accetta inviti automaticamente: ON", autoOff = "Accetta inviti automaticamente: OFF", signOn = "Iscrizione automatica: ON", signOff = "Iscrizione automatica: OFF" },
    ptBR = { best = "Melhor chave", score = "Pontuação", time = "Tempo", timed = "No prazo", overtime = "Fora do prazo", none = "Nenhuma chave concluída", autoOn = "Aceitar convites automaticamente: LIGADO", autoOff = "Aceitar convites automaticamente: DESLIGADO", signOn = "Inscrição automática: LIGADA", signOff = "Inscrição automática: DESLIGADA" },
    ruRU = { best = "Лучший ключ", score = "Рейтинг", time = "Время", timed = "В срок", overtime = "Просрочен", none = "Нет завершённых ключей", autoOn = "Автопринятие приглашений: ВКЛ", autoOff = "Автопринятие приглашений: ВЫКЛ", signOn = "Автозапись: ВКЛ", signOff = "Автозапись: ВЫКЛ" },
    koKR = { best = "최고 쐐기", score = "점수", time = "시간", timed = "제한 시간 내", overtime = "시간 초과", none = "완료한 쐐기 없음", autoOn = "초대 자동 수락: 켜짐", autoOff = "초대 자동 수락: 꺼짐", signOn = "자동 신청: 켜짐", signOff = "자동 신청: 꺼짐" },
    zhCN = { best = "最佳钥石", score = "评分", time = "用时", timed = "限时完成", overtime = "超时", none = "尚未完成钥石", autoOn = "自动接受邀请：开", autoOff = "自动接受邀请：关", signOn = "自动报名：开", signOff = "自动报名：关" },
    zhTW = { best = "最佳鑰石", score = "評分", time = "用時", timed = "限時完成", overtime = "超時", none = "尚未完成鑰石", autoOn = "自動接受邀請：開", autoOff = "自動接受邀請：關", signOn = "自動報名：開", signOff = "自動報名：關" },
}
local L = setmetatable(LOCALES[GetLocale()] or {}, { __index = LOCALES.enUS })

-- Textes du panneau de réglages (EN + FR ; autres langues -> anglais)
local SETTINGS_TEXT = {
    enUS = {
        signHeader = "Auto Sign-Up (Premade Groups)",
        signLabel  = "Auto-sign when clicking a premade group",
        signDesc   = "Skips the role dialog and instantly signs up with your selected roles.\nHold Shift when clicking a group to skip auto-sign.",
        rolesHeader = "Preferred Roles",
        tank = "Tank", healer = "Healer", dps = "Damage",
        acceptHeader = "Auto Accept",
        acceptLabel  = "Auto-accept group invites",
        acceptDesc   = "Automatically accepts the invite when a group leader invites you after your application.",
        queueHeader  = "Auto Accept Queue",
        queueDesc    = "Auto-accept queue pops and auto-sign for LFG groups.",
        queueLabel   = "Enable Auto Accept Queue",
        barHeader = "Overview bar",
        barLabel  = "Show the M+ overview bar below the Dungeons & Raids window",
        minimapLabel = "Show the minimap button",
        appearHeader = "Appearance",
        iconSize = "Icon size", levelSize = "Key level size", yOffset = "Vertical position", bgAlpha = "Background opacity",
        showAbbr = "Show dungeon abbreviation", showScore = "Show score",
        previewLabel = "Live preview",
        previewDesc  = "The bar is previewed at the top of this panel. Vertical position only applies to the real window.",
        reset = "Reset appearance",
        mmLeft = "Left-click: open settings", mmRight = "Right-click: show / hide the bar", mmDrag = "Drag: move the button",
    },
    frFR = {
        signHeader = "Inscription auto (groupes prédéfinis)",
        signLabel  = "S'inscrire automatiquement en cliquant sur un groupe",
        signDesc   = "Saute la fenêtre de rôle et t'inscrit directement avec tes rôles choisis.\nMaintiens Maj en cliquant sur un groupe pour ignorer l'inscription auto.",
        rolesHeader = "Rôles préférés",
        tank = "Tank", healer = "Soigneur", dps = "Dégâts",
        acceptHeader = "Acceptation auto",
        acceptLabel  = "Accepter automatiquement les invitations de groupe",
        acceptDesc   = "Accepte automatiquement l'invitation quand le chef de groupe t'invite après ta candidature.",
        queueHeader  = "Acceptation auto des files",
        queueDesc    = "Accepte automatiquement les files (fenêtre « Prêt ») et valide la vérification de rôle pour les groupes LFG.",
        queueLabel   = "Activer l'acceptation auto des files",
        barHeader = "Barre récapitulative",
        barLabel  = "Afficher la barre M+ sous la fenêtre Donjons & Raids",
        minimapLabel = "Afficher le bouton de la minimap",
        appearHeader = "Apparence",
        iconSize = "Taille des icônes", levelSize = "Taille du niveau de clé", yOffset = "Position verticale", bgAlpha = "Opacité du fond",
        showAbbr = "Afficher l'abréviation du donjon", showScore = "Afficher le score",
        previewLabel = "Aperçu en direct",
        previewDesc  = "La barre s'affiche en aperçu en haut de ce panneau. La position verticale ne s'applique qu'à la vraie fenêtre.",
        reset = "Réinitialiser l'apparence",
        mmLeft = "Clic gauche : ouvrir les réglages", mmRight = "Clic droit : afficher / cacher la barre", mmDrag = "Glisser : déplacer le bouton",
    },
}
local T = setmetatable(SETTINGS_TEXT[GetLocale()] or {}, { __index = SETTINGS_TEXT.enUS })

local bar
local cells = {}

-- Abréviations personnalisées (optionnel) : [mapID] = "ABR"
local OVERRIDES = {}

local SKIP = { ["the"] = true }

local function Abbrev(mapID, name)
    if OVERRIDES[mapID] then return OVERRIDES[mapID] end
    name = name:gsub("[%-:']", " ")
    local letters = {}
    for word in name:gmatch("%S+") do
        if not SKIP[word:lower()] then
            local first = word:match("^[%z\1-\127\194-\244][\128-\191]*")
            if first then letters[#letters + 1] = first:upper() end
        end
    end
    if #letters <= 1 then
        return (name:gsub("%s", ""):sub(1, 3)):upper()
    end
    return table.concat(letters):sub(1, 4)
end

local function ScoreColor(score, overall)
    if score and score > 0 then
        local fn = overall and C_ChallengeMode.GetDungeonScoreRarityColor
                           or C_ChallengeMode.GetSpecificDungeonScoreRarityColor
        if fn then
            local c = fn(score)
            if c then return c.r, c.g, c.b end
        end
        return 1, 1, 1
    end
    return 0.5, 0.5, 0.5
end

local function GetRunInfo(mapID)
    local level, score, overtime, duration = 0, 0, false, nil

    if C_MythicPlus.GetSeasonBestAffixScoreInfoForMap then
        local affixScores, overall = C_MythicPlus.GetSeasonBestAffixScoreInfoForMap(mapID)
        if affixScores then
            for _, info in ipairs(affixScores) do
                if (info.score or 0) >= score and (info.level or 0) > 0 then
                    level    = info.level
                    score    = info.score or 0
                    overtime = info.overTime and true or false
                    duration = info.durationSec
                end
            end
        end
        if overall and overall > score then score = overall end
    end

    if level == 0 and C_MythicPlus.GetSeasonBestForMap then
        local inTime, overTime = C_MythicPlus.GetSeasonBestForMap(mapID)
        local best = inTime or overTime
        if best then
            level    = best.level or 0
            score    = best.dungeonScore or 0
            overtime = (inTime == nil)
            duration = best.durationSec
        end
    end

    return level, score, overtime, duration
end

-- Mise en page (dépend des réglages) + aperçu en direct
local preview = false
local previewAnchor

local function CellHeight()
    local levelSize = Get("levelSize")
    local h = 6 + Get("iconSize") + 3 + levelSize + 4
    if Get("showAbbr") then h = h + 16 end
    if Get("showScore") then h = h + math.max(9, math.floor(levelSize * 0.6)) + 2 end
    return h
end

local function LayoutCell(c)
    local showAbbr, showScore = Get("showAbbr"), Get("showScore")
    local size, levelSize = Get("iconSize"), Get("levelSize")
    c:SetHeight(CellHeight())

    c.abbr:ClearAllPoints()
    c.abbr:SetPoint("TOP", 0, -4)
    c.abbr:SetShown(showAbbr)

    c.icon:ClearAllPoints()
    c.icon:SetSize(size, size)
    if showAbbr then
        c.icon:SetPoint("TOP", c.abbr, "BOTTOM", 0, -2)
    else
        c.icon:SetPoint("TOP", 0, -4)
    end

    c.level:SetFont(STANDARD_TEXT_FONT, levelSize, "OUTLINE")
    c.level:ClearAllPoints()
    c.level:SetPoint("TOP", c.icon, "BOTTOM", 0, -1)

    c.score:SetFont(STANDARD_TEXT_FONT, math.max(9, math.floor(levelSize * 0.6)), "OUTLINE")
    c.score:ClearAllPoints()
    c.score:SetPoint("TOP", c.level, "BOTTOM", 0, 0)
    c.score:SetShown(showScore)
end

local function PositionBar()
    if not bar then return end
    local yo = Get("yOffset")
    bar:ClearAllPoints()
    if preview and previewAnchor then
        bar:SetParent(previewAnchor)
        bar:SetFrameStrata(previewAnchor:GetFrameStrata())
        bar:SetFrameLevel(previewAnchor:GetFrameLevel() + 2)
        bar:SetPoint("TOPLEFT", previewAnchor, "TOPLEFT", 8, -8)
        bar:SetPoint("TOPRIGHT", previewAnchor, "TOPRIGHT", -8, -8)
        bar:Show()
    else
        bar:SetParent(PVEFrame)
        bar:SetFrameStrata(PVEFrame:GetFrameStrata())
        bar:SetPoint("TOPLEFT", PVEFrame, "BOTTOMLEFT", 0, yo)
        bar:SetPoint("TOPRIGHT", PVEFrame, "BOTTOMRIGHT", 0, yo)
        bar:SetShown(MPlusOverviewDB.showBar ~= false)
    end
end

local function ApplyLayout()
    if not bar then return end
    PositionBar()
    for _, c in ipairs(cells) do LayoutCell(c) end
    bar:SetHeight(CellHeight())
    bar.bg:SetColorTexture(0.03, 0.03, 0.05, Get("bgAlpha"))
    if previewAnchor then
        previewAnchor:SetHeight(preview and (CellHeight() + 16) or 1)
        previewAnchor.bg:SetShown(preview and true or false)
    end
end

local function SetPreview(on)
    if preview == on then return end
    preview = on
    if not bar then return end
    ApplyLayout()
    if bar.Refresh then bar:Refresh() end
    ApplyLayout()
end

local function CreateCell(i)
    local c = CreateFrame("Frame", nil, bar)
    c:EnableMouse(true)

    c.abbr = c:CreateFontString(nil, "OVERLAY")
    c.abbr:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
    c.abbr:SetPoint("TOP", 0, -4)
    c.abbr:SetTextColor(1, 0.82, 0)

    c.icon = c:CreateTexture(nil, "ARTWORK")
    c.icon:SetPoint("TOP", c.abbr, "BOTTOM", 0, -2)
    c.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    c.level = c:CreateFontString(nil, "OVERLAY")
    c.level:SetFont(STANDARD_TEXT_FONT, 20, "OUTLINE")
    c.level:SetPoint("TOP", c.icon, "BOTTOM", 0, -1)

    c.score = c:CreateFontString(nil, "OVERLAY")
    c.score:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
    c.score:SetPoint("TOP", c.level, "BOTTOM", 0, 0)

    c:SetScript("OnEnter", function(self)
        if not self.mapID then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine(self.fullName or "", 1, 1, 1)
        if self.runLevel and self.runLevel > 0 then
            local r, g, b = ScoreColor(self.runScore)
            GameTooltip:AddDoubleLine(L.best, "+" .. self.runLevel, 0.8, 0.8, 0.8, r, g, b)
            GameTooltip:AddDoubleLine(L.score, tostring(math.floor(self.runScore + 0.5)), 0.8, 0.8, 0.8, r, g, b)
            if self.runDuration then
                GameTooltip:AddDoubleLine(L.time, SecondsToClock(self.runDuration), 0.8, 0.8, 0.8, 1, 1, 1)
            end
            if self.runOvertime then
                GameTooltip:AddLine(L.overtime, 1, 0.3, 0.3)
            else
                GameTooltip:AddLine(L.timed, 0.3, 1, 0.3)
            end
        else
            GameTooltip:AddLine(L.none, 0.6, 0.6, 0.6)
        end
        GameTooltip:Show()
    end)
    c:SetScript("OnLeave", GameTooltip_Hide)

    LayoutCell(c)
    cells[i] = c
    return c
end

local function BuildBar()
    if bar or not PVEFrame then return end

    bar = CreateFrame("Frame", "MPlusOverviewFrame", PVEFrame)

    bar.bg = bar:CreateTexture(nil, "BACKGROUND")
    bar.bg:SetAllPoints()

    bar:SetScript("OnShow", function() if bar.Refresh then bar:Refresh() end end)
    bar:SetScript("OnSizeChanged", function(self, w)
        if self.Refresh and w ~= self._w then self._w = w; self:Refresh() end
    end)
    ApplyLayout()
end

function MPlusOverview_Refresh()
    if not bar then return end
    bar:Refresh()
end

local function Refresh()
    if not bar then return end

    local maps = C_ChallengeMode.GetMapTable() or {}
    local n = #maps
    local cw = (bar:GetWidth() - LEFT_W) / math.max(n, 1)

    -- Tri : clés dans les temps d'abord (niveau puis score décroissants),
    -- ensuite les clés hors délai, enfin les donjons sans clé
    local list = {}
    for i = 1, n do
        local mapID = maps[i]
        local level, score, overtime, duration = GetRunInfo(mapID)
        local rank = (level > 0 and not overtime) and 1 or (level > 0 and 2 or 3)
        list[i] = { mapID = mapID, level = level, score = score, overtime = overtime, duration = duration, rank = rank, order = i }
    end
    table.sort(list, function(a, b)
        if a.rank ~= b.rank then return a.rank < b.rank end
        if a.level ~= b.level then return a.level > b.level end
        if a.score ~= b.score then return a.score > b.score end
        return a.order < b.order
    end)

    for i = 1, math.max(n, #cells) do
        local c = cells[i] or CreateCell(i)
        local entry = list[i]
        local mapID = entry and entry.mapID
        if mapID then
            local name, _, _, texture, bgTexture = C_ChallengeMode.GetMapUIInfo(mapID)
            local level, score, overtime, duration = entry.level, entry.score, entry.overtime, entry.duration

            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", bar, "TOPLEFT", LEFT_W + (i - 1) * cw, 0)
            c:SetWidth(cw)

            c.mapID, c.fullName = mapID, name
            c.runLevel, c.runScore, c.runOvertime, c.runDuration = level, score, overtime, duration

            c.abbr:SetText(Abbrev(mapID, name or "?"))
            c.icon:SetTexture(texture)

            if level > 0 then
                c.level:SetText(level)
                if overtime then
                    c.level:SetTextColor(0.7, 0.3, 0.3)
                    c.score:SetTextColor(0.7, 0.3, 0.3)
                else
                    c.level:SetTextColor(ScoreColor(score))
                    c.score:SetTextColor(ScoreColor(score))
                end
                c.score:SetText(math.floor(score + 0.5))
            else
                c.level:SetText("-")
                c.level:SetTextColor(0.5, 0.5, 0.5)
                c.score:SetText("")
            end
            c:Show()
        else
            c:Hide()
        end
    end
end

-- Auto-sign : clic sur un groupe = inscription directe avec tes rôles déjà choisis
-- (saute la fenêtre de rôle). Maintiens Maj (Shift) en cliquant pour l'ignorer.
local hooked, autoSigning = false, false

local function ApplyPreferredRoles(dialog)
    local r = MPlusOverviewDB.roles
    if not r or not (r.tank or r.healer or r.dps) then return end
    local canTank, canHeal, canDps = UnitGetAvailableRoles("player")
    local t, h, d = r.tank and canTank, r.healer and canHeal, r.dps and canDps
    if not (t or h or d) then return end
    local function set(btn, v)
        if btn and btn.CheckButton then btn.CheckButton:SetChecked(v and true or false) end
    end
    set(dialog.TankButton, t)
    set(dialog.HealerButton, h)
    set(dialog.DamagerButton, d)
    if LFGListApplicationDialog_UpdateValidState then LFGListApplicationDialog_UpdateValidState(dialog) end
end

local function InstallHooks()
    if hooked then return end
    if not (LFGListSearchEntry_OnClick and LFGListApplicationDialog_Show) then return end
    hooked = true

    hooksecurefunc("LFGListSearchEntry_OnClick", function(self, button)
        if not MPlusOverviewDB.autoSign then return end
        if button ~= "LeftButton" or IsShiftKeyDown() then return end
        local panel = LFGListFrame and LFGListFrame.SearchPanel
        if not panel or not self.resultID then return end
        if LFGListSearchPanelUtil_CanSelectResult and not LFGListSearchPanelUtil_CanSelectResult(self.resultID) then return end
        if panel.selectedResult ~= self.resultID and LFGListSearchPanel_SelectResult then
            LFGListSearchPanel_SelectResult(panel, self.resultID)
        end
        if panel.SignUpButton and panel.SignUpButton:IsEnabled() then
            autoSigning = true
            LFGListSearchPanel_SignUp(panel)
            autoSigning = false
        end
    end)

    hooksecurefunc("LFGListApplicationDialog_Show", function(dialog)
        if not autoSigning then return end
        if dialog then ApplyPreferredRoles(dialog) end
        if dialog and dialog.SignUpButton and dialog.SignUpButton:IsEnabled() then
            dialog.SignUpButton:Click()
        end
    end)
end

local settingsBuilt, categoryID
local SetMinimapShown

local function OpenSettings()
    if Settings and Settings.OpenToCategory and categoryID then
        Settings.OpenToCategory(categoryID)
    end
end

local function BuildSettings()
    if settingsBuilt or not (Settings and Settings.RegisterCanvasLayoutCategory) then return end
    settingsBuilt = true

    local panel = CreateFrame("Frame")
    panel.name = "M+ Overview"

    -- Titre fixe
    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -14)
    title:SetText("M+ Overview")
    local ver
    if C_AddOns and C_AddOns.GetAddOnMetadata then ver = C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version") end
    local sub = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("LEFT", title, "RIGHT", 10, -1)
    sub:SetTextColor(0.6, 0.6, 0.66)
    sub:SetText((ver and ("v" .. ver .. "  ·  ") or "") .. "/mpo")

    -- Zone d'aperçu fixe (la barre s'y affiche pendant que le panneau est ouvert)
    previewAnchor = CreateFrame("Frame", nil, panel)
    previewAnchor:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -44)
    previewAnchor:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -12, -44)
    previewAnchor:SetHeight(1)
    previewAnchor.bg = previewAnchor:CreateTexture(nil, "BACKGROUND")
    previewAnchor.bg:SetAllPoints()
    previewAnchor.bg:SetColorTexture(0.02, 0.02, 0.03, 0.75)
    previewAnchor.bg:Hide()

    local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", previewAnchor, "BOTTOMLEFT", -4, -6)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -30, 8)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(600, 1000)
    scroll:SetScrollChild(content)

    local CARD_X, CARD_W = 4, 588
    local X0 = CARD_X + 18
    local y = -4
    local refreshers, roleChecks = {}, {}
    local card

    -- Cartes (une par section)
    local function BeginCard(text)
        card = { top = y }
        card.border = content:CreateTexture(nil, "BACKGROUND", nil, 0)
        card.border:SetColorTexture(0.35, 0.35, 0.42, 0.55)
        card.bg = content:CreateTexture(nil, "BACKGROUND", nil, 1)
        card.bg:SetColorTexture(0.06, 0.06, 0.08, 0.92)
        local fs = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        fs:SetPoint("TOPLEFT", CARD_X + 14, y - 12)
        fs:SetText(text)
        local line = content:CreateTexture(nil, "ARTWORK")
        line:SetColorTexture(1, 0.82, 0, 0.25)
        line:SetHeight(1)
        line:SetPoint("TOPLEFT", content, "TOPLEFT", CARD_X + 14, y - 34)
        line:SetPoint("TOPRIGHT", content, "TOPLEFT", CARD_X + CARD_W - 14, y - 34)
        y = y - 48
    end

    local function EndCard()
        local h = (card.top - y) + 6
        card.border:SetPoint("TOPLEFT", content, "TOPLEFT", CARD_X, card.top)
        card.border:SetSize(CARD_W, h)
        card.bg:SetPoint("TOPLEFT", content, "TOPLEFT", CARD_X + 1, card.top - 1)
        card.bg:SetSize(CARD_W - 2, h - 2)
        y = card.top - h - 12
    end

    local function SubLabel(text)
        local fs = content:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        fs:SetPoint("TOPLEFT", X0, y)
        fs:SetText(text)
        y = y - 22
    end

    -- Case à cocher (libellé cliquable)
    local function CheckAt(x, rowY, label, get, set)
        local cb = CreateFrame("CheckButton", nil, content, "UICheckButtonTemplate")
        cb:SetSize(26, 26)
        cb:SetPoint("TOPLEFT", x, rowY)
        local txt = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        txt:SetPoint("LEFT", cb, "RIGHT", 4, 0)
        txt:SetText(label)
        cb:SetHitRectInsets(0, -(txt:GetStringWidth() + 6), 0, 0)
        cb:SetScript("OnClick", function(self) set(self:GetChecked() and true or false) end)
        refreshers[#refreshers + 1] = function() cb:SetChecked(get() and true or false) end
        return cb, txt
    end

    local function Check(label, desc, get, set)
        local cb, txt = CheckAt(X0, y, label, get, set)
        y = y - 28
        if desc then
            local d = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            d:SetPoint("TOPLEFT", X0 + 30, y + 2)
            d:SetWidth(CARD_W - 80)
            d:SetJustifyH("LEFT")
            d:SetJustifyV("TOP")
            d:SetTextColor(0.62, 0.62, 0.68)
            d:SetText(desc)
            y = y - math.max(12, d:GetStringHeight()) - 6
        end
        y = y - 8
        return cb, txt
    end

    local function RoleCheck(key, label, idx, x)
        local cb, txt = CheckAt(x, y, label,
            function() return MPlusOverviewDB.roles and MPlusOverviewDB.roles[key] end,
            function(v)
                MPlusOverviewDB.roles = MPlusOverviewDB.roles or {}
                MPlusOverviewDB.roles[key] = v
            end)
        roleChecks[#roleChecks + 1] = { cb = cb, txt = txt, idx = idx }
    end

    local function RefreshBar()
        ApplyLayout()
        if bar and bar.Refresh then bar:Refresh() end
    end

    -- Carte 1 : inscription auto + rôles
    BeginCard(T.signHeader)
    Check(T.signLabel, T.signDesc,
        function() return MPlusOverviewDB.autoSign end,
        function(v) MPlusOverviewDB.autoSign = v end)
    SubLabel(T.rolesHeader)
    RoleCheck("tank",   T.tank,   1, X0)
    RoleCheck("healer", T.healer, 2, X0 + 150)
    RoleCheck("dps",    T.dps,    3, X0 + 300)
    y = y - 36
    EndCard()

    -- Carte 2 : acceptation auto
    BeginCard(T.acceptHeader)
    Check(T.acceptLabel, T.acceptDesc,
        function() return MPlusOverviewDB.autoAccept end,
        function(v) MPlusOverviewDB.autoAccept = v end)
    Check(T.queueLabel, T.queueDesc,
        function() return MPlusOverviewDB.autoQueue end,
        function(v) MPlusOverviewDB.autoQueue = v end)
    EndCard()

    -- Carte 3 : affichage
    BeginCard(T.barHeader)
    Check(T.barLabel, nil,
        function() return MPlusOverviewDB.showBar ~= false end,
        function(v)
            MPlusOverviewDB.showBar = v
            if bar then bar:SetShown(v) end
        end)
    Check(T.minimapLabel, nil,
        function() return not MPlusOverviewDB.minimapHide end,
        function(v)
            MPlusOverviewDB.minimapHide = not v
            if SetMinimapShown then SetMinimapShown(v) end
        end)
    EndCard()

    -- Carte 4 : apparence
    local function Slider(label, key, minV, maxV, step, fmt, x, rowY)
        local name = "MPlusOverviewSlider_" .. key
        local sl = CreateFrame("Slider", name, content, "OptionsSliderTemplate")
        sl:SetPoint("TOPLEFT", x, rowY - 18)
        sl:SetWidth(250)
        sl:SetMinMaxValues(minV, maxV)
        sl:SetValueStep(step)
        if sl.SetObeyStepOnDrag then sl:SetObeyStepOnDrag(true) end
        local text = sl.Text or _G[name .. "Text"]
        local low  = sl.Low  or _G[name .. "Low"]
        local high = sl.High or _G[name .. "High"]
        if low then low:SetText(fmt(minV)) end
        if high then high:SetText(fmt(maxV)) end
        local function upd(v) if text then text:SetText(label .. " : " .. fmt(v)) end end
        sl:SetScript("OnValueChanged", function(self, v)
            if self.silent then return end
            v = math.floor(v / step + 0.5) * step
            MPlusOverviewDB[key] = v
            upd(v)
            RefreshBar()
        end)
        refreshers[#refreshers + 1] = function()
            sl.silent = true
            local v = Get(key)
            sl:SetValue(v)
            upd(v)
            sl.silent = false
        end
    end

    local function fmtInt(v) return string.format("%d", math.floor(v + 0.5)) end
    local function fmtPct(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end

    BeginCard(T.appearHeader)
    Check(T.previewLabel, T.previewDesc,
        function() return MPlusOverviewDB.noPreview ~= true end,
        function(v)
            MPlusOverviewDB.noPreview = not v
            SetPreview(v)
        end)

    local COL2 = 290
    local row = y
    Slider(T.iconSize,  "iconSize",  24, 80, 2, fmtInt, X0 + 10, row)
    Slider(T.levelSize, "levelSize", 12, 36, 1, fmtInt, X0 + 10 + COL2, row)
    y = row - 62
    row = y
    Slider(T.yOffset, "yOffset", -120, 20, 1,  fmtInt, X0 + 10, row)
    Slider(T.bgAlpha, "bgAlpha", 0, 1, 0.05,  fmtPct, X0 + 10 + COL2, row)
    y = row - 62

    CheckAt(X0, y, T.showAbbr,
        function() return Get("showAbbr") end,
        function(v) MPlusOverviewDB.showAbbr = v; RefreshBar() end)
    CheckAt(X0 + COL2, y, T.showScore,
        function() return Get("showScore") end,
        function(v) MPlusOverviewDB.showScore = v; RefreshBar() end)
    y = y - 38

    local resetBtn = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
    resetBtn:SetSize(200, 24)
    resetBtn:SetPoint("TOPLEFT", X0 + 4, y)
    resetBtn:SetText(T.reset)
    resetBtn:SetScript("OnClick", function()
        for k in pairs(DEFAULTS) do MPlusOverviewDB[k] = nil end
        for _, fn in ipairs(refreshers) do fn() end
        RefreshBar()
    end)
    y = y - 34
    EndCard()

    content:SetHeight(-y + 10)

    panel:SetScript("OnShow", function()
        for _, fn in ipairs(refreshers) do fn() end
        SetPreview(MPlusOverviewDB.noPreview ~= true)
        local avail = { UnitGetAvailableRoles("player") }
        for _, rc in ipairs(roleChecks) do
            local ok = avail[rc.idx] and true or false
            rc.cb:SetEnabled(ok)
            if ok then rc.txt:SetTextColor(1, 1, 1) else rc.txt:SetTextColor(0.4, 0.4, 0.4) end
        end
    end)

    panel:SetScript("OnHide", function() SetPreview(false) end)

    local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(category)
    categoryID = category:GetID()
end

-- Bouton de minimap (compatible avec les collecteurs de boutons : nom "LibDBIcon10_...")
local ICON_PATH = "Interface\\Icons\\Achievement_ChallengeMode_Gold"
local mmButton

local function UpdateMinimapPosition()
    if not mmButton then return end
    local angle = math.rad(MPlusOverviewDB.minimapAngle or 215)
    local x, y = math.cos(angle), math.sin(angle)
    local w, h = Minimap:GetWidth() / 2 + 5, Minimap:GetHeight() / 2 + 5
    local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
    if shape == "SQUARE" then
        x = math.max(-1, math.min(1, x * 1.4142))
        y = math.max(-1, math.min(1, y * 1.4142))
    end
    mmButton:ClearAllPoints()
    mmButton:SetPoint("CENTER", Minimap, "CENTER", x * w, y * h)
end

local function ShowTooltip(anchor, side)
    GameTooltip:SetOwner(anchor, side or "ANCHOR_LEFT")
    GameTooltip:AddLine("M+ Overview", 1, 0.82, 0)
    GameTooltip:AddLine(T.mmLeft, 1, 1, 1)
    GameTooltip:AddLine(T.mmRight, 1, 1, 1)
    GameTooltip:AddLine(T.mmDrag, 0.6, 0.6, 0.6)
    GameTooltip:Show()
end

local function BuildMinimapButton()
    if mmButton or not Minimap then return end

    local b = CreateFrame("Button", "LibDBIcon10_MPlusOverview", Minimap)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:SetSize(31, 31)
    b:RegisterForClicks("AnyUp")
    b:RegisterForDrag("LeftButton")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local overlay = b:CreateTexture(nil, "OVERLAY")
    overlay:SetSize(53, 53)
    overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    overlay:SetPoint("TOPLEFT")

    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(20, 20)
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetPoint("TOPLEFT", 7, -5)

    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetSize(17, 17)
    icon:SetTexture(ICON_PATH)
    icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
    icon:SetPoint("TOPLEFT", 7, -6)
    b.icon = icon

    b:SetScript("OnClick", function(_, button)
        if button == "RightButton" then
            if bar then
                bar:SetShown(not bar:IsShown())
            end
        else
            OpenSettings()
        end
    end)
    b:SetScript("OnEnter", function(self) ShowTooltip(self) end)
    b:SetScript("OnLeave", GameTooltip_Hide)

    b:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local px, py = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            px, py = px / scale, py / scale
            MPlusOverviewDB.minimapAngle = math.deg(math.atan2(py - my, px - mx))
            UpdateMinimapPosition()
        end)
        GameTooltip:Hide()
    end)
    b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

    mmButton = b
    UpdateMinimapPosition()
    b:SetShown(not MPlusOverviewDB.minimapHide)
end

SetMinimapShown = function(show)
    if mmButton then mmButton:SetShown(show) end
end

-- Menu des addons (compartiment de la minimap)
function MPlusOverview_OnCompartmentClick()
    OpenSettings()
end
function MPlusOverview_OnCompartmentEnter(_, menuButtonFrame)
    ShowTooltip(menuButtonFrame or UIParent, "ANCHOR_LEFT")
end
function MPlusOverview_OnCompartmentLeave()
    GameTooltip:Hide()
end

local function InitDB()
    local db = MPlusOverviewDB
    if db.showBar == nil then db.showBar = true end
    if db.roles == nil then
        local role
        pcall(function()
            local getSpec = (C_SpecializationInfo and C_SpecializationInfo.GetSpecialization) or GetSpecialization
            local getRole = (C_SpecializationInfo and C_SpecializationInfo.GetSpecializationRole) or GetSpecializationRole
            role = getRole(getSpec())
        end)
        db.roles = { tank = role == "TANK", healer = role == "HEALER", dps = (role == "DAMAGER") or role == nil }
    end
end

local function Setup()
    InstallHooks()
    BuildSettings()
    BuildMinimapButton()
    BuildBar()
    if bar then
        bar.Refresh = Refresh
        if C_MythicPlus.RequestMapInfo then C_MythicPlus.RequestMapInfo() end
        Refresh()
    end
end

-- Auto-accept : accepte automatiquement l'invitation quand le chef de groupe
-- t'invite après ta candidature (groupes prédéfinis / Premade Groups)
local function TryAccept(searchResultID)
    if not MPlusOverviewDB.autoAccept then return end
    local dlg = LFGListInviteDialog
    if dlg and dlg:IsShown() and dlg.AcceptButton and dlg.AcceptButton:IsEnabled() then
        dlg.AcceptButton:Click()
    elseif searchResultID and C_LFGList.AcceptInvite then
        pcall(C_LFGList.AcceptInvite, searchResultID)
    end
end

-- Auto-accept des files LFG/LFR : accepte la fenêtre "Prêt" et la vérification de rôle
local function AcceptQueuePop()
    if not MPlusOverviewDB.autoQueue then return end
    local dlg = LFGDungeonReadyDialog
    local btn = dlg and dlg.enterButton or _G.LFGDungeonReadyDialogEnterDungeonButton
    if btn and btn:IsShown() and btn:IsEnabled() then
        btn:Click()
    elseif AcceptProposal then
        pcall(AcceptProposal)
    end
end

local function AcceptRoleCheck()
    if not MPlusOverviewDB.autoQueue then return end
    if CompleteLFGRoleCheck then pcall(CompleteLFGRoleCheck, true) end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("CHALLENGE_MODE_MAPS_UPDATE")
f:RegisterEvent("CHALLENGE_MODE_COMPLETED")
f:RegisterEvent("MYTHIC_PLUS_CURRENT_AFFIX_UPDATE")
f:RegisterEvent("LFG_LIST_APPLICATION_STATUS_UPDATED")
f:RegisterEvent("LFG_PROPOSAL_SHOW")
f:RegisterEvent("LFG_ROLE_CHECK_SHOW")
f:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "PLAYER_LOGIN" then
        InitDB()
        Setup()
    elseif event == "ADDON_LOADED" then
        if arg1 == "Blizzard_GroupFinder" or arg1 == "Blizzard_ChallengesUI" then Setup() end
    elseif event == "LFG_LIST_APPLICATION_STATUS_UPDATED" then
        -- arg1 = searchResultID, arg2 = nouveau statut
        if arg2 == "invited" and MPlusOverviewDB.autoAccept then
            C_Timer.After(0.3, function() TryAccept(arg1) end)
        end
    elseif event == "LFG_PROPOSAL_SHOW" then
        if MPlusOverviewDB.autoQueue then C_Timer.After(0.5, AcceptQueuePop) end
    elseif event == "LFG_ROLE_CHECK_SHOW" then
        if MPlusOverviewDB.autoQueue then C_Timer.After(0.3, AcceptRoleCheck) end
    elseif bar then
        Refresh()
    end
end)

-- /mpo         : affiche / cache la barre
-- /mpo config  : ouvre les réglages
-- /mpo sign    : active / désactive l'inscription automatique au clic sur un groupe
-- /mpo queue   : active / désactive l'acceptation automatique des files LFG/LFR
-- /mpo auto    : active / désactive l'acceptation automatique des invitations
SLASH_MPLUSOVERVIEW1 = "/mpo"
SlashCmdList["MPLUSOVERVIEW"] = function(msg)
    msg = (msg or ""):lower():match("^%s*(%S*)")
    if msg == "auto" then
        MPlusOverviewDB.autoAccept = not MPlusOverviewDB.autoAccept
        print("|cffffd100M+ Overview|r: " .. (MPlusOverviewDB.autoAccept and L.autoOn or L.autoOff))
    elseif msg == "queue" then
        MPlusOverviewDB.autoQueue = not MPlusOverviewDB.autoQueue
        print("|cffffd100M+ Overview|r: " .. (MPlusOverviewDB.autoQueue and L.queueOn or L.queueOff))
    elseif msg == "config" or msg == "options" then
        OpenSettings()
    elseif msg == "sign" then
        MPlusOverviewDB.autoSign = not MPlusOverviewDB.autoSign
        print("|cffffd100M+ Overview|r: " .. (MPlusOverviewDB.autoSign and L.signOn or L.signOff))
    elseif bar then
        bar:SetShown(not bar:IsShown())
    end
end
