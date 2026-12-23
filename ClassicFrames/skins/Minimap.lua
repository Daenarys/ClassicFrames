if not _G.MinimapCluster then return end

hooksecurefunc(MinimapCluster, "SetHeaderUnderneath", function(self)
	self.ZoneTextButton:ClearAllPoints()
	self.ZoneTextButton:SetPoint("TOP", 15, -6)
end)