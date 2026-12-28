local L = LibStub("AceLocale-3.0"):GetLocale("AccWideUIAceAddonLocale")

function AccWideUIAceAddon:ToBoolean(str)
	local bool = false
	if (str == "true" or str == true) then
		bool = true
	end
	return bool
end

-- Only call SetCVar when the value actually differs. Saved values come from GetCVar, so on a typical
-- load most of them already match and the write (and any UI refresh it triggers) can be skipped.
-- Anything that doesn't compare equal as a string still goes through a normal SetCVar.
function AccWideUIAceAddon:SetCVarIfChanged(cvarName, value)
	if (value == nil) then
		return
	end
	local current = GetCVar(cvarName)
	if (current ~= nil and tostring(current) == tostring(value)) then
		return
	end
	SetCVar(cvarName, value)
end

function AccWideUIAceAddon:GetPlayerName()
	if ((RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled()) and (NameUtil and NameUtil.FormatUnitNameForDisplay)) then
		return(NameUtil.FormatUnitNameForDisplay("player", true))
	else
		local thisCharName, thisRealm = UnitFullName("player")
		if not thisRealm then
			thisRealm = GetNormalizedRealmName()
		end
		if (thisCharName and thisRealm) then
			return (string.join(((Constants and Constants.CharacterNameSeparatorConsts and Constants.CharacterNameSeparatorConsts.CHARACTERNAME_REALM_SEPARATOR) or "-"), (thisCharName or CHARACTER), (thisRealm or VAS_REALM_LABEL)))
		else
			return thisCharName
		end
	end
end

function AccWideUIAceAddon:GetInterfaceVersion()
	local thisInterface, _, _ = select(4, GetBuildInfo())
	return thisInterface
end

function AccWideUIAceAddon:IsRetail() -- Retail
	return (WOW_PROJECT_ID == WOW_PROJECT_MAINLINE) or false
end

function AccWideUIAceAddon:IsForever() -- Forever
	return (WOW_PROJECT_ID == WOW_PROJECT_CAMELOT) or false
end

function AccWideUIAceAddon:IsModern() -- Mainline, either Retail or Forever
	return (self:IsRetail() or self:IsForever())
end

function AccWideUIAceAddon:IsMainline() -- Alias for above
	return (self:IsModern())
end

function AccWideUIAceAddon:IsClassicAny() -- Not Retail or Forever
	return (not self:IsModern()) or false
end

function AccWideUIAceAddon:IsClassicProgression() -- MoP Classic
	return (WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC) or false
end

function AccWideUIAceAddon:IsClassicWrath() -- Wrath Classic
	return (WOW_PROJECT_ID == WOW_PROJECT_WRATH_CLASSIC) or false
end

function AccWideUIAceAddon:IsClassicTBC() -- TBC Classic
	return (WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC) or false
end

function AccWideUIAceAddon:IsClassicVanilla() -- Era
	return (WOW_PROJECT_ID == WOW_PROJECT_CLASSIC) or false
end

function AccWideUIAceAddon:IsClassicEra() -- Era
	return (WOW_PROJECT_ID == WOW_PROJECT_CLASSIC) or false
end


-- China WoW Specific
function AccWideUIAceAddon:IsClassicWrathChina()
	return (WOW_PROJECT_ID == WOW_PROJECT_WRATH_CLASSIC and self:GetInterfaceVersion() < 30800) or false
end
-- EO China WoW Specific

function AccWideUIAceAddon:IsUsingGamepadUI()
	return(InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled() == true)
end


function AccWideUIAceAddon:SupportsGameFunction(functionName)
	-- Should return True if the game supports a particular function and therefore can be synced. 
	-- Only things that are not in all clients (e.g. Arena) should be listed here.
	
	if (functionName == "editModeLayout") then -- Edit Mode (C_EditMode)
		return (C_AddOns.DoesAddOnExist("Blizzard_EditMode"))
	elseif (functionName == "multiSpec") then -- Multiple Specs
		return (GetNumSpecializations and GetNumSpecializations() > 1)
	elseif (functionName == "arenaFrames") then -- Arena Frames
		return (not self:IsClassicEra() and not self:IsForever())
	elseif (functionName == "spellOverlay") then -- Spell Overlay (C_SpellActivationOverlay)
		return (not self:IsClassicTBC() and not self:IsClassicEra())
	elseif (functionName == "empowerTap") then -- Empower Tap
		return (self:IsModern())
	elseif (functionName == "assistedCombat") then -- Rotation Assist (C_AssistedCombat)
		return (C_AssistedCombat and C_AssistedCombat.IsAvailable and C_AssistedCombat.IsAvailable())
	elseif (functionName == "locationVisibility") then -- Location Visibility Toggle (SetAllowRecentAlliesSeeLocation)
		return (self:IsModern())
	elseif (functionName == "blockNeighborhoodInvites") then -- Block Neighborhood Invites (SetAutoDeclineNeighborhoodInvites)
		return (self:IsRetail())
	elseif (functionName == "bagOrganisation") then -- Bag Organisation (C_Container.SetBankAutosortDisabled)
		return (self:IsModern())
	elseif (functionName == "damageMeter") then -- Damage Meter (C_DamageMeter)
		return (C_DamageMeter and C_DamageMeter.IsDamageMeterAvailable and C_DamageMeter.IsDamageMeterAvailable())
	elseif (functionName == "cooldownViewer") then -- Cooldown Manager (C_CooldownViewer)
		return (C_CooldownViewer and C_CooldownViewer.IsCooldownViewerAvailable and C_CooldownViewer.IsCooldownViewerAvailable())
	elseif (functionName == "externalDefensives") then -- External Defensives
		return (self:IsModern())
	elseif (functionName == "encounterTimeline") then -- Encounter Timeline
		return (C_EncounterTimeline and C_EncounterTimeline.IsFeatureAvailable and C_EncounterTimeline.IsFeatureAvailable())
	elseif (functionName == "gamepad") then -- Gamepad
		return (InputUtil and InputUtil.IsGamepadUISupported and InputUtil.IsGamepadUISupported())
	elseif (functionName == "minimapTracking") then -- Minimap Tracking
		return ((C_Minimap and C_Minimap.GetTrackingInfo) and MinimapUtil)
	elseif (functionName == "actionBars") then
		return (not self:IsUsingGamepadUI()) -- Modifying action bars breaks if Gamepad UI is enabled
	else
		return true
	end

end
