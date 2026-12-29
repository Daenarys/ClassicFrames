local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(self, event, name)
    AlertFrame:ClearAllPoints()
    AlertFrame:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 175)

    GroupLootContainer.ignoreFramePositionManager = true
    GroupLootContainer:ClearAllPoints()
    GroupLootContainer:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 175)
end)