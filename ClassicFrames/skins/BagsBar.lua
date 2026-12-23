if not _G.BagsBar then return end

hooksecurefunc(MainMenuBarBackpackButton, "SetCountShown", function(self)
	self.FreeSlots:SetShown(true)
end)