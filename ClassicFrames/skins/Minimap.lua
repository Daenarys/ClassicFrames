if not _G.MinimapCluster then return end

hooksecurefunc(MinimapCluster, "SetHeaderUnderneath", function(self)
	self.ZoneTextButton:ClearAllPoints()
	self.ZoneTextButton:SetPoint("TOP", 15, -6)
end)

MinimapZoneText:ClearAllPoints()
MinimapZoneText:SetPoint("LEFT", MinimapCluster.ZoneTextButton, "LEFT", 7, 1)

MinimapCluster.Tracking:ClearAllPoints()
MinimapCluster.Tracking:SetPoint("RIGHT", MinimapCluster.ZoneTextButton, "LEFT", -2, 0)

Minimap:HookScript("OnEvent", function(self, event, ...)
	if event == "PLAYER_ENTERING_WORLD" then
		TimeManagerClockButton:ClearAllPoints()
		TimeManagerClockButton:SetPoint("TOPRIGHT", MinimapCluster.ZoneTextButton, "TOPRIGHT", -4, 2)
	end
end)