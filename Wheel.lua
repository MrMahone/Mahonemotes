local _, ns = ...
local Spiral = ns.Spiral
local L = ns.L

local Wheel = {}
ns.Wheel = Wheel

local MASK = "Interface\\CHARACTERFRAME\\TempPortraitAlphaMask"
local OUTER_SIZE, INNER_SIZE = 64, 48
local INNER_RADIUS, RING_BOUNDARY = 0.47, 0.7 -- Anteile des Außenradius

local state = Spiral.New(#ns.Pages)
local innerSlot -- aktives Feld im Innenring oder nil
local cx, cy = 0, 0
local openedAt = 0
local sticky = false
local outerSlots, innerSlots = {}, {}

-- Vollbild-Fangframe: nimmt Klicks und Mausrad, solange das Rad offen ist
local catcher = CreateFrame("Frame", "MahonemotesCatcher", UIParent)
catcher:SetAllPoints(UIParent)
catcher:SetFrameStrata("FULLSCREEN_DIALOG")
catcher:EnableMouse(true)
catcher:EnableMouseWheel(true)
catcher:Hide()
tinsert(UISpecialFrames, "MahonemotesCatcher") -- Escape schließt

local wheel = CreateFrame("Frame", nil, catcher)

local disk = wheel:CreateTexture(nil, "BACKGROUND")
disk:SetAllPoints()
disk:SetTexture(MASK)
disk:SetVertexColor(0, 0, 0, 0.55)

-- Fläche des Innenrings, hebt die Grenze zum Außenring ab
local innerDisk = wheel:CreateTexture(nil, "BORDER", nil, 1)
innerDisk:SetPoint("CENTER")
innerDisk:SetTexture(MASK)
innerDisk:SetVertexColor(0.16, 0.16, 0.2, 0.6)

local hub = wheel:CreateTexture(nil, "BORDER", nil, 2)
hub:SetPoint("CENTER")
hub:SetTexture(MASK)
hub:SetVertexColor(0.12, 0.12, 0.12, 0.9)

local pointer = wheel:CreateTexture(nil, "OVERLAY")
pointer:SetSize(10, 10)
pointer:SetTexture(MASK)
pointer:SetVertexColor(1, 0.82, 0)

local title = wheel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("CENTER", 0, 6)

local pageText = wheel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
pageText:SetPoint("TOP", title, "BOTTOM", 0, -2)

local function MakeSlot(size)
	local f = CreateFrame("Frame", nil, wheel)
	f:SetSize(size, size)
	f.bg = f:CreateTexture(nil, "ARTWORK")
	f.bg:SetAllPoints()
	f.bg:SetTexture(MASK)
	f.text = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	f.text:SetPoint("CENTER")
	f.text:SetWidth(size + 16)
	return f
end

for i = 1, Spiral.SEGMENTS do
	outerSlots[i] = MakeSlot(OUTER_SIZE)
end
for i = 1, Spiral.INNER do
	innerSlots[i] = MakeSlot(INNER_SIZE)
end

local function Current()
	if innerSlot then
		return ns.Inner[innerSlot]
	end
	return state.slot and ns.Pages[state.page][state.slot]
end

local function Paint(f, e, active)
	f:SetShown(e ~= nil)
	if not e then
		return
	end
	f.text:SetText(e.label)
	if active then
		f.bg:SetVertexColor(1, 0.82, 0, 0.95)
		f.text:SetTextColor(0, 0, 0)
	else
		f.bg:SetVertexColor(0.1, 0.1, 0.1, 0.85)
		f.text:SetTextColor(1, 1, 1)
	end
end

local function Refresh()
	local page = ns.Pages[state.page]
	for i, f in ipairs(outerSlots) do
		Paint(f, page[i], i == state.slot)
	end
	for i, f in ipairs(innerSlots) do
		Paint(f, ns.Inner[i], i == innerSlot)
	end
	local cur = Current()
	title:SetText(cur and cur.label or "")
	pageText:SetText(L.PAGE:format(state.page, state.pages))
end

local function Place(slots, n, r)
	for i, f in ipairs(slots) do
		local a = math.rad((i - 1) * 360 / n)
		f:ClearAllPoints()
		f:SetPoint("CENTER", wheel, "CENTER", math.sin(a) * r, math.cos(a) * r)
	end
end

function Wheel:ApplyLayout()
	local r, dz = ns.db.radius, ns.db.deadzone
	local boundary = r * RING_BOUNDARY
	wheel:SetSize(2 * r + OUTER_SIZE + 16, 2 * r + OUTER_SIZE + 16)
	innerDisk:SetSize(2 * boundary, 2 * boundary)
	hub:SetSize(2 * dz, 2 * dz)
	Place(outerSlots, Spiral.SEGMENTS, r)
	Place(innerSlots, Spiral.INNER, r * INNER_RADIUS)
	state.deadzone = boundary
end

function Wheel:IsOpen()
	return catcher:IsShown()
end

function Wheel:Open()
	local scale = UIParent:GetEffectiveScale()
	local x, y = GetCursorPosition()
	-- Rad am Cursor, aber vollständig auf dem Bildschirm halten
	local hw, hh = wheel:GetWidth() / 2, wheel:GetHeight() / 2
	cx = math.min(math.max(x / scale, hw), UIParent:GetWidth() - hw)
	cy = math.min(math.max(y / scale, hh), UIParent:GetHeight() - hh)
	wheel:ClearAllPoints()
	wheel:SetPoint("CENTER", UIParent, "BOTTOMLEFT", cx, cy)
	Spiral.Reset(state)
	innerSlot = nil
	sticky = false
	openedAt = GetTime()
	Refresh()
	catcher:Show()
end

function Wheel:Close()
	catcher:Hide()
end

function Wheel:Confirm()
	local e = Current()
	self:Close()
	if e then
		ns.PerformEmote(e.token)
	end
end

function Wheel:KeyDown()
	if catcher:IsShown() then
		-- Sticky-Modus: erneuter Tastendruck wählt
		if sticky then
			self:Confirm()
		end
		return
	end
	self:Open()
end

function Wheel:KeyUp()
	if not catcher:IsShown() or sticky then
		return
	end
	if Current() then
		self:Confirm()
	elseif GetTime() - openedAt < ns.db.hold then
		sticky = true
	else
		self:Close()
	end
end

catcher:SetScript("OnUpdate", function()
	local scale = UIParent:GetEffectiveScale()
	local x, y = GetCursorPosition()
	local dx, dy = x / scale - cx, y / scale - cy
	local page, slot, inner = state.page, state.slot, innerSlot
	-- Außenring: Spiral-Totzone ist die Ringgrenze, innen bleibt state.slot nil
	Spiral.Update(state, dx, dy)
	local len = math.sqrt(dx * dx + dy * dy)
	local dz = ns.db.deadzone
	innerSlot = (len >= dz and len < state.deadzone) and Spiral.InnerSlot(dx, dy) or nil
	if state.page ~= page or state.slot ~= slot or innerSlot ~= inner then
		Refresh()
	end
	if len < dz then
		pointer:Hide()
	else
		pointer:ClearAllPoints()
		pointer:SetPoint("CENTER", wheel, "CENTER", dx / len * dz, dy / len * dz)
		pointer:Show()
	end
end)

catcher:SetScript("OnMouseDown", function(_, button)
	if button == "LeftButton" then
		Wheel:Confirm()
	else
		Wheel:Close()
	end
end)

catcher:SetScript("OnMouseWheel", function(_, delta)
	Spiral.Turn(state, -delta)
	Refresh()
end)

catcher:SetScript("OnHide", function()
	sticky = false
end)
