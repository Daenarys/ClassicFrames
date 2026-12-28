-- Dropdowns listed here get the dialog border, everything else gets the tooltip border.
-- Frames are looked up when a menu opens, so frames from addons that load later still match.
local DIALOG_OWNERS = {
	"AddonList.Dropdown",
	"AuctionHouseFrame.CommoditiesSellFrame.Duration.Dropdown",
	"AuctionHouseFrame.ItemSellFrame.Duration.Dropdown",
	"BankPanel.TabSettingsMenu.BorderBox.IconTypeDropdown",
	"BankPanel.TabSettingsMenu.DepositSettingsMenu.ExpansionFilterDropdown",
	"CalendarCreateEventFrame.AMPMDropdown",
	"CalendarCreateEventFrame.EventTypeDropdown",
	"CalendarCreateEventFrame.HourDropdown",
	"CalendarCreateEventFrame.MinuteDropdown",
	"ClubFinderCommunityAndGuildFinderFrame.OptionsList.ClubFilterDropdown",
	"ClubFinderCommunityAndGuildFinderFrame.OptionsList.SortByDropdown",
	"ClubFinderGuildFinderFrame.OptionsList.ClubFilterDropdown",
	"ClubFinderGuildFinderFrame.OptionsList.ClubSizeDropdown",
	"CommunitiesFrame.GuildMemberListDropdown",
	"CommunitiesFrame.StreamDropdown",
	"CompactRaidFrameManagerDisplayFrameModeControlDropdown",
	"CompactRaidFrameManagerDisplayFrameRestrictPingsDropdown",
	"CooldownViewerSettings.LayoutDropdown",
	"CurrencyTransferMenu.Content.SourceSelector.Dropdown",
	"DelvesCompanionAbilityListFrame.DelvesCompanionRoleDropdown",
	"DelvesDifficultyPickerFrame.Dropdown",
	"DressUpFrameCustomSetDropdown",
	"EditModeManagerFrame.LayoutDropdown",
	"EncounterJournalInstanceSelect.ExpansionDropdown",
	"FriendsFrameStatusDropdown",
	"GearManagerPopupFrame.BorderBox.IconTypeDropdown",
	"GroupLootHistoryFrame.EncounterDropdown",
	"HeirloomsJournal.ClassDropdown",
	"HonorFrameTypeDropdown",
	"HousingDashboardFrame.HouseInfoContent.HouseDropdown",
	"ItemUpgradeFrame.ItemInfo.Dropdown",
	"LFDQueueFrameTypeDropdown",
	"LFGListEntryCreationActivityDropdown",
	"LFGListEntryCreationGroupDropdown",
	"LFGListEntryCreationPlayStyleDropdown",
	"LFGListFrame.EntryCreation.VoiceChat.Dropdown",
	"MacroPopupFrame.BorderBox.IconTypeDropdown",
	"MerchantFrame.FilterDropdown",
	"PlayerSpellsFrame.TalentsFrame.LoadSystem.Dropdown",
	"RaidFinderQueueFrameSelectionDropdown",
	"ReportFrame.ReportingMajorCategoryDropdown",
	"TimeManagerAlarmTimeFrame.AMPMDropdown",
	"TimeManagerAlarmTimeFrame.HourDropdown",
	"TimeManagerAlarmTimeFrame.MinuteDropdown",
	"TrainingGroundsFrameTypeDropdown",
	"TransmogFrame.OutfitPopup.BorderBox.IconTypeDropdown",
	"TransmogFrame.WardrobeCollection.TabContent.ItemsFrame.WeaponDropdown",
	"TransmogFrame.WardrobeCollection.TabContent.ItemsFrame.WeaponSheatheDropdown",
	"WardrobeCollectionFrame.ItemsCollectionFrame.WeaponDropdown",
	"WhoFrameDropdown",
	"WorldMapFrame.overlayFrames.1",
}

-- Split the paths once at load, so opening a menu allocates nothing for the lookup.
for i, path in ipairs(DIALOG_OWNERS) do
	local keys = {}
	for key in path:gmatch("[^.]+") do
		keys[#keys + 1] = tonumber(key) or key
	end
	DIALOG_OWNERS[i] = keys
end

local function Resolve(keys)
	local object = _G
	for i = 1, #keys do
		object = object[keys[i]]
		if not object then return end
	end
	return object
end

local function IsDialogMenu(owner)
	if not owner then return false end

	-- Pooled dropdowns have no fixed path.
	if EditModeSystemSettingsDialog then
		for _, frame in next, { EditModeSystemSettingsDialog.Settings:GetChildren() } do
			if frame.Dropdown == owner then return true end
		end
	end

	local situations = TransmogFrame and TransmogFrame.WardrobeCollection.TabContent.SituationsFrame
	if situations and situations.SituationFramePool then
		for frame in situations.SituationFramePool:EnumerateActive() do
			if frame.Dropdown == owner then return true end
		end
	end

	for _, keys in ipairs(DIALOG_OWNERS) do
		if Resolve(keys) == owner then return true end
	end

	return false
end

-- skins caches one border per pooled menu frame, so every open submenu level keeps its own.
local DIALOG = { template = "DialogBorderDarkTemplate", left = -8, top = 5, right = 8, bottom = 2, skins = {} }
local TOOLTIP = { template = "TooltipBackdropTemplate", left = -3, top = -1, right = 3, bottom = 7, skins = {} }

local function GetSkin(menu, style)
	local skin = style.skins[menu]
	if not skin then
		skin = CreateFrame("Frame", nil, menu, style.template)
		skin:SetPoint("TOPLEFT", menu, "TOPLEFT", style.left, style.top)
		skin:SetPoint("BOTTOMRIGHT", menu, "BOTTOMRIGHT", style.right, style.bottom)
		skin:SetUsingParentLevel(true)
		-- Menu frames are recycled. Stay hidden after this menu closes.
		skin:HookScript("OnHide", skin.Hide)
		style.skins[menu] = skin
	end
	return skin
end

-- Returns false for menus using the "c" style, which keep their own art.
local function SkinFrame(menu, style)
	for _, region in ipairs({ menu:GetRegions() }) do
		if region:IsObjectType("Texture") then
			local atlas = region:GetAtlas()
			if atlas == "common-dropdown-c-bg" then
				return false
			elseif atlas == "common-dropdown-bg" then
				region:SetAlpha(0)
			end
		end
	end

	GetSkin(menu, style):Show()
	return true
end

-- One submenu callback per style, instead of a new closure on every open.
for _, style in ipairs({ DIALOG, TOOLTIP }) do
	style.onSubmenu = function(submenu)
		SkinFrame(submenu, style)
	end
end

local function SkinMenu(manager, owner, menuDescription)
	local menu = manager:GetOpenMenu()
	if not menu then return end

	local style = IsDialogMenu(owner) and DIALOG or TOOLTIP
	if not SkinFrame(menu, style) then return end

	-- The root menu already exists, so this only runs for submenus.
	menuDescription:AddMenuAcquiredCallback(style.onSubmenu)
end

local manager = Menu.GetManager()
if manager then
	hooksecurefunc(manager, "OpenMenu", SkinMenu)
	hooksecurefunc(manager, "OpenContextMenu", SkinMenu)
end

local CHECK_COORDS = {
	["common-dropdown-ticksquare"]             = { 0.5, 1, 0, 0.5 },
	["common-dropdown-icon-checkmark-yellow"]  = { 0, 0.5, 0, 0.5 },
	["common-dropdown-tickradial"]             = { 0.5, 1, 0.5, 1 },
	["common-dropdown-icon-radialtick-yellow"] = { 0, 0.5, 0.5, 1 },
}

-- The hook receives the compositor, and the new font string is its last attachment.
hooksecurefunc(CompositorMixin, "AttachFontString", function(compositor)
	local attachments = compositor.attachments
	if not attachments then return end

	-- Only the new one, so fonts already set on earlier strings are left alone.
	attachments[#attachments]:SetFontObject(GameFontHighlightSmallLeft)

	-- Check and radio textures are attached before their label.
	for _, widget in ipairs(attachments) do
		if widget:GetObjectType() == "Texture" then
			local coords = CHECK_COORDS[widget:GetAtlas()]
			if coords then
				widget:SetSize(16, 16)
				widget:SetTexture([[Interface\Common\UI-DropDownRadioChecks]])
				widget:SetTexCoord(unpack(coords))
			end
		end
	end
end)