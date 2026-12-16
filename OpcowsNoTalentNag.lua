-- Hides the "You have unspent Talent points" reminder bubble on the micro bar.

local TEXT = TALENT_MICRO_BUTTON_UNSPENT_TALENTS

local function IsNag(text)
	return TEXT and text == TEXT
end

local function HideNag(parent)
	if HelpTip and HelpTip.Hide then
		HelpTip:Hide(parent or UIParent, TEXT)
		if parent ~= UIParent then HelpTip:Hide(UIParent, TEXT) end
	end
end

if HelpTip and HelpTip.Show then
	hooksecurefunc(HelpTip, "Show", function(_, parent, info)
		if info and IsNag(info.text) then HideNag(parent) end
	end)
end

if MainMenuMicroButton_ShowAlert then
	hooksecurefunc("MainMenuMicroButton_ShowAlert", function(button, text)
		if not IsNag(text) then return end
		if MainMenuMicroButton_HideAlert then MainMenuMicroButton_HideAlert(button) end
		HideNag(button)
	end)
end
