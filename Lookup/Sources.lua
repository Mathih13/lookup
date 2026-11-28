local _, ns = ...

local RANK = {
	panel = 1, addon = 1.5, setting = 2, zone = 3, quest = 4, collection = 5, spell = 6, macro = 7,
	item = 8, progress = 9, slash = 10, people = 11,
}
local GREEN = "|cff3fd13f"

local function label(global, command)
	local s = global and _G[global]
	if type(s) == "string" then return s end
	s = command and _G["BINDING_NAME_" .. command]
	return s and (s:gsub("^Toggle ", "")) or nil
end

local function paint(c, s)
	if not c then return s end
	return ("|cff%02x%02x%02x%s|r"):format(math.floor(c.r * 255), math.floor(c.g * 255), math.floor(c.b * 255), s)
end

local REP_ICON = "Interface/ICONS/INV_SideTab_Reputation2_c60"
local CURRENCY_ICON = "Interface/ICONS/INV_SideTab_Currency_c60"
local PANELS = {
	{ global = "CHARACTER_BUTTON", binding = "TOGGLECHARACTER0", button = "CharacterMicroButton", portrait = true },
	{ global = "REPUTATION", binding = "TOGGLECHARACTER2", button = "CharacterMicroButton", icon = REP_ICON },
	{ global = "CURRENCY", binding = "TOGGLECURRENCY", button = "CharacterMicroButton", icon = CURRENCY_ICON },
	{ binding = "TOGGLECHARACTER4", button = "CharacterMicroButton", pvp = true },
	{ global = "SPELLBOOK_ABILITIES_BUTTON", binding = "TOGGLESPELLBOOK", button = "SpellbookMicroButton", micro = "SpellbookAbilities" },
	{ global = "PLAYERSPELLS_BUTTON", binding = "TOGGLETALENTS", button = "TalentMicroButton", micro = "SpecTalents" },
	{ global = "PROFESSIONS_BUTTON", binding = "TOGGLEPROFESSIONBOOK", button = "ProfessionMicroButton", micro = "Professions" },
	{ global = "LEGACY_BUTTON", binding = "TOGGLELEGACYSYSTEM", button = "LegacyMicroButton", micro = "Legacy" },
	{ global = "QUESTLOG_BUTTON", binding = "TOGGLEQUESTLOG", button = "QuestLogMicroButton", micro = "Questlog" },
	{ global = "WORLD_MAP", binding = "TOGGLEWORLDMAP", micro = "Questlog" },
	{ global = "GUILD_AND_COMMUNITIES", binding = "TOGGLEGUILDTAB", button = "GuildMicroButton", micro = "GuildCommunities" },
	{ global = "DUNGEONS_BUTTON", binding = "TOGGLEGROUPFINDER", button = "LFDMicroButton", micro = "Groupfinder" },
	{ global = "COLLECTIONS", binding = "TOGGLECOLLECTIONS", button = "CollectionsMicroButton", micro = "Collections" },
	{ global = "MOUNTS", binding = "TOGGLECOLLECTIONSMOUNTJOURNAL", button = "CollectionsMicroButton", micro = "Collections" },
	{ global = "PETS", binding = "TOGGLECOLLECTIONSPETJOURNAL", button = "CollectionsMicroButton", micro = "Collections" },
	{ global = "TOYS", binding = "TOGGLECOLLECTIONSTOYBOX", button = "CollectionsMicroButton", micro = "Collections" },
	{ global = "WARDROBE", binding = "TOGGLECOLLECTIONSWARDROBE", button = "CollectionsMicroButton", micro = "Collections" },
	{ global = "FRIENDS", binding = "TOGGLESOCIAL", micro = "GuildCommunities" },
	{ binding = "TOGGLEWHOTAB", micro = "GuildCommunities" },
	{ binding = "TOGGLERAIDTAB", micro = "GuildCommunities" },
	{ global = "BAGSLOTTEXT", binding = "OPENALLBAGS", button = "MainMenuBarBackpackButton" },
	{ global = "MAINMENU_BUTTON", binding = "TOGGLEGAMEMENU", micro = "GameMenu" },
}

local function inPanel(e, open, binding, button, select)
	if open then
		e.call = select
	else
		e.binding, e.button, e.after = binding, button, select
	end
	return e
end

local LEGACY_PAGES = { "LEGACY_REWARD_TRACK_TAB_TOOLTIP", "LEGACY_CHALLENGE_TAB_TOOLTIP", "LEGACY_TREE_TAB_TOOLTIP" }

local function legacyTab(text)
	for _, tab in ipairs(LegacySystemFrame and LegacySystemFrame.Tabs or {}) do
		if tab.tooltipText == text then return tab end
	end
end

local function selectLegacyPage(text)
	local tab = LegacySystemFrame and LegacySystemFrame:IsShown() and legacyTab(text)
	if tab then EventRegistry:TriggerEvent("Legacy.SelectPage", tab:GetID()) end
end

ns.provide("panels", RANK.panel, function(add)
	local pvpIcon = "Interface/ICONS/INV_SideTab_Honor_" .. (UnitFactionGroup("player") or "Alliance") .. "_c60"
	for _, p in ipairs(PANELS) do
		local name = label(p.global, p.binding)
		if name and _G["BINDING_NAME_" .. p.binding] then
			local e = { name = name, cat = "Panel", key = "panel:" .. p.binding, binding = p.binding, button = p.button,
				icon = p.pvp and pvpIcon or p.icon or 133633, portrait = p.portrait and "player" or nil,
				atlas = p.micro and "UI-HUD-MicroMenu-" .. p.micro .. "-Up" or nil }
			if p.binding == "TOGGLECURRENCY" and C_CurrencyInfo.GetCurrencyListSize() <= 0 then
				e.binding, e.button = nil, nil
				e.value, e.action = "|cff808080None yet|r", "No currencies yet"
				e.call = function() print("Lookup: this character has no currencies yet.") end
			end
			add(e)
		end
	end
	local modeTabs = CharacterFrame and CharacterFrame.ModeTabs
	local characterOpen = CharacterFrame and CharacterFrame:IsShown()
	for _, key in ipairs({ "SkillsTab", "StatisticsTab" }) do
		local tab = modeTabs and modeTabs[key]
		if tab and tab:IsShown() and type(tab.tooltipText) == "string" then
			add(inPanel({ name = tab.tooltipText, cat = "Panel", key = "panel:" .. key, icon = tab.iconTexture or 133633 },
				characterOpen, "TOGGLECHARACTER2", "CharacterMicroButton", function()
					if CharacterFrame:IsShown() and tab:IsShown() then CharacterFrame:OnModeTabClicked(tab) end
				end))
		end
	end
	if _G["BINDING_NAME_TOGGLELEGACYSYSTEM"] then
		local legacyOpen = LegacySystemFrame and LegacySystemFrame:IsShown()
		for _, global in ipairs(LEGACY_PAGES) do
			local text = _G[global]
			if type(text) == "string" then
				local tab = legacyTab(text)
				add(inPanel({ name = text, cat = "Panel", key = "panel:" .. global, icon = tab and tab.iconTexture,
					atlas = not (tab and tab.iconTexture) and "UI-HUD-MicroMenu-Legacy-Up" or nil },
					legacyOpen, "TOGGLELEGACYSYSTEM", "LegacyMicroButton", function() selectLegacyPage(text) end))
			end
		end
	end
	add({ name = MACROS or "Macros", cat = "Panel", key = "panel:macros",
		icon = 136377, line = "/macro" })
	local stopwatch, editMode = _G["SLASH_STOPWATCH1"], _G["SLASH_EDITMODE1"]
	for _, p in ipairs({
		{ global = "CALENDAR", name = "Calendar", line = _G["GameTimeFrame"] and "/click GameTimeFrame",
			atlas = "ui-hud-calendar-1-up" },
		{ global = "STOPWATCH_TITLE", name = "Stopwatch", line = type(stopwatch) == "string" and stopwatch,
			icon = "Interface/Icons/INV_Misc_PocketWatch_01" },
		{ global = "TIMEMANAGER_TITLE", name = "Clock", line = _G["TimeManagerClockButton"] and "/click TimeManagerClockButton",
			icon = "Interface/Icons/INV_Misc_PocketWatch_02" },
		{ global = "HUD_EDIT_MODE_MENU", name = "Edit Mode", line = type(editMode) == "string" and editMode,
			icon = "Interface/Icons/INV_Misc_Wrench_01" },
	}) do
		if p.line then
			local name = _G[p.global]
			add({ name = type(name) == "string" and name or p.name, cat = "Panel", key = "panel:" .. p.name:lower(),
				icon = p.icon, atlas = p.atlas, action = "Open", line = p.line })
		end
	end
	add({ name = SETTINGS or "Settings", cat = "Panel", key = "panel:settings",
		atlas = "UI-HUD-MicroMenu-GameMenu-Up", call = function() Settings.OpenToCategory() end })
	add({ name = KEY_BINDINGS or "Key Bindings", cat = "Panel", key = "panel:keybindings",
		atlas = "UI-HUD-MicroMenu-GameMenu-Up",
		call = function() Settings.OpenToCategory(Settings.KEYBINDINGS_CATEGORY_ID) end })
end)

local function toggle(add, name, sub, key, get, set)
	add({
		name = name, cat = "Setting", sub = sub, key = key, icon = 136243,
		toggle = { get = get, set = set },
		action = function() return get() and "Turn off" or "Turn on" end,
	})
end

local CVAR_FALLBACKS = { { cvar = "damageMeterEnabled", name = "Damage Meter" } }

local function addSetting(add, category, path, initializer)
	local setting = initializer.GetSetting and initializer:GetSetting()
	local name = initializer.GetName and initializer:GetName()
	if not setting or type(name) ~= "string" or name == "" then return end
	local variable = setting:GetVariable()
	local categoryID = category:GetID()
	if setting:GetVariableType() == "boolean" then
		toggle(add, name, path, "setting:" .. variable,
			function() return setting:GetValue() end,
			function(v) setting:SetValue(v, true) end)
	else
		add({
			name = name, cat = "Setting", sub = path, key = "setting:" .. variable,
			icon = 136243, action = "Open settings",
			call = function() Settings.OpenToCategory(categoryID, name) end,
		})
	end
end

local function walkCategory(add, category, parentName)
	local target = category.redirectCategory or category
	local id = target:GetID()
	local name = category:GetName()
	local path = parentName and parentName .. " > " .. name or name
	add({ name = name, cat = "Settings", sub = parentName, key = "settings:" .. tostring(id),
		icon = 136243, action = "Open settings", call = function() Settings.OpenToCategory(id) end })
	local layout = SettingsPanel:GetLayout(category)
	if layout and layout:IsVerticalLayout() then
		for _, initializer in layout:EnumerateInitializers() do
			if not initializer:IsSearchIgnoredInLayout(layout) and initializer:ShouldShow() then
				addSetting(add, target, path, initializer)
			end
		end
	end
end

local function trackingIndex(name)
	for i = 1, C_Minimap.GetNumTrackingTypes() do
		local t = C_Minimap.GetTrackingInfo(i)
		if t and t.name == name then return i, t end
	end
end

ns.provide("tracking", RANK.setting, function(add)
	local setTracking = MinimapUtil and MinimapUtil.SetTrackingFilterByFilterIndex or C_Minimap.SetTracking
	local sub = type(_G["TRACKING"]) == "string" and _G["TRACKING"] or "Tracking"
	for i = 1, C_Minimap.GetNumTrackingTypes() do
		local t = C_Minimap.GetTrackingInfo(i)
		if t and type(t.name) == "string" and t.name ~= "" then
			local name = t.name
			local function get()
				local _, now = trackingIndex(name)
				return now ~= nil and now.active == true
			end
			add({
				name = name, cat = "Tracking", key = "tracking:" .. (t.spellID or name), icon = t.texture,
				toggle = { get = get, set = function(on)
					local index = trackingIndex(name)
					if index then setTracking(index, on) end
				end },
				action = function() return get() and "Stop tracking" or "Track" end,
			})
		end
	end
	if C_Minimap.GetNumTrackingTypes() > 0 and type(_G["UNCHECK_ALL"]) == "string" then
		add({ name = sub .. ": " .. _G["UNCHECK_ALL"], cat = "Tracking", key = "tracking:none", icon = 136243,
			action = "Stop all tracking", call = function() C_Minimap.ClearAllTracking() end })
	end
end)

ns.provide("settings", RANK.setting, function(add)
	local added = {}
	local function addAndNote(e)
		added[e.key] = true
		add(e)
	end
	for _, category in ipairs(SettingsPanel:GetAllCategories()) do
		walkCategory(addAndNote, category)
		for _, sub in ipairs(category:GetSubcategories()) do walkCategory(addAndNote, sub, category:GetName()) end
	end
	for _, f in ipairs(CVAR_FALLBACKS) do
		local key = "setting:" .. f.cvar
		if not added[key] and C_CVar.GetCVar(f.cvar) then
			ns.log("settings: no Settings entry for", f.cvar, "- using the CVar")
			toggle(add, f.name, nil, key,
				function() return C_CVar.GetCVarBool(f.cvar) end,
				function(v) C_CVar.SetCVar(f.cvar, v and "1" or "0") end)
		end
	end
end, { "ADDON_LOADED" })

ns.provide("bindings", RANK.setting, function(add)
	for _, b in ipairs(ns.discover.bindings()) do
		local key = "binding:" .. b.command
		if b.title and not b.command:find("^CLICK ") then
			add({ name = b.name, cat = "Key binding", sub = b.header or b.title, key = key, icon = 136243,
				binding = b.command, action = "Run" })
		else
			add({ name = b.name, cat = "Key binding", sub = b.header, key = key, icon = 136243, shortcut = b.command,
				value = not b.bound and "Not bound" or nil, action = "Open key bindings",
				call = function() Settings.OpenToCategory(Settings.KEYBINDINGS_CATEGORY_ID) end })
		end
	end
end, { "ADDON_LOADED", "UPDATE_BINDINGS" })

local MAP_KIND = { [Enum.UIMapType.Continent] = "Continent", [Enum.UIMapType.Zone] = "Zone",
	[Enum.UIMapType.Dungeon] = "Dungeon" }

local mapNames = {}
ns.provide("zones", RANK.zone, function(add)
	local seen = {}
	local maps = C_Map.GetMapChildrenInfo(C_Map.GetFallbackWorldMapID(), nil, true) or {}
	for _, m in ipairs(maps) do mapNames[m.mapID] = m.name end
	for _, m in ipairs(maps) do
		local kind = MAP_KIND[m.mapType]
		if kind and bit.band(m.flags or 0, Enum.UIMapFlag.IsCityMap) ~= 0 then kind = "City" end
		if kind and not seen[m.name .. kind] then
			seen[m.name .. kind] = true
			local mapID = m.mapID
			local low, high = C_Map.GetMapLevels(mapID)
			local levels
			if low and low > 0 then levels = low == high and "Lvl " .. low or "Lvl " .. low .. "-" .. high end
			add({ name = m.name, cat = kind, sub = mapNames[m.parentMapID], key = "zone:" .. mapID,
				icon = 137176, value = levels, action = "Open map",
				call = function() OpenWorldMap(mapID) end })
		end
	end
end, {})

local function questProgress(questID)
	if C_QuestLog.IsComplete(questID) then return GREEN .. "Complete|r" end
	local objectives = C_QuestLog.GetQuestObjectives(questID) or {}
	if #objectives == 0 then return nil end
	local done = 0
	for _, o in ipairs(objectives) do
		if o.finished then done = done + 1 end
	end
	return done .. "/" .. #objectives
end

ns.provide("quests", RANK.quest, function(add)
	local perMap, header = {}, nil
	for i = 1, C_QuestLog.GetNumQuestLogEntries() do
		local q = C_QuestLog.GetInfo(i)
		if q and q.isHeader then
			header = q.title
		elseif q and not q.isHidden then
			local questID = q.questID
			local sub = paint(GetQuestDifficultyColor(q.level), "Lvl " .. q.level)
			if header then sub = sub .. " · " .. header end
			add({ name = q.title, cat = "Quest", sub = sub, key = "quest:" .. questID,
				atlas = C_QuestLog.IsComplete(questID) and "QuestTurnin" or "Quest-In-Progress-Icon-yellow",
				value = function() return questProgress(questID) end, action = "Show in quest log",
				call = function() QuestMapFrame_OpenToQuestDetails(questID) end })
			---@diagnostic disable-next-line: redundant-parameter -- the annotation lacks the questID parameter
			local mapID = GetQuestUiMapID(questID)
			if mapID and mapID > 0 then perMap[mapID] = (perMap[mapID] or 0) + 1 end
		end
	end
	for mapID, n in pairs(perMap) do
		local info = mapNames[mapID] and { name = mapNames[mapID] } or C_Map.GetMapInfo(mapID)
		if info then
			add({ name = "Quests in " .. info.name, cat = "Quests", value = tostring(n),
				key = "questzone:" .. mapID, icon = 136797, shortcut = "TOGGLEQUESTLOG", action = "Open quest log",
				call = function() OpenQuestLog(mapID) end })
		end
	end
end, { "QUEST_LOG_UPDATE" })

local function slash(command, english)
	local localized = _G["SLASH_" .. command .. "1"]
	return type(localized) == "string" and localized or english
end

local function mountActive(id)
	local _, _, _, active = C_MountJournal.GetMountInfoByID(id)
	return active
end

ns.provide("collections", RANK.collection, function(add)
	for _, id in ipairs(C_MountJournal.GetMountIDs()) do
		local name, spellID, icon, _, _, _, _, _, _, hidden, collected = C_MountJournal.GetMountInfoByID(id)
		if collected and not hidden then
			add({ name = name, cat = "Mount", key = "mount:" .. id, icon = icon,
				action = function() return mountActive(id) and "Dismount" or "Mount" end,
				line = "/cast " .. (C_Spell.GetSpellName(spellID) or name),
				alt = { action = "Show in mount journal", call = function()
					SetCollectionsJournalShown(true, COLLECTIONS_JOURNAL_TAB_INDEX_MOUNTS)
					MountJournal_SelectByMountID(id)
				end },
				tooltip = function(tip) tip:SetMountBySpellID(spellID) end,
				drag = function() C_Spell.PickupSpell(spellID) end })
		end
	end
	local summonPet = slash("SUMMON_BATTLE_PET", "/summonpet")
	for i = 1, (C_PetJournal.GetNumPets()) do
		local petID, _, owned, customName, level, _, _, speciesName, icon = C_PetJournal.GetPetInfoByIndex(i)
		if petID and owned then
			local journal = { action = "Show in pet journal", call = function()
				SetCollectionsJournalShown(true, COLLECTIONS_JOURNAL_TAB_INDEX_PETS)
				PetJournal_SelectPet(PetJournal, petID)
			end }
			local e = { name = customName or speciesName, cat = "Pet", sub = customName and speciesName or nil,
				key = "pet:" .. petID, icon = icon, value = level and "Lvl " .. level or nil,
				drag = function() C_PetJournal.PickupPet(petID) end }
			if C_PetJournal.PetIsSummonable(petID) then
				e.action = function() return petID == C_PetJournal.GetSummonedPetGUID() and "Dismiss" or "Summon" end
				e.line, e.alt = summonPet .. " " .. petID, journal
			else
				e.action, e.call = journal.action, journal.call
			end
			add(e)
		end
	end
	local useToy = slash("USE_TOY", "/usetoy")
	for i = 1, C_ToyBox.GetNumToys() do
		local itemID = C_ToyBox.GetToyFromIndex(i)
		if itemID and itemID > 0 and PlayerHasToy(itemID) then
			local _, name, icon = C_ToyBox.GetToyInfo(itemID)
			if name then
				add({ name = name, cat = "Toy", key = "toy:" .. itemID, icon = icon,
					action = "Use", line = useToy .. " " .. name,
					alt = { action = "Show in toy box", call = function() ToggleToyCollection(itemID) end },
					tooltip = function(tip) tip:SetToyByItemID(itemID) end,
					drag = function() C_ToyBox.PickupToyBoxItem(itemID) end })
			end
		end
	end
end, { "NEW_MOUNT_ADDED", "COMPANION_LEARNED", "COMPANION_UNLEARNED", "PET_JOURNAL_LIST_UPDATE",
	"NEW_PET_ADDED", "NEW_TOY_ADDED", "TOYS_UPDATED" })

local function spellTab(skillLine)
	local book = PlayerSpellsFrame and PlayerSpellsFrame.SpellBookFrame
	for _, category in ipairs(book and book.categoryMixins or {}) do
		if category.skillLineIndex == skillLine then
			return book.CategoryTabSystem:GetTabButton(category:GetTabID())
		end
	end
end

ns.provide("spells", RANK.spell, function(add)
	local bank = Enum.SpellBookSpellBank.Player
	local best, order = {}, {}
	for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
		local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
		if info and not info.shouldHide then
			for slot = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
				local s = C_SpellBook.GetSpellBookItemInfo(slot, bank)
				if s and s.spellID and s.itemType ~= Enum.SpellBookItemType.FutureSpell and not s.isOffSpec then
					local rank = tonumber(s.subName and s.subName:match("%d+")) or 0
					local old = best[s.name]
					if not old then order[#order + 1] = s.name end
					if not old or rank > old.rankNumber then
						best[s.name] = { s = s, slot = slot, line = line, lineName = info.name, rankNumber = rank }
					end
				end
			end
		end
	end
	for _, name in ipairs(order) do
		local b = best[name]
		local s, slot, line = b.s, b.slot, b.line
		local rankText = s.subName ~= "" and s.subName or nil
		local book = { action = "Open spellbook", binding = "TOGGLESPELLBOOK", button = "SpellbookMicroButton",
			tab = function() return spellTab(line) end }
		local e = { name = name, cat = s.isPassive and "Passive" or "Spell", sub = b.lineName,
			key = "spell:" .. name, icon = s.iconID, value = rankText,
			tooltip = function(tip) tip:SetSpellByID(s.spellID) end,
			dragHint = rankText and rankText .. " to your bars",
			drag = not s.isPassive and function() C_SpellBook.PickupSpellBookItem(slot, bank) end or nil }
		if s.isPassive then
			for k, v in pairs(book) do e[k] = v end
		else
			e.line, e.action, e.alt = "/cast " .. name, "Cast", book
		end
		add(e)
	end
end, { "SPELLS_CHANGED" })

ns.provide("macros", RANK.macro, function(add)
	local account, character = GetNumMacros()
	local base = Constants.MacroConsts.MAX_ACCOUNT_MACROS
	local function addMacro(index, tab, tabIndex)
		local name, icon = GetMacroInfo(index)
		if not name then return end
		add({ name = name, cat = "Macro", sub = tab == 1 and "Account" or "Character",
			key = "macro:" .. name, icon = icon, action = "Run", macro = index,
			alt = { action = "Edit", line = "/macro", after = function()
				if MacroFrame and MacroFrame:IsShown() then
					MacroFrame:ChangeTab(tab)
					MacroFrame:SelectMacro(tabIndex, true)
				end
			end },
			drag = function() PickupMacro(index) end })
	end
	for i = 1, account do addMacro(i, 1, i) end
	for i = 1, character do addMacro(base + i, 2, i) end
end, { "UPDATE_MACROS" })

local bagSearchSet = false
for _, name in ipairs({ "ContainerFrameCombinedBags", "ContainerFrame1" }) do
	local bagFrame = _G[name]
	if bagFrame then
		bagFrame:HookScript("OnHide", function()
			if bagSearchSet then
				bagSearchSet = false
				C_Container.SetItemSearch("")
			end
		end)
	end
end

local function qualityColor(quality)
	local r, g, b = C_Item.GetItemQualityColor(quality)
	return { r, g, b }
end

ns.provide("items", RANK.item, function(add)
	local seen = {}
	for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or 5 do
		for slot = 1, C_Container.GetContainerNumSlots(bag) do
			local info = C_Container.GetContainerItemInfo(bag, slot)
			local name = info and info.hyperlink and info.hyperlink:match("%[(.-)%]")
			if name and not seen[info.itemID] then
				seen[info.itemID] = true
				local n = C_Item.GetItemCount(info.itemID)
				local alt
				if C_Item.GetItemSpell(info.itemID) then
					alt = { line = "/use item:" .. info.itemID, action = "Use" }
				elseif C_Item.IsEquippableItem(info.itemID) then
					alt = { line = "/equip item:" .. info.itemID, action = "Equip" }
				end
				add({ name = name, cat = "Item", key = "item:" .. info.itemID, alt = alt,
					color = info.quality and qualityColor(info.quality),
					tooltip = function(tip) tip:SetBagItem(bag, slot) end,
					icon = info.iconFileID, value = n > 1 and "×" .. n or nil, action = "Show in bags",
					binding = "OPENALLBAGS", button = "MainMenuBarBackpackButton",
					after = function()
						C_Container.SetItemSearch(name)
						bagSearchSet = true
					end,
					drag = function() C_Container.PickupContainerItem(bag, slot) end })
			end
		end
	end
end, { "BAG_UPDATE_DELAYED", "GET_ITEM_INFO_RECEIVED" })

ns.provide("equipment sets", RANK.item, function(add)
	local equipSet = slash("EQUIP_SET", "/equipset")
	local manager = { action = "Open equipment manager", binding = "TOGGLECHARACTER0",
		button = "CharacterMicroButton", tab = function() return _G["PaperDollSidebarTab2"] end }
	for _, id in ipairs(C_EquipmentSet.GetEquipmentSetIDs()) do
		local name, icon = C_EquipmentSet.GetEquipmentSetInfo(id)
		if name then
			add({ name = name, cat = "Equipment set", key = "equipmentset:" .. name, icon = icon,
				value = function() return select(4, C_EquipmentSet.GetEquipmentSetInfo(id)) and "Equipped" or nil end,
				action = "Equip",
				line = equipSet .. " " .. name, alt = manager,
				tooltip = function(tip) tip:SetEquipmentSet(id) end,
				drag = function() C_EquipmentSet.PickupEquipmentSet(id) end })
		end
	end
end, { "EQUIPMENT_SETS_CHANGED" })

local SPEC_GROUPS = {
	{ global = "DUAL_SPEC_PRIMARY", english = "Primary Specialization" },
	{ global = "DUAL_SPEC_SECONDARY", english = "Secondary Specialization" },
}

ns.provide("specializations", RANK.spell, function(add)
	if (GetNumSpecGroups(false) or 0) < 2 then return end
	local talents = { action = "Open talents", binding = "TOGGLETALENTS", button = "TalentMicroButton" }
	local word = label("SPECIALIZATION") or "Specialization"
	for index, group in ipairs(SPEC_GROUPS) do
		local short = label(group.global)
		local name = short and short .. " " .. word or group.english
		add({ name = name, cat = "Specialization", key = "specgroup:" .. index,
			icon = "Interface/ICONS/Ability_Marksmanship",
			value = function() return C_SpecializationInfo.GetActiveSpecGroup() == index and "Active" or nil end,
			action = "Activate",
			call = function() C_SpecializationInfo.SetActiveSpecGroup(index) end,
			alt = talents })
	end
end, { "ACTIVE_TALENT_GROUP_CHANGED", "PLAYER_TALENT_UPDATE" })

ns.provide("currencies", RANK.progress, function(add)
	for i = 1, C_CurrencyInfo.GetCurrencyListSize() do
		local c = C_CurrencyInfo.GetCurrencyListInfo(i)
		if c and not c.isHeader and c.name then
			add({ name = c.name, cat = "Currency", key = "currency:" .. (c.currencyID or c.name),
				icon = c.iconFileID or CURRENCY_ICON, value = c.quantity and "|cffffffff" .. c.quantity .. "|r",
				action = "Open currency", binding = "TOGGLECURRENCY", button = "CharacterMicroButton",
				tooltip = c.currencyID and function(tip) tip:SetCurrencyByID(c.currencyID) end })
		end
	end
end, { "CURRENCY_DISPLAY_UPDATE" })

ns.provide("reputations", RANK.progress, function(add)
	for i = 1, C_Reputation.GetNumFactions() do
		local f = C_Reputation.GetFactionDataByIndex(i)
		if f and f.name and (not f.isHeader or f.isHeaderWithRep) then
			local standing = f.reaction and _G["FACTION_STANDING_LABEL" .. f.reaction]
			add({ name = f.name, cat = "Reputation", key = "rep:" .. f.factionID,
				icon = REP_ICON, value = type(standing) == "string" and paint(FACTION_BAR_COLORS[f.reaction], standing) or nil,
				action = "Open reputation", binding = "TOGGLECHARACTER2", button = "CharacterMicroButton" })
		end
	end
end, { "UPDATE_FACTION" })

local function selectChallenge(id)
	local frame = LegacySystemFrame
	if not (frame and frame:IsShown()) then return end
	selectLegacyPage(_G["LEGACY_CHALLENGE_TAB_TOOLTIP"])
	local find = AchievementFrame_FindDisplayedAchievement
	frame:SelectChallenge(find and find(id) or id)
end

ns.provide("legacy", RANK.progress, function(add)
	local open = LegacySystemFrame and LegacySystemFrame:IsShown()
	for _, category in ipairs(GetCategoryList() or {}) do
		for i = 1, GetCategoryNumAchievements(category) do
			local id, name, _, completed, _, _, _, _, _, icon = GetAchievementInfo(category, i)
			if id then
				add(inPanel({ name = name, cat = "Legacy Challenge", key = "ach:" .. id, icon = icon,
					value = completed and GREEN .. "Complete|r" or nil, action = "Open challenge" },
					open, "TOGGLELEGACYSYSTEM", "LegacyMicroButton", function() selectChallenge(id) end))
			end
		end
	end
end)

ns.provide("commands", RANK.slash, function(add)
	for _, r in ipairs(ns.discover.slash()) do
		local also = #r.aliases > 0 and "also " .. table.concat(r.aliases, ", ") or nil
		add({
			name = r.command, cat = "Command", sub = r.title and (also and r.title .. " · " .. also or r.title) or also,
			key = "slash:" .. r.command, slash = r.command, aliases = r.aliases, addon = r.title,
			icon = r.icon or (r.folder and 136243 or "Interface/Icons/UI_Chat"), atlas = r.atlas,
			action = "Run " .. r.command, line = r.command,
		})
	end
end, { "ADDON_LOADED" })

local launcherAnchor
local function anchorFor(name)
	local button = ns.discover.minimapButton(name)
	if button and button:IsVisible() then return button end
	if not launcherAnchor then
		launcherAnchor = CreateFrame("Frame", nil, UIParent)
		launcherAnchor:SetSize(1, 1)
		launcherAnchor:SetPoint("TOP", LookupFrame, "TOP")
	end
	return launcherAnchor
end

ns.provide("launchers", RANK.addon, function(add)
	for _, r in ipairs(ns.discover.launchers()) do
		add({ name = r.label, cat = "Addon", sub = r.title ~= r.label and r.title or nil, key = "ldb:" .. r.name,
			icon = r.icon or 136243, atlas = r.atlas, action = "Open",
			call = function() r.onClick(anchorFor(r.name), "LeftButton") end })
	end
end)

local classFiles
local function classFile(localized)
	if not classFiles then
		classFiles = {}
		for _, names in ipairs({ LOCALIZED_CLASS_NAMES_MALE or {}, LOCALIZED_CLASS_NAMES_FEMALE or {} }) do
			for file, name in pairs(names) do classFiles[name] = file end
		end
	end
	return localized and classFiles[localized]
end

local function who(level, className, file, area)
	local s = className and paint(file and RAID_CLASS_COLORS[file], className) or ""
	if level and level > 0 then s = level .. " " .. s end
	if area and area ~= "" then s = s .. " · " .. area end
	return s ~= "" and s or nil
end

local function whisper(add, name, key, cat, sub, file, send)
	add({ name = name, cat = cat, sub = sub, key = key,
		icon = not file and 132200 or nil, atlas = file and "groupfinder-icon-class-" .. file:lower(),
		action = "Whisper", call = send })
end

ns.provide("people", RANK.people, function(add)
	for i = 1, C_FriendList.GetNumFriends() do
		local f = C_FriendList.GetFriendInfoByIndex(i)
		if f and f.connected and f.name then
			local name, file = f.name, classFile(f.className)
			whisper(add, name, "friend:" .. name, "Friend", who(f.level, f.className, file, f.area), file,
				function() ChatFrameUtil.SendTell(name) end)
		end
	end
	for i = 1, BNGetNumFriends() do
		local a = C_BattleNet.GetFriendAccountInfo(i)
		if a and a.accountName and not issecretvalue(a.accountName) and a.gameAccountInfo.isOnline then
			local account = a.accountName
			whisper(add, account, "bnet:" .. a.battleTag, "Friend", "Battle.net", nil,
				function() ChatFrameUtil.SendBNetTell(account) end)
		end
	end
	if IsInGuild() then
		C_GuildInfo.GuildRoster()
		for i = 1, GetNumGuildMembers() do
			local full, _, _, level, className, zone, _, _, online, _, file = GetGuildRosterInfo(i)
			if full and online then
				whisper(add, Ambiguate(full, "guild"), "guild:" .. full, "Guild", who(level, className, file, zone), file,
					function() ChatFrameUtil.SendTell(full) end)
			end
		end
	end
end)
