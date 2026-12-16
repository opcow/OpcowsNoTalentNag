-- Hides the "You have unspent Talent points" reminder bubble on the micro bar.
--
-- Taint: calling Blizzard's HelpTip:Hide or MainMenuMicroButton_HideAlert from
-- addon code taints their state, and that spread to the action bars (they
-- vanished in combat). So this never calls Blizzard code or writes Blizzard
-- fields: after a bubble is shown it finds the frame and only sets its alpha
-- and mouse, which run no Blizzard scripts.

local TEXT = TALENT_MICRO_BUTTON_UNSPENT_TALENTS
local hidden = setmetatable({}, { __mode = "k" }) -- frames we made see-through

local function Says(region)
	if not (region and region.GetText) then return false end
	local t = region:GetText()
	if t == nil or (issecretvalue and issecretvalue(t)) then return false end
	return t == TEXT
end

local function IsNag(frame)
	if Says(frame.Text) then return true end
	for _, r in ipairs({ frame:GetRegions() }) do
		if Says(r) then return true end
	end
	return false
end

-- The see-through bubble mustn't eat clicks meant for the buttons under it:
-- mouse off for it and its children (the X), remembering which had it on.
local function MouseOff(frame, list)
	if frame.IsMouseEnabled and frame:IsMouseEnabled() then
		frame:EnableMouse(false)
		list[#list + 1] = frame
	end
	for _, child in ipairs({ frame:GetChildren() }) do MouseOff(child, list) end
	return list
end

local function Check(frame)
	if hidden[frame] then
		-- a pooled bubble reused for another tip gets its alpha and mouse back
		if not (frame:IsShown() and IsNag(frame)) then
			frame:SetAlpha(1)
			for _, f in ipairs(hidden[frame]) do f:EnableMouse(true) end
			hidden[frame] = nil
		end
	elseif frame:IsShown() and IsNag(frame) then
		frame:SetAlpha(0)
		hidden[frame] = MouseOff(frame, {})
	end
end

local function Scan(...)
	for i = 1, select("#", ...) do
		local parent = select(i, ...)
		if parent and parent.GetChildren then
			for _, child in ipairs({ parent:GetChildren() }) do
				if not (child.IsForbidden and child:IsForbidden()) then Check(child) end
			end
		end
	end
	for frame in pairs(hidden) do Check(frame) end
end

if not TEXT then return end

if HelpTip and HelpTip.Show then
	hooksecurefunc(HelpTip, "Show", function(_, parent) Scan(UIParent, parent) end)
end

if MainMenuMicroButton_ShowAlert then
	hooksecurefunc("MainMenuMicroButton_ShowAlert", function(button) Scan(UIParent, button) end)
end
