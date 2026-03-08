--[[
    MouseOver - Create mouseover macros for spells
    Usage:
        /mo                    - Show help
        /mo ui                 - Open graphical interface
        /mo create SpellName   - Create mouseover macro (friendly/heal)
        /mo create harm SpellName - Create mouseover macro (hostile/damage)
        /mo create 2061        - Create by spell ID
        /mo createall          - Create for healing spells only (heals, HoTs, defensives, cleanses, max 15)
]]

local ADDON_NAME = "MouseOver"
local MAX_MACRO_NAME = 16
local MAX_CREATEALL = 15
local MAX_ACCOUNT_MACROS = 120
local MAX_CHAR_MACROS = 18

local function Print(msg)
	print("|cff00ff00" .. ADDON_NAME .. "|r: " .. msg)
end

local function PrintError(msg)
	print("|cffff0000" .. ADDON_NAME .. "|r: " .. msg)
end

local function IsInCombat()
	return UnitAffectingCombat("player")
end

local function HasMacroSlots(perCharacter)
	local numGlobal, numPerChar = GetNumMacros()
	if perCharacter then
		return numPerChar < MAX_CHAR_MACROS
	else
		return numGlobal < MAX_ACCOUNT_MACROS
	end
end

local function FindMacroByName(name)
	local numGlobal, numPerChar = GetNumMacros()
	for i = 1, numGlobal do
		local macroName = GetMacroInfo(i)
		if macroName == name then
			return i, false -- account macro
		end
	end
	-- Character macros use fixed indices 121-138 in Retail (account = 1-120)
	for i = 1, numPerChar do
		local idx = MAX_ACCOUNT_MACROS + i
		local macroName = GetMacroInfo(idx)
		if macroName == name then
			return idx, true -- char macro
		end
	end
	return nil, nil
end

local function CreateMacroName(spellName)
	local suffix = " MO"
	local maxBase = MAX_MACRO_NAME - #suffix
	if #spellName > maxBase then
		return spellName:sub(1, maxBase) .. suffix
	end
	return spellName .. suffix
end

local function CreateMouseoverMacro(spellName, spellID, iconID, useHarm)
	local macroName = CreateMacroName(spellName)
	local conditions
	if useHarm then
		conditions = "[@mouseover,harm,nodead][@target,harm,nodead]"
	else
		conditions = "[@mouseover,help,nodead][@target,help,nodead][@player]"
	end
	-- /cast only accepts spell names, not spell IDs
	local body = "#showtooltip " .. spellName .. "\n/cast " .. conditions .. " " .. spellName

	local existingIndex, isPerChar = FindMacroByName(macroName)
	if existingIndex then
		EditMacro(existingIndex, nil, iconID or "INV_Misc_QuestionMark", body)
		return true, true -- created, was update
	else
		if not HasMacroSlots(true) then
			return false, false, "No per-character macro slots available (max " .. MAX_CHAR_MACROS .. ")."
		end
		CreateMacro(macroName, iconID or "INV_Misc_QuestionMark", body, true)
		return true, false -- created, was new
	end
end

local function GetSpellInfoByNameOrID(input)
	local spellID = tonumber(input)
	if spellID then
		local info = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(spellID)
		if info and info.name then
			return info.name, spellID, info.iconID
		end
		-- Fallback for older clients
		local name, _, icon = GetSpellInfo(spellID)
		if name then
			return name, spellID, icon
		end
		return nil, nil, nil
	end

	-- Search spellbook by name
	if not C_SpellBook or not C_SpellBook.GetNumSpellBookSkillLines then
		return nil, nil, nil
	end

	local searchName = input:lower()
	for i = 1, C_SpellBook.GetNumSpellBookSkillLines() do
		local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(i)
		if skillLineInfo then
			for j = skillLineInfo.itemIndexOffset + 1, skillLineInfo.itemIndexOffset + skillLineInfo.numSpellBookItems do
				local info = C_SpellBook.GetSpellBookItemInfo(j, Enum.SpellBookSpellBank.Player)
				if
					info
					and (
						info.itemType == Enum.SpellBookItemType.Spell
						or info.itemType == Enum.SpellBookItemType.FutureSpell
					)
				then
					if info.name and info.name:lower():find(searchName, 1, true) then
						local sid = info.spellID or info.actionID
						return info.name, sid, info.iconID
					end
				end
			end
		end
	end
	return nil, nil, nil
end

-- Spell IDs for heals, HoTs, defensives, cleanses that may not have "Healing"/"Defensive"/"Dispel" subtext
local HEALING_SPELL_IDS = {
	[17] = true, -- Power Word: Shield (Priest)
	[139] = true, -- Renew (Priest)
	[527] = true, -- Purify (Priest)
	[2060] = true, -- Heal (Priest)
	[2061] = true, -- Flash Heal (Priest)
	[4987] = true, -- Cleanse (Paladin)
	[774] = true, -- Rejuvenation (Druid)
	[8936] = true, -- Regrowth (Druid)
	[102342] = true, -- Ironbark (Druid)
	[19750] = true, -- Flash of Light (Paladin)
	[82326] = true, -- Holy Light (Paladin)
	[53563] = true, -- Beacon of Light (Paladin)
	[1064] = true, -- Chain Heal (Shaman)
	[8004] = true, -- Healing Surge (Shaman)
	[61295] = true, -- Riptide (Shaman)
	[77130] = true, -- Purify Spirit (Shaman)
	[115175] = true, -- Soothing Mist (Monk)
	[116670] = true, -- Vivify (Monk)
	[124682] = true, -- Enveloping Mist (Monk)
	[218164] = true, -- Detox (Monk)
	[88423] = true, -- Nature's Cure (Druid)
	[213634] = true, -- Purify Disease (Priest)
	[391208] = true, -- Expel Harm (Monk)
	[32546] = true, -- Binding Heal (Priest)
	[596] = true, -- Prayer of Healing (Priest)
	[64843] = true, -- Divine Hymn (Priest)
	[47788] = true, -- Guardian Spirit (Priest)
	[33206] = true, -- Pain Suppression (Priest)
	[48438] = true, -- Wild Growth (Druid)
	[33763] = true, -- Lifebloom (Druid)
	[18562] = true, -- Swiftmend (Druid)
	[20473] = true, -- Holy Shock (Paladin)
	[85222] = true, -- Light of Dawn (Paladin)
	[114163] = true, -- Eternal Flame (Paladin)
	[158409] = true, -- Arcing Light (Paladin)
	[37877] = true, -- Blessing of Protection (Paladin)
	[1022] = true, -- Blessing of Protection (Paladin - alt)
	[6940] = true, -- Blessing of Sacrifice (Paladin)
	[31821] = true, -- Aura Mastery (Paladin)
	[633] = true, -- Lay on Hands (Paladin)
	[73920] = true, -- Healing Rain (Shaman)
	[98008] = true, -- Spirit Link Totem (Shaman)
	[108280] = true, -- Healing Tide Totem (Shaman)
	[198838] = true, -- Earthen Wall Totem (Shaman)
	[114080] = true, -- Ascendance (Resto Shaman)
	[115310] = true, -- Revival (Monk)
	[116849] = true, -- Life Cocoon (Monk)
	[116694] = true, -- Effuse (Monk)
	[191837] = true, -- Essence Font (Monk)
	[355913] = true, -- Emerald Blossom (Evoker)
	[366155] = true, -- Reversion (Evoker)
	[364343] = true, -- Echo (Evoker)
	[370960] = true, -- Dream Breath (Evoker)
	[375783] = true, -- Life-Bind (Evoker)
	[360823] = true, -- Naturalize (Evoker - cleanse)
	[361227] = true, -- Return (Evoker)
	[461528] = true, -- Mass Return (Evoker)
	[212036] = true, -- Mass Resurrection (Priest)
	[2006] = true, -- Resurrection (Priest)
	[7328] = true, -- Redemption (Paladin)
	[50769] = true, -- Revive (Druid)
	[2008] = true, -- Ancestral Spirit (Shaman)
	[115178] = true, -- Resuscitate (Monk)
}

local function IsHealingSpell(spellID)
	if HEALING_SPELL_IDS[spellID] then
		return true
	end
	local subtext = C_Spell and C_Spell.GetSpellSubtext and C_Spell.GetSpellSubtext(spellID)
	if subtext and subtext ~= "" then
		local lower = subtext:lower()
		if lower:find("healing") or lower:find("defensive") or lower:find("dispel") then
			return true
		end
	end
	return false
end

local function EnumerateSpells()
	local spells = {}
	if not C_SpellBook or not C_SpellBook.GetNumSpellBookSkillLines then
		return spells
	end

	local seen = {}
	for i = 1, C_SpellBook.GetNumSpellBookSkillLines() do
		local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(i)
		if skillLineInfo then
			for j = skillLineInfo.itemIndexOffset + 1, skillLineInfo.itemIndexOffset + skillLineInfo.numSpellBookItems do
				local info = C_SpellBook.GetSpellBookItemInfo(j, Enum.SpellBookSpellBank.Player)
				if
					info
					and (info.itemType == Enum.SpellBookItemType.Spell or info.itemType == Enum.SpellBookItemType.FutureSpell)
					and not info.isPassive
				then
					local spellID = info.spellID or info.actionID
					if spellID and not seen[spellID] then
						seen[spellID] = true
						table.insert(spells, {
							name = info.name,
							spellID = spellID,
							iconID = info.iconID,
						})
					end
				end
			end
		end
	end
	return spells
end

local function EnumerateHealingSpells()
	local all = EnumerateSpells()
	local spells = {}
	for _, s in ipairs(all) do
		if IsHealingSpell(s.spellID) then
			table.insert(spells, s)
		end
	end
	return spells
end

local function CmdCreate(args, useHarm)
	if IsInCombat() then
		PrintError("Cannot create macros in combat.")
		return
	end

	if not args or args == "" then
		Print("Usage: /mo create [harm] SpellName or /mo create SpellID")
		return
	end

	local spellName, spellID, iconID = GetSpellInfoByNameOrID(args)
	if not spellName then
		PrintError("Spell not found: " .. args)
		return
	end

	local ok, wasUpdate, err = CreateMouseoverMacro(spellName, spellID, iconID, useHarm)
	if ok then
		Print("Macro created for |cffffcc00" .. spellName .. "|r" .. (wasUpdate and " (updated)." or "."))
	else
		PrintError(err or "Failed to create macro.")
	end
end

local function CmdCreateAll(useHarm)
	if IsInCombat() then
		PrintError("Cannot create macros in combat.")
		return
	end

	local spells = useHarm and EnumerateSpells() or EnumerateHealingSpells()
	if #spells == 0 then
		Print(
			useHarm and "No spells found in spellbook."
				or "No healing spells (heals, HoTs, defensives, cleanses) found."
		)
		return
	end

	local limit = math.min(#spells, MAX_CREATEALL)
	local created = 0
	local updated = 0

	for i = 1, limit do
		local s = spells[i]
		if HasMacroSlots(true) then
			local ok, wasUpdate = CreateMouseoverMacro(s.name, s.spellID, s.iconID, useHarm)
			if ok then
				if wasUpdate then
					updated = updated + 1
				else
					created = created + 1
				end
			end
		else
			PrintError("No macro slots left. Created " .. (created + updated) .. " macros.")
			break
		end
	end

	Print("Created " .. created .. " new, updated " .. updated .. " existing macros (of " .. limit .. " spells).")
end

local function ShowHelp()
	Print("Create mouseover macros for spells:")
	print("  |cffffcc00/mo create SpellName|r - Create macro (friendly/heal)")
	print("  |cffffcc00/mo create harm SpellName|r - Create macro (hostile/damage)")
	print("  |cffffcc00/mo create 2061|r - Create by spell ID")
	print(
		"  |cffffcc00/mo createall|r - Create for healing spells (heals, HoTs, defensives, cleanses, max "
			.. MAX_CREATEALL
			.. ")"
	)
	print("  |cffffcc00/mo createall harm|r - Same, but for damage spells")
	print("  |cffffcc00/mo ui|r - Open the graphical interface")
end

local function SlashHandler(msg)
	msg = msg:match("^%s*(.-)%s*$") or ""
	local parts = {}
	for p in msg:gmatch("%S+") do
		table.insert(parts, p)
	end

	if #parts == 0 then
		ShowHelp()
		return
	end

	local cmd = parts[1]:lower()
	if cmd == "ui" or cmd == "config" or cmd == "gui" then
		MouseOver_ShowUI()
		return
	end
	if cmd == "create" then
		if parts[2] and parts[2]:lower() == "harm" then
			local rest = table.concat(parts, " ", 3)
			CmdCreate(rest, true)
		else
			CmdCreate(table.concat(parts, " ", 2), false)
		end
	elseif cmd == "createall" then
		local useHarm = parts[2] and parts[2]:lower() == "harm"
		CmdCreateAll(useHarm)
	else
		ShowHelp()
	end
end

-- Expose API for UI
MouseOver = {
	CreateMacro = CreateMouseoverMacro,
	GetSpellInfo = GetSpellInfoByNameOrID,
	CmdCreate = CmdCreate,
	CmdCreateAll = CmdCreateAll,
	IsInCombat = IsInCombat,
	Print = Print,
	PrintError = PrintError,
	EnumerateHealingSpells = EnumerateHealingSpells,
	EnumerateSpells = EnumerateSpells,
	HasMacroSlots = HasMacroSlots,
}

SLASH_MOUSEOVER1 = "/mo"
SLASH_MOUSEOVER2 = "/mouseover"
SlashCmdList["MOUSEOVER"] = SlashHandler
