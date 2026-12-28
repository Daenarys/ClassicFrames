if not _G.MinimapCluster then return end

hooksecurefunc(MinimapCluster, "SetHeaderUnderneath", function(self)
	self.ZoneTextButton:ClearAllPoints()
	self.ZoneTextButton:SetPoint("TOP", 15, -4)
end)

MinimapCluster.ZoneTextButton.BorderTop:ClearAllPoints()
MinimapCluster.ZoneTextButton.BorderTop:SetPoint("TOPLEFT")

MinimapCluster.Tracking:ClearAllPoints()
MinimapCluster.Tracking:SetPoint("RIGHT", MinimapCluster.ZoneTextButton, "LEFT", -2, -2)

GameTimeFrame:ClearAllPoints()
GameTimeFrame:SetPoint("TOPLEFT", MinimapCluster.ZoneTextButton, "TOPRIGHT", 1, 0)