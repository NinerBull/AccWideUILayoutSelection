local L = LibStub("AceLocale-3.0"):GetLocale("AccWideUIAceAddonLocale")

function AccWideUIAceAddon:LoadUISettings(doNotLoadChatOrBagSettings, doNotLoadSystemSettings)

	local LoadUIAllowSaveTime = 36
	
	if (self.db.global.hasDoneFirstTimeSetup == true) then
	
		self:CancelAllTimers()
		
		if (InCombatLockdown() or IsEncounterInProgress()) then
			self.TempData.LoadSettingsAfterCombat = true
		else
			self.TempData.LoadSettingsAfterCombat = false
		
			doNotLoadChatOrBagSettings = doNotLoadChatOrBagSettings or false
			doNotLoadSystemSettings = doNotLoadSystemSettings or false
			
			self:ScheduleTimer(function()
				self.TempData.IsCurrentlyLoadingSettings = true
			end, 6.5)
			
		
			if (self.db.global.printWhenLastSaved == true and not self.TempData.HasPartiallyLoaded) then
				self:Printf(L["ACCWUI_LOAD_LASTUPDATED"], LIGHTBLUE_FONT_COLOR:WrapTextInColorCode(self.db.profile.lastSaved.character), LIGHTBLUE_FONT_COLOR:WrapTextInColorCode(date("%Y-%m-%d %H:%M", self.db.profile.lastSaved.unixTime)), self.db:GetCurrentProfile())
			end

		
			if (self.db.global.printDebugTextToChat == true) then
				self:Print("[Debug] Loading UI Settings. (" .. self.db:GetCurrentProfile() .. ")")
				if (self.TempData.HasPartiallyLoaded) then
					self:Print("[Debug] Skipping already loaded CVars due to loading settings being interrupted by combat.")
				end
			end
			
			
			if (self:SupportsGameFunction("editModeLayout") and not self.TempData.HasPartiallyLoaded) then
				self:LoadEditModeSettings()
			end
			
			
			
			-- Use Action Bars
			if (self:SupportsGameFunction("actionBars") and self.db.profile.syncToggles.actionBars == true and not self.TempData.HasPartiallyLoaded) then
			
				local haveActionBarsChanged
				local existingBars = {}
				existingBars.Bar2, existingBars.Bar3, existingBars.Bar4, existingBars.Bar5, existingBars.Bar6, existingBars.Bar7, existingBars.Bar8  = GetActionBarToggles()
					
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Action Bars] Loading Settings.")
				end
				
				
				for k, v in pairs(AccWideUIAceAddon.CVars.ActionBars) do
					if (self.db.profile.syncData.actionBars.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.actionBars.cvars[v])
					end
				end
				
				
				if (type(self.db.profile.syncData.actionBars.visible.Bar2) == "boolean") then
				
					self:ScheduleTimer(function()
					
				
						if self:SupportsGameFunction("editModeLayout") then
							
							for k,v in pairs(existingBars) do
								if (self.db.profile.syncData.actionBars.visible[k] ~= v) then
									haveActionBarsChanged = true
								end
							end
							
							SetActionBarToggles(self.db.profile.syncData.actionBars.visible.Bar2, self.db.profile.syncData.actionBars.visible.Bar3, self.db.profile.syncData.actionBars.visible.Bar4, self.db.profile.syncData.actionBars.visible.Bar5, self.db.profile.syncData.actionBars.visible.Bar6, self.db.profile.syncData.actionBars.visible.Bar7, self.db.profile.syncData.actionBars.visible.Bar8)
						
						else
						
							SetActionBarToggles(self.db.profile.syncData.actionBars.visible.Bar2, self.db.profile.syncData.actionBars.visible.Bar3, self.db.profile.syncData.actionBars.visible.Bar4, self.db.profile.syncData.actionBars.visible.Bar5)
						
						end
					
					end, 4)
				
				end
				
				
				self:ScheduleTimer(function() 
					if (not InCombatLockdown() and haveActionBarsChanged) then
						securecall(MultiActionBar_Update) -- Settings.SetValue("PROXY_SHOW_ACTIONBAR_2", false);
						
						if (self.db.global.printDebugTextToChat == true) then
							self:Print("[Action Bars] Bar visibility changed.")
						end
						
						if (self:IsForever()) then
							self:Print(string.join(" ", L["ACCWUI_TAINTABLES_ACTIONBARLOADED"], L["ACCWUI_TAINTABLES_RELOADNOW"]))
							StaticPopup_Show("ACCWIDEUI_LOAD_ACTIONBAR_REQUIREDRELOAD")
						end
					end
					
					if (not haveActionBarsChanged) then
						if (self.db.global.printDebugTextToChat == true) then
							self:Print("[Action Bars] Bar visibility not changed.")
						end
					end
					
				end, 6)
			
			end 

			
			
			-- Use Raid Frames
			if (self:SupportsGameFunction("raidFrames") and self.db.profile.syncToggles.raidFrames == true and not self.TempData.HasPartiallyLoaded) then
		
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Raid Frames] Loading Settings.")
				end
				
				for k, v in pairs(self.CVars.RaidFrames) do
					if (self.db.profile.syncData.raidFrames.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.raidFrames.cvars[v])
					end
				end
			
				if (not self:SupportsGameFunction("editModeLayout")) then
				
					--How many Raid Profiles?
					
					local ThisNumRaidProfilesSaved = 0
					local HasSetRaidFramesActive = false
					local NamesOfSavedRaidProfiles = {}
					
					
					if (type(self.db.profile.syncData.raidFrames.profiles) == "table") then
						for key, value in pairs(self.db.profile.syncData.raidFrames.profiles) do 
							ThisNumRaidProfilesSaved = ThisNumRaidProfilesSaved + 1 
							
							if (type(value.name) == "string") then
								table.insert(NamesOfSavedRaidProfiles, value.name)
							end
						end
					end
					
					
					if (ThisNumRaidProfilesSaved > 0) then
					
						--Remove Raid Frame Profiles that we do not have saved.
						for i=GetMaxNumCUFProfiles(), 1, -1 do
							
							local KeepThisProfile = false
							
							local thisProfileName = GetRaidProfileName(i) or nil
							
							for key, value in pairs(NamesOfSavedRaidProfiles) do
								
								if (type(thisProfileName) == "string") then
									if (value == thisProfileName) then
										KeepThisProfile = true
									end
								end
							 
							end
								
							if ((KeepThisProfile == false) and (type(thisProfileName) == "string")) then
								if (self.db.global.printDebugTextToChat == true) then
									self:Print("[Raid Frames] Deleting Old Raid Profile with Name " .. thisProfileName .. ".")
								end
								DeleteRaidProfile(thisProfileName)
							end
						
						end
					
						--Create/Update Raid Profiles
						for i=1, GetMaxNumCUFProfiles() do
								
							if (type(self.db.profile.syncData.raidFrames.profiles[i]) == "table") then
								if (type(self.db.profile.syncData.raidFrames.profiles[i].name) == "string") then
								
									--table.insert(NamesOfSavedRaidProfiles, self.db.profile.syncData.raidFrames.profiles[i].name)

									if (RaidProfileExists(self.db.profile.syncData.raidFrames.profiles[i].name) == false) then
										CreateNewRaidProfile(self.db.profile.syncData.raidFrames.profiles[i].name)
										
										if (self.db.global.printDebugTextToChat == true) then
											self:Print("[Raid Frames] Creating Raid Profile with Name " .. self.db.profile.syncData.raidFrames.profiles[i].name .. ".")
										end
										
									else
										if (self.db.global.printDebugTextToChat == true) then
											self:Print("[Raid Frames] Using Existing Raid Profile with Name " .. self.db.profile.syncData.raidFrames.profiles[i].name .. ".")
										end
									
									end
									
									SetRaidProfileSavedPosition(
										self.db.profile.syncData.raidFrames.profiles[i].name,
										self.db.profile.syncData.raidFrames.profiles[i].position.isDynamic,
										self.db.profile.syncData.raidFrames.profiles[i].position.topPoint,
										self.db.profile.syncData.raidFrames.profiles[i].position.topOffset,
										self.db.profile.syncData.raidFrames.profiles[i].position.bottomPoint,
										self.db.profile.syncData.raidFrames.profiles[i].position.bottomOffset,
										self.db.profile.syncData.raidFrames.profiles[i].position.leftPoint,
										self.db.profile.syncData.raidFrames.profiles[i].position.leftOffset
									)
									
									for k, v in pairs(self.db.profile.syncData.raidFrames.profiles[i].options) do
										SetRaidProfileOption(self.db.profile.syncData.raidFrames.profiles[i].name, tostring(k), v)
									end
											
									if (self.db.profile.syncData.raidFrames.profiles[i].isActive == true) then
										CompactUnitFrameProfiles_ActivateRaidProfile(self.db.profile.syncData.raidFrames.profiles[i].name)
										HasSetRaidFramesActive = true
									end
							
								end
							end
			
						end
						
					end


					--Fallback incase no raid frames profiles are set up.
					if (GetNumRaidProfiles() == 0) then
						if (self.db.global.printDebugTextToChat == true) then
							self:Print("[Raid Frames] No Raid Profiles found, resetting.")
						end
						CompactUnitFrameProfiles_ResetToDefaults()
						
					end
					
					--Fallback in case none of the profiles are set active for some reason.
					if (HasSetRaidFramesActive == false) then
						CompactUnitFrameProfiles_ActivateRaidProfile(GetRaidProfileName(1))
					end
					

				end

			
			end 
			
			
			
			-- Block Channel Invite Variables
			if (self:SupportsGameFunction("blockChannelInvites") and self.db.profile.syncToggles.blockChannelInvites == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Block Channel Invites] Loading Settings.")
				end
							
				for k, v in pairs(self.CVars.BlockChannelInvites) do
					if (self.db.profile.syncData.blockChannelInvites.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.blockChannelInvites.cvars[v])
					end
				end
				
			end
			
			
			-- Block Trade Variables
			if (self:SupportsGameFunction("blockTrades") and self.db.profile.syncToggles.blockTrades == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Block Trade Invites] Loading Settings.")
				end
							
				for k, v in pairs(self.CVars.BlockTrades) do
					if (self.db.profile.syncData.blockTrades.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.blockTrades.cvars[v])
					end
				end
				
			end
			
	
			
			-- Block Guild Invite Variables
			if (self:SupportsGameFunction("blockGuildInvites") and self.db.profile.syncToggles.blockGuildInvites == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Block Guild Invites] Loading Settings.")
				end
				
				--Special
				if (self.db.profile.syncData.blockGuildInvites.special.blockGuildInvites ~= nil) then
					SetAutoDeclineGuildInvites(self.db.profile.syncData.blockGuildInvites.special.blockGuildInvites)
				end
			
			end 
	
			
			
			
			-- Tutorial Variables
			if (self:SupportsGameFunction("tutorialTooltips") and self.db.profile.syncToggles.tutorialTooltips == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Tutorial Tooltip] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.TutorialTooltip) do
					if (self.db.profile.syncData.tutorialTooltips.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.tutorialTooltips.cvars[v])
					end
				end
			end 
			
			
			
			
			-- Auto Loot Variables
			if (self:SupportsGameFunction("autoLoot") and self.db.profile.syncToggles.autoLoot == true and not self.TempData.HasPartiallyLoaded) then
				
				-- C_AutoLoot.SetUseAutoLootToggle
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Auto Loot] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.AutoLoot) do
					if (self.db.profile.syncData.autoLoot.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.autoLoot.cvars[v])
					end
				end
			
			end
			
			
			
			-- Soft Target Variables
			if (self:SupportsGameFunction("softTarget") and self.db.profile.syncToggles.softTarget == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Soft Target] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.SoftTarget) do
					if (self.db.profile.syncData.softTarget.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.softTarget.cvars[v])
					end
				end
			
			end 
			
			
			
			-- Battlefield Map Variables
			if (self:SupportsGameFunction("battlefieldMap") and self.db.profile.syncToggles.battlefieldMap == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Zone Map] Loading Settings.")
				end
				
				self:EnsureBattlefieldMapLoaded() -- also installs the move hook if needed
				
				for k, v in pairs(self.CVars.BattlefieldMap) do
					if (self.db.profile.syncData.battlefieldMap.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.battlefieldMap.cvars[v])
					end
				end
				
				
				if (self.db.profile.syncData.battlefieldMap.options) then
				
					-- Defaults from https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_BattlefieldMap/Blizzard_BattlefieldMap.lua#L11
					if not BattlefieldMapOptions then
						BattlefieldMapOptions = {
							opacity = 0.7,
							locked = true,
							showPlayers = true
						}
						
						if (self.db.global.printDebugTextToChat == true) then
							self:Print("[Zone Map] BMOptions did not exist.")
						end
						
					end

					if (type(self.db.profile.syncData.battlefieldMap.options.opacity) == "number") then
						BattlefieldMapOptions.opacity = self.db.profile.syncData.battlefieldMap.options.opacity
					end
					
					if (type(self.db.profile.syncData.battlefieldMap.options.locked) == "boolean") then
						BattlefieldMapOptions.locked = self.db.profile.syncData.battlefieldMap.options.locked
					end
					
					if (type(self.db.profile.syncData.battlefieldMap.options.showPlayers) == "number") then
						BattlefieldMapOptions.showPlayers = self.db.profile.syncData.battlefieldMap.options.showPlayers
					end
					
					
					BattlefieldMapOptions.position = {}
					
					if self.db.global.useScreenSizeSpecificSettings == true then
						
						if (type(self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].battlefieldMap.options.position) == "table") then
							BattlefieldMapOptions.position.x = self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].battlefieldMap.options.position.x
							BattlefieldMapOptions.position.y = self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].battlefieldMap.options.position.y
						end
					
					else
					
						if (type(self.db.profile.syncData.battlefieldMap.options.position) == "table") then
							BattlefieldMapOptions.position.x = self.db.profile.syncData.battlefieldMap.options.position.x
							BattlefieldMapOptions.position.y = self.db.profile.syncData.battlefieldMap.options.position.y
						end
					
					end
					
				end
				
				
				self:ScheduleTimer(function() 
				
					if (self.db.global.printDebugTextToChat == true) then
						self:Print("[Zone Map] Setting Placement etc.")
					end
					
					if (self.db.profile.syncData.battlefieldMap.cvars["showBattlefieldMinimap"] == "1") then
						BattlefieldMapFrame:Show()
					else
						BattlefieldMapFrame:Hide()
					end
					
					--BattlefieldMapTab:ClearAllPoints();
					if self.db.global.useScreenSizeSpecificSettings == true then
					
						if (self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].battlefieldMap.options.position) then
							if (self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].battlefieldMap.options.position.x and self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].battlefieldMap.options.position.y) then
								
								if (self.db.global.printDebugTextToChat == true) then
									self:Print("[Zone Map] Moving Map (Screen Res).")
								end
							
								BattlefieldMapTab:ClearAllPoints()
								BattlefieldMapTab:SetPoint("CENTER", "UIParent", "BOTTOMLEFT", self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].battlefieldMap.options.position.x, self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].battlefieldMap.options.position.y);
								BattlefieldMapTab:SetUserPlaced(true)
								--ValidateFramePosition(BattlefieldMapTab)
							else
								BattlefieldMapTab:SetUserPlaced(false)
							end
						else
							BattlefieldMapTab:SetUserPlaced(false)
						end
					
					else
						
						if (self.db.profile.syncData.battlefieldMap.options.position) then
							if (self.db.profile.syncData.battlefieldMap.options.position.x and self.db.profile.syncData.battlefieldMap.options.position.y) then
							
								if (self.db.global.printDebugTextToChat == true) then
									self:Print("[Zone Map] Moving Map (Global).")
								end
							
								BattlefieldMapTab:ClearAllPoints()
								BattlefieldMapTab:SetPoint("CENTER", "UIParent", "BOTTOMLEFT", self.db.profile.syncData.battlefieldMap.options.position.x, self.db.profile.syncData.battlefieldMap.options.position.y);
								BattlefieldMapTab:SetUserPlaced(true)
								--ValidateFramePosition(BattlefieldMapTab)
							else
								BattlefieldMapTab:SetUserPlaced(false)
							end
						else
							BattlefieldMapTab:SetUserPlaced(false)
						end
					
					end
					
					
					
					

					BattlefieldMapFrame:RefreshAlpha()
					
					BattlefieldMapFrame:UpdateUnitsVisibility()
					--BattlefieldMapFrame:StopMovingOrSizing()
					
					BattlefieldMapFrame:OnEvent("PLAYER_ENTERING_WORLD")
				
				end, 5)
				
				
			end
			
			
						
			
			-- Self Cast Variables
			if (self:SupportsGameFunction("selfCast") and self.db.profile.syncToggles.selfCast == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Self Cast] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.SelfCast) do
					if (self.db.profile.syncData.selfCast.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.selfCast.cvars[v])
					end
				end
			
			end 
			
			
			
			
			-- World Map Variables
			if (self:SupportsGameFunction("worldMap") and self.db.profile.syncToggles.worldMap == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[World Map] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.WorldMap) do
					if (self.db.profile.syncData.worldMap.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.worldMap.cvars[v])
					end
				end
			
			end 
			
			
			
			
			-- Minimap Variables
			if (self:SupportsGameFunction("minimap") and self.db.profile.syncToggles.minimap == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Minimap] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.Minimap) do
					if (self.db.profile.syncData.minimap.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.minimap.cvars[v])
					end
				end
				
				if Minimap then
					if IsIndoors and IsIndoors() then
						Minimap:SetZoom(GetCVar("minimapInsideZoom") or GetCVarDefault("minimapInsideZoom"))
					elseif IsOutdoors and IsOutdoors() then
						Minimap:SetZoom(GetCVar("minimapZoom") or GetCVarDefault("minimapZoom"))
					end
				end
			
			end 
			
			
			-- Minimap Tracking Variables
			if (self:SupportsGameFunction("minimapTracking") and self.db.profile.syncToggles.minimapTracking == true and not self.TempData.HasPartiallyLoaded) then
			
				self:LoadMinimapTrackingSettings()
			
			end 
			
			
			-- Calendar Filter Variables
			if (self:SupportsGameFunction("calendarFilters") and self.db.profile.syncToggles.calendarFilters == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Calendar Filters] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.CalendarFilters) do
					if (self.db.profile.syncData.calendarFilters.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.calendarFilters.cvars[v])
					end
				end
			
			end 
			
			
			
			-- Camera Variables
			if (self:SupportsGameFunction("camera") and self.db.profile.syncToggles.camera == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Camera] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.Camera) do
					if (self.db.profile.syncData.camera.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.camera.cvars[v])
					end
				end
			
			end 
			

			
			-- Use Nameplates 
			if (self:SupportsGameFunction("nameplates") and self.db.profile.syncToggles.nameplates == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Nameplates] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.Nameplates) do
					if (self.db.profile.syncData.nameplates.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.nameplates.cvars[v])
					end
				end
				
				if (C_NamePlate.SetNamePlateSize) then -- New Nameplate Size Func
					if (self.db.profile.syncData.nameplates.special.NamePlateSize) then
						if (not self:IsForever()) then-- Breaks Edit Mode
							C_NamePlate.SetNamePlateSize(self.db.profile.syncData.nameplates.special.NamePlateSize[1], self.db.profile.syncData.nameplates.special.NamePlateSize[2])
						end
					end
				else -- Old Nameplate Size Func
					if (self.db.profile.syncData.nameplates.special.NamePlateEnemyClickThrough) then
						C_NamePlate.SetNamePlateEnemyClickThrough(self.db.profile.syncData.nameplates.special.NamePlateEnemyClickThrough)
					end
					
					if (self.db.profile.syncData.nameplates.special.NamePlateEnemyPreferredClickInsets) then
						C_NamePlate.SetNamePlateEnemyPreferredClickInsets(self.db.profile.syncData.nameplates.special.NamePlateEnemyPreferredClickInsets[1], self.db.profile.syncData.nameplates.special.NamePlateEnemyPreferredClickInsets[2], self.db.profile.syncData.nameplates.special.NamePlateEnemyPreferredClickInsets[3], self.db.profile.syncData.nameplates.special.NamePlateEnemyPreferredClickInsets[4])
					end
					
					if (self.db.profile.syncData.nameplates.special.NamePlateEnemySize) then
						C_NamePlate.SetNamePlateEnemySize(self.db.profile.syncData.nameplates.special.NamePlateEnemySize[1], self.db.profile.syncData.nameplates.special.NamePlateEnemySize[2])
					end
					
					if (self.db.profile.syncData.nameplates.special.NamePlateFriendlyClickThrough) then
						C_NamePlate.SetNamePlateFriendlyClickThrough(self.db.profile.syncData.nameplates.special.NamePlateFriendlyClickThrough)
					end
					
					if (self.db.profile.syncData.nameplates.special.NamePlateFriendlyPreferredClickInsets) then
						C_NamePlate.SetNamePlateFriendlyPreferredClickInsets(self.db.profile.syncData.nameplates.special.NamePlateFriendlyPreferredClickInsets[1], self.db.profile.syncData.nameplates.special.NamePlateFriendlyPreferredClickInsets[2], self.db.profile.syncData.nameplates.special.NamePlateFriendlyPreferredClickInsets[3], self.db.profile.syncData.nameplates.special.NamePlateFriendlyPreferredClickInsets[4])
					end
					
					if (self.db.profile.syncData.nameplates.special.NamePlateFriendlySize) then
						C_NamePlate.SetNamePlateFriendlySize(self.db.profile.syncData.nameplates.special.NamePlateFriendlySize[1], self.db.profile.syncData.nameplates.special.NamePlateFriendlySize[2])
					end
					
					if (self.db.profile.syncData.nameplates.special.NamePlateSelfClickThrough) then
						C_NamePlate.SetNamePlateSelfClickThrough(self.db.profile.syncData.nameplates.special.NamePlateSelfClickThrough)
					end
					
					if (self.db.profile.syncData.nameplates.special.NamePlateSelfPreferredClickInsets) then
						C_NamePlate.SetNamePlateSelfPreferredClickInsets(self.db.profile.syncData.nameplates.special.NamePlateSelfPreferredClickInsets[1], self.db.profile.syncData.nameplates.special.NamePlateSelfPreferredClickInsets[2], self.db.profile.syncData.nameplates.special.NamePlateSelfPreferredClickInsets[3], self.db.profile.syncData.nameplates.special.NamePlateSelfPreferredClickInsets[4])
					end
					
					if (self.db.profile.syncData.nameplates.special.NamePlateSelfSize) then
						C_NamePlate.SetNamePlateSelfSize(self.db.profile.syncData.nameplates.special.NamePlateSelfSize[1], self.db.profile.syncData.nameplates.special.NamePlateSelfSize[2])
					end
				end
				
			end
			
			
			-- Gamepad Variables
			if (self:SupportsGameFunction("gamepad") and self.db.profile.syncToggles.gamepad == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Gamepad] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.Gamepad) do
					if (self.db.profile.syncData.gamepad.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.gamepad.cvars[v])
					end
				end
			
			end 
			
			
			-- Misc. Combat Variables
			if (self:SupportsGameFunction("combatMisc") and self.db.profile.syncToggles.combatMisc == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Misc. Combat] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.CombatMisc) do
					if (self.db.profile.syncData.combatMisc.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.combatMisc.cvars[v])
					end
				end
			
			end 
			
			
			-- Misc. UI Variables
			if (self:SupportsGameFunction("uiMisc") and self.db.profile.syncToggles.uiMisc == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Misc. UI] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.UIMisc) do
					if (self.db.profile.syncData.uiMisc.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.uiMisc.cvars[v])
					end
				end
			
			end 
			
			
			-- Loss of Control Variables
			if (self:SupportsGameFunction("lossOfControl") and self.db.profile.syncToggles.lossOfControl == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Loss of Control] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.LossOfControl) do
					if (self.db.profile.syncData.lossOfControl.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.lossOfControl.cvars[v])
					end
				end
			
			end
			
			
			
			-- External Defensives Variables
			if (self:SupportsGameFunction("externalDefensives") and self.db.profile.syncToggles.externalDefensives == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[External Defensives] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.ExternalDefensives) do
					if (self.db.profile.syncData.externalDefensives.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.externalDefensives.cvars[v])
					end
				end
			
			end 
			
			
		
			-- Mouseover Cast Variables
			if (self:SupportsGameFunction("mouseoverCast") and self.db.profile.syncToggles.mouseoverCast == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Mouseover Cast] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.MouseoverCast) do
					if (self.db.profile.syncData.mouseoverCast.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.mouseoverCast.cvars[v])
					end
				end
			
			end 
			
			
	
			-- Empowered Tap/Hold Variables
			if (self:SupportsGameFunction("empowerTap") and self.db.profile.syncToggles.empowerTap == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Empowered Tap/Hold] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.EmpowerTap) do
					if (self.db.profile.syncData.empowerTap.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.empowerTap.cvars[v])
					end
				end
			
			end 
			
			
			
			-- Assisted Highlight Variables
			if (self:SupportsGameFunction("assistedCombat") and self.db.profile.syncToggles.assistedCombat == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Assisted Highlight] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.AssistedCombat) do
					if (self.db.profile.syncData.assistedCombat.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.assistedCombat.cvars[v])
					end
				end
			
			end 
			
			

			-- Cooldown Manager Variables
			if (self:SupportsGameFunction("cooldownViewer") and self.db.profile.syncToggles.cooldownViewer == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Cooldown Manager] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.CooldownViewer) do
					if (self.db.profile.syncData.cooldownViewer.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.cooldownViewer.cvars[v])
					end
				end
				
				
			end
			
			
			
			-- Block Neighborhood Invite
			if (self:SupportsGameFunction("blockNeighborhoodInvites") and self.db.profile.syncToggles.blockNeighborhoodInvites == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Block Neighborhood Invites] Loading Settings.")
				end
				
				--Special
				if (self.db.profile.syncData.blockNeighborhoodInvites.special.blockNeighborhoodInvites ~= nil) then
					SetAutoDeclineNeighborhoodInvites(self.db.profile.syncData.blockNeighborhoodInvites.special.blockNeighborhoodInvites)
				end
			
			end
			
			
			
			-- Location Visibility Variables
			if (self:SupportsGameFunction("locationVisibility") and self.db.profile.syncToggles.locationVisibility == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Location Visibility] Loading Settings.")
				end

				--Special
				if (self.db.profile.syncData.locationVisibility.special.allowRecentAlliesSeeLocation ~= nil) then
					SetAllowRecentAlliesSeeLocation(self.db.profile.syncData.locationVisibility.special.allowRecentAlliesSeeLocation)
				end
			
			end
			
			
			-- Bag Organisation Settings
			if (self.db.global.allowExperimentalSyncs == true) then
				if (self:SupportsGameFunction("bagOrganisation") and self.db.profile.syncToggles.bagOrganisation == true and doNotLoadChatOrBagSettings == false) then
				
					if (self.db.global.printDebugTextToChat == true) then
						self:Print("[Bags] Loading Settings.")
					end
					
					
					local extraTimer = 1
					local extraTimerAdd = 0.7
					
					self:ScheduleTimer(function() 
					
						C_Container.SetSortBagsRightToLeft(self.db.profile.syncData.bagOrganisation.settings.sortBagsRightToLeft)
						C_Container.SetInsertItemsLeftToRight(self.db.profile.syncData.bagOrganisation.settings.insertItemsLeftToRight)
						
						C_Container.SetBackpackAutosortDisabled(self.db.profile.syncData.bagOrganisation.settings.backpackAutosortDisabled)
						C_Container.SetBackpackSellJunkDisabled(self.db.profile.syncData.bagOrganisation.settings.backpackSellJunkDisabled)
						
						C_Container.SetBankAutosortDisabled(self.db.profile.syncData.bagOrganisation.settings.bankAutosortDisabled)
						
						
						for bagName, bagId in pairs(Enum.BagIndex) do
						
							if (string.find(string.lower(bagName), "bank") == nil) then 
								
								if (type(self.db.profile.syncData.bagOrganisation.bags[bagName]) == "table") then	

									for k, v in pairs(Enum.BagSlotFlags) do
										if (type(self.db.profile.syncData.bagOrganisation.bags[bagName][tostring(k)]) == "boolean") then
										
											self:ScheduleTimer(function() 
											
												if (self.db.global.printDebugTextToChat == true) then
													self:Print("[Bags] Setting " .. k .. " to " .. tostring(self.db.profile.syncData.bagOrganisation.bags[bagName][tostring(k)]) .. " for " .. bagName .. ".")
													--print("C_Container.SetBagSlotFlag(" .. bagId .. ", " .. Enum.BagSlotFlags[tostring(k)] .. ", " .. tostring(self:ToBoolean(self.db.profile.syncData.bagOrganisation.bags[bagName][tostring(k)])) .. ")")
												end
											
												C_Container.SetBagSlotFlag(bagId, Enum.BagSlotFlags[tostring(k)], self.db.profile.syncData.bagOrganisation.bags[bagName][tostring(k)])
												
												ContainerFrameSettingsManager:SetFilterFlag(bagId, Enum.BagSlotFlags[tostring(k)], self.db.profile.syncData.bagOrganisation.bags[bagName][tostring(k)]);
											
											end, extraTimer)
											
											extraTimer = extraTimer + extraTimerAdd
											
										end
									end

								end
							
							end
						
						end
						
					end, 4)
					
				
				end
			end
			
			
			
			-- Use Damage Meter Setting
			if (self:SupportsGameFunction("damageMeter") and self.db.profile.syncToggles.damageMeter == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Damage Meter] Loading Settings.")
				end
				
				for k, v in pairs(self.CVars.DamageMeter) do
					if (self.db.profile.syncData.damageMeter.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.damageMeter.cvars[v])
					end
				end
				
			end
			
			
			
			-- Spell Overlay Variables
			if (self:SupportsGameFunction("spellOverlay") and self.db.profile.syncToggles.spellOverlay == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Spell Overlay] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.SpellOverlay) do
					if (self.db.profile.syncData.spellOverlay.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.spellOverlay.cvars[v])
					end
				end
				
			end
			
			
			
			-- Arena Frames Variables
			if (self:SupportsGameFunction("arenaFrames") and self.db.profile.syncToggles.arenaFrames == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Arena Frames] Loading Settings.")
				end
			
				for k, v in pairs(self.CVars.ArenaFrames) do
					if (self.db.profile.syncData.arenaFrames.cvars[v] ~= nil) then
						self:SetCVarIfChanged(v, self.db.profile.syncData.arenaFrames.cvars[v])
					end
				end
			
			end 
			
			
			
			-- Custom CVars
			if (self:SupportsGameFunction("customCVars") and self.db.global.allowCustomCVars == true and not self.TempData.HasPartiallyLoaded) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Custom CVars] Loading Settings.")
				end
			
				for line in self.db.profile.syncData.customCVars.cvarList:gmatch("([^\n]*)\n?") do
					line = line:gsub("[^%w]+", "")
					if (line ~= "" and GetCVar(line) ~= nil and self.db.profile.syncData.customCVars.cvarData[line] ~= nil) then
						self:SetCVarIfChanged(line, self.db.profile.syncData.customCVars.cvarData[line])
					end
				end
			
			end 
			
			

			
			-- Custom Chat Channels
			if (self:SupportsGameFunction("customChatChannels") and self.db.profile.syncToggles.chatChannels == true) then
				
				self:ScheduleTimer(function() 
					if (self.db.global.printDebugTextToChat == true) then
						self:Print("[Chat Channels] Joining Channels.")
					end
					
					self:BlizzChannelManager()
					
					
					for k, v in pairs(self.db.profile.syncData.chat.channelsJoined) do
						JoinChannelByName(v)
					end
				end, 10)
				
			end
		
		
		
			-- Chat Window Settings
			if (self.db.profile.syncToggles.chatWindow == true and doNotLoadChatOrBagSettings == false and C_AddOns.IsAddOnLoaded("Chattynator") == false) then
			
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Chat Window] Loading Settings.")
				end
				

				
				if (self:IsModern() ~= true) then -- 12.0.1 Sometimes Taints in Combat
				
					self:ScheduleTimer(function() 
						
						if (self.db.global.printDebugTextToChat == true) then
							self:Print("[Chat Window] Reordering Channels.")
						end
						--Reorder Chat Channels
						for k, v in pairs(self.db.profile.syncData.chat.channelOrder) do
							
							local id, name, instanceID, isCommunitiesChannel = GetChannelName(v)
							
							if (id ~= k) then
								-- Move Channel
								C_ChatInfo.SwapChatChannelsByChannelIndex(id, k)
							end
							
						end
					end, 17)
				
				end
				

				self:ScheduleTimer(function() 
					if (self.db.global.printDebugTextToChat == true) then
						self:Print("[Chat Window] Setting Channel Colors.")
					end
					-- Chat Colours
					for k, v in pairs(self.CVars.ChatTypes) do
						if (type(ChatTypeInfo[v]) == "table" and type(self.db.profile.syncData.chat.info[v]) == "table") then
							if (type(self.db.profile.syncData.chat.info[v][1]) == "table") then
								ChangeChatColor(v, self.db.profile.syncData.chat.info[v][1].r, self.db.profile.syncData.chat.info[v][1].g, self.db.profile.syncData.chat.info[v][1].b)
								
								SetChatColorNameByClass(v, self.db.profile.syncData.chat.info[v][1].colorNameByClass)
							end
						end
					end
				end, 20)
				
				
				-- Newcomer Chat Exception
				if (self:IsRetail() and self.chatChannelNames.newcomerChat) then
					local id, name, instanceID, isCommunitiesChannel = GetChannelName(self.chatChannelNames.newcomerChat)
					if (id ~= 0) then
						self:ScheduleTimer(function()
						
							if (self.db.global.printDebugTextToChat == true) then
								self:Print("[Chat Window] Setting Newcomer Chat Settings.")
							end
							
							if (self.db.profile.syncData.chat.channelSpecial.newcomerChat.channelIndex) then
								
								
								if (id ~= self.db.profile.syncData.chat.channelSpecial.newcomerChat.channelIndex) then
									-- Move Channel
									C_ChatInfo.SwapChatChannelsByChannelIndex(id, self.db.profile.syncData.chat.channelSpecial.newcomerChat.channelIndex)
								end
								
								if (self.db.profile.syncData.chat.channelSpecial.newcomerChat.channelColor.r) then
									local v = "CHANNEL" .. self.db.profile.syncData.chat.channelSpecial.newcomerChat.channelIndex
									ChangeChatColor(v, self.db.profile.syncData.chat.channelSpecial.newcomerChat.channelColor.r, self.db.profile.syncData.chat.channelSpecial.newcomerChat.channelColor.g, self.db.profile.syncData.chat.channelSpecial.newcomerChat.channelColor.b)
									SetChatColorNameByClass(v, self.db.profile.syncData.chat.channelSpecial.newcomerChat.channelColorByClass)
								end
							end
						end, 22)
					end
				end
				
				
				
				
				-- Individual Chat Window/Tab Settings
				local dockUpdateScheduled = false -- one FCF_DockUpdate covers every window changed below
				for thisChatFrame = 1, NUM_CHAT_WINDOWS do -- 12.0.0 Constants.ChatFrameConstants.MaxChatWindows
					
					--local thisChatFrameVar = _G["ChatFrame" .. thisChatFrame]
					local thisChatFrameVar = FCF_GetChatFrameByID(thisChatFrame);
					local thisChatFrameTab =  _G["ChatFrame"..thisChatFrame.."Tab"];
					local isThisChatFrameVisible = nil
					local hasThisChatFrameChanged = nil
					
					local name, size, r, g, b, a, isShown, isLocked, isDocked, isUninteractable = GetChatWindowInfo(thisChatFrame);
					local point, xOffset, yOffset = GetChatWindowSavedPosition(thisChatFrame);
					local width, height = GetChatWindowSavedDimensions(thisChatFrame);
					
					if (type(self.db.profile.syncData.chat.windows[thisChatFrame]) == "table") then
					
						if(type(self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo) == "table") then

							isThisChatFrameVisible = self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isDocked or self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isShown
							
							self:ScheduleTimer(function()
																						
								if (RoundToSignificantDigits(self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.a, 5) ~= RoundToSignificantDigits(a, 5)) then
								
									SetChatWindowAlpha(
										thisChatFrame, 
										self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.a
									)
									
									--[[ FCF_SetWindowAlpha(
											thisChatFrameVar, 
											self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.a
									) ]]
									
									if (self.db.global.printDebugTextToChat == true) then
										self:Print("[Chat Window " .. thisChatFrame .. "] Setting Window Alpha.")
									end
											
									hasThisChatFrameChanged = true
								
								end
								
								if ((self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.r ~= r)
									and (self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.g ~= g)
									and (self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.b ~= b)) then
								
									SetChatWindowColor(
										thisChatFrame,
										self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.r,
										self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.g,
										self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.b
									)
									
									--[[ FCF_SetWindowColor(
										thisChatFrameVar,
										self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.r,
										self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.g,
										self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.b
									) ]]
									
									if (self.db.global.printDebugTextToChat == true) then
										self:Print("[Chat Window " .. thisChatFrame .. "] Setting Window Color.")
									end
											
									hasThisChatFrameChanged = true
								
								end
								
								
								if (self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isDocked ~= isDocked) then
								
									SetChatWindowDocked(
										thisChatFrame,
										(self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isDocked or false)
									)
									
									--[[ if (self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isDocked and self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isDocked == true) then
										FCF_DockFrame(
											thisChatFrameVar,
											(#FCFDock_GetChatFrames(GENERAL_CHAT_DOCK)+1),
											(self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isDocked or false)
										)
									else
										FCF_UnDockFrame(
											thisChatFrameVar
										)
									end ]]
									
									if (self.db.global.printDebugTextToChat == true) then
										self:Print("[Chat Window " .. thisChatFrame .. "] Setting Window Docked.")
									end
											
									hasThisChatFrameChanged = true
								
								end
								
								
								
								if (self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isLocked ~= isLocked) then
								
									SetChatWindowLocked(
										thisChatFrame,
										(self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isLocked or false)
									)
									
									--[[ FCF_SetLocked(
										thisChatFrameVar,
										(self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isLocked or false)
									) ]]
								
									if (self.db.global.printDebugTextToChat == true) then
										self:Print("[Chat Window " .. thisChatFrame .. "] Setting Window Locked.")
									end
											
									hasThisChatFrameChanged = true
								
								end
								
								
								
								if (self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isShown ~= isShown) then
								
									SetChatWindowShown(
										thisChatFrame,
										(self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isShown or false)
									)
									
									--[[ if (self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isShown == true) then
										thisChatFrameVar:Show()
									else
										thisChatFrameVar:Hide()
									end ]]
									
									if (self.db.global.printDebugTextToChat == true) then
										self:Print("[Chat Window " .. thisChatFrame .. "] Setting Window Shown.")
									end
											
									hasThisChatFrameChanged = true
								
								end
								
								if (self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isUninteractable ~= isUninteractable) then
								
									SetChatWindowUninteractable(
										thisChatFrame,
										(self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isUninteractable or false)
									)
									
									--[[ FCF_SetUninteractable(
										thisChatFrameVar,
										(self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isUninteractable or false)
									) ]]
									
									if (self.db.global.printDebugTextToChat == true) then
										self:Print("[Chat Window " .. thisChatFrame .. "] Setting Window Uninteractable.")
									end
											
									hasThisChatFrameChanged = true
								
								end
								
								
								if (self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.name ~= name) then
								
									if (not self:IsModern()) then
									
										SetChatWindowName(
											thisChatFrame,
											self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.name
										)
										
									else
									
										FCF_SetWindowName(
											thisChatFrameVar,
											self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.name
										)
									
									end
									
									if (self.db.global.printDebugTextToChat == true) then
										self:Print("[Chat Window " .. thisChatFrame .. "] Setting Window Name.")
									end
											
									hasThisChatFrameChanged = true
									
								end
								
								
								
								if (self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.size 
								and self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.size >= 10) then
								
									if (self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.size ~= size) then
								
										SetChatWindowSize(
											thisChatFrame,
											self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.size
										)
										
										if (self:IsModern()) then
											FCF_SetChatWindowFontSize(
												nil,
												thisChatFrameVar,
												self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.size
											)
										end
										
										if (self.db.global.printDebugTextToChat == true) then
											self:Print("[Chat Window " .. thisChatFrame .. "] Setting Chat Size.")
										end
												
										hasThisChatFrameChanged = true
									
									end
								
								else
								
									if (self.db.global.printDebugTextToChat == true) then
										self:Print("[Chat Window " .. thisChatFrame .. "] Invalid Chat Text Size.")
									end
								
								end
							
							end, 2)
							
						end
						
							
						
						self:ScheduleTimer(function()
							if (self.db.profile.syncToggles.chatWindowPosition == true 
							and isThisChatFrameVisible
							and (self:SupportsGameFunction("editModeLayout") and DEFAULT_CHAT_FRAME ~= thisChatFrameVar)) then
							
									if self.db.global.useScreenSizeSpecificSettings == true then
										--Res Specific
										if (type(self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].chat.windows[thisChatFrame].Positions)  ~= "nil") then
											if (type(self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].chat.windows[thisChatFrame].Positions.xOffset) ~= "nil") then
												SetChatWindowSavedPosition(
													thisChatFrame,
													self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].chat.windows[thisChatFrame].Positions.point,
													self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].chat.windows[thisChatFrame].Positions.xOffset,
													self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].chat.windows[thisChatFrame].Positions.yOffset
												)
											end
										end
										
										if (type(self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].chat.windows[thisChatFrame].Dimensions) ~= "nil") then
											if (type(self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].chat.windows[thisChatFrame].Dimensions.width) ~= "nil") then
												SetChatWindowSavedDimensions(
													thisChatFrame,
													self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].chat.windows[thisChatFrame].Dimensions.width,
													self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].chat.windows[thisChatFrame].Dimensions.height
												)
											end
										end
										
									else
									
										--Global
										if (type(self.db.profile.syncData.chat.windows[thisChatFrame].Positions)  ~= "nil") then
											if (type(self.db.profile.syncData.chat.windows[thisChatFrame].Positions.xOffset) ~= "nil") then
												SetChatWindowSavedPosition(
													thisChatFrame,
													self.db.profile.syncData.chat.windows[thisChatFrame].Positions.point,
													self.db.profile.syncData.chat.windows[thisChatFrame].Positions.xOffset,
													self.db.profile.syncData.chat.windows[thisChatFrame].Positions.yOffset
												)
											end
										end
										
										if (type(self.db.profile.syncData.chat.windows[thisChatFrame].Dimensions)  ~= "nil") then
											if (type(self.db.profile.syncData.chat.windows[thisChatFrame].Dimensions.width) ~= "nil") then
												SetChatWindowSavedDimensions(
													thisChatFrame,
													self.db.profile.syncData.chat.windows[thisChatFrame].Dimensions.width,
													self.db.profile.syncData.chat.windows[thisChatFrame].Dimensions.height
												)
											end
										end
									
									end
								
							
					
								--FCF_RestorePositionAndDimensions(thisChatFrameVar)
							end
						end, 3)
						
						
						
						
						self:ScheduleTimer(function()
							if (hasThisChatFrameChanged) then
							
								FloatingChatFrame_Update(thisChatFrame, true)

								--[[self:ScheduleTimer(function()							
									if (not self:IsModern()) then
										--Triggering this in Retail causes secret errors when chat lockdown is enabled
										local f = _G["ChatFrame" .. thisChatFrame];
										f:GetScript("OnEvent")(f, "UPDATE_FLOATING_CHAT_WINDOWS");
									else 
										
									end
									
								end, 4)]]
								
								if (not dockUpdateScheduled) then
									dockUpdateScheduled = true
									self:ScheduleTimer(function()
										FCF_DockUpdate()
									end, 5.5)
								end
								
								if (self.db.global.printDebugTextToChat == true) then
									self:Print("[Chat Window " .. thisChatFrame .. "] Triggering FCF Update.")
								end
								
							else
								
								--[[if (not IsBuiltinChatWindow(thisChatFrameVar) then)
									FCF_Close(thisChatFrameVar)
								end]]
								
								--[[if (self.db.global.printDebugTextToChat == true) then
									self:Print("[Chat Window] Closing Chat Frame " .. thisChatFrame .. ".")
								end]]
							
							end
						
						end, 4)
						
					
					
					end
					
					-- Not per-window work: schedule it once, not once per pass of the loop
					if (thisChatFrame == 1) then
						self:ScheduleTimer(function()
					
							if (C_AddOns.IsAddOnLoaded("ElvUI") == true) then
								-- Redock chat windows in ElvUI if panel docking is enabled
								local E, L, V, P, G = unpack(ElvUI);
								local CH = E:GetModule('Chat');
							
								if (CH.LeftChatWindow ~= nil) then
									CH:PositionChat(CH.LeftChatWindow);
								end
							
								if (CH.RightChatWindow ~= nil) then
									CH:PositionChat(CH.RightChatWindow);
								end
							
							end
						
						end, 5)
					end
					
					
					
					--Visible Chat Channels
					self:ScheduleTimer(function() 
					
						-- Duplicated in Taintables below
						if (not self:IsModern()) then
					
							if (self.db.profile.syncData.chat.windows[thisChatFrame]) then
								if (type(self.db.profile.syncData.chat.windows[thisChatFrame].ChatChannelsVisible) == "table") then
								
									local thisWindowChannels = {GetChatWindowChannels(thisChatFrame)}
									
									if thisWindowChannels then
						
										for i = 1, #thisWindowChannels, 2 do
											local chn, idx = thisWindowChannels[i], thisWindowChannels[i+1]
											
											if (self.db.global.printDebugTextToChat == true) then
												self:Print("[Chat Window] Removing " .. chn .. " From Window " .. thisChatFrame .. ".")
											end

											if thisChatFrameVar.RemoveChannel then
												thisChatFrameVar:RemoveChannel(chn) -- 12.0.0
											else
												ChatFrame_RemoveChannel(thisChatFrameVar, chn)
											end
											
										end
									
									end
								
									for k,v in pairs(self.db.profile.syncData.chat.windows[thisChatFrame].ChatChannelsVisible) do
									
										if (self.db.global.printDebugTextToChat == true) then
											self:Print("[Chat Window] Adding " .. v .. " To Window " .. thisChatFrame .. ".")
										end
											
										if thisChatFrameVar.AddChannel then
											thisChatFrameVar:AddChannel(v) -- 12.0.0
										else
											ChatFrame_AddChannel(thisChatFrameVar, v)
										end
																												
									end
								end
							end
							
						end -- EO Not Retail

					end, (22 + (thisChatFrame * 2)))
					
					
					
					-- Types of Chat
					self:ScheduleTimer(function() 
					
						if (self.db.profile.syncData.chat.windows[thisChatFrame]) then
					
							if (type(self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo) == "table") then
							
								if ((self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isShown == true) or (self.db.profile.syncData.chat.windows[thisChatFrame].ChatWindowInfo.isDocked)) then
							
									if (self.db.global.printDebugTextToChat == true) then
										self:Print("[Chat Window] Setting Chat Types for Window " .. thisChatFrame .. ".")
									end
									
									thisChatFrameVar:ReceiveAllPrivateMessages()
								
									if (type(self.db.profile.syncData.chat.windows[thisChatFrame].MessageTypes) == "table") then
									
										if (ChatFrame_RemoveAllMessageGroups) then
											ChatFrame_RemoveAllMessageGroups(thisChatFrameVar)
										else
											thisChatFrameVar:RemoveAllMessageGroups() -- 12.0.0
										end
										


										for k,v in pairs(self.db.profile.syncData.chat.windows[thisChatFrame].MessageTypes) do
										
											if (ChatFrame_AddMessageGroup) then
												ChatFrame_AddMessageGroup(thisChatFrameVar, v)
											else
												thisChatFrameVar:AddMessageGroup(v) -- 12.0.0 
											end


											if (self.db.global.printDebugTextToChat == true) then
												self:Print("[Chat Window] Adding " .. v .. " to Window " .. thisChatFrame .. ".")
											end
										end
									
									end
								
								end
							
							end
						
						end
						
					end, (30 + (thisChatFrame * 2)))
				
					
				end
				
				
			
				self:ScheduleTimer(function()
				
					--Fix for Leatrix Plus where Hide Combat Log is Enabled
					if (C_AddOns.IsAddOnLoaded("Leatrix_Plus") == true) then
						if (LeaPlusDB and LeaPlusDB.NoCombatLogTab == "On") then
							if ChatFrame2.isDocked then
								ChatFrame2Tab:SetText(" ")
								FCF_DockUpdate()
								if (self.db.global.printDebugTextToChat == true) then
									self:Print("[Leatrix Plus] Combat Log Tab is Hidden, fixing text.")
								end
							end
						end
					end
				
					
				end, 5)
				
			
			else
			
				LoadUIAllowSaveTime = 15
				
			end
			
			
			if (self.db.profile.syncToggles.bagOrganisation == true) then
				LoadUIAllowSaveTime = 70
			end
			
			
			
			if (doNotLoadSystemSettings ~= true) then
			
				-- Use Graphics Settings
				if (self.db.profile.syncToggles.systemGraphics == true and not self.TempData.HasPartiallyLoaded) then
			
					if (self.db.global.printDebugTextToChat == true) then
						self:Print("[Graphics Settings] Loading Settings.")
					end
					
					for k, v in pairs(self.CVars.System_Graphics) do
						if (self.db.profile.syncData.systemGraphics.cvars[v] ~= nil) then
							self:SetCVarIfChanged(v, self.db.profile.syncData.systemGraphics.cvars[v])
						end
					end
					
				end
				
				
				-- Use Audio Settings
				if (self.db.profile.syncToggles.systemAudio == true and not self.TempData.HasPartiallyLoaded) then
			
					if (self.db.global.printDebugTextToChat == true) then
						self:Print("[Audio Settings] Loading Settings.")
					end
					
					for k, v in pairs(self.CVars.System_Audio) do
						if (self.db.profile.syncData.systemAudio.cvars[v] ~= nil) then
							self:SetCVarIfChanged(v, self.db.profile.syncData.systemAudio.cvars[v])
						end
					end
					
				end
			
			end
			
			
			-- Use Modifier Keybind Settings
			if (self.db.profile.syncToggles.systemModifierKeys == true and not self.TempData.HasPartiallyLoaded) then
		
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Modifier Keybind Settings] Loading Settings.")
				end
				
				for k, v in pairs(self.CVars.System_ModifierKeys) do
					if (self.db.profile.syncData.systemModifierKeys.special[v] ~= nil) then
						SetModifiedClick(v, self.db.profile.syncData.systemModifierKeys.special[v])
					end
				end
				
			end
			
			
			self:ScheduleTimer(function()
				self.TempData.IsCurrentlyLoadingSettings = false
				self.TempData.HasPartiallyLoaded = false
				self.TempData.HasLoadedSettingsAtLeastOnce = true
				if (self.db.global.printDebugTextToChat == true) then
					self:Print("[Debug] Settings can now be saved.")
				end
			end, LoadUIAllowSaveTime)
			
			
			
		end
	
	end
	
end




function AccWideUIAceAddon:LoadEditModeSettings()
	
	if (self:SupportsGameFunction("editModeLayout") and not InCombatLockdown() and self.db.global.hasDoneFirstTimeSetup == true and type(self.db.profile.syncData.editModeLayoutID) == "number") then
				
		-- Use Edit Mode Layout
		local currentSpec = tostring(C_SpecializationInfo.GetSpecialization())
		
		if (self.db.profile.syncToggles.editModeLayout == true) and (self.db.char.useEditModeLayout["specialization" .. currentSpec] == true) then
		
			local thisEditModeLayoutID = self.db.profile.syncData.editModeLayoutID or (C_EditMode.GetEditModeDefaultLayout and C_EditMode.GetEditModeDefaultLayout() or 1)
			local thisEditModeLayoutIDGamepad = self.db.profile.syncData.editModeLayoutIDGamepad or (C_EditMode.GetEditModeDefaultLayout and C_EditMode.GetEditModeDefaultLayout() or 1)

			local currentLayout = C_EditMode.GetLayouts().activeLayout
			
			if (self:IsUsingGamepadUI()) then
			
				-- Gamepad Screen Specific Size
				if self.db.global.useScreenSizeSpecificSettings == true then
					if (self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].editModeLayoutIDGamepad
					and self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].editModeLayoutIDGamepad ~= currentLayout) then
						C_EditMode.SetActiveLayout(self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].editModeLayoutIDGamepad)
						if (self.db.global.printDebugTextToChat == true) then
							self:Print("[Debug] Loading Screen Specific Gamepad Edit Mode Layout (ID: " .. self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].editModeLayoutIDGamepad .. ").")
						end
					end	
				else -- Gamepad Layout
					if (self.db.profile.syncData.editModeLayoutIDGamepad 
					and self.db.profile.syncData.editModeLayoutIDGamepad ~= currentLayout) then
						C_EditMode.SetActiveLayout(self.db.profile.syncData.editModeLayoutIDGamepad)
						if (self.db.global.printDebugTextToChat == true) then
							self:Print("[Debug] Loading Gamepad Edit Mode Layout (ID: " .. self.db.profile.syncData.editModeLayoutIDGamepad .. ").")
						end
					end	
				end
				
			else
			
				-- Desktop Screen Specific Size Layout
				if self.db.global.useScreenSizeSpecificSettings == true then
					if (self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].editModeLayoutID 
					and self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].editModeLayoutID ~= currentLayout) then
						C_EditMode.SetActiveLayout(self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].editModeLayoutID)
						if (self.db.global.printDebugTextToChat == true) then
							self:Print("[Debug] Loading Screen Specific Desktop Edit Mode Layout (ID: " .. self.db.profile.syncData.screenResolutionSpecific[self.TempData.ScreenRes].editModeLayoutID .. ").")
						end
					end	
				else -- Desktop Layout
					if (self.db.profile.syncData.editModeLayoutID
					and self.db.profile.syncData.editModeLayoutID ~= currentLayout) then
						C_EditMode.SetActiveLayout(self.db.profile.syncData.editModeLayoutID)
						if (self.db.global.printDebugTextToChat == true) then
							self:Print("[Debug] Loading Desktop Edit Mode Layout (ID: " .. self.db.profile.syncData.editModeLayoutID .. ").")
						end
					end	
				end
			
			end

			
			-- If CooldownManagerCentered is installed, changing the EditMode Layout this way makes any custom CD bars visible, whether they should do or not.
			-- So let's refresh their visibility status. https://www.curseforge.com/wow/addons/cooldown-manager-centered
			if (C_AddOns.IsAddOnLoaded("CooldownManagerCentered") == true) then
			
				self:ScheduleTimer(function() 
					if (self.db.global.printDebugTextToChat == true) then
						self:Print("[Debug] CooldownManagerCentered installed, refreshing visibility of custom CD bars.")
					end
				
					if (CooldownManagerCentered and CooldownManagerCentered.ns and CooldownManagerCentered.ns.CMCVisibility) then
						CooldownManagerCentered.ns.CMCVisibility:UpdateAll()	
					end
				end, 0.5)
			
			end
			
			
	
		end
	
	end

end


function AccWideUIAceAddon:ForceLoadSettings() 
	self.TempData.HasPartiallyLoaded = false
	if (not InCombatLockdown() and not IsEncounterInProgress()) then
		if (C_AddOns.IsAddOnLoaded("EditModeExpanded") == true and not self.TempData.EditModeExpandedTriggered) then
			 self.TempData.EditModeExpandedTriggered = true
		end
		self:CancelAllTimers(); 
		self:Print(L["ACCWUI_DEBUG_TXT_FORCELOAD"]);
		self:LoadUISettings();
	else
		self:Print(L["ACCWUI_WAIT_TILL_COMBAT"])
		self.TempData.LoadSettingsAfterCombat = true
	end
end



function AccWideUIAceAddon:LoadMinimapTrackingSettings()

	if (self:SupportsGameFunction("minimapTracking") and self.db.profile.syncToggles.minimapTracking == true) then
			
		if (self.db.global.printDebugTextToChat == true) then
			self:Print("[Minimap Tracking] Loading Settings.")
		end
	
		for k, v in pairs(self.CVars.MinimapTracking) do
			if (self.db.profile.syncData.minimapTracking.cvars[v] ~= nil) then
				self:SetCVarIfChanged(v, self.db.profile.syncData.minimapTracking.cvars[v])
			end
		end
		
		for i = 1, C_Minimap.GetNumTrackingTypes() do
		
			local thisTrackingType = C_Minimap.GetTrackingInfo(i)
			
			if (thisTrackingType and self.db.profile.syncData.minimapTracking.special[tostring(thisTrackingType.name)]) then
									
				MinimapUtil.SetTrackingFilterByFilterIndex(i, self.db.profile.syncData.minimapTracking.special[thisTrackingType.name] == "true" and true or false);
			
			end
		
		end
	
	end 

end


function AccWideUIAceAddon:RetailTaintableLoadAll() 
	
	if (self:IsModern() and not InCombatLockdown() and not IsEncounterInProgress()) then
		self:RetailTaintableLoadDamageMeter(true) 
		self:RetailTaintableLoadChat(true)
		self:Print("[Midnight] Loaded all Midnight Settings.")
		StaticPopup_Show("ACCWIDEUI_LOAD_REQUIREDRELOAD")
	end

end

function AccWideUIAceAddon:RetailTaintableLoadDamageMeter(skipLoadMessage) 

	if (self:IsModern() and not InCombatLockdown() and not IsEncounterInProgress()) then
	
		if (self.db.profile.syncData.retailTaintables.damageMeter.special.settings) then
		
			if next(self.db.profile.syncData.retailTaintables.damageMeter.special.settings) then
		
				DamageMeterPerCharacterSettings = CopyTable(self.db.profile.syncData.retailTaintables.damageMeter.special.settings)
				
				DamageMeter:LoadSavedWindowDataList()
				
				-- Create Windows
				--[[for i = 1, DamageMeter:GetMaxSessionWindowCount() do 
					DamageMeter:ShowNewSessionWindow()
				end]]
				
				for i = 1, DamageMeter:GetMaxSessionWindowCount() do 
					local thisDamageMeter = DamageMeter:GetSessionWindow(i) -- DamageMeterSessionWindow1 / 2 / 3
					
					if (thisDamageMeter) then
						--Hide Windows we don't need
						if (self.db.profile.syncData.retailTaintables.damageMeter.special.settings.windowDataList[i]) then
						
							if (DamageMeter:CanHideSessionWindow(thisDamageMeter)) then
								if (self.db.profile.syncData.retailTaintables.damageMeter.special.settings.windowDataList[i].shown == true) then
									thisDamageMeter:Show()
								else
									DamageMeter:HideSessionWindow(thisDamageMeter) --thisDamageMeter:Hide()
								end
							end
							
						else
							--Hide if we have no saved info
							if (DamageMeter:CanHideSessionWindow(thisDamageMeter)) then
								DamageMeter:HideSessionWindow(thisDamageMeter) --thisDamageMeter:Hide()
							end
						end
					
					end
					
					
					self:ScheduleTimer(function() 
					
						local thisDamageMeter = DamageMeter:GetSessionWindow(i) 
						
						if (self.db.global.printDebugTextToChat == true) then
							self:Print("[Midnight Damage Meter] Check WDL for DM " .. i)
						end
					
						if (thisDamageMeter and self.db.profile.syncData.retailTaintables.damageMeter.special.settings.windowDataList[i]) then
						
							if (self.db.global.printDebugTextToChat == true) then
								self:Print("[Midnight Damage Meter] WDL for DM " .. i)
							end
						
							thisDamageMeter:SetDamageMeterType(self.db.profile.syncData.retailTaintables.damageMeter.special.settings.windowDataList[i].damageMeterType)
							--DamageMeter:SetSessionWindowDamageMeterType(thisDamageMeter, self.db.profile.syncData.retailTaintables.damageMeter.special.settings.windowDataList[i].damageMeterType)
							
							thisDamageMeter:SetLocked(self.db.profile.syncData.retailTaintables.damageMeter.special.settings.windowDataList[i].locked)
							--DamageMeter:SetSessionWindowLocked(thisDamageMeter, self.db.profile.syncData.retailTaintables.damageMeter.special.settings.windowDataList[i].locked)
							
							if (DamageMeter:CanMoveOrResizeSessionWindow(thisDamageMeter)) then
							
								self:ScheduleTimer(function() 
									if (self.db.profile.syncData.retailTaintables.damageMeter.special.size[i]) then -- First window is set via Edit Mode
									
										if (self.db.global.printDebugTextToChat == true) then
											self:Print("[Midnight Damage Meter] Set Size for DM " .. i)
										end
									
										thisDamageMeter:SetSize(
											self.db.profile.syncData.retailTaintables.damageMeter.special.size[i].x,
											self.db.profile.syncData.retailTaintables.damageMeter.special.size[i].y
										)
									end
								end, 0.3)
								
								
								self:ScheduleTimer(function() 
									if (self.db.profile.syncData.retailTaintables.damageMeter.special.position[i]) then -- First window is set via Edit Mode
									
										if (self.db.global.printDebugTextToChat == true) then
											self:Print("[Midnight Damage Meter] Set Position for DM " .. i)
										end
									
										thisDamageMeter:ClearAllPoints()
										thisDamageMeter:SetUserPlaced(true)
										thisDamageMeter:SetPoint(
											self.db.profile.syncData.retailTaintables.damageMeter.special.position[i].point,
											UIParent,
											self.db.profile.syncData.retailTaintables.damageMeter.special.position[i].relativePoint,
											self.db.profile.syncData.retailTaintables.damageMeter.special.position[i].offsetX,
											self.db.profile.syncData.retailTaintables.damageMeter.special.position[i].offsetY
										)
										thisDamageMeter:StopMovingOrSizing()
									end
								end, 0.6)
							
							end
							
						end
					
					end, 0.3)
					
				end
			
			end
			
			self:Print("[Midnight] Loaded Damage Meter Settings.")
			
			if not skipLoadMessage then
				StaticPopup_Show("ACCWIDEUI_LOAD_REQUIREDRELOAD")
			end
			
		end
	
		
	end

end


function AccWideUIAceAddon:RetailTaintableLoadChat(skipLoadMessage)
	
	if (self:IsModern() and not InCombatLockdown() and not IsEncounterInProgress()) then
	
		-- Visible Chat Channels
		for thisChatFrame = 1, NUM_CHAT_WINDOWS do -- 12.0.0 Constants.ChatFrameConstants.MaxChatWindows
		
			local thisChatFrameVar = _G["ChatFrame" .. thisChatFrame]
	
			if (self.db.profile.syncData.retailTaintables.chat.windows[thisChatFrame]) then
				if (type(self.db.profile.syncData.retailTaintables.chat.windows[thisChatFrame].ChatChannelsVisible) == "table") then
				
					local thisWindowChannels = {GetChatWindowChannels(thisChatFrame)}
					
					if thisWindowChannels then
		
						for i = 1, #thisWindowChannels, 2 do
							local chn, idx = thisWindowChannels[i], thisWindowChannels[i+1]
							
							if (self.db.global.printDebugTextToChat == true) then
								self:Print("[Midnight Chat Window] Removing " .. chn .. " From Window " .. thisChatFrame .. ".")
							end

							if thisChatFrameVar.RemoveChannel then
								thisChatFrameVar:RemoveChannel(chn) -- 12.0.0
							else
								ChatFrame_RemoveChannel(thisChatFrameVar, chn)
							end
							
						end
					
					end
				
					for k,v in pairs(self.db.profile.syncData.retailTaintables.chat.windows[thisChatFrame].ChatChannelsVisible) do
					
						if (self.db.global.printDebugTextToChat == true) then
							self:Print("[Midnight Chat Window] Adding " .. v .. " To Window " .. thisChatFrame .. ".")
						end
							
						if thisChatFrameVar.AddChannel then
							thisChatFrameVar:AddChannel(v) -- 12.0.0
						else
							ChatFrame_AddChannel(thisChatFrameVar, v)
						end
																								
					end
				end
				
				
				
			end
		
		end
		
		-- Channel Order
		for k, v in pairs(self.db.profile.syncData.chat.channelOrder) do
			
			local id, name, instanceID, isCommunitiesChannel = GetChannelName(v)
			
			if (id ~= k) then
				-- Move Channel
				C_ChatInfo.SwapChatChannelsByChannelIndex(id, k)
			end
			
		end

		self:Print("[Midnight] Loaded Chat Tab Settings.")
		
		if not skipLoadMessage then
			StaticPopup_Show("ACCWIDEUI_LOAD_REQUIREDRELOAD")
		end
		
	end
	
end 