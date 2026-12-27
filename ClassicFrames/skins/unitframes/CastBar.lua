local function SkinCastbar(frame)
	hooksecurefunc(frame, "HandleInterruptOrSpellFailed", function(self, _, event)
		if self.Text then
			if event == "UNIT_SPELLCAST_FAILED" then
				self.Text:SetText(FAILED)
			else
				self.Text:SetText(INTERRUPTED)
			end
		end
	end)
end

SkinCastbar(PlayerCastingBarFrame)
SkinCastbar(TargetFrame.spellbar)
SkinCastbar(FocusFrame.spellbar)

for _, frame in _G.pairs(_G.BossTargetFrameContainer.BossTargetFrames) do
	SkinCastbar(frame.spellbar)
end