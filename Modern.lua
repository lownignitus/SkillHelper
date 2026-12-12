-- Title: Skill Helper
-- Author: JerichoHM, LownIgnitus
-- Desc: The Modern layout: a row of round profession icons, each in a ring that fills with its skill

local addonName, ns = ...

-- Ring size and the width of its ring, in pixels at UI scale 1. The gap
-- is between rings, the padding around the row.
local RING_SIZE = 40
local RING_EDGE = 4
local RING_GAP  = 6
local PADDING   = 2

-- The extra spell's icon, and the least gap between it and a ring.
local SPELL_SIZE = 22
local SPELL_GAP  = 3

-- A spell icon is tucked between its ring and the next: centered on the
-- gap after its ring (SPELL_ALONG from the ring's center, along the row
-- or column), and moved in toward the row as far as SPELL_GAP from both
-- rings allows (SPELL_OUT from the row's center line). SPELL_STRIP is
-- how far it reaches past the rings' side, SPELL_END past the last ring
-- of a row or the first of a column.
local SPELL_ALONG = (RING_SIZE + RING_GAP) / 2
local SPELL_OUT   = math.ceil(math.sqrt(math.max(0,
	(RING_SIZE / 2 + SPELL_SIZE / 2 + SPELL_GAP) ^ 2 - SPELL_ALONG ^ 2)))
local SPELL_STRIP = SPELL_OUT + SPELL_SIZE / 2 - RING_SIZE / 2
local SPELL_END   = SPELL_ALONG + SPELL_SIZE / 2 - RING_SIZE / 2

-- Blizzard's round mask, used with these wrap modes on round icons in the
-- PvP UI and the reward track (PVPUITemplates.xml, RewardTrackTemplates.xml).
-- iLvLr's Modern style cuts its rings the same way.
local CIRCLE_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local MASK_WRAP   = "CLAMPTOBLACKADDITIVE"

-- How much of each side of a profession icon to leave out. Blizzard's
-- icons have a thin dark frame drawn into the image, which showed inside
-- the circle at its top and left edges; this keeps only the art.
local ICON_CROP = 0.07

-- The lowest alpha the icon and its black disc fade to. Modern fades
-- each part and the window stays at full alpha: with the Minimum alpha
-- setting at S, the icon and disc fade to ICON_FLOOR + (1 - ICON_FLOOR)
-- * S, from 0.5 to 1, and the track and fill to S, from 0 to 1. The
-- track and fill are full discs under the icon, so they fade further,
-- and the black disc, fading with the icon, hides them further still.
local ICON_FLOOR = 0.5

-- The professions book at one end of the rings, a little larger than a
-- ring: the professions book's own portrait (Blizzard_ProfessionsBook.lua
-- :222), cut round, in the golden minimap button ring, the pairing
-- Blizzard uses in ItemDisplay.xml:78-87. The ring texture is 64 pixels
-- with the ring's center at (19, 18) from its top left and an outer
-- diameter of about 37 (a hypothesis from that pairing and the minimap
-- buttons), so it is scaled to BOOK_SIZE. The portrait sits over the
-- ring's inner part, BOOK_EDGE in from its outer edge, which thins it.
local BOOK_SIZE      = 44
local BOOK_EDGE      = 4
local BOOK_ART       = "Interface\\Spellbook\\Spellbook-Icon"
local BOOK_RING      = "Interface\\Minimap\\MiniMap-TrackingBorder"
local BOOK_RING_FILE = 64
local BOOK_RING_SPAN = 37
local BOOK_RING_X    = 19
local BOOK_RING_Y    = 18

-- The bag bar's arrow (MainMenuBarBagButtonTemplates.xml:63-87), between
-- the book and the rings: its size along the rings and across them, and
-- the gap on each side. The art points left at no rotation. The gaps
-- leave room for a spell icon that hangs past the end ring toward the
-- book (SPELL_END), so it never reaches the book.
local ARROW_ATLAS = "bag-arrow"
local ARROW_ALONG = 10
local ARROW_CROSS = 16
local ARROW_GAP   = 3

-- Blizzard's mouseover highlight, as on Legacy's buttons, cut round
-- for the spell icons.
local HIGHLIGHT = "Interface\\Buttons\\UI-Common-MouseHilight"

-- The badges on the icon, the training alert centered at its top and
-- the pin centered at its bottom: their height, how far their centers
-- sit above or below the icon's center (they may reach onto the ring),
-- and the width of the black stroke around them.
local ALERT_HEIGHT = 16
local PIN_HEIGHT   = 15
local BADGE_OFFSET = 10
local BADGE_STROKE = 1.1

-- The eight directions the stroke's copies are moved in.
local STROKE_DIRECTIONS = {
	{ -1, 1 }, { 0, 1 }, { 1, 1 },
	{ -1, 0 },           { 1, 0 },
	{ -1, -1 }, { 0, -1 }, { 1, -1 },
}

-- A badge: an atlas on its own frame over the icon, height pixels high
-- in the atlas's shape, centered y above the icon's center. Its stroke
-- is eight black copies of the atlas under it, each moved BADGE_STROKE
-- in one direction, so only Blizzard's art is used. The frame shows and
-- hides the badge and its stroke together, and fades with the icon.
local function makeBadge(top, atlas, height, y)
	local badge = CreateFrame("Frame", nil, top)
	badge:SetAllPoints()
	local tex = badge:CreateTexture(nil, "OVERLAY", nil, 1)
	tex:SetAtlas(atlas, true)
	local w, h = tex:GetSize()
	w = w * height / h
	tex:SetSize(w, height)
	tex:SetPoint("CENTER", badge, "CENTER", 0, y)
	for _, d in ipairs(STROKE_DIRECTIONS) do
		local stroke = badge:CreateTexture(nil, "OVERLAY", nil, 0)
		stroke:SetAtlas(atlas)
		stroke:SetSize(w, height)
		stroke:SetDesaturated(true)
		stroke:SetVertexColor(0, 0, 0)
		stroke:SetPoint("CENTER", badge, "CENTER", d[1] * BADGE_STROKE, y + d[2] * BADGE_STROKE)
	end
	badge.tex = tex
	return badge
end

-- The empty ring, and the fill over it. D6 revisits the colors.
local TRACK_COLOR = { 0.3, 0.3, 0.3, 1 }
local FILL_COLOR  = { 0, 0.7, 0, 1 }

-- The row of rings, in the window. Created on the first draw, with the
-- book and the arrow.
local row
local book, arrow
-- The rings, by profession name. Kept across updates and reused.
local rings = {}

-- A texture cut to a circle, inset from its frame's edges.
local function makeCircle(frame, layer, sublevel, inset)
	local tex = frame:CreateTexture(nil, layer, nil, sublevel)
	tex:SetPoint("TOPLEFT", inset, -inset)
	tex:SetPoint("BOTTOMRIGHT", -inset, inset)
	local mask = frame:CreateMaskTexture()
	mask:SetTexture(CIRCLE_MASK, MASK_WRAP, MASK_WRAP)
	mask:SetAllPoints(tex)
	tex:AddMaskTexture(mask)
	return tex
end

-- One profession's ring: a button the size of the ring, holding, from
-- the bottom up, the gray track, the fill, a black disc, and the
-- profession's icon on it. The disc and icon are smaller by the ring's
-- width, so the ring shows around them.
local function makeRing()
	local ring = CreateFrame("Button", nil, row)
	ring:SetSize(RING_SIZE, RING_SIZE)
	ring:RegisterForClicks("LeftButtonUp", "RightButtonUp")

	ring.track = makeCircle(ring, "BACKGROUND", 0, 0)
	ring.track:SetColorTexture(unpack(TRACK_COLOR))

	-- The fill is Blizzard's technique for its progress rings: a Cooldown
	-- frame, paused at the share to show, as the Delves companion's
	-- experience ring (Blizzard_DelvesCompanionConfiguration.lua:212-218).
	-- Reversed, the swipe covers the elapsed share, so it grows clockwise
	-- from the top. Its swipe texture is the round mask, so it draws a
	-- slice of a circle; the icon covers the middle.
	ring.fill = CreateFrame("Cooldown", nil, ring)
	ring.fill:SetAllPoints()
	ring.fill:SetReverse(true)
	ring.fill:SetHideCountdownNumbers(true)
	ring.fill:SetDrawEdge(false)
	ring.fill:SetDrawBling(false)
	ring.fill:SetSwipeTexture(CIRCLE_MASK)
	ring.fill:SetSwipeColor(unpack(FILL_COLOR))

	-- The icon sits on its own frame above the fill.
	local top = CreateFrame("Frame", nil, ring)
	top:SetAllPoints()
	top:SetFrameLevel(ring.fill:GetFrameLevel() + 1)
	ring.top = top
	ring.backing = makeCircle(top, "BACKGROUND", 0, RING_EDGE)
	ring.backing:SetColorTexture(0, 0, 0, 1)
	ring.icon = makeCircle(top, "ARTWORK", 0, RING_EDGE)
	ring.icon:SetTexCoord(ICON_CROP, 1 - ICON_CROP, ICON_CROP, 1 - ICON_CROP)

	-- The badges, the same atlases as Legacy's bar. The training alert
	-- shows when the newest tier isn't trained: QuestNormal, the yellow
	-- "!" over quest givers, made gray and tinted red. The pin shows
	-- while the tier is pinned: friends-icon-pinned, from Blizzard's
	-- Recent Allies list.
	ring.alert = makeBadge(top, "QuestNormal", ALERT_HEIGHT, BADGE_OFFSET)
	ring.alert.tex:SetDesaturated(true)
	ring.alert.tex:SetVertexColor(1, 0.3, 0.3)
	ring.pin = makeBadge(top, "friends-icon-pinned", PIN_HEIGHT, -BADGE_OFFSET)

	ring:SetScript("OnEnter", function(self)
		ns.professionTooltip(self, self.info)
		ns.mouseOverEnter()
	end)
	ring:SetScript("OnLeave", function(self)
		GameTooltip:Hide()
		ns.mouseOverLeave()
	end)
	ring:SetScript("OnClick", function(self, button)
		if button == "RightButton" then
			GameTooltip:Hide()
			ns.openTierMenu(self, self.info)
		else
			ns.toggleProfession(self.info.skillLine)
		end
	end)

	-- The extra spell's icon, a secure action button that casts the spell
	-- on a left-click, as Legacy's second button. Secure buttons can't be
	-- created, moved or shown in combat; ns.updateData, which draws, waits
	-- for combat to end. It sits on the row, anchored to its ring.
	local spell = CreateFrame("Button", nil, row, "SecureActionButtonTemplate")
	spell:SetSize(SPELL_SIZE, SPELL_SIZE)
	spell:RegisterForClicks("AnyUp", "AnyDown")
	spell:SetAttribute("type1", "spell")
	spell.icon = makeCircle(spell, "ARTWORK", 0, 0)
	spell.icon:SetTexCoord(ICON_CROP, 1 - ICON_CROP, ICON_CROP, 1 - ICON_CROP)
	-- The HIGHLIGHT layer shows only while the mouse is over the button.
	local highlight = makeCircle(spell, "HIGHLIGHT", 0, 0)
	highlight:SetTexture(HIGHLIGHT)
	highlight:SetBlendMode("ADD")
	spell:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:ClearLines()
		GameTooltip:AddLine(self.spellName)
		GameTooltip:Show()
		ns.mouseOverEnter()
	end)
	spell:SetScript("OnLeave", function(self)
		GameTooltip:Hide()
		ns.mouseOverLeave()
	end)
	ring.spell = spell
	return ring
end

-- Sets a ring to its profession: the icon, and the fill at the share of
-- the tier's max. An untrained tier, with a max of 0, is empty. A full
-- Cooldown would end and hide its swipe, so a full ring colors the track
-- instead: blue at max, as Legacy's bar (its skill without bonuses at
-- the max), and the fill's green when only a bonus fills it.
local function setRing(ring, info)
	ring.info = info
	ring.icon:SetTexture(info.ringIcon)
	ring.alert:SetShown(info.newTierName ~= nil)
	ring.pin:SetShown(info.pinned)
	local share = 0
	if info.max > 0 then
		share = (info.rank + info.modifier) / info.max
	end
	if share >= 1 then
		ring.fill:Clear()
		if info.rank >= info.max then
			local colors = shSettings.colors
			ring.track:SetColorTexture(colors.maxr, colors.maxg, colors.maxb, 1)
		else
			ring.track:SetColorTexture(unpack(FILL_COLOR))
		end
	else
		ring.track:SetColorTexture(unpack(TRACK_COLOR))
		CooldownFrame_SetDisplayAsPercentage(ring.fill, share)
	end
end

-- Places a ring's spell icon, tucked beside it: on the first side,
-- above a row or right of a column, or the opposite one, and shifted
-- toward the next ring (after: right in a row, down in a column) or the
-- previous one (before). Shown only for a profession with an extra
-- spell.
local function placeSpell(ring, info, vertical, opposite, before)
	local spell = ring.spell
	local out = opposite and -SPELL_OUT or SPELL_OUT
	local along = before and -SPELL_ALONG or SPELL_ALONG
	spell:ClearAllPoints()
	if vertical then
		spell:SetPoint("CENTER", ring, "CENTER", out, -along)
	else
		spell:SetPoint("CENTER", ring, "CENTER", along, out)
	end
	spell.spellName = info.spellName
	spell:SetAttribute("spell", info.spellName)
	spell.icon:SetTexture(info.spellIcon)
	spell:SetShown(info.spellName ~= nil)
end

-- The professions book: left-click opens the professions book (K), as
-- Legacy's title bar button, right-click the options.
local function makeBook()
	local button = CreateFrame("Button", nil, row)
	button:SetSize(BOOK_SIZE, BOOK_SIZE)
	button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	local ring = button:CreateTexture(nil, "ARTWORK")
	ring:SetTexture(BOOK_RING)
	local size = BOOK_SIZE * BOOK_RING_FILE / BOOK_RING_SPAN
	local scale = size / BOOK_RING_FILE
	ring:SetSize(size, size)
	ring:SetPoint("TOPLEFT", button, "CENTER", -BOOK_RING_X * scale, BOOK_RING_Y * scale)
	local art = makeCircle(button, "OVERLAY", 0, BOOK_EDGE)
	art:SetTexture(BOOK_ART)
	local highlight = makeCircle(button, "HIGHLIGHT", 0, BOOK_EDGE)
	highlight:SetTexture(HIGHLIGHT)
	highlight:SetBlendMode("ADD")
	button:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:ClearLines()
		GameTooltip:AddLine("Professions")
		GameTooltip:AddLine("Left-click to open the professions book", 1, 1, 1)
		GameTooltip:AddLine("Right-click to open options", 1, 1, 1)
		GameTooltip:Show()
		ns.mouseOverEnter()
	end)
	button:SetScript("OnLeave", function()
		GameTooltip:Hide()
		ns.mouseOverLeave()
	end)
	button:SetScript("OnClick", function(_, mouseButton)
		GameTooltip:Hide()
		if mouseButton == "RightButton" then
			ns.option()
		else
			ToggleProfessionsBook()
		end
	end)
	return button
end

-- The arrow, Blizzard's bag bar arrow built the same way: a click folds
-- the rings into the book or brings them back. The spell icons are
-- secure, so not in combat.
local function makeArrow()
	local button = CreateFrame("Button", nil, row)
	button:RegisterForClicks("LeftButtonUp")
	button:SetNormalAtlas(ARROW_ATLAS)
	button:SetPushedAtlas(ARROW_ATLAS)
	button:SetHighlightAtlas(ARROW_ATLAS, "ADD")
	button:GetHighlightTexture():SetAlpha(0.4)
	for _, tex in ipairs({ button:GetNormalTexture(), button:GetPushedTexture(), button:GetHighlightTexture() }) do
		tex:ClearAllPoints()
		tex:SetSize(ARROW_ALONG, ARROW_CROSS)
		tex:SetPoint("CENTER")
	end
	button:SetScript("OnEnter", ns.mouseOverEnter)
	button:SetScript("OnLeave", ns.mouseOverLeave)
	button:SetScript("OnClick", function()
		if InCombatLockdown() then
			ns.print("Can't collapse in combat.")
			return
		end
		ns.settings.collapsed:SetValue(not shSettings.options.collapsed)
	end)
	return button
end

-- Turns the arrow as the bag bar's (MainMenuBarBagButtons.lua:641-667):
-- toward the book while the rings show, away from it while folded. The
-- texture stays ARROW_ALONG by ARROW_CROSS and turns; the button turns
-- its size with it, so its click area matches.
local function setArrow(vertical, bookAtEnd, folded)
	local rotation
	if vertical then
		rotation = bookAtEnd and math.pi / 2 or 3 * math.pi / 2
		arrow:SetSize(ARROW_CROSS, ARROW_ALONG)
	else
		rotation = bookAtEnd and math.pi or 0
		arrow:SetSize(ARROW_ALONG, ARROW_CROSS)
	end
	if folded then
		rotation = (rotation + math.pi) % (2 * math.pi)
	end
	arrow:GetNormalTexture():SetRotation(rotation)
	arrow:GetPushedTexture():SetRotation(rotation)
	arrow:GetHighlightTexture():SetRotation(rotation)
end

-- Sets a frame's top left at a point along the rings and across them:
-- right and down in a row, down and right in a column.
local function place(frame, along, across, vertical)
	frame:ClearAllPoints()
	if vertical then
		frame:SetPoint("TOPLEFT", row, "TOPLEFT", across, -along)
	else
		frame:SetPoint("TOPLEFT", row, "TOPLEFT", along, -across)
	end
end

-- Draws the book, the arrow and a ring per profession in ns.updateData's
-- order, left to right in a row or top to bottom in a column, with the
-- spell icons beside the rings, hides the rings of the professions not
-- drawn, and sizes the window to fit. The book sits at the start or the
-- end, the arrow between it and the rings. Folded, only the book and the
-- arrow show. The spell icons' strip takes room only when a profession
-- drawn has one, and their end only when its end ring has one: the last
-- ring for after, the first for before. An end toward the book fits in
-- the arrow's room.
local function draw(entries)
	local options = shSettings.options
	local vertical = options.orientation == "vertical"
	local position = options.spellPosition
	local opposite = position == "oppositeAfter" or position == "oppositeBefore"
	local before = position == "before" or position == "oppositeBefore"
	local bookAtEnd = options.bookPosition == "end"
	local count = #entries
	local folded = options.collapsed or count == 0

	local strip = 0
	if not folded then
		for _, info in ipairs(entries) do
			if info.spellName then
				strip = SPELL_STRIP
				break
			end
		end
	end

	-- Across: the book, rings and arrow share a center line. The spell
	-- icons' strip is above a row or right of a column, or opposite.
	local half = math.max(BOOK_SIZE, RING_SIZE) / 2
	local spellSide = math.max(half, RING_SIZE / 2 + strip)
	local first, second = half, spellSide
	if vertical == opposite then
		first, second = spellSide, half
	end
	local center = PADDING + first
	local across = 2 * PADDING + first + second

	-- Along: the book, the arrow and the rings in order, or the other
	-- way round with the book at the end.
	local endRing = before and entries[1] or entries[count]
	local hangs = not folded and endRing ~= nil and endRing.spellName ~= nil
	local hangStart = (hangs and before and bookAtEnd) and SPELL_END or 0
	local hangEnd = (hangs and not before and not bookAtEnd) and SPELL_END or 0
	local ringsLength = 0
	if not folded then
		ringsLength = count * RING_SIZE + (count - 1) * RING_GAP
	end
	local along = PADDING
	local bookAt, arrowAt, ringsAt
	if not bookAtEnd then
		bookAt = along
		along = along + BOOK_SIZE + ARROW_GAP
		arrowAt = along
		along = along + ARROW_ALONG
		if not folded then
			along = along + ARROW_GAP + hangStart
			ringsAt = along
			along = along + ringsLength + hangEnd
		end
	else
		if not folded then
			along = along + hangStart
			ringsAt = along
			along = along + ringsLength + hangEnd + ARROW_GAP
		end
		arrowAt = along
		along = along + ARROW_ALONG + ARROW_GAP
		bookAt = along
		along = along + BOOK_SIZE
	end
	along = along + PADDING

	place(book, bookAt, center - BOOK_SIZE / 2, vertical)
	setArrow(vertical, bookAtEnd, folded)
	place(arrow, arrowAt, center - ARROW_CROSS / 2, vertical)
	arrow:SetShown(count > 0)

	local shown = {}
	if not folded then
		for i, info in ipairs(entries) do
			local ring = rings[info.profName]
			if not ring then
				ring = makeRing()
				rings[info.profName] = ring
			end
			setRing(ring, info)
			place(ring, ringsAt + (i - 1) * (RING_SIZE + RING_GAP), center - RING_SIZE / 2, vertical)
			placeSpell(ring, info, vertical, opposite, before)
			shown[info.profName] = true
		end
	end
	for name, ring in pairs(rings) do
		ring:SetShown(shown[name] == true)
		if not shown[name] then
			ring.spell:Hide()
		end
	end

	if vertical then
		ns.frame:SetSize(across, along)
	else
		ns.frame:SetSize(along, across)
	end
end

-- Switching to Modern: only the row shows, with no backdrop or title bar.
local function show()
	if not row then
		row = CreateFrame("Frame", nil, ns.frame)
		row:SetAllPoints()
		book = makeBook()
		arrow = makeArrow()
	end
	row:Show()
end

local function hide()
	if row then
		row:Hide()
	end
end

-- Fades the book, the arrow, each ring's icon and its spell icon and,
-- further, its track and fill. The spell icon's texture fades, not the
-- secure button, which stays untouched in combat. Bars.lua calls this
-- after each draw, so new rings take the current fade.
local function setFade(amount)
	local minAlpha = shSettings.options.shalpha
	local iconFaded = ICON_FLOOR + (1 - ICON_FLOOR) * minAlpha
	local iconAlpha = 1 - (1 - iconFaded) * amount
	local ringAlpha = 1 - (1 - minAlpha) * amount
	if book then
		book:SetAlpha(iconAlpha)
		arrow:SetAlpha(iconAlpha)
	end
	for _, ring in pairs(rings) do
		ring.top:SetAlpha(iconAlpha)
		ring.spell.icon:SetAlpha(iconAlpha)
		ring.track:SetAlpha(ringAlpha)
		ring.fill:SetAlpha(ringAlpha)
	end
end

ns.layouts.modern = { show = show, hide = hide, draw = draw, setFade = setFade }
