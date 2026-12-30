--!nolint
--[[
	TETOVIBECODE 5.0 — красивый адаптивный интерфейс для Roblox
	Куда вставить: StarterPlayer > StarterPlayerScripts (LocalScript)
	Управление: перетаскивание за верхнюю панель, Right Ctrl — скрыть/показать.
	Aimbot: удерживайте ПКМ или E (либо включите постоянный режим / Rage-режим).
	14 тем оформления, 9 пресетов шейдеров, скайбокс с пресетами и своими текстурами,
	ESP со скелетом, умный Aimbot с пресетами силы (Full Rage … Legit) и точным
	упреждением, конфиги с сохранением в файлы и обменом кодом, плавные анимации.
	Скрипт не использует внешние ассеты (кроме ID скайбоксов) и работает в обычном Roblox Studio.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local camera = Workspace.CurrentCamera
while not camera do
	task.wait()
	camera = Workspace.CurrentCamera
end

for _, oldName in ipairs({ "TetoVibecode", "TetoVibecodeOverlay", "NebulaUI" }) do
	local old = playerGui:FindFirstChild(oldName)
	if old then
		old:Destroy()
	end
end

--------------------------------------------------------------------------------
-- КОНСТАНТЫ И ПАЛИТРА
--------------------------------------------------------------------------------

local BASE_W, BASE_H = 900, 580
local SIDEBAR_W = 232
local CONTENT_X, CONTENT_Y = 258, 82
local CONTENT_W, CONTENT_H = 616, 476
local CARD_W = 606

local F = {
	regular = Enum.Font.Gotham,
	medium = Enum.Font.GothamMedium,
	bold = Enum.Font.GothamBold,
	black = Enum.Font.GothamBlack,
}

local C = {
	bg = Color3.fromRGB(10, 12, 20),
	sidebar = Color3.fromRGB(12, 14, 24),
	card = Color3.fromRGB(17, 20, 33),
	input = Color3.fromRGB(26, 31, 50),
	text = Color3.fromRGB(244, 246, 255),
	muted = Color3.fromRGB(142, 150, 178),
	faint = Color3.fromRGB(96, 104, 132),
	green = Color3.fromRGB(52, 211, 153),
	rage = Color3.fromRGB(255, 72, 102),
	red = Color3.fromRGB(248, 113, 113),
	yellow = Color3.fromRGB(251, 191, 36),
	white = Color3.fromRGB(255, 255, 255),
	black = Color3.fromRGB(0, 0, 0),
}

-- Каждая тема меняет не только акцент, но и все поверхности окна, карточек и свечение.
local THEMES = {
	{
		name = "Небула", glyph = "✦",
		c1 = Color3.fromRGB(139, 92, 246), c2 = Color3.fromRGB(56, 189, 248), c3 = Color3.fromRGB(236, 72, 153),
		bgTop = Color3.fromRGB(17, 21, 42), bgBottom = Color3.fromRGB(8, 10, 20),
		sideTop = Color3.fromRGB(17, 20, 40), sideBottom = Color3.fromRGB(8, 10, 19),
		cardTop = Color3.fromRGB(25, 29, 56), cardBottom = Color3.fromRGB(14, 17, 34),
		cardHi = Color3.fromRGB(33, 38, 72),
		input = Color3.fromRGB(26, 31, 56), track = Color3.fromRGB(42, 49, 82), trackHi = Color3.fromRGB(55, 63, 102),
		text = Color3.fromRGB(244, 246, 255), muted = Color3.fromRGB(142, 150, 178), faint = Color3.fromRGB(96, 104, 132),
	},
	{
		name = "Сакура", glyph = "✿",
		c1 = Color3.fromRGB(244, 114, 182), c2 = Color3.fromRGB(253, 164, 175), c3 = Color3.fromRGB(192, 132, 252),
		bgTop = Color3.fromRGB(37, 19, 34), bgBottom = Color3.fromRGB(20, 9, 22),
		sideTop = Color3.fromRGB(38, 19, 35), sideBottom = Color3.fromRGB(20, 10, 22),
		cardTop = Color3.fromRGB(54, 28, 50), cardBottom = Color3.fromRGB(32, 16, 33),
		cardHi = Color3.fromRGB(68, 36, 64),
		input = Color3.fromRGB(58, 31, 55), track = Color3.fromRGB(84, 47, 78), trackHi = Color3.fromRGB(106, 60, 96),
		text = Color3.fromRGB(255, 245, 250), muted = Color3.fromRGB(198, 156, 178), faint = Color3.fromRGB(148, 110, 134),
	},
	{
		name = "Океан", glyph = "≈",
		c1 = Color3.fromRGB(14, 165, 233), c2 = Color3.fromRGB(45, 212, 191), c3 = Color3.fromRGB(99, 102, 241),
		bgTop = Color3.fromRGB(8, 26, 48), bgBottom = Color3.fromRGB(4, 10, 24),
		sideTop = Color3.fromRGB(8, 27, 48), sideBottom = Color3.fromRGB(4, 11, 23),
		cardTop = Color3.fromRGB(14, 37, 64), cardBottom = Color3.fromRGB(8, 21, 40),
		cardHi = Color3.fromRGB(19, 48, 82),
		input = Color3.fromRGB(17, 45, 76), track = Color3.fromRGB(27, 65, 104), trackHi = Color3.fromRGB(36, 84, 129),
		text = Color3.fromRGB(239, 250, 255), muted = Color3.fromRGB(134, 166, 196), faint = Color3.fromRGB(86, 118, 150),
	},
	{
		name = "Изумруд", glyph = "❖",
		c1 = Color3.fromRGB(16, 185, 129), c2 = Color3.fromRGB(163, 230, 53), c3 = Color3.fromRGB(45, 212, 191),
		bgTop = Color3.fromRGB(8, 30, 27), bgBottom = Color3.fromRGB(4, 13, 13),
		sideTop = Color3.fromRGB(9, 31, 28), sideBottom = Color3.fromRGB(4, 14, 14),
		cardTop = Color3.fromRGB(15, 42, 37), cardBottom = Color3.fromRGB(9, 24, 22),
		cardHi = Color3.fromRGB(22, 55, 47),
		input = Color3.fromRGB(18, 50, 44), track = Color3.fromRGB(29, 72, 63), trackHi = Color3.fromRGB(40, 93, 80),
		text = Color3.fromRGB(241, 255, 248), muted = Color3.fromRGB(136, 176, 157), faint = Color3.fromRGB(88, 126, 112),
	},
	{
		name = "Закат", glyph = "☀",
		c1 = Color3.fromRGB(245, 158, 11), c2 = Color3.fromRGB(244, 63, 94), c3 = Color3.fromRGB(236, 72, 153),
		bgTop = Color3.fromRGB(40, 22, 20), bgBottom = Color3.fromRGB(19, 9, 12),
		sideTop = Color3.fromRGB(40, 22, 21), sideBottom = Color3.fromRGB(19, 9, 12),
		cardTop = Color3.fromRGB(55, 31, 27), cardBottom = Color3.fromRGB(33, 17, 18),
		cardHi = Color3.fromRGB(70, 40, 35),
		input = Color3.fromRGB(60, 34, 30), track = Color3.fromRGB(86, 50, 43), trackHi = Color3.fromRGB(108, 64, 54),
		text = Color3.fromRGB(255, 247, 240), muted = Color3.fromRGB(196, 162, 144), faint = Color3.fromRGB(138, 106, 94),
	},
	{
		name = "Киберпанк", glyph = "⚡",
		c1 = Color3.fromRGB(255, 46, 136), c2 = Color3.fromRGB(0, 229, 255), c3 = Color3.fromRGB(168, 85, 247),
		bgTop = Color3.fromRGB(18, 10, 38), bgBottom = Color3.fromRGB(6, 5, 18),
		sideTop = Color3.fromRGB(17, 10, 38), sideBottom = Color3.fromRGB(6, 5, 18),
		cardTop = Color3.fromRGB(25, 16, 54), cardBottom = Color3.fromRGB(13, 10, 33),
		cardHi = Color3.fromRGB(34, 23, 74),
		input = Color3.fromRGB(29, 20, 60), track = Color3.fromRGB(46, 32, 88), trackHi = Color3.fromRGB(63, 43, 118),
		text = Color3.fromRGB(246, 247, 255), muted = Color3.fromRGB(150, 148, 196), faint = Color3.fromRGB(106, 103, 156),
	},
	{
		name = "Лаванда", glyph = "❀",
		c1 = Color3.fromRGB(167, 139, 250), c2 = Color3.fromRGB(244, 114, 182), c3 = Color3.fromRGB(129, 140, 248),
		bgTop = Color3.fromRGB(27, 22, 48), bgBottom = Color3.fromRGB(13, 10, 27),
		sideTop = Color3.fromRGB(27, 22, 49), sideBottom = Color3.fromRGB(13, 10, 27),
		cardTop = Color3.fromRGB(40, 33, 70), cardBottom = Color3.fromRGB(24, 19, 45),
		cardHi = Color3.fromRGB(52, 44, 88),
		input = Color3.fromRGB(46, 38, 80), track = Color3.fromRGB(64, 54, 104), trackHi = Color3.fromRGB(82, 69, 128),
		text = Color3.fromRGB(249, 246, 255), muted = Color3.fromRGB(184, 172, 220), faint = Color3.fromRGB(124, 114, 162),
	},
	{
		name = "Аврора", glyph = "✧",
		c1 = Color3.fromRGB(45, 212, 191), c2 = Color3.fromRGB(129, 140, 248), c3 = Color3.fromRGB(110, 231, 183),
		bgTop = Color3.fromRGB(8, 31, 38), bgBottom = Color3.fromRGB(6, 11, 25),
		sideTop = Color3.fromRGB(8, 31, 39), sideBottom = Color3.fromRGB(6, 12, 26),
		cardTop = Color3.fromRGB(13, 44, 53), cardBottom = Color3.fromRGB(9, 23, 39),
		cardHi = Color3.fromRGB(18, 58, 69),
		input = Color3.fromRGB(17, 52, 64), track = Color3.fromRGB(25, 72, 88), trackHi = Color3.fromRGB(35, 94, 112),
		text = Color3.fromRGB(238, 253, 252), muted = Color3.fromRGB(140, 184, 184), faint = Color3.fromRGB(92, 132, 136),
	},
	{
		name = "Магма", glyph = "▲",
		c1 = Color3.fromRGB(249, 115, 22), c2 = Color3.fromRGB(239, 68, 68), c3 = Color3.fromRGB(253, 224, 71),
		bgTop = Color3.fromRGB(38, 17, 14), bgBottom = Color3.fromRGB(17, 7, 8),
		sideTop = Color3.fromRGB(38, 17, 15), sideBottom = Color3.fromRGB(17, 8, 8),
		cardTop = Color3.fromRGB(54, 24, 20), cardBottom = Color3.fromRGB(31, 13, 13),
		cardHi = Color3.fromRGB(69, 31, 26),
		input = Color3.fromRGB(59, 27, 23), track = Color3.fromRGB(86, 41, 34), trackHi = Color3.fromRGB(110, 53, 43),
		text = Color3.fromRGB(255, 244, 238), muted = Color3.fromRGB(200, 156, 138), faint = Color3.fromRGB(142, 104, 90),
	},
	{
		name = "Лёд", glyph = "❄",
		c1 = Color3.fromRGB(56, 189, 248), c2 = Color3.fromRGB(165, 243, 252), c3 = Color3.fromRGB(129, 140, 248),
		bgTop = Color3.fromRGB(11, 27, 46), bgBottom = Color3.fromRGB(5, 13, 26),
		sideTop = Color3.fromRGB(11, 28, 47), sideBottom = Color3.fromRGB(5, 13, 26),
		cardTop = Color3.fromRGB(17, 39, 64), cardBottom = Color3.fromRGB(10, 25, 44),
		cardHi = Color3.fromRGB(24, 53, 82),
		input = Color3.fromRGB(21, 48, 75), track = Color3.fromRGB(33, 67, 100), trackHi = Color3.fromRGB(46, 88, 126),
		text = Color3.fromRGB(240, 250, 255), muted = Color3.fromRGB(142, 174, 202), faint = Color3.fromRGB(92, 124, 154),
	},
	{
		name = "Золото", glyph = "★",
		c1 = Color3.fromRGB(245, 158, 11), c2 = Color3.fromRGB(253, 224, 71), c3 = Color3.fromRGB(254, 240, 138),
		bgTop = Color3.fromRGB(33, 24, 11), bgBottom = Color3.fromRGB(15, 10, 6),
		sideTop = Color3.fromRGB(33, 24, 12), sideBottom = Color3.fromRGB(15, 10, 6),
		cardTop = Color3.fromRGB(48, 36, 17), cardBottom = Color3.fromRGB(28, 20, 11),
		cardHi = Color3.fromRGB(62, 47, 22),
		input = Color3.fromRGB(54, 41, 20), track = Color3.fromRGB(80, 61, 31), trackHi = Color3.fromRGB(105, 81, 42),
		text = Color3.fromRGB(255, 250, 235), muted = Color3.fromRGB(196, 178, 138), faint = Color3.fromRGB(140, 122, 88),
	},
	{
		name = "Вишня", glyph = "♥",
		c1 = Color3.fromRGB(225, 29, 72), c2 = Color3.fromRGB(251, 113, 133), c3 = Color3.fromRGB(244, 114, 182),
		bgTop = Color3.fromRGB(40, 13, 23), bgBottom = Color3.fromRGB(18, 6, 12),
		sideTop = Color3.fromRGB(40, 13, 24), sideBottom = Color3.fromRGB(18, 7, 12),
		cardTop = Color3.fromRGB(56, 19, 34), cardBottom = Color3.fromRGB(32, 11, 21),
		cardHi = Color3.fromRGB(73, 25, 44),
		input = Color3.fromRGB(63, 22, 38), track = Color3.fromRGB(90, 33, 54), trackHi = Color3.fromRGB(116, 44, 69),
		text = Color3.fromRGB(255, 242, 246), muted = Color3.fromRGB(204, 152, 166), faint = Color3.fromRGB(146, 102, 118),
	},
	{
		name = "Миднайт", glyph = "☽",
		c1 = Color3.fromRGB(99, 102, 241), c2 = Color3.fromRGB(250, 204, 21), c3 = Color3.fromRGB(129, 140, 248),
		bgTop = Color3.fromRGB(13, 18, 44), bgBottom = Color3.fromRGB(5, 7, 18),
		sideTop = Color3.fromRGB(13, 18, 45), sideBottom = Color3.fromRGB(5, 7, 19),
		cardTop = Color3.fromRGB(22, 29, 68), cardBottom = Color3.fromRGB(12, 17, 42),
		cardHi = Color3.fromRGB(30, 39, 88),
		input = Color3.fromRGB(24, 32, 70), track = Color3.fromRGB(36, 46, 94), trackHi = Color3.fromRGB(48, 60, 116),
		text = Color3.fromRGB(244, 246, 255), muted = Color3.fromRGB(158, 168, 204), faint = Color3.fromRGB(104, 114, 154),
	},
	{
		name = "Карамель", glyph = "◒",
		c1 = Color3.fromRGB(217, 119, 6), c2 = Color3.fromRGB(253, 186, 116), c3 = Color3.fromRGB(251, 146, 60),
		bgTop = Color3.fromRGB(36, 24, 18), bgBottom = Color3.fromRGB(17, 11, 8),
		sideTop = Color3.fromRGB(36, 24, 18), sideBottom = Color3.fromRGB(17, 11, 9),
		cardTop = Color3.fromRGB(52, 35, 25), cardBottom = Color3.fromRGB(31, 20, 15),
		cardHi = Color3.fromRGB(66, 45, 32),
		input = Color3.fromRGB(54, 36, 26), track = Color3.fromRGB(80, 54, 38), trackHi = Color3.fromRGB(102, 69, 48),
		text = Color3.fromRGB(255, 247, 240), muted = Color3.fromRGB(198, 164, 142), faint = Color3.fromRGB(140, 110, 92),
	},
}

local PAGES = {
	{ id = "home", title = "Главная", icon = "✦" },
	{ id = "character", title = "Персонаж", icon = "◉" },
	{ id = "world", title = "Мир", icon = "◐" },
	{ id = "combat", title = "Бой", icon = "◎" },
	{ id = "visuals", title = "Визуал", icon = "◈" },
	{ id = "effects", title = "Эффекты", icon = "✪" },
	{ id = "themes", title = "Темы", icon = "❖" },
	{ id = "configs", title = "Конфиги", icon = "▣" },
	{ id = "settings", title = "Настройки", icon = "⚙" },
}

local controls = {}
local callbacks = {}
local activeToasts = {}
local navItems = {}
local themeCards = {}
local pageObjects = {}
local sliderGlowEntries = {}
local animTime = 0

-- Функции, определяемые после сборки интерфейса (нужны страницам «Бой» и «Визуал»)
local refreshAimbotVisuals = function() end
local refreshEspSettings = function() end
local resetAimbotSettings = function() end
local resetEspSettings = function() end

-- Состояние Aimbot и ESP (меняется со страниц «Бой» и «Визуал»)
local aimbot = {
	enabled = false,
	fovCircle = true,
	always = false,
	head = true,
	prediction = true,
	visibleOnly = false,
	teamCheck = true,
	npcs = true,
	sticky = true,
	nearest = false,
	priority = "fov",
	rage = false,
	throughWalls = false,
	quickSwitch = false,
	fov = 130,
	smooth = 45,
	range = 600,
	lead = 100,
	projectile = 0,
	pingComp = 0,
	hitbox = 1,
	reaction = 0,
	jitter = 0,
}
local visuals = {
	enabled = false,
	players = true,
	npcs = true,
	names = true,
	distance = true,
	health = true,
	throughWalls = true,
	boxes = true,
	bones = true,
	tracers = false,
	range = 1500,
	fill = 35,
}

-- Скайбокс: собственный Sky + Clouds в Workspace, пресеты и ручные ID текстур
local SKY_FACES = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }
local SKY_FACE_LABELS = { "Зад", "Низ", "Перед", "Лево", "Право", "Верх" }
local skybox = {
	enabled = false,
	preset = "standard",
	textures = { "", "", "", "", "", "" },
	stars = 3000,
	celestial = true,
	rotation = 0,
	clouds = false,
	cloudCover = 0.55,
	cloudDensity = 0.45,
	cloudHue = 0,
	cloudSat = 0.08,
}

-- Цветовой «лук» шейдеров: если nil — оттенки берутся из активной темы
local shaderLook = {
	tint = nil,
	atmoColor = nil,
	atmoDecay = nil,
}

-- Конфиги: визуал, мир, интерфейс, скайбокс, шейдеры и Aimbot.
-- Сохраняются в файлы (если среда разрешает writefile/readfile), а также
-- экспортируются строкой, которую можно передать другому человеку.
-- Реализация и страница «Конфиги» находятся ниже, в отдельном do-блоке.

-- Реестры для автоматической перекраски под тему (слабые ссылки, чтобы не держать удалённые тосты)
local textBindings = {
	text = setmetatable({}, { __mode = "k" }),
	muted = setmetatable({}, { __mode = "k" }),
	faint = setmetatable({}, { __mode = "k" }),
}
local surfaceBindings = setmetatable({}, { __mode = "k" })
local themeIndex = 1
local palette = THEMES[1]

--------------------------------------------------------------------------------
-- БАЗОВЫЕ ХЕЛПЕРЫ
--------------------------------------------------------------------------------

local function computeScale(viewport)
	return math.clamp(math.min(viewport.X / 1000, viewport.Y / 680), 0.45, 1.25)
end

local uiScaleTarget = computeScale(camera.ViewportSize)
local dragOffset = Vector2.new(0, 0)

local function make(class, props, children)
	local inst = Instance.new(class)
	local parent = props and props.Parent
	if props then
		for k, v in pairs(props) do
			if k ~= "Parent" then
				inst[k] = v
			end
		end
	end
	if children then
		for _, child in ipairs(children) do
			child.Parent = inst
		end
	end
	if parent then
		inst.Parent = parent
	end
	if props then
		local bg = props.BackgroundColor3
		if bg == C.card then
			surfaceBindings[inst] = "card"
		elseif bg == C.input then
			surfaceBindings[inst] = "input"
		elseif bg == C.sidebar then
			surfaceBindings[inst] = "sidebar"
		elseif bg == C.bg then
			surfaceBindings[inst] = "bg"
		end
	end
	return inst
end

local function makeText(props)
	local merged = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = F.regular,
		TextColor3 = C.text,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTransparency = 0,
	}
	for k, v in pairs(props or {}) do
		merged[k] = v
	end
	local label = make("TextLabel", merged)
	local col = merged.TextColor3
	if col == C.text then
		textBindings.text[label] = true
	elseif col == C.muted then
		textBindings.muted[label] = true
	elseif col == C.faint then
		textBindings.faint[label] = true
	end
	return label
end

local function makeButton(props)
	local merged = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		TextTransparency = 1,
	}
	for k, v in pairs(props or {}) do
		merged[k] = v
	end
	local button = make("TextButton", merged)
	button.AutoButtonColor = false
	return button
end

local function gradeSeq(c1, c2)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1),
		ColorSequenceKeypoint.new(1, c2),
	})
end

local function grade3(c1, c2, c3)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1),
		ColorSequenceKeypoint.new(0.5, c2),
		ColorSequenceKeypoint.new(1, c3),
	})
end

local function themeGrade(T)
	return grade3(T.c1, T.c3 or T.c2, T.c2)
end

local function mixColor(a, b, t)
	return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end

-- Трёхцветный градиент для акцентов: c1 → c3 → c2 (середина делает переход живым и «дорогим»)
local function themeGradeSoft(T)
	return grade3(
		mixColor(T.c1, C.bg, 0.1),
		mixColor(T.c3 or T.c2, C.bg, 0.16),
		mixColor(T.c2, C.bg, 0.22)
	)
end

local function themeHeroGrade(T)
	return grade3(
		mixColor(T.c1, T.bgTop, 0.42),
		mixColor(T.c3 or T.c2, T.bgTop, 0.3),
		mixColor(T.c2, T.bgBottom, 0.55)
	)
end

local function addCorner(parent, radius)
	return make("UICorner", { CornerRadius = UDim.new(0, radius), Parent = parent })
end

local function addStroke(parent, color, transparency, thickness)
	return make("UIStroke", {
		Color = color or C.white,
		Transparency = transparency == nil and 0.9 or transparency,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

local function addGradient(parent, c1, c2, rotation, transparency)
	local grad = make("UIGradient", { Parent = parent })
	grad.Color = gradeSeq(c1, c2)
	grad.Rotation = rotation or 0
	if transparency then
		grad.Transparency = transparency
	end
	return grad
end

-- Трёхцветный градиент акцента для UI-элемента + автоматическая перекраска под тему
local function addAccentGradient(parent, rotation, transparency)
	local grad = addGradient(parent, palette.c1, palette.c2, rotation, transparency)
	grad.Color = themeGrade(palette)
	return grad
end



local animsEnabled = true

local function tween(obj, duration, props, style, dir)
	if not animsEnabled or duration <= 0 then
		for k, v in pairs(props) do
			obj[k] = v
		end
		return nil
	end
	local t = TweenService:Create(
		obj,
		TweenInfo.new(duration, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

-- Отклик на нажатие: лёгкое сжатие и пружинистый возврат
local function bindPressFeedback(btn, scaleObj, getHoverScale)
	local pressing = false
	local function release()
		if not pressing then
			return
		end
		pressing = false
		tween(scaleObj, 0.26, { Scale = getHoverScale() }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end
	btn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			pressing = true
			tween(scaleObj, 0.09, { Scale = getHoverScale() * 0.94 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end
	end)
	btn.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			release()
		end
	end)
	btn.MouseLeave:Connect(function()
		if pressing then
			pressing = false
			tween(scaleObj, 0.26, { Scale = getHoverScale() }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end)
	return release
end

-- Текстовое поле в стиле интерфейса: контейнер со скруглением + TextBox внутри
local function createTextBox(parent, opts)
	opts = opts or {}
	local multiLine = opts.multiLine == true
	local box = make("Frame", {
		Name = opts.name or "TextBox",
		Parent = parent,
		AnchorPoint = opts.anchor or Vector2.new(0, 0),
		Position = opts.position or UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(opts.width or 200, opts.height or 34),
		BackgroundColor3 = C.input,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	addCorner(box, opts.radius or 10)
	local stroke = addStroke(box, C.white, 0.9, 1)
	local input = make("TextBox", {
		Name = "Input",
		Parent = box,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),
		Font = opts.font or F.medium,
		TextSize = opts.textSize or 12,
		TextColor3 = C.text,
		TextTransparency = 0,
		PlaceholderColor3 = C.faint,
		PlaceholderText = opts.placeholder or "",
		Text = opts.text or "",
		ClearTextOnFocus = false,
		MultiLine = multiLine,
		TextEditable = opts.editable ~= false,
		TextXAlignment = opts.align or Enum.TextXAlignment.Left,
		TextYAlignment = multiLine and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
		TextWrapped = multiLine,
		ClipsDescendants = true,
		ZIndex = 7,
	})
	make("UIPadding", {
		Parent = input,
		PaddingLeft = UDim.new(0, opts.padX or 10),
		PaddingRight = UDim.new(0, opts.padX or 10),
		PaddingTop = UDim.new(0, multiLine and 8 or 0),
		PaddingBottom = UDim.new(0, multiLine and 8 or 0),
	})
	input.Focused:Connect(function()
		tween(stroke, 0.16, { Color = palette.c2, Transparency = 0.15 })
	end)
	input.FocusLost:Connect(function()
		tween(stroke, 0.16, { Color = C.white, Transparency = 0.9 })
		if opts.onCommit then
			opts.onCommit(input.Text)
		end
	end)
	return {
		frame = box,
		input = input,
		stroke = stroke,
		Get = function()
			return input.Text
		end,
		Set = function(_, text)
			input.Text = text or ""
		end,
	}
end

-- Акцентная кнопка с градиентом темы — для главных действий на страницах
local function createAccentButton(parent, opts)
	opts = opts or {}
	local btn = makeButton({
		Name = opts.name or "AccentButton",
		Parent = parent,
		AnchorPoint = opts.anchor or Vector2.new(0, 0),
		Position = opts.position or UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(opts.width or 160, opts.height or 36),
		BackgroundColor3 = C.white,
		ZIndex = 6,
	})
	addCorner(btn, opts.radius or 11)
	local grad = addAccentGradient(btn, 20)
	local stroke = addStroke(btn, C.white, 0.72, 1)
	makeText({
		Parent = btn,
		Size = UDim2.fromScale(1, 1),
		Text = opts.text or "Применить",
		Font = F.bold,
		TextSize = opts.textSize or 12,
		TextColor3 = C.white,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 7,
	})
	local btnScale = make("UIScale", { Scale = 1, Parent = btn })
	local hovered = false
	btn.MouseEnter:Connect(function()
		hovered = true
		tween(btnScale, 0.2, { Scale = 1.035 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		tween(stroke, 0.16, { Transparency = 0.35 })
	end)
	btn.MouseLeave:Connect(function()
		hovered = false
		tween(btnScale, 0.2, { Scale = 1 })
		tween(stroke, 0.16, { Transparency = 0.72 })
	end)
	btn.Activated:Connect(function()
		if opts.onClick then
			opts.onClick()
		end
	end)
	bindPressFeedback(btn, btnScale, function()
		return hovered and 1.035 or 1
	end)
	return btn
end

--------------------------------------------------------------------------------
-- СИСТЕМА ТЕМ
--------------------------------------------------------------------------------

local accentListeners = {}
local themeListeners = {}

local function onAccent(fn)
	accentListeners[#accentListeners + 1] = fn
	fn(palette, themeIndex)
end

local function onTheme(fn)
	themeListeners[#themeListeners + 1] = fn
	fn(THEMES[themeIndex], themeIndex)
end

local function bindGradient(grad, keyA, keyB)
	local function apply(T)
		local a, b = T[keyA], T[keyB]
		grad.Color = grade3(a, mixColor(a, b, 0.5), b)
	end
	apply(THEMES[themeIndex])
	themeListeners[#themeListeners + 1] = apply
	return grad
end

-- Трёхцветный градиент поверхностей (верх → средний тон с лёгким оттенком акцента → низ)
local function addSurfaceGradient(parent, keyA, keyB, rotation, transparency, accentKey)
	local T = THEMES[themeIndex]
	local grad = addGradient(parent, T[keyA], T[keyB], rotation, transparency)
	local function apply(P)
		local a, b = P[keyA], P[keyB]
		local mid = mixColor(a, b, 0.45)
		if accentKey then
			local accent = P[accentKey] or P.c2
			mid = mixColor(accent, mid, 0.12)
		end
		grad.Color = grade3(a, mid, b)
	end
	apply(THEMES[themeIndex])
	themeListeners[#themeListeners + 1] = apply
	return grad
end

local function bindStroke(stroke, key, transparency)
	stroke.Color = THEMES[themeIndex][key]
	if transparency then
		stroke.Transparency = transparency
	end
	themeListeners[#themeListeners + 1] = function(T)
		stroke.Color = T[key]
	end
	return stroke
end

local applyThemeVisuals

local function setTheme(index, silent)
	if type(index) ~= "number" or not THEMES[index] then
		index = 1
	end
	themeIndex = index
	palette = THEMES[index]
	local T = palette
	for key, list in pairs(textBindings) do
		local color = T[key]
		for label in pairs(list) do
			label.TextColor3 = color
		end
	end
	for obj, key in pairs(surfaceBindings) do
		local color = T[key]
		if color then
			obj.BackgroundColor3 = color
		end
	end
	for _, fn in ipairs(accentListeners) do
		fn(palette, themeIndex)
	end
	for _, fn in ipairs(themeListeners) do
		fn(palette, themeIndex)
	end
	if applyThemeVisuals then
		applyThemeVisuals(T, themeIndex, silent)
	end
end

--------------------------------------------------------------------------------
-- КОРЕНЬ ИНТЕРФЕЙСА
--------------------------------------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name = "TetoVibecode"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 50
gui.Parent = playerGui

-- Отдельный слой для ESP и круга захвата: остаётся на экране, даже когда окно свёрнуто
local overlay = Instance.new("ScreenGui")
overlay.Name = "TetoVibecodeOverlay"
overlay.IgnoreGuiInset = true
overlay.ResetOnSpawn = false
overlay.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
overlay.DisplayOrder = 45
overlay.Parent = playerGui

local scaler = make("Frame", {
	Name = "Stage",
	Parent = gui,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(BASE_W * uiScaleTarget, BASE_H * uiScaleTarget),
	BackgroundTransparency = 1,
	ZIndex = 10,
})

local pop = make("Frame", {
	Name = "Pop",
	Parent = scaler,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
})
local popScale = make("UIScale", { Scale = 1, Parent = pop })

-- Настройки свечения (меняются со страницы «Темы»)
local glowLevel = 0.75
local cursorGlowEnabled = true
local bgAnimationEnabled = true
local themePulse = 0

-- Индикатор захвата цели и липкая цель Aimbot
local aimLocked = false
local aimStickyChar = nil

-- Круг захвата Aimbot на слое поверх игры
local fovWrap = make("Frame", {
	Name = "FovCircle",
	Parent = overlay,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(260, 260),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 6,
})

-- Два контура на разных кадрах: UIStroke на одном объекте может отрисоваться только один
local fovGlow = make("Frame", {
	Name = "FovGlow",
	Parent = fovWrap,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, 10, 1, 10),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 6,
})
addCorner(fovGlow, 999)
local fovGlowStroke = addStroke(fovGlow, palette.c1, 0.72, 6)

local fovRing = make("Frame", {
	Name = "FovRing",
	Parent = fovWrap,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 7,
})
addCorner(fovRing, 999)
local fovStroke = addStroke(fovRing, palette.c2, 0.3, 1.5)

local fovDot = make("Frame", {
	Name = "FovDot",
	Parent = fovWrap,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(5, 5),
	BackgroundColor3 = palette.c2,
	BorderSizePixel = 0,
	ZIndex = 8,
})
addCorner(fovDot, 999)

local espLayer = make("Frame", {
	Name = "EspLayer",
	Parent = overlay,
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 2,
})

-- Цвет индикатора захвата: изумрудный в обычном режиме, алый в Rage-режиме
local function getAimLockColor()
	return aimbot.rage and C.rage or C.green
end

local function refreshAimLockColors()
	local lockColor = aimLocked and getAimLockColor() or palette.c2
	fovGlowStroke.Color = aimLocked and getAimLockColor() or palette.c1
	fovStroke.Color = lockColor
	fovDot.BackgroundColor3 = lockColor
end

onAccent(function()
	refreshAimLockColors()
end)

local function setAimLocked(locked)
	locked = locked == true
	if aimLocked == locked then
		return
	end
	aimLocked = locked
	refreshAimLockColors()
end

-- Мягкое неоновое гало вокруг окна
local haloA = make("Frame", {
	Name = "HaloA",
	Parent = pop,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 8),
	Size = UDim2.new(1, 38, 1, 38),
	BackgroundColor3 = palette.c1,
	BackgroundTransparency = 0.86,
	BorderSizePixel = 0,
	ZIndex = 1,
})
addCorner(haloA, 36)
local haloAGrad = addAccentGradient(haloA, 35)

local haloB = make("Frame", {
	Name = "HaloB",
	Parent = pop,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 12),
	Size = UDim2.new(1, 82, 1, 78),
	BackgroundColor3 = palette.c2,
	BackgroundTransparency = 0.9,
	BorderSizePixel = 0,
	ZIndex = 1,
})
addCorner(haloB, 48)
local haloBGrad = addAccentGradient(haloB, 35)

local wideShadow = make("Frame", {
	Name = "WideShadow",
	Parent = pop,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 14),
	Size = UDim2.new(1, 16, 1, 24),
	BackgroundColor3 = C.black,
	BackgroundTransparency = 0.72,
	BorderSizePixel = 0,
})
addCorner(wideShadow, 30)

local nearShadow = make("Frame", {
	Name = "Shadow",
	Parent = pop,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 7),
	Size = UDim2.new(1, 2, 1, 8),
	BackgroundColor3 = C.black,
	BackgroundTransparency = 0.5,
	BorderSizePixel = 0,
})
addCorner(nearShadow, 23)

local main = make("Frame", {
	Name = "Window",
	Parent = pop,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(BASE_W, BASE_H),
	BackgroundColor3 = C.bg,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 2,
})
addCorner(main, 20)
local windowGrad = addSurfaceGradient(main, "bgTop", "bgBottom", 55, nil, "c3")
local windowStroke = addStroke(main, palette.c1, 0.55, 1.4)
bindStroke(windowStroke, "c1")
local windowStrokeGrad = addAccentGradient(windowStroke, 45)
local windowScale = make("UIScale", { Scale = uiScaleTarget, Parent = main })

-- Плавающие цветные орбы (аврора)
local orbA = make("Frame", {
	Name = "AccentOrbA",
	Parent = main,
	Position = UDim2.new(1, -290, 0, -240),
	Size = UDim2.fromOffset(500, 500),
	BackgroundColor3 = palette.c1,
	BackgroundTransparency = 0.9,
	BorderSizePixel = 0,
	ZIndex = 1,
})
addCorner(orbA, 999)

local orbB = make("Frame", {
	Name = "AccentOrbB",
	Parent = main,
	Position = UDim2.new(1, -140, 0, -80),
	Size = UDim2.fromOffset(210, 210),
	BackgroundColor3 = palette.c2,
	BackgroundTransparency = 0.88,
	BorderSizePixel = 0,
	ZIndex = 1,
})
addCorner(orbB, 999)

local orbC = make("Frame", {
	Name = "AccentOrbC",
	Parent = main,
	Position = UDim2.new(0, 150, 1, -190),
	Size = UDim2.fromOffset(330, 330),
	BackgroundColor3 = palette.c1,
	BackgroundTransparency = 0.93,
	BorderSizePixel = 0,
	ZIndex = 1,
})
addCorner(orbC, 999)

-- Искры, медленно плывущие в фоне
local sparkSeed = 1337
local function nextSeed()
	sparkSeed = (sparkSeed * 1103515245 + 12345) % 2147483648
	return sparkSeed / 2147483648
end

local sparkles = {}
for i = 1, 16 do
	local sSize = 2 + math.floor(nextSeed() * 3)
	local spark = make("Frame", {
		Name = "Sparkle",
		Parent = main,
		Size = UDim2.fromOffset(sSize, sSize),
		BackgroundColor3 = (i % 2 == 0) and palette.c2 or C.white,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 1,
	})
	addCorner(spark, 999)
	sparkles[i] = {
		obj = spark,
		x = nextSeed() * 870,
		y = nextSeed() * 550,
		phase = nextSeed() * math.pi * 2,
		speed = 0.25 + nextSeed() * 0.5,
		drift = 8 + nextSeed() * 20,
		rise = 14 + nextSeed() * 26,
		size = sSize,
		accent = (i % 2 == 0),
	}
end

-- Шлейф-аврора за курсором: мягкое гало, ленты, кольца, хвост из сфер, искры и звезда.
-- Слой лежит выше страниц и сайдбара (ZIndex 20), но ниже FX-оверлеев (40+), и не перехватывает ввод.
local aura = { halos = {}, ribbons = {}, rings = {}, trails = {}, streaks = {}, sparkles = {} }
do
	local CURSOR_TRAIL = 12
	local cursorAura = make("Frame", {
		Name = "CursorAura",
		Parent = main,
		Size = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 20,
	})
	aura.root = cursorAura

	-- Мягкое многослойное гало (имитация размытого свечения без ассетов)
	local haloDefs = {
		{ key = "c1", size = 150, alpha = 0.045, phase = 0.0 },
		{ key = "c3", size = 96, alpha = 0.075, phase = 1.7 },
		{ key = "c2", size = 56, alpha = 0.12, phase = 3.1 },
	}
	for i, def in ipairs(haloDefs) do
		local halo = make("Frame", {
			Name = "AuraHalo",
			Parent = cursorAura,
			Position = UDim2.fromOffset(-500, -500),
			Size = UDim2.fromOffset(def.size, def.size),
			BackgroundColor3 = palette[def.key] or palette.c2,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 1,
		})
		addCorner(halo, 999)
		aura.halos[i] = { obj = halo, key = def.key, baseSize = def.size, alpha = def.alpha, phase = def.phase }
	end

	for i = 1, 3 do
		local ribbon = make("Frame", {
			Name = "AuraRibbon",
			Parent = cursorAura,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(-500, -500),
			Size = UDim2.fromOffset(214 - i * 24, 66 - i * 9),
			BackgroundColor3 = C.white,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Rotation = 0,
			ZIndex = 2,
		})
		addCorner(ribbon, 999)
		local grad = addAccentGradient(ribbon, 25, NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(0.45, 0.55),
			NumberSequenceKeypoint.new(0.72, 0.72),
			NumberSequenceKeypoint.new(1, 1),
		}))
		aura.ribbons[i] = { obj = ribbon, grad = grad, phase = i * 2.1, baseW = 214 - i * 24, baseH = 66 - i * 9 }
	end

	-- Тонкие вращающиеся кольца с градиентной обводкой (светящиеся дуги)
	for i = 1, 2 do
		local ring = make("Frame", {
			Name = "AuraRing",
			Parent = cursorAura,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(-500, -500),
			Size = UDim2.fromOffset(44 + i * 18, 44 + i * 18),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 3,
		})
		addCorner(ring, 999)
		local stroke = addStroke(ring, C.white, 0, 2.2 - i * 0.4)
		local grad = make("UIGradient", { Parent = stroke })
		grad.Color = themeGrade(palette)
		grad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.92),
			NumberSequenceKeypoint.new(0.18, 0.25),
			NumberSequenceKeypoint.new(0.34, 0.92),
			NumberSequenceKeypoint.new(0.52, 0.92),
			NumberSequenceKeypoint.new(0.68, 0.25),
			NumberSequenceKeypoint.new(0.84, 0.92),
			NumberSequenceKeypoint.new(1, 0.92),
		})
		aura.rings[i] = {
			obj = ring,
			stroke = stroke,
			grad = grad,
			phase = i * 1.9,
			baseSize = 44 + i * 18,
			speed = (i == 1) and 150 or -110,
		}
	end

	-- Пульсирующая волна, расходящаяся от курсора
	local ripple = make("Frame", {
		Name = "AuraRipple",
		Parent = cursorAura,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(-500, -500),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	addCorner(ripple, 999)
	aura.ripple = ripple
	aura.rippleStroke = addStroke(ripple, C.white, 1, 1.5)

	for i = 1, CURSOR_TRAIL do
		local frac = (i - 1) / (CURSOR_TRAIL - 1)
		local sSize = math.floor(34 - frac * 25)
		local orb = make("Frame", {
			Name = "CursorTrail",
			Parent = cursorAura,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(-500, -500),
			Size = UDim2.fromOffset(sSize, sSize),
			BackgroundColor3 = palette.c1,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 4,
		})
		addCorner(orb, 999)
		aura.trails[i] = {
			obj = orb,
			x = -500,
			y = -500,
			size = sSize,
			weight = 1 - frac * 0.72,
			tone = (i - 1) % 3,
		}
	end

	-- Световые «нити» между соседними сферами хвоста
	for i = 1, 5 do
		local streak = make("Frame", {
			Name = "AuraStreak",
			Parent = cursorAura,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromOffset(-500, -500),
			Size = UDim2.fromOffset(1, 2),
			BackgroundColor3 = (i % 2 == 0) and C.white or (palette.c3 or palette.c2),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 3,
		})
		addGradient(streak, C.white, C.white, 0, NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.15),
			NumberSequenceKeypoint.new(1, 1),
		}))
		aura.streaks[i] = { obj = streak, alpha = 0.42 - i * 0.055, thickness = 2.6 - i * 0.3, tone = i % 2 }
	end

	for i = 1, 5 do
		local dot = make("Frame", {
			Name = "AuraSpark",
			Parent = cursorAura,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(-500, -500),
			Size = UDim2.fromOffset((i % 2 == 0) and 5 or 4, (i % 2 == 0) and 5 or 4),
			BackgroundColor3 = (i % 2 == 0) and palette.c2 or C.white,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 5,
		})
		addCorner(dot, 999)
		aura.sparkles[i] = { obj = dot, phase = i * 1.2566, radius = 26 + (i % 3) * 8, speed = 1.8 + i * 0.24, accent = (i % 2 == 0) }
	end

	local coreGlow = make("Frame", {
		Name = "AuraCoreGlow",
		Parent = cursorAura,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(-500, -500),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = palette.c3 or palette.c2,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	addCorner(coreGlow, 999)
	aura.coreGlow = coreGlow

	local starA = make("Frame", {
		Name = "CursorStar",
		Parent = cursorAura,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(-500, -500),
		Size = UDim2.fromOffset(26, 3),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	addCorner(starA, 2)
	aura.starA = starA

	local starB = make("Frame", {
		Name = "CursorStarB",
		Parent = cursorAura,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(-500, -500),
		Size = UDim2.fromOffset(3, 26),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	addCorner(starB, 2)
	aura.starB = starB

	local core = make("Frame", {
		Name = "CursorCore",
		Parent = cursorAura,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(-500, -500),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	addCorner(core, 999)
	aura.core = core

	onAccent(function(p)
		local grade = themeGrade(p)
		for _, h in ipairs(aura.halos) do
			h.obj.BackgroundColor3 = p[h.key] or p.c2
		end
		for _, r in ipairs(aura.ribbons) do
			r.grad.Color = grade
		end
		for _, ring in ipairs(aura.rings) do
			ring.grad.Color = grade
		end
		for _, t in ipairs(aura.trails) do
			if t.tone == 0 then
				t.obj.BackgroundColor3 = p.c1
			elseif t.tone == 1 then
				t.obj.BackgroundColor3 = p.c3 or p.c2
			else
				t.obj.BackgroundColor3 = p.c2
			end
		end
		for _, s in ipairs(aura.streaks) do
			s.obj.BackgroundColor3 = (s.tone == 0) and C.white or (p.c3 or p.c2)
		end
		for _, s in ipairs(aura.sparkles) do
			s.obj.BackgroundColor3 = s.accent and p.c2 or C.white
		end
		aura.rippleStroke.Color = p.c2
		aura.coreGlow.BackgroundColor3 = p.c3 or p.c2
	end)
end

-- Вспышка при смене темы
local themeFlash = make("Frame", {
	Name = "ThemeFlash",
	Parent = main,
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = palette.c1,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 60,
})
local themeFlashGrad = addAccentGradient(themeFlash, 35)

onAccent(function(p)
	haloAGrad.Color = themeGrade(p)
	haloBGrad.Color = themeGrade(p)
	windowStrokeGrad.Color = themeGrade(p)
	themeFlashGrad.Color = themeGrade(p)
	orbA.BackgroundColor3 = p.c1
	orbB.BackgroundColor3 = p.c2
	orbC.BackgroundColor3 = p.c1
	themeFlash.BackgroundColor3 = p.c1
end)

-- Эффекты интерфейса: виньетка, диагональный блик и сканлайны
local fxNodes = {}
do
	local vignette = make("Frame", {
		Name = "FxVignette",
		Parent = main,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Visible = true,
		ZIndex = 40,
	})
	fxNodes.vignette = vignette
	local function addVignetteEdge(position, size, rotation, keys)
		local edge = make("Frame", {
			Parent = vignette,
			Position = position,
			Size = size,
			BackgroundColor3 = C.black,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 40,
		})
		addGradient(edge, C.black, C.black, rotation, NumberSequence.new(keys))
	end
	addVignetteEdge(UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 96), 90, {
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	addVignetteEdge(UDim2.new(0, 0, 1, -96), UDim2.new(1, 0, 0, 96), 90, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 0.58),
	})
	addVignetteEdge(UDim2.new(0, 0, 0, 0), UDim2.new(0, 96, 1, 0), 0, {
		NumberSequenceKeypoint.new(0, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	addVignetteEdge(UDim2.new(1, -96, 0, 0), UDim2.new(0, 96, 1, 0), 0, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(1, 0.55),
	})

	local shine = make("Frame", {
		Name = "FxShine",
		Parent = main,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(-0.35, 0, 0.5, 0),
		Size = UDim2.new(0, 180, 1, 340),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
		Rotation = 24,
		Active = false,
		Visible = true,
		ZIndex = 43,
	})
	addGradient(shine, C.white, C.white, 0, NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.45, 0.2),
		NumberSequenceKeypoint.new(0.55, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	}))
	fxNodes.shine = shine

	local scanlines = make("Frame", {
		Name = "FxScanlines",
		Parent = main,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = false,
		Visible = false,
		ZIndex = 42,
	})
	for i = 1, 96 do
		make("Frame", {
			Parent = scanlines,
			Position = UDim2.fromOffset(0, (i - 1) * 6),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = C.black,
			BackgroundTransparency = 0.86,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 42,
		})
	end
	fxNodes.scanlines = scanlines
end

--------------------------------------------------------------------------------
-- САЙДБАР
--------------------------------------------------------------------------------

local sidebar = make("Frame", {
	Name = "Sidebar",
	Parent = main,
	Size = UDim2.new(0, SIDEBAR_W, 1, 0),
	BackgroundColor3 = C.sidebar,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 2,
})
addSurfaceGradient(sidebar, "sideTop", "sideBottom", 90)

make("Frame", {
	Name = "SidebarLine",
	Parent = sidebar,
	Position = UDim2.new(1, -1, 0, 0),
	Size = UDim2.new(0, 1, 1, 0),
	BackgroundColor3 = C.white,
	BackgroundTransparency = 0.93,
	BorderSizePixel = 0,
	ZIndex = 4,
})

local logoGlow = make("Frame", {
	Name = "LogoGlow",
	Parent = sidebar,
	Position = UDim2.fromOffset(-90, -100),
	Size = UDim2.fromOffset(210, 210),
	BackgroundColor3 = palette.c1,
	BackgroundTransparency = 0.88,
	BorderSizePixel = 0,
	ZIndex = 3,
})
addCorner(logoGlow, 999)

local logo = make("Frame", {
	Name = "Logo",
	Parent = sidebar,
	Position = UDim2.fromOffset(22, 24),
	Size = UDim2.fromOffset(40, 40),
	BackgroundColor3 = C.white,
	BorderSizePixel = 0,
	ZIndex = 4,
})
addCorner(logo, 12)
local logoGrad = addAccentGradient(logo, 45)
makeText({
	Parent = logo,
	Size = UDim2.fromScale(1, 1),
	Text = "T",
	Font = F.black,
	TextSize = 20,
	TextColor3 = C.white,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 5,
})

makeText({
	Parent = sidebar,
	Position = UDim2.fromOffset(72, 22),
	Size = UDim2.fromOffset(100, 22),
	Text = "TETO",
	Font = F.black,
	TextSize = 18,
	ZIndex = 4,
})
makeText({
	Parent = sidebar,
	Position = UDim2.fromOffset(73, 44),
	Size = UDim2.fromOffset(100, 14),
	Text = "VIBECODE",
	Font = F.medium,
	TextSize = 9,
	TextColor3 = C.muted,
	ZIndex = 4,
})

local versionBadge = make("Frame", {
	Parent = sidebar,
	Position = UDim2.fromOffset(174, 26),
	Size = UDim2.fromOffset(38, 18),
	BackgroundColor3 = C.input,
	BorderSizePixel = 0,
	ZIndex = 4,
})
addCorner(versionBadge, 9)
addStroke(versionBadge, C.white, 0.9, 1)
makeText({
	Parent = versionBadge,
	Size = UDim2.fromScale(1, 1),
	Text = "v5.0",
	Font = F.bold,
	TextSize = 9,
	TextColor3 = C.muted,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 5,
})

makeText({
	Parent = sidebar,
	Position = UDim2.fromOffset(24, 86),
	Size = UDim2.fromOffset(160, 16),
	Text = "НАВИГАЦИЯ",
	Font = F.bold,
	TextSize = 10,
	TextColor3 = C.faint,
	ZIndex = 4,
})

onAccent(function(p)
	logoGrad.Color = themeGrade(p)
	logoGlow.BackgroundColor3 = p.c1
end)

for i, page in ipairs(PAGES) do
	local btn = makeButton({
		Name = "Nav_" .. page.id,
		Parent = sidebar,
		Position = UDim2.fromOffset(20, 104 + (i - 1) * 42),
		Size = UDim2.fromOffset(192, 38),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 1,
		ZIndex = 4,
	})
	addCorner(btn, 12)
	local navScale = make("UIScale", { Scale = 1, Parent = btn })

	local glow = make("Frame", {
		Parent = btn,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 8, 1, 10),
		BackgroundColor3 = palette.c1,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	addCorner(glow, 16)

	local bg = make("Frame", {
		Parent = btn,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	addCorner(bg, 12)
	local bgGrad = addAccentGradient(bg, 0, NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(1, 0.34),
	}))

	local icon = makeText({
		Parent = btn,
		Position = UDim2.fromOffset(15, 0),
		Size = UDim2.fromOffset(24, 38),
		Text = page.icon,
		Font = F.bold,
		TextSize = 16,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 5,
	})
	local label = makeText({
		Parent = btn,
		Position = UDim2.fromOffset(46, 0),
		Size = UDim2.new(1, -64, 1, 0),
		Text = page.title,
		Font = F.medium,
		TextSize = 14,
		TextColor3 = C.muted,
		ZIndex = 5,
	})
	local dot = make("Frame", {
		Parent = btn,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	addCorner(dot, 3)

	local activeBar = make("Frame", {
		Parent = btn,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(3, 20),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	addCorner(activeBar, 2)

	local item = {
		id = page.id,
		btn = btn,
		bg = bg,
		glow = glow,
		grad = bgGrad,
		icon = icon,
		label = label,
		dot = dot,
		bar = activeBar,
		scale = navScale,
		hovered = false,
		active = false,
	}
	navItems[#navItems + 1] = item

	btn.MouseEnter:Connect(function()
		item.hovered = true
		tween(navScale, 0.22, { Scale = 1.025 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		tween(icon, 0.2, { Position = UDim2.fromOffset(18, 0) })
		tween(label, 0.2, { Position = UDim2.fromOffset(49, 0) })
		if not item.active then
			tween(btn, 0.16, { BackgroundTransparency = 0.94 })
			tween(item.glow, 0.22, { BackgroundTransparency = 0.9 })
		end
	end)
	btn.MouseLeave:Connect(function()
		item.hovered = false
		tween(navScale, 0.24, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		tween(icon, 0.2, { Position = UDim2.fromOffset(15, 0) })
		tween(label, 0.2, { Position = UDim2.fromOffset(46, 0) })
		if not item.active then
			tween(btn, 0.16, { BackgroundTransparency = 1 })
			tween(item.glow, 0.22, { BackgroundTransparency = 1 })
		end
	end)
	btn.Activated:Connect(function()
		if callbacks.switchPage then
			callbacks.switchPage(page.id)
		end
	end)
	bindPressFeedback(btn, navScale, function()
		return item.hovered and 1.025 or 1
	end)
end

local userCard = make("Frame", {
	Name = "UserCard",
	Parent = sidebar,
	Position = UDim2.fromOffset(16, 486),
	Size = UDim2.fromOffset(200, 78),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.22,
	BorderSizePixel = 0,
	ZIndex = 4,
})
addCorner(userCard, 14)
addStroke(userCard, C.white, 0.92, 1)
addSurfaceGradient(userCard, "cardTop", "cardBottom", 45, nil, "c2")

local avatar = make("Frame", {
	Name = "Avatar",
	Parent = userCard,
	Position = UDim2.fromOffset(14, 16),
	Size = UDim2.fromOffset(46, 46),
	BackgroundColor3 = C.input,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 5,
})
addCorner(avatar, 14)
local avatarInitial = makeText({
	Parent = avatar,
	Size = UDim2.fromScale(1, 1),
	Text = string.upper(string.sub(player.DisplayName, 1, 1)),
	Font = F.bold,
	TextSize = 17,
	TextColor3 = palette.c2,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 5,
})
local avatarImage = make("ImageLabel", {
	Parent = avatar,
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", player.UserId),
	ScaleType = Enum.ScaleType.Crop,
	ZIndex = 6,
})
addCorner(avatarImage, 14)
local onlineDot = make("Frame", {
	Parent = userCard,
	Position = UDim2.fromOffset(52, 54),
	Size = UDim2.fromOffset(11, 11),
	BackgroundColor3 = C.green,
	BorderSizePixel = 0,
	ZIndex = 7,
})
addCorner(onlineDot, 999)
addStroke(onlineDot, Color3.fromRGB(13, 16, 29), 0, 2)

makeText({
	Parent = userCard,
	Position = UDim2.fromOffset(70, 17),
	Size = UDim2.new(1, -80, 0, 18),
	Text = player.DisplayName,
	Font = F.bold,
	TextSize = 13,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 5,
})
makeText({
	Parent = userCard,
	Position = UDim2.fromOffset(70, 36),
	Size = UDim2.new(1, -80, 0, 16),
	Text = "@" .. player.Name,
	TextSize = 11,
	TextColor3 = C.muted,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 5,
})
onAccent(function(p)
	avatarInitial.TextColor3 = p.c2
end)

--------------------------------------------------------------------------------
-- ВЕРХНЯЯ ПАНЕЛЬ
--------------------------------------------------------------------------------

local topbar = make("Frame", {
	Name = "Topbar",
	Parent = main,
	Position = UDim2.fromOffset(SIDEBAR_W, 0),
	Size = UDim2.new(1, -SIDEBAR_W, 0, 78),
	BackgroundTransparency = 1,
	Active = true,
	ZIndex = 3,
})

local titleAccent = make("Frame", {
	Name = "TitleAccent",
	Parent = topbar,
	Position = UDim2.fromOffset(22, 31),
	Size = UDim2.fromOffset(4, 16),
	BackgroundColor3 = C.white,
	BorderSizePixel = 0,
	ZIndex = 4,
})
addCorner(titleAccent, 2)
local titleAccentGrad = addAccentGradient(titleAccent, 90)
local titleLabel = makeText({
	Parent = topbar,
	Position = UDim2.fromOffset(34, 21),
	Size = UDim2.fromOffset(380, 36),
	Text = "Главная",
	Font = F.bold,
	TextSize = 21,
	ZIndex = 4,
})

local fpsChip = make("Frame", {
	Name = "FpsChip",
	Parent = topbar,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -98, 0, 25),
	Size = UDim2.fromOffset(72, 28),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	ZIndex = 4,
})
addCorner(fpsChip, 14)
addStroke(fpsChip, C.white, 0.92, 1)
makeText({
	Parent = fpsChip,
	Position = UDim2.fromOffset(10, 0),
	Size = UDim2.fromOffset(30, 28),
	Text = "FPS",
	Font = F.bold,
	TextSize = 9,
	TextColor3 = C.muted,
	ZIndex = 5,
})
local fpsChipValue = makeText({
	Parent = fpsChip,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 0),
	Size = UDim2.fromOffset(38, 28),
	Text = "60",
	Font = F.bold,
	TextSize = 12,
	TextColor3 = palette.c2,
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 5,
})

local clockChip = make("Frame", {
	Name = "ClockChip",
	Parent = topbar,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -178, 0, 25),
	Size = UDim2.fromOffset(84, 28),
	BackgroundColor3 = C.card,
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	ZIndex = 4,
})
addCorner(clockChip, 14)
addStroke(clockChip, C.white, 0.92, 1)
makeText({
	Parent = clockChip,
	Position = UDim2.fromOffset(10, 0),
	Size = UDim2.fromOffset(40, 28),
	Text = "ВРЕМЯ",
	Font = F.bold,
	TextSize = 8,
	TextColor3 = C.muted,
	ZIndex = 5,
})
local topClockValue = makeText({
	Parent = clockChip,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -9, 0, 0),
	Size = UDim2.fromOffset(38, 28),
	Text = "00:00",
	Font = F.bold,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 5,
})
onAccent(function(p)
	fpsChipValue.TextColor3 = p.c2
	titleAccentGrad.Color = themeGrade(p)
end)

local function makeWindowButton(name, glyph, x, danger, onClick)
	local btn = makeButton({
		Name = name,
		Parent = main,
		Position = UDim2.fromOffset(x, 23),
		Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = danger and C.red or C.white,
		BackgroundTransparency = 1,
		ZIndex = 6,
	})
	addCorner(btn, 10)
	local lbl = makeText({
		Parent = btn,
		Size = UDim2.fromScale(1, 1),
		Text = glyph,
		Font = F.medium,
		TextSize = danger and 21 or 16,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 7,
	})
	btn.MouseEnter:Connect(function()
		tween(btn, 0.15, { BackgroundTransparency = danger and 0.84 or 0.9 })
		tween(lbl, 0.15, { TextColor3 = danger and C.white or C.text })
	end)
	btn.MouseLeave:Connect(function()
		tween(btn, 0.15, { BackgroundTransparency = 1 })
		tween(lbl, 0.15, { TextColor3 = C.muted })
	end)
	btn.Activated:Connect(onClick)
	return btn
end

makeWindowButton("MinimizeButton", "—", 814, false, function()
	if callbacks.hideWindow then
		callbacks.hideWindow()
	end
end)
makeWindowButton("CloseButton", "×", 852, true, function()
	if callbacks.hideWindow then
		callbacks.hideWindow()
	end
end)

--------------------------------------------------------------------------------
-- СТРАНИЦЫ (КАРКАС)
--------------------------------------------------------------------------------

local pagesRoot = make("Frame", {
	Name = "Pages",
	Parent = main,
	Position = UDim2.fromOffset(CONTENT_X, CONTENT_Y),
	Size = UDim2.fromOffset(CONTENT_W, CONTENT_H),
	BackgroundTransparency = 1,
	ZIndex = 3,
})

local pageOrder = {}
for i, meta in ipairs(PAGES) do
	pageOrder[meta.id] = i
	local frame = make("ScrollingFrame", {
		Name = "Page_" .. meta.id,
		Parent = pagesRoot,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = palette.c2,
		ScrollBarImageTransparency = 0.7,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		Visible = false,
		ZIndex = 3,
	})
	local body = make("CanvasGroup", {
		Name = "Body",
		Parent = frame,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		GroupTransparency = 0,
		ZIndex = 3,
	})
	make("UIListLayout", {
		Parent = body,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 12),
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
	})
	pageObjects[meta.id] = { id = meta.id, meta = meta, frame = frame, body = body, animToken = 0 }
end

onAccent(function(p)
	for _, obj in pairs(pageObjects) do
		obj.frame.ScrollBarImageColor3 = p.c2
	end
end)

--------------------------------------------------------------------------------
-- НАВИГАЦИЯ
--------------------------------------------------------------------------------

local function styleNavItem(item, active, instant)
	item.active = active
	local duration = instant and 0 or 0.24
	if active then
		item.btn.BackgroundTransparency = 1
		tween(item.bg, duration, { BackgroundTransparency = 0 })
		tween(item.icon, duration, { TextColor3 = C.white })
		tween(item.label, duration, { TextColor3 = C.white })
		tween(item.dot, duration, { BackgroundTransparency = 0 })
		tween(item.bar, duration, { BackgroundTransparency = 0.15 })
	else
		tween(item.bg, duration, { BackgroundTransparency = 1 })
		tween(item.icon, duration, { TextColor3 = C.muted })
		tween(item.label, duration, { TextColor3 = C.muted })
		tween(item.dot, duration, { BackgroundTransparency = 1 })
		tween(item.bar, duration, { BackgroundTransparency = 1 })
		tween(item.glow, duration, { BackgroundTransparency = 1 })
		item.btn.BackgroundTransparency = item.hovered and 0.94 or 1
	end
end

onAccent(function(p)
	for _, item in ipairs(navItems) do
		item.grad.Color = themeGradeSoft(p)
		item.glow.BackgroundColor3 = p.c1
	end
end)

local activePageId = nil
local titleTween = nil

local function animateTitle(meta, instant)
	titleLabel.Text = meta.title
	if titleTween then
		titleTween:Cancel()
		titleTween = nil
	end
	if instant or not animsEnabled then
		titleLabel.Position = UDim2.fromOffset(34, 21)
		titleLabel.TextTransparency = 0
		return
	end
	titleLabel.Position = UDim2.fromOffset(18, 21)
	titleLabel.TextTransparency = 1
	local t = TweenService:Create(
		titleLabel,
		TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ Position = UDim2.fromOffset(34, 21), TextTransparency = 0 }
	)
	titleTween = t
	t:Play()
end

local function ensureCardScale(child)
	local existing = child:FindFirstChildOfClass("UIScale")
	if existing then
		return existing
	end
	return make("UIScale", { Parent = child, Scale = 1 })
end

local function cancelBodyTween(obj)
	if obj.bodyTween then
		obj.bodyTween:Cancel()
		obj.bodyTween = nil
	end
end

local function animatePageIn(obj, direction)
	obj.animToken += 1
	local body = obj.body
	cancelBodyTween(obj)
	if not animsEnabled then
		body.Position = UDim2.fromOffset(0, 0)
		body.GroupTransparency = 0
		for _, child in ipairs(body:GetChildren()) do
			if child:IsA("GuiObject") then
				ensureCardScale(child).Scale = 1
			end
		end
		return
	end

	body.Position = UDim2.fromOffset(34 * direction, 6)
	body.GroupTransparency = 1
	local bodyTween = TweenService:Create(
		body,
		TweenInfo.new(0.46, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 }
	)
	obj.bodyTween = bodyTween
	bodyTween:Play()

	local index = 0
	for _, child in ipairs(body:GetChildren()) do
		if child:IsA("GuiObject") then
			index += 1
			local scale = ensureCardScale(child)
			scale.Scale = 0.93
			local info = TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.03 + index * 0.042)
			TweenService:Create(scale, info, { Scale = 1 }):Play()
		end
	end
end

local function animatePageOut(obj, direction)
	obj.animToken += 1
	local token = obj.animToken
	local body = obj.body
	cancelBodyTween(obj)
	if not animsEnabled then
		obj.frame.Visible = false
		return
	end
	local outTween = TweenService:Create(
		body,
		TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ Position = UDim2.fromOffset(-16 * direction, 0), GroupTransparency = 1 }
	)
	obj.bodyTween = outTween
	outTween.Completed:Connect(function()
		if obj.animToken == token and activePageId ~= obj.id then
			obj.frame.Visible = false
		end
	end)
	outTween:Play()
end

local function setPage(id, instant)
	if not pageObjects[id] then
		id = "home"
	end
	if activePageId == id and not instant then
		return
	end
	local prev = activePageId
	activePageId = id
	local direction = 1
	if prev and pageOrder[prev] and pageOrder[id] < pageOrder[prev] then
		direction = -1
	end

	for pageId, obj in pairs(pageObjects) do
		if pageId == id then
			obj.frame.Visible = true
			obj.frame.CanvasPosition = Vector2.new(0, 0)
			if instant then
				cancelBodyTween(obj)
				obj.body.Position = UDim2.fromOffset(0, 0)
				obj.body.GroupTransparency = 0
				for _, child in ipairs(obj.body:GetChildren()) do
					if child:IsA("GuiObject") then
						ensureCardScale(child).Scale = 1
					end
				end
			else
				animatePageIn(obj, direction)
			end
		elseif pageId == prev and not instant then
			animatePageOut(obj, direction)
		else
			cancelBodyTween(obj)
			obj.frame.Visible = false
		end
	end

	animateTitle(pageObjects[id].meta, instant)

	for _, item in ipairs(navItems) do
		styleNavItem(item, item.id == id, instant)
	end
end

callbacks.switchPage = function(id)
	setPage(id, false)
end

--------------------------------------------------------------------------------
-- УВЕДОМЛЕНИЯ
--------------------------------------------------------------------------------

local toastHolder = make("Frame", {
	Name = "Toasts",
	Parent = gui,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -20, 0, 20),
	Size = UDim2.fromOffset(332, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	ZIndex = 50,
})
make("UIListLayout", {
	Parent = toastHolder,
	FillDirection = Enum.FillDirection.Vertical,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 8),
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
})

local TOAST_KINDS = {
	info = { glyph = "i", getColor = function() return palette.c2 end },
	success = { glyph = "✓", getColor = function() return C.green end },
	warning = { glyph = "!", getColor = function() return C.yellow end },
	error = { glyph = "×", getColor = function() return C.red end },
}

local dismissToast
local toastSerial = 0

dismissToast = function(entry)
	if entry.closing then
		return
	end
	entry.closing = true
	local index = table.find(activeToasts, entry)
	if index then
		table.remove(activeToasts, index)
	end
	if not animsEnabled then
		entry.frame:Destroy()
		return
	end
	local t = TweenService:Create(
		entry.card,
		TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ Position = UDim2.fromOffset(36, 0), GroupTransparency = 1 }
	)
	t.Completed:Connect(function()
		entry.frame:Destroy()
	end)
	t:Play()
end

local function notify(titleText, message, kind, duration)
	kind = kind or "info"
	toastSerial += 1
	local info = TOAST_KINDS[kind] or TOAST_KINDS.info
	local color = info.getColor()

	while #activeToasts >= 4 do
		dismissToast(activeToasts[1])
	end

	local frame = make("Frame", {
		Name = "Toast",
		Parent = toastHolder,
		Size = UDim2.fromOffset(332, 68),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = toastSerial,
		ZIndex = 51,
	})
	local card = make("CanvasGroup", {
		Parent = frame,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.02,
		BorderSizePixel = 0,
		GroupTransparency = 0,
		Position = UDim2.fromOffset(0, 0),
		ZIndex = 52,
	})
	addCorner(card, 15)
	addSurfaceGradient(card, "cardHi", "cardTop", 45, nil, "c2")
	addStroke(card, C.white, 0.9, 1)

	local bar = make("Frame", {
		Parent = card,
		Position = UDim2.fromOffset(0, 12),
		Size = UDim2.fromOffset(3, 44),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = 53,
	})
	addCorner(bar, 2)
	local iconTile = make("Frame", {
		Parent = card,
		Position = UDim2.fromOffset(14, 18),
		Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		ZIndex = 53,
	})
	addCorner(iconTile, 16)
	makeText({
		Parent = iconTile,
		Size = UDim2.fromScale(1, 1),
		Text = info.glyph,
		Font = F.black,
		TextSize = 13,
		TextColor3 = color,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 54,
	})
	makeText({
		Parent = card,
		Position = UDim2.fromOffset(58, 11),
		Size = UDim2.new(1, -92, 0, 18),
		Text = titleText,
		Font = F.bold,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 53,
	})
	makeText({
		Parent = card,
		Position = UDim2.fromOffset(58, 29),
		Size = UDim2.new(1, -82, 0, 28),
		Text = message,
		TextSize = 11,
		TextColor3 = C.muted,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 53,
	})

	local progressTrack = make("Frame", {
		Name = "ToastProgressTrack",
		Parent = card,
		Position = UDim2.new(0, 12, 1, -5),
		Size = UDim2.new(1, -24, 0, 2),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 53,
	})
	addCorner(progressTrack, 1)
	local progressFill = make("Frame", {
		Name = "ToastProgress",
		Parent = progressTrack,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = 54,
	})
	addCorner(progressFill, 1)

	local totalDuration = duration or 3.8
	local entry = {
		frame = frame,
		card = card,
		closing = false,
		progress = progressFill,
		startedAt = animTime,
		duration = totalDuration,
	}
	local closeBtn = makeButton({
		Parent = card,
		Position = UDim2.new(1, -28, 0, 6),
		Size = UDim2.fromOffset(22, 22),
		ZIndex = 54,
	})
	local closeLbl = makeText({
		Parent = closeBtn,
		Size = UDim2.fromScale(1, 1),
		Text = "×",
		Font = F.medium,
		TextSize = 16,
		TextColor3 = C.faint,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 55,
	})
	closeBtn.MouseEnter:Connect(function()
		closeLbl.TextColor3 = C.text
	end)
	closeBtn.MouseLeave:Connect(function()
		closeLbl.TextColor3 = C.faint
	end)
	closeBtn.Activated:Connect(function()
		dismissToast(entry)
	end)

	activeToasts[#activeToasts + 1] = entry
	card.Position = UDim2.fromOffset(36, 0)
	card.GroupTransparency = 1
	tween(card, 0.3, { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 })
	task.delay(totalDuration, function()
		dismissToast(entry)
	end)
end

--------------------------------------------------------------------------------
-- ОБЩИЕ ЭЛЕМЕНТЫ СТРАНИЦ
--------------------------------------------------------------------------------

local function addCard(parent, height, order)
	local card = make("Frame", {
		Parent = parent,
		Size = UDim2.new(0, CARD_W, 0, height),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.02,
		BorderSizePixel = 0,
		LayoutOrder = order,
		ClipsDescendants = true,
		ZIndex = 3,
	})
	addCorner(card, 16)
	addSurfaceGradient(card, "cardTop", "cardBottom", 55, nil, "c2")
	local stroke = addStroke(card, C.white, 0.93, 1)
	-- Тонкий блик по верхней кромке для «стеклянного» эффекта
	local sheen = make("Frame", {
		Parent = card,
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	addGradient(sheen, C.white, C.white, 0, NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.45, 0.45),
		NumberSequenceKeypoint.new(0.55, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	}))
	card.MouseEnter:Connect(function()
		tween(stroke, 0.2, { Color = palette.c2, Transparency = 0.55 })
	end)
	card.MouseLeave:Connect(function()
		tween(stroke, 0.2, { Color = C.white, Transparency = 0.93 })
	end)
	return card
end

local function makeRowsCard(parent, order, rowCount)
	local card = addCard(parent, 16 + rowCount * 64, order)
	make("UIPadding", {
		Parent = card,
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 8),
	})
	make("UIListLayout", {
		Parent = card,
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
	})
	return card
end

local function addSectionLabel(parent, textStr, order)
	local holder = make("Frame", {
		Parent = parent,
		Size = UDim2.new(0, CARD_W, 0, 20),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = order,
		ZIndex = 3,
	})
	local bar = make("Frame", {
		Parent = holder,
		Position = UDim2.fromOffset(2, 4),
		Size = UDim2.fromOffset(3, 12),
		BackgroundColor3 = palette.c2,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	addCorner(bar, 2)
	makeText({
		Parent = holder,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -206, 1, 0),
		Text = textStr,
		Font = F.bold,
		TextSize = 14,
		ZIndex = 4,
	})
	local line = make("Frame", {
		Parent = holder,
		Position = UDim2.fromOffset(200, 10),
		Size = UDim2.new(1, -206, 0, 1),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	local lineGrad = addGradient(line, palette.c2, palette.c1, 0, NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(0.45, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	}))
	onAccent(function(p)
		bar.BackgroundColor3 = p.c2
		lineGrad.Color = grade3(p.c2, p.c3 or p.c2, p.c1)
	end)
	return holder
end

local function addSeparator(row)
	make("Frame", {
		Parent = row,
		Position = UDim2.new(0, 20, 1, -1),
		Size = UDim2.new(1, -40, 0, 1),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 0.94,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
end

local function createGhostButton(parent, opts)
	local btn = makeButton({
		Parent = parent,
		AnchorPoint = opts.anchor or Vector2.new(0, 0),
		Position = opts.position or UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(opts.width, opts.height or 34),
		BackgroundColor3 = C.input,
		BackgroundTransparency = 0,
		ZIndex = 6,
	})
	addCorner(btn, opts.radius or 10)
	local stroke = addStroke(btn, C.white, 0.9, 1)
	local label = makeText({
		Parent = btn,
		Size = UDim2.fromScale(1, 1),
		Text = opts.text,
		Font = F.bold,
		TextSize = opts.textSize or 12,
		TextColor3 = opts.danger and Color3.fromRGB(255, 200, 200) or C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 7,
	})
	local btnScale = make("UIScale", { Scale = 1, Parent = btn })
	local hovered = false
	btn.MouseEnter:Connect(function()
		hovered = true
		local T = palette
		tween(btn, 0.18, {
			BackgroundColor3 = opts.danger and Color3.fromRGB(52, 23, 32) or T.cardHi,
		})
		tween(stroke, 0.18, {
			Color = opts.danger and C.red or T.c2,
			Transparency = 0.3,
		})
		tween(btnScale, 0.22, { Scale = 1.035 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end)
	btn.MouseLeave:Connect(function()
		hovered = false
		tween(btn, 0.18, { BackgroundColor3 = palette.input })
		tween(stroke, 0.18, { Color = C.white, Transparency = 0.9 })
		tween(btnScale, 0.22, { Scale = 1 })
	end)
	btn.Activated:Connect(function()
		if opts.onClick then
			opts.onClick()
		end
	end)
	bindPressFeedback(btn, btnScale, function()
		return hovered and 1.035 or 1
	end)
	return btn, label
end

--------------------------------------------------------------------------------
-- СЛАЙДЕР
--------------------------------------------------------------------------------

local function createSlider(holder, opts)
	local slider = {
		value = 0,
		min = opts.min,
		max = opts.max,
		step = opts.step or 1,
		format = opts.format or function(v)
			return tostring(v)
		end,
		onChanged = opts.onChanged,
		valueLabel = opts.valueLabel,
	}

	local track = make("Frame", {
		Parent = holder,
		Position = UDim2.fromOffset(8, 14),
		Size = UDim2.fromOffset(212, 6),
		BackgroundColor3 = palette.track,
		BorderSizePixel = 0,
		ZIndex = 1,
	})
	addCorner(track, 3)
	onTheme(function(T)
		track.BackgroundColor3 = T.track
	end)

	local fill = make("Frame", {
		Parent = track,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	addCorner(fill, 3)
	local fillGrad = addAccentGradient(fill, 0)

	local knobGlow = make("Frame", {
		Parent = track,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = palette.c2,
		BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	addCorner(knobGlow, 999)
	local glowIdx = #sliderGlowEntries + 1
	sliderGlowEntries[glowIdx] = { glow = knobGlow, phase = glowIdx * 1.37 }

	local knob = make("Frame", {
		Parent = track,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	addCorner(knob, 999)
	local knobStroke = addStroke(knob, palette.c2, 0.05, 2)

	local dragging = false
	local isTouch = false
	local activeInput = nil

	local function quantize(x)
		local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local raw = slider.min + rel * (slider.max - slider.min)
		local stepped = math.floor(raw / slider.step + 0.5) * slider.step
		return math.clamp(stepped, slider.min, slider.max)
	end

	holder.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			isTouch = false
			activeInput = nil
			slider:Set(quantize(input.Position.X), false)
		elseif input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			isTouch = true
			activeInput = input
			slider:Set(quantize(input.Position.X), false)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if not isTouch and input.UserInputType == Enum.UserInputType.MouseMovement then
			slider:Set(quantize(input.Position.X), false)
		elseif isTouch and input == activeInput then
			slider:Set(quantize(input.Position.X), false)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if not dragging then
			return
		end
		if not isTouch and input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		elseif isTouch and input == activeInput then
			dragging = false
			activeInput = nil
		end
	end)

	holder.MouseEnter:Connect(function()
		tween(knob, 0.18, { Size = UDim2.fromOffset(18, 18) }, Enum.EasingStyle.Back)
		tween(knobGlow, 0.2, { Size = UDim2.fromOffset(36, 36) })
	end)
	holder.MouseLeave:Connect(function()
		if not dragging then
			tween(knob, 0.2, { Size = UDim2.fromOffset(16, 16) })
			tween(knobGlow, 0.2, { Size = UDim2.fromOffset(28, 28) })
		end
	end)

	function slider:Set(value, silent)
		local v = math.clamp(value, self.min, self.max)
		self.value = v
		local alpha = (v - self.min) / (self.max - self.min)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		local pos = UDim2.new(alpha, 0, 0.5, 0)
		knob.Position = pos
		knobGlow.Position = pos
		if self.valueLabel then
			self.valueLabel.Text = self.format(v)
		end
		if not silent and self.onChanged then
			self.onChanged(v)
		end
	end

	onAccent(function(p)
		fillGrad.Color = themeGrade(p)
		knobStroke.Color = p.c2
		knobGlow.BackgroundColor3 = p.c2
		if slider.valueLabel then
			slider.valueLabel.TextColor3 = p.c2
		end
	end)

	slider:Set(opts.value, true)
	return slider
end

--------------------------------------------------------------------------------
-- ПЕРЕКЛЮЧАТЕЛЬ
--------------------------------------------------------------------------------

local function createToggle(row, opts)
	local toggle = {
		value = opts.value == true,
		onChanged = opts.onChanged,
	}
	local button = makeButton({
		Parent = row,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = opts.position or UDim2.new(1, -18, 0.5, 0),
		Size = UDim2.fromOffset(52, 36),
		ZIndex = 6,
	})
	local track = make("Frame", {
		Parent = button,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(46, 26),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	addCorner(track, 13)
	local trackGrad = addGradient(track, Color3.fromRGB(36, 42, 64), Color3.fromRGB(46, 52, 78), 0)
	local trackStroke = addStroke(track, C.white, 0.9, 1)
	local knobGlow = make("Frame", {
		Parent = track,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 13, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = palette.c2,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	addCorner(knobGlow, 999)
	local knob = make("Frame", {
		Parent = track,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	addCorner(knob, 10)

	local function applyVisual(animate)
		local T = palette
		if toggle.value then
			trackGrad.Color = themeGrade(T)
		else
			trackGrad.Color = grade3(T.track, mixColor(T.track, T.trackHi, 0.5), T.trackHi)
		end
		knobGlow.BackgroundColor3 = T.c2
		knobGlow.BackgroundTransparency = toggle.value and 0.7 or 1
		local target = toggle.value and UDim2.new(0, 23, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		local glowTarget = toggle.value and UDim2.new(0, 33, 0.5, 0) or UDim2.new(0, 13, 0.5, 0)
		if animate then
			tween(knob, 0.26, { Position = target }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			tween(knobGlow, 0.26, { Position = glowTarget }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			knob.Position = target
			knobGlow.Position = glowTarget
		end
	end

	button.MouseEnter:Connect(function()
		tween(trackStroke, 0.15, { Transparency = 0.6 })
	end)
	button.MouseLeave:Connect(function()
		tween(trackStroke, 0.15, { Transparency = 0.9 })
	end)
	button.Activated:Connect(function()
		toggle:Set(not toggle.value, false)
	end)

	function toggle:Set(v, silent)
		local nv = v and true or false
		local changed = nv ~= self.value
		self.value = nv
		applyVisual(changed)
		if not silent and self.onChanged then
			self.onChanged(nv)
		end
	end

	applyVisual(false)
	onAccent(function()
		applyVisual(false)
	end)
	onTheme(function()
		applyVisual(false)
	end)
	return toggle
end

--------------------------------------------------------------------------------
-- СТРОКИ НАСТРОЕК
--------------------------------------------------------------------------------

local function addSliderRow(card, order, title, sliderOpts, isLast)
	local row = make("Frame", {
		Parent = card,
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = order,
		ZIndex = 4,
	})
	makeText({
		Parent = row,
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.fromOffset(258, 64),
		Text = title,
		Font = F.medium,
		TextSize = 14,
		ZIndex = 5,
	})

	local pill = make("Frame", {
		Parent = row,
		Position = UDim2.fromOffset(534, 18),
		Size = UDim2.fromOffset(54, 28),
		BackgroundColor3 = C.input,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	addCorner(pill, 9)
	addStroke(pill, C.white, 0.92, 1)
	local pillValue = makeText({
		Parent = pill,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		Font = F.bold,
		TextSize = 12,
		TextColor3 = palette.c2,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 6,
	})

	local holder = makeButton({
		Parent = row,
		Position = UDim2.fromOffset(290, 15),
		Size = UDim2.fromOffset(228, 34),
		ZIndex = 5,
	})

	local opts = {}
	for k, v in pairs(sliderOpts) do
		opts[k] = v
	end
	opts.valueLabel = pillValue
	local slider = createSlider(holder, opts)

	if not isLast then
		addSeparator(row)
	end
	return slider
end

local function addToggleRow(card, order, title, toggleOpts, isLast)
	local row = make("Frame", {
		Parent = card,
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = order,
		ZIndex = 4,
	})
	makeText({
		Parent = row,
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -100, 1, 0),
		Text = title,
		Font = F.medium,
		TextSize = 14,
		ZIndex = 5,
	})
	local toggle = createToggle(row, {
		value = toggleOpts.value,
		onChanged = toggleOpts.onChanged,
		position = UDim2.new(1, -18, 0.5, 0),
	})
	if not isLast then
		addSeparator(row)
	end
	return toggle
end

--------------------------------------------------------------------------------
-- КНОПКА-ЛАУНЧЕР И СКРЫТИЕ ОКНА
--------------------------------------------------------------------------------

local launcher = makeButton({
	Name = "Launcher",
	Parent = gui,
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -24, 1, -24),
	Size = UDim2.fromOffset(190, 54),
	Visible = false,
	ZIndex = 20,
})
local launcherScale = make("UIScale", { Scale = 1, Parent = launcher })

local launcherGlow = make("Frame", {
	Parent = launcher,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, 26, 1, 24),
	BackgroundColor3 = palette.c1,
	BackgroundTransparency = 0.8,
	BorderSizePixel = 0,
	ZIndex = 19,
})
addCorner(launcherGlow, 26)

local launcherPill = make("Frame", {
	Parent = launcher,
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = C.card,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 21,
})
addCorner(launcherPill, 16)
addSurfaceGradient(launcherPill, "cardHi", "cardBottom", 45, nil, "c2")
local launcherStroke = addStroke(launcherPill, C.white, 0.88, 1)

local launcherIcon = make("Frame", {
	Parent = launcherPill,
	Position = UDim2.fromOffset(9, 9),
	Size = UDim2.fromOffset(36, 36),
	BackgroundColor3 = C.white,
	BorderSizePixel = 0,
	ZIndex = 22,
})
addCorner(launcherIcon, 11)
local launcherIconGrad = addAccentGradient(launcherIcon, 45)
makeText({
	Parent = launcherIcon,
	Size = UDim2.fromScale(1, 1),
	Text = "T",
	Font = F.black,
	TextSize = 16,
	TextColor3 = C.white,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 23,
})
makeText({
	Parent = launcherPill,
	Position = UDim2.fromOffset(55, 8),
	Size = UDim2.fromOffset(112, 20),
	Text = "TetoVibecode",
	Font = F.bold,
	TextSize = 13,
	ZIndex = 22,
})
makeText({
	Parent = launcherPill,
	Position = UDim2.fromOffset(55, 27),
	Size = UDim2.fromOffset(100, 16),
	Text = "Открыть меню",
	TextSize = 10,
	TextColor3 = C.muted,
	ZIndex = 22,
})
local launcherArrow = makeText({
	Parent = launcherPill,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -14, 0.5, 0),
	Size = UDim2.fromOffset(20, 24),
	Text = "→",
	Font = F.bold,
	TextSize = 16,
	TextColor3 = palette.c2,
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 22,
})
onAccent(function(p)
	launcherIconGrad.Color = themeGrade(p)
	launcherArrow.TextColor3 = p.c2
	launcherGlow.BackgroundColor3 = p.c1
end)
local launcherHovered = false
launcher.MouseEnter:Connect(function()
	launcherHovered = true
	tween(launcherStroke, 0.2, { Color = palette.c2, Transparency = 0.2 })
	tween(launcherArrow, 0.2, { Position = UDim2.new(1, -10, 0.5, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	tween(launcherScale, 0.24, { Scale = 1.04 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end)
launcher.MouseLeave:Connect(function()
	launcherHovered = false
	tween(launcherStroke, 0.2, { Color = C.white, Transparency = 0.88 })
	tween(launcherArrow, 0.2, { Position = UDim2.new(1, -14, 0.5, 0) })
	tween(launcherScale, 0.24, { Scale = 1 })
end)
launcher.Activated:Connect(function()
	if callbacks.openWindow then
		callbacks.openWindow()
	end
end)
bindPressFeedback(launcher, launcherScale, function()
	return launcherHovered and 1.04 or 1
end)

local isOpen = true
local windowAnimToken = 0

callbacks.openWindow = function()
	if isOpen then
		return
	end
	isOpen = true
	windowAnimToken += 1
	launcher.Visible = false
	scaler.Visible = true
	popScale.Scale = 0.92
	tween(popScale, 0.32, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

callbacks.hideWindow = function()
	if not isOpen then
		return
	end
	isOpen = false
	windowAnimToken += 1
	local token = windowAnimToken

	local function finishHide()
		if token ~= windowAnimToken then
			return
		end
		scaler.Visible = false
		launcher.Visible = true
		launcherScale.Scale = 0.7
		tween(launcherScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end

	if not animsEnabled then
		popScale.Scale = 1
		finishHide()
		return
	end

	local t = TweenService:Create(
		popScale,
		TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ Scale = 0.9 }
	)
	t.Completed:Connect(function(state)
		if state == Enum.PlaybackState.Completed then
			finishHide()
		end
	end)
	t:Play()
end

callbacks.toggleWindow = function()
	if isOpen then
		callbacks.hideWindow()
	else
		callbacks.openWindow()
	end
end

--------------------------------------------------------------------------------
-- ИСХОДНЫЕ ЗНАЧЕНИЯ И ПРИМЕНЕНИЕ НАСТРОЕК
--------------------------------------------------------------------------------

local startChar = player.Character
local startHum = startChar and startChar:FindFirstChildOfClass("Humanoid")

local originalAmbient = Lighting.Ambient
local originalOutdoorAmbient = Lighting.OutdoorAmbient
local originalFogEnd = Lighting.FogEnd or 100000

local DEFAULTS = {
	speed = math.clamp((startHum and startHum.WalkSpeed) or 16, 8, 200),
	jump = math.clamp((startHum and startHum.UseJumpPower and startHum.JumpPower) or 50, 20, 300),
	fov = math.clamp((camera and camera.FieldOfView) or 70, 50, 120),
	clock = math.clamp(Lighting.ClockTime or 14, 0, 24),
	brightness = math.clamp(Lighting.Brightness or 2, 0, 4),
	shadows = Lighting.GlobalShadows,
	fog = math.clamp(originalFogEnd, 100, 3000),
	theme = 1,
	glow = 0.75,
	aimFov = 130,
	aimSmooth = 45,
	aimRange = 600,
	aimLead = 100,
	aimProjectile = 0,
	aimPingComp = 0,
	aimHitbox = 1,
	aimReaction = 0,
	aimJitter = 0,
	espRange = 1500,
	espFill = 35,
	bloomPower = 1.2,
	blurSize = 12,
	bloomSize = 24,
	bloomThreshold = 0.9,
	ccSaturation = 0.3,
	ccContrast = 0.08,
	ccBrightness = 0,
	ccTintMix = 0.16,
	sunRaysPower = 0.3,
	sunRaysSpread = 0.85,
	dofFocus = 60,
	dofFar = 0.7,
	dofNear = 0.18,
	atmoDensity = 0.35,
	atmoOffset = 0.15,
	atmoGlare = 0.55,
	atmoHaze = 0.9,
}

local infiniteJump = false
local characterTouched = false

local function applyCharacter()
	if not controls.speed then
		return
	end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = controls.speed.value
		hum.UseJumpPower = true
		hum.JumpPower = controls.jump.value
	end
end

local function applyCameraFov()
	local cam = Workspace.CurrentCamera
	if cam and controls.fov then
		cam.FieldOfView = controls.fov.value
	end
end

local function applyGhostPart(part, ghost)
	if part:IsA("BasePart") or part:IsA("Decal") then
		part.LocalTransparencyModifier = ghost and 1 or 0
	end
end

local function applyGhost()
	local ghost = controls.ghost and controls.ghost.value or false
	local char = player.Character
	if not char then
		return
	end
	for _, d in ipairs(char:GetDescendants()) do
		applyGhostPart(d, ghost)
	end
end

local function applyLighting()
	if not controls.clock then
		return
	end
	local fullbright = controls.fullbright and controls.fullbright.value or false
	local fogValue = controls.fog and controls.fog.value or DEFAULTS.fog

	Lighting.ClockTime = controls.clock.value % 24
	if fullbright then
		Lighting.GlobalShadows = false
		Lighting.Brightness = math.max(controls.brightness.value, 3)
		Lighting.Ambient = Color3.fromRGB(190, 190, 190)
		Lighting.OutdoorAmbient = Color3.fromRGB(205, 205, 205)
		Lighting.FogEnd = math.max(originalFogEnd, 100000)
	else
		Lighting.GlobalShadows = controls.shadows.value
		Lighting.Brightness = controls.brightness.value
		Lighting.Ambient = originalAmbient
		Lighting.OutdoorAmbient = originalOutdoorAmbient
		if fogValue >= 2999 then
			Lighting.FogEnd = math.max(originalFogEnd, 100000)
		else
			Lighting.FogEnd = fogValue
		end
	end
end

local function formatClock(value)
	local totalMinutes = math.floor(value * 60 + 0.5)
	local hours = math.floor(totalMinutes / 60) % 24
	local minutes = totalMinutes % 60
	return string.format("%02d:%02d", hours, minutes)
end

--------------------------------------------------------------------------------
-- СКАЙБОКС: пресеты, облака, ручные ID текстур
--------------------------------------------------------------------------------

local SKY_PRESETS = {
	{
		id = "standard", label = "Стандарт", glyph = "○", hint = "исходное небо",
		stars = 3000, celestial = true, rotation = 0, clouds = false,
		cloudCover = 0.55, cloudDensity = 0.45, cloudHue = 0, cloudSat = 0.08,
	},
	{
		id = "starry", label = "Звёздная ночь", glyph = "✦", hint = "яркие звёзды",
		stars = 6000, celestial = true, rotation = 0, clouds = false,
		cloudCover = 0.55, cloudDensity = 0.45, cloudHue = 0, cloudSat = 0.08,
	},
	{
		id = "soft", label = "Мягкие облака", glyph = "☁", hint = "лёгкая дымка",
		stars = 3000, celestial = true, rotation = 0, clouds = true,
		cloudCover = 0.55, cloudDensity = 0.5, cloudHue = 205, cloudSat = 0.08,
	},
	{
		id = "sunset", label = "Закат", glyph = "◒", hint = "тёплые облака",
		stars = 2200, celestial = true, rotation = 0, clouds = true,
		cloudCover = 0.48, cloudDensity = 0.42, cloudHue = 18, cloudSat = 0.34,
	},
	{
		id = "storm", label = "Гроза", glyph = "☁", hint = "плотные тучи",
		stars = 0, celestial = false, rotation = 0, clouds = true,
		cloudCover = 0.95, cloudDensity = 0.9, cloudHue = 225, cloudSat = 0.3,
	},
	{
		id = "frost", label = "Мороз", glyph = "❄", hint = "ледяные облака",
		stars = 4800, celestial = true, rotation = 0, clouds = true,
		cloudCover = 0.4, cloudDensity = 0.35, cloudHue = 195, cloudSat = 0.22,
	},
	{
		id = "cosmos", label = "Космос", glyph = "◈", hint = "максимум звёзд",
		stars = 8000, celestial = true, rotation = 0, clouds = false,
		cloudCover = 0.55, cloudDensity = 0.45, cloudHue = 0, cloudSat = 0.08,
	},
	{
		id = "custom", label = "Свой", glyph = "✎", hint = "ручные ID",
		keepTextures = true,
	},
}

-- Вспомогательные функции скайбокса живут в собственном блоке, чтобы не
-- раздувать таблицу локальных переменных главного чанка (лимит регистров Luau).
do
local function captureSkyProps(sky)
	local props = {}
	for _, prop in ipairs(SKY_FACES) do
		pcall(function()
			props[prop] = sky[prop]
		end)
	end
	pcall(function()
		props.StarCount = sky.StarCount
		props.CelestialBodiesShown = sky.CelestialBodiesShown
		props.SkyboxOrientation = sky.SkyboxOrientation
	end)
	return props
end

local function restoreSkybox()
	local active = skybox.activeSky
	if skybox.originalSky and skybox.originalProps then
		if active and active.Parent == Lighting then
			for k, v in pairs(skybox.originalProps) do
				pcall(function()
					active[k] = v
				end)
			end
		end
	elseif active and skybox.createdSky then
		active:Destroy()
	end
	skybox.activeSky = nil
	skybox.originalSky = nil
	skybox.originalProps = nil
	skybox.createdSky = false
	local terrain = Workspace:FindFirstChildOfClass("Terrain")
	local clouds = terrain and terrain:FindFirstChild("TetoVibe_Clouds")
	if clouds then
		clouds:Destroy()
	end
	local stray = Workspace:FindFirstChild("TetoVibe_Clouds")
	if stray then
		stray:Destroy()
	end
end

-- Берёт существующий Sky из Lighting (запоминая его настройки), либо создаёт свой
local function ensureActiveSky()
	local active = skybox.activeSky
	if active and active.Parent == Lighting and active:IsA("Sky") then
		return active
	end
	if skybox.originalSky and skybox.originalSky.Parent == Lighting then
		skybox.activeSky = skybox.originalSky
		return skybox.activeSky
	end
	local existing = nil
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("Sky") then
			existing = child
			break
		end
	end
	if existing then
		skybox.originalSky = existing
		skybox.originalProps = captureSkyProps(existing)
		skybox.createdSky = false
		skybox.activeSky = existing
	else
		local sky = Instance.new("Sky")
		sky.Name = "TetoVibe_Sky"
		sky.Parent = Lighting
		skybox.originalSky = nil
		skybox.originalProps = nil
		skybox.createdSky = true
		skybox.activeSky = sky
	end
	return skybox.activeSky
end

local function applySkybox()
	if not skybox.enabled then
		restoreSkybox()
		return
	end
	local ok, err = pcall(function()
		local sky = ensureActiveSky()
		local orig = skybox.originalProps
		for i, prop in ipairs(SKY_FACES) do
			local id = tostring(skybox.textures[i] or "")
			if id == "" then
				if orig and orig[prop] ~= nil then
					pcall(function()
						sky[prop] = orig[prop]
					end)
				end
			else
				pcall(function()
					sky[prop] = id
				end)
			end
		end
		pcall(function()
			sky.StarCount = math.floor(skybox.stars + 0.5)
			sky.CelestialBodiesShown = skybox.celestial == true
			sky.SkyboxOrientation = Vector3.new(0, skybox.rotation % 360, 0)
		end)

		local terrain = Workspace:FindFirstChildOfClass("Terrain")
		local oldClouds = terrain and terrain:FindFirstChild("TetoVibe_Clouds")
		if skybox.clouds and terrain and terrain:IsA("Terrain") then
			local clouds = oldClouds
			if not clouds or not clouds:IsA("Clouds") then
				if oldClouds then
					oldClouds:Destroy()
				end
				clouds = Instance.new("Clouds")
				clouds.Name = "TetoVibe_Clouds"
				clouds.Parent = terrain
			end
			clouds.Color = Color3.fromHSV((skybox.cloudHue % 360) / 360, math.clamp(skybox.cloudSat, 0, 1), 1)
			clouds.Cover = math.clamp(skybox.cloudCover, 0, 1)
			clouds.Density = math.clamp(skybox.cloudDensity, 0, 1)
			clouds.Enabled = true
		elseif oldClouds then
			oldClouds:Destroy()
		end
	end)
	if not ok then
		warn("[TetoVibecode] Skybox: " .. tostring(err))
	end
end

local function findSkyPreset(id)
	for _, def in ipairs(SKY_PRESETS) do
		if def.id == id then
			return def
		end
	end
	return nil
end

-- Применяет пресет скайбокса: обновляет состояние, контролы и само небо
local function applySkyPreset(id, silent)
	local def = findSkyPreset(id) or SKY_PRESETS[1]
	skybox.preset = def.id
	if not def.keepTextures then
		skybox.textures = { "", "", "", "", "", "" }
		skybox.stars = def.stars
		skybox.celestial = def.celestial
		skybox.rotation = def.rotation
		skybox.clouds = def.clouds
		skybox.cloudCover = def.cloudCover
		skybox.cloudDensity = def.cloudDensity
		skybox.cloudHue = def.cloudHue
		skybox.cloudSat = def.cloudSat
	end
	skybox.enabled = true
	if callbacks.syncSkyboxControls then
		callbacks.syncSkyboxControls()
	end
	if callbacks.refreshSkyPresetCards then
		callbacks.refreshSkyPresetCards()
	end
	applySkybox()
	if not silent then
		notify("Скайбокс", "Пресет «" .. def.label .. "» применён", "success", 2.2)
	end
end

callbacks.applySkybox = applySkybox
callbacks.restoreSkybox = restoreSkybox
callbacks.applySkyPreset = applySkyPreset
end

-- Шейдеры освещения (постобработка Lighting) и эффекты интерфейса
local function ensureShader(className, name)
	local existing = Lighting:FindFirstChild(name)
	if existing then
		if existing:IsA(className) then
			return existing
		end
		existing:Destroy()
	end
	local effect = Instance.new(className)
	effect.Name = name
	effect.Enabled = false
	effect.Parent = Lighting
	return effect
end

-- Atmosphere не является PostEffect и не имеет свойства Enabled,
-- поэтому включаем/выключаем его через родителя (Lighting / nil).
local function ensureAtmosphere()
	local atmo = Lighting:FindFirstChild("TetoVibe_Atmosphere")
	if atmo and not atmo:IsA("Atmosphere") then
		atmo:Destroy()
		atmo = nil
	end
	if not atmo then
		atmo = Instance.new("Atmosphere")
		atmo.Name = "TetoVibe_Atmosphere"
	end
	return atmo
end

-- Живые шейдеры: Bloom, Blur, ColorCorrection, SunRays, DoF, Atmosphere и тональная плёнка.
-- Все объекты создаются лениво при первом включении любого шейдера.
local function applyShaders()
	if not controls.bloom or not controls.bloomSize then
		return
	end
	local bloom = ensureShader("BloomEffect", "TetoVibe_Bloom")
	bloom.Enabled = controls.bloom.value
	bloom.Intensity = controls.bloomPower.value
	bloom.Size = controls.bloomSize.value
	bloom.Threshold = controls.bloomThreshold.value

	local blur = ensureShader("BlurEffect", "TetoVibe_Blur")
	blur.Enabled = controls.blur.value
	blur.Size = controls.blurSize.value

	-- Цветокоррекция: тонирование в цвет темы или в цвет выбранного пресета
	local color = ensureShader("ColorCorrectionEffect", "TetoVibe_Color")
	color.Enabled = controls.ccEnabled.value
	color.Saturation = controls.ccSaturation.value
	color.Contrast = controls.ccContrast.value
	color.Brightness = controls.ccBrightness.value
	color.TintColor = mixColor(C.white, shaderLook.tint or palette.c1, controls.ccTintMix.value)

	local sunRays = ensureShader("SunRaysEffect", "TetoVibe_SunRays")
	sunRays.Enabled = controls.sunRays.value
	sunRays.Intensity = controls.sunRaysPower.value
	sunRays.Spread = controls.sunRaysSpread.value

	local dof = ensureShader("DepthOfFieldEffect", "TetoVibe_DoF")
	dof.Enabled = controls.dof.value
	local focus = controls.dofFocus.value
	dof.FocusDistance = focus
	dof.InFocusRadius = math.max(1, focus * 0.85)
	dof.FarIntensity = controls.dofFar.value
	dof.NearIntensity = controls.dofNear.value

	-- Атмосферная дымка: плотность, свечение, высота и цвет берутся из слайдеров и лока
	local atmo = ensureAtmosphere()
	atmo.Density = controls.atmoDensity.value
	atmo.Offset = controls.atmoOffset.value
	atmo.Glare = controls.atmoGlare.value
	atmo.Haze = controls.atmoHaze.value
	atmo.Decay = shaderLook.atmoDecay or mixColor(palette.c1, palette.bgTop, 0.45)
	atmo.Color = shaderLook.atmoColor or mixColor(palette.c2, C.white, 0.45)
	atmo.StartDistance = 12
	if controls.atmo.value then
		if atmo.Parent ~= Lighting then
			atmo.Parent = Lighting
		end
	elseif atmo.Parent ~= nil then
		atmo.Parent = nil
	end

	-- Киноплёночный тонемаппинг (Retro) для стилизованной картинки
	local grade = ensureShader("ColorGradingEffect", "TetoVibe_Grade")
	grade.Enabled = controls.grade.value
	grade.TonemapperPreset = controls.grade.value and Enum.TonemapperPreset.Retro or Enum.TonemapperPreset.Default

	if callbacks.syncShaderPresets then
		callbacks.syncShaderPresets()
	end
end

-- При смене темы перекрашиваем тонирование цветокоррекции и атмосферу.
-- Если шейдеры ещё ни разу не включали, остаёмся ленивыми и ничего не создаём.
onAccent(function()
	if controls.bloom and Lighting:FindFirstChild("TetoVibe_Bloom") then
		applyShaders()
	end
end)

local function applyInterfaceFx()
	if not controls.fxScanlines then
		return
	end
	fxNodes.scanlines.Visible = controls.fxScanlines.value
	fxNodes.shine.Visible = controls.fxShine.value
	fxNodes.vignette.Visible = controls.fxVignette.value
	if not controls.fxNeon.value then
		windowStroke.Transparency = 0.55
	end
end

local function resetEffectsSettings(showToast)
	if not controls.bloom then
		return
	end
	controls.bloom:Set(false, true)
	controls.blur:Set(false, true)
	controls.ccEnabled:Set(false, true)
	controls.sunRays:Set(false, true)
	controls.dof:Set(false, true)
	controls.atmo:Set(false, true)
	controls.grade:Set(false, true)
	shaderLook.tint = nil
	shaderLook.atmoColor = nil
	shaderLook.atmoDecay = nil
	controls.bloomPower:Set(DEFAULTS.bloomPower, true)
	controls.bloomSize:Set(DEFAULTS.bloomSize, true)
	controls.bloomThreshold:Set(DEFAULTS.bloomThreshold, true)
	controls.blurSize:Set(DEFAULTS.blurSize, true)
	controls.ccSaturation:Set(DEFAULTS.ccSaturation, true)
	controls.ccContrast:Set(DEFAULTS.ccContrast, true)
	controls.ccBrightness:Set(DEFAULTS.ccBrightness, true)
	controls.ccTintMix:Set(DEFAULTS.ccTintMix, true)
	controls.sunRaysPower:Set(DEFAULTS.sunRaysPower, true)
	controls.sunRaysSpread:Set(DEFAULTS.sunRaysSpread, true)
	controls.dofFocus:Set(DEFAULTS.dofFocus, true)
	controls.dofFar:Set(DEFAULTS.dofFar, true)
	controls.dofNear:Set(DEFAULTS.dofNear, true)
	controls.atmoDensity:Set(DEFAULTS.atmoDensity, true)
	controls.atmoOffset:Set(DEFAULTS.atmoOffset, true)
	controls.atmoGlare:Set(DEFAULTS.atmoGlare, true)
	controls.atmoHaze:Set(DEFAULTS.atmoHaze, true)
	controls.fxScanlines:Set(false, true)
	controls.fxShine:Set(true, true)
	controls.fxVignette:Set(true, true)
	controls.fxNeon:Set(true, true)
	applyShaders()
	applyInterfaceFx()
	if showToast then
		notify("Эффекты", "Настройки эффектов сброшены", "success", 2.4)
	end
end

--------------------------------------------------------------------------------
-- СТРАНИЦА «ГЛАВНАЯ»
--------------------------------------------------------------------------------

local home = pageObjects.home.body

local hero = make("Frame", {
	Parent = home,
	Size = UDim2.new(0, CARD_W, 0, 136),
	BackgroundColor3 = C.white,
	BorderSizePixel = 0,
	LayoutOrder = 1,
	ClipsDescendants = true,
	ZIndex = 3,
})
addCorner(hero, 18)
local heroGrad = addGradient(hero, mixColor(palette.c1, palette.bgTop, 0.42), mixColor(palette.c2, palette.bgBottom, 0.55), 25)
heroGrad.Color = themeHeroGrade(palette)
addStroke(hero, C.white, 0.86, 1)
local heroShine = make("Frame", {
	Name = "HeroShine",
	Parent = hero,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.76, 0.08),
	Size = UDim2.fromOffset(520, 44),
	BackgroundColor3 = C.white,
	BackgroundTransparency = 0.92,
	BorderSizePixel = 0,
	Rotation = -24,
	ZIndex = 3,
})
addCorner(heroShine, 22)

local ring1 = make("Frame", {
	Name = "HeroRing1",
	Parent = hero,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(1, -70, 0.5, -34),
	Size = UDim2.fromOffset(190, 190),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
})
addCorner(ring1, 999)
local ring1Stroke = addStroke(ring1, C.white, 0.82, 1)

local ring2 = make("Frame", {
	Name = "HeroRing2",
	Parent = hero,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(1, -30, 0.5, 58),
	Size = UDim2.fromOffset(116, 116),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
})
addCorner(ring2, 999)
local ring2Stroke = addStroke(ring2, C.white, 0.86, 1)

local heroOrb = make("Frame", {
	Name = "HeroOrb",
	Parent = hero,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(1, -155, 0.5, -44),
	Size = UDim2.fromOffset(52, 52),
	BackgroundColor3 = C.white,
	BackgroundTransparency = 0.92,
	BorderSizePixel = 0,
})
addCorner(heroOrb, 999)

local heroBadge = make("Frame", {
	Parent = hero,
	Position = UDim2.fromOffset(22, 18),
	Size = UDim2.fromOffset(176, 24),
	BackgroundColor3 = C.white,
	BackgroundTransparency = 0.86,
	BorderSizePixel = 0,
	ZIndex = 4,
})
addCorner(heroBadge, 12)
addStroke(heroBadge, C.white, 0.8, 1)
makeText({
	Parent = heroBadge,
	Size = UDim2.fromScale(1, 1),
	Text = "✦  TETO VIBECODE • v5.0",
	Font = F.bold,
	TextSize = 10,
	TextColor3 = C.white,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 5,
})
makeText({
	Parent = hero,
	Position = UDim2.fromOffset(22, 47),
	Size = UDim2.new(1, -190, 0, 46),
	Text = "Привет, " .. player.DisplayName .. "!",
	Font = F.bold,
	TextSize = 28,
	TextColor3 = C.white,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 4,
})

onAccent(function(p)
	heroGrad.Color = themeHeroGrade(p)
end)

local statsRow = make("Frame", {
	Parent = home,
	Size = UDim2.new(0, CARD_W, 0, 88),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 2,
	ZIndex = 3,
})
local STAT_W = (CARD_W - 24) / 3

local function makeStatCard(index, titleText, glyph, initialValue, valueSize)
	local card = make("Frame", {
		Parent = statsRow,
		Position = UDim2.fromOffset((index - 1) * (STAT_W + 12), 0),
		Size = UDim2.fromOffset(STAT_W, 88),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.02,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	addCorner(card, 16)
	addSurfaceGradient(card, "cardTop", "cardBottom", 45, nil, "c2")
	addStroke(card, C.white, 0.93, 1)

	local tile = make("Frame", {
		Parent = card,
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = palette.c1,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	addCorner(tile, 9)
	local glyphLabel = makeText({
		Parent = tile,
		Size = UDim2.fromScale(1, 1),
		Text = glyph,
		Font = F.bold,
		TextSize = 12,
		TextColor3 = palette.c2,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 5,
	})
	makeText({
		Parent = card,
		Position = UDim2.fromOffset(50, 18),
		Size = UDim2.new(1, -58, 0, 18),
		Text = titleText,
		Font = F.medium,
		TextSize = 12,
		TextColor3 = C.muted,
		ZIndex = 4,
	})
	local valueLabel = makeText({
		Parent = card,
		Position = UDim2.fromOffset(14, 45),
		Size = UDim2.new(1, -28, 0, 34),
		Text = initialValue,
		Font = F.bold,
		TextSize = valueSize,
		ZIndex = 4,
	})
	onAccent(function(p)
		tile.BackgroundColor3 = p.c1
		glyphLabel.TextColor3 = p.c2
	end)
	return valueLabel
end

local statFps = makeStatCard(1, "Кадры в секунду", "▲", "60", 26)
local statPing = makeStatCard(2, "Задержка сети", "◉", "—", 24)
local statSession = makeStatCard(3, "Время в игре", "◆", "00:00:00", 24)

addSectionLabel(home, "Быстрые действия", 3)

local actionsRow = make("Frame", {
	Parent = home,
	Size = UDim2.new(0, CARD_W, 0, 98),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 4,
	ZIndex = 3,
})

local function makeActionCard(index, glyph, titleText, onClick)
	local btn = makeButton({
		Parent = actionsRow,
		Position = UDim2.fromOffset((index - 1) * (STAT_W + 12), 0),
		Size = UDim2.fromOffset(STAT_W, 98),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.02,
		ZIndex = 4,
	})
	addCorner(btn, 16)
	addSurfaceGradient(btn, "cardTop", "cardBottom", 45, nil, "c2")
	local stroke = addStroke(btn, C.white, 0.93, 1)
	local cardScale = make("UIScale", { Scale = 1, Parent = btn })

	local tile = make("Frame", {
		Parent = btn,
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = palette.c1,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	addCorner(tile, 11)
	local glyphLabel = makeText({
		Parent = tile,
		Size = UDim2.fromScale(1, 1),
		Text = glyph,
		Font = F.bold,
		TextSize = 15,
		TextColor3 = palette.c2,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 6,
	})
	local arrow = makeText({
		Parent = btn,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 18),
		Size = UDim2.fromOffset(20, 20),
		Text = "→",
		Font = F.bold,
		TextSize = 15,
		TextColor3 = C.faint,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 5,
	})
	makeText({
		Parent = btn,
		Position = UDim2.fromOffset(14, 58),
		Size = UDim2.new(1, -28, 0, 26),
		Text = titleText,
		Font = F.bold,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
	})

	local isHovered = false
	btn.MouseEnter:Connect(function()
		isHovered = true
		tween(stroke, 0.2, { Color = palette.c2, Transparency = 0.25 })
		tween(cardScale, 0.24, { Scale = 1.035 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		arrow.TextColor3 = palette.c2
	end)
	btn.MouseLeave:Connect(function()
		isHovered = false
		tween(stroke, 0.2, { Color = C.white, Transparency = 0.93 })
		tween(cardScale, 0.24, { Scale = 1 })
		arrow.TextColor3 = palette.faint
	end)
	onAccent(function(p)
		tile.BackgroundColor3 = p.c1
		glyphLabel.TextColor3 = p.c2
		arrow.TextColor3 = isHovered and p.c2 or p.faint
	end)
	btn.Activated:Connect(function()
		onClick()
	end)
	bindPressFeedback(btn, cardScale, function()
		return isHovered and 1.035 or 1
	end)
	return btn
end

makeActionCard(1, "☀", "Дневной свет", function()
	if controls.clock then
		controls.clock:Set(12, false)
	end
	if controls.brightness then
		controls.brightness:Set(2, false)
	end
	notify("Дневной свет", "Установлено время 12:00 и яркость 2.0", "info")
end)
makeActionCard(2, "☾", "Ночная атмосфера", function()
	if controls.clock then
		controls.clock:Set(0, false)
	end
	if controls.brightness then
		controls.brightness:Set(0.8, false)
	end
	notify("Ночная атмосфера", "Установлена полночь и яркость 0.8", "info")
end)
makeActionCard(3, "↺", "Сбросить всё", function()
	if callbacks.resetAll then
		callbacks.resetAll(true)
	end
end)

--------------------------------------------------------------------------------
-- СТРАНИЦА «ПЕРСОНАЖ»
--------------------------------------------------------------------------------

local characterPage = pageObjects.character.body

local function addButtonRow(card, order, titleText, buttonText, buttonWidth, danger, onClick)
	local row = make("Frame", {
		Parent = card,
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = order,
		ZIndex = 4,
	})
	makeText({
		Parent = row,
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -180, 1, 0),
		Text = titleText,
		Font = F.medium,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
	})
	createGhostButton(row, {
		text = buttonText,
		width = buttonWidth,
		height = 34,
		anchor = Vector2.new(1, 0.5),
		position = UDim2.new(1, -18, 0.5, 0),
		danger = danger,
		onClick = onClick,
	})
	return row
end

addSectionLabel(characterPage, "Передвижение", 1)
local moveCard = makeRowsCard(characterPage, 2, 3)

controls.speed = addSliderRow(moveCard, 1, "Скорость ходьбы", {
	value = DEFAULTS.speed,
	min = 8,
	max = 200,
	step = 1,
	format = function(v)
		return string.format("%d", math.floor(v + 0.5))
	end,
	onChanged = function()
		characterTouched = true
		applyCharacter()
	end,
}, false)

controls.jump = addSliderRow(moveCard, 2, "Сила прыжка", {
	value = DEFAULTS.jump,
	min = 20,
	max = 300,
	step = 1,
	format = function(v)
		return string.format("%d", math.floor(v + 0.5))
	end,
	onChanged = function()
		characterTouched = true
		applyCharacter()
	end,
}, false)

controls.fov = addSliderRow(moveCard, 3, "Угол обзора", {
	value = DEFAULTS.fov,
	min = 50,
	max = 120,
	step = 1,
	format = function(v)
		return string.format("%d°", math.floor(v + 0.5))
	end,
	onChanged = function()
		characterTouched = true
		applyCameraFov()
	end,
}, true)

local jumpCard = makeRowsCard(characterPage, 3, 2)
controls.infJump = addToggleRow(jumpCard, 1, "Бесконечный прыжок", {
	value = false,
	onChanged = function(v)
		infiniteJump = v
	end,
}, false)
controls.ghost = addToggleRow(jumpCard, 2, "Режим призрака", {
	value = false,
	onChanged = function()
		applyGhost()
	end,
}, true)

addSectionLabel(characterPage, "Управление", 4)
local charResetCard = makeRowsCard(characterPage, 5, 1)
addButtonRow(charResetCard, 1, "Сбросить параметры", "Сбросить", 118, false, function()
	controls.speed:Set(DEFAULTS.speed, true)
	controls.jump:Set(DEFAULTS.jump, true)
	controls.fov:Set(DEFAULTS.fov, true)
	controls.infJump:Set(false, true)
	infiniteJump = false
	controls.ghost:Set(false, true)
	characterTouched = true
	applyCharacter()
	applyCameraFov()
	applyGhost()
	notify("Персонаж", "Параметры возвращены к исходным значениям", "success")
end)

--------------------------------------------------------------------------------
-- СТРАНИЦА «МИР»
--------------------------------------------------------------------------------

local worldPage = pageObjects.world.body
addSectionLabel(worldPage, "Освещение", 1)
local lightCard = makeRowsCard(worldPage, 2, 5)

controls.clock = addSliderRow(lightCard, 1, "Время суток", {
	value = DEFAULTS.clock,
	min = 0,
	max = 24,
	step = 0.5,
	format = formatClock,
	onChanged = function()
		applyLighting()
		if callbacks.syncPresets then
			callbacks.syncPresets()
		end
	end,
}, false)

controls.brightness = addSliderRow(lightCard, 2, "Яркость", {
	value = DEFAULTS.brightness,
	min = 0,
	max = 4,
	step = 0.1,
	format = function(v)
		return string.format("%.1f", v)
	end,
	onChanged = function()
		applyLighting()
	end,
}, false)

controls.fog = addSliderRow(lightCard, 3, "Дальность тумана", {
	value = DEFAULTS.fog,
	min = 100,
	max = 3000,
	step = 25,
	format = function(v)
		if v >= 2999 then
			return "∞"
		end
		return string.format("%d", math.floor(v + 0.5))
	end,
	onChanged = function()
		applyLighting()
	end,
}, false)

controls.shadows = addToggleRow(lightCard, 4, "Глобальные тени", {
	value = DEFAULTS.shadows,
	onChanged = function()
		applyLighting()
	end,
}, false)

controls.fullbright = addToggleRow(lightCard, 5, "Полная яркость", {
	value = false,
	onChanged = function()
		applyLighting()
	end,
}, true)

addSectionLabel(worldPage, "Пресеты времени", 3)
local presetsRow = make("Frame", {
	Parent = worldPage,
	Size = UDim2.new(0, CARD_W, 0, 78),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 4,
	ZIndex = 3,
})

local PRESETS = {
	{ label = "Рассвет", time = 6.5, glyph = "◐" },
	{ label = "День", time = 12, glyph = "☀" },
	{ label = "Закат", time = 18, glyph = "◑" },
	{ label = "Ночь", time = 0, glyph = "☾" },
}
local PRESET_W = (CARD_W - 30) / 4
local presetCards = {}

for i, def in ipairs(PRESETS) do
	local btn = makeButton({
		Parent = presetsRow,
		Position = UDim2.fromOffset((i - 1) * (PRESET_W + 10), 0),
		Size = UDim2.fromOffset(PRESET_W, 78),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.02,
		ZIndex = 4,
	})
	addCorner(btn, 14)
	addSurfaceGradient(btn, "cardTop", "cardBottom", 45, nil, "c2")
	local stroke = addStroke(btn, C.white, 0.93, 1)
	local presetScale = make("UIScale", { Scale = 1, Parent = btn })

	local tile = make("Frame", {
		Parent = btn,
		Position = UDim2.fromOffset(12, 24),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = C.input,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	addCorner(tile, 10)
	local glyph = makeText({
		Parent = tile,
		Size = UDim2.fromScale(1, 1),
		Text = def.glyph,
		Font = F.bold,
		TextSize = 14,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 6,
	})
	makeText({
		Parent = btn,
		Position = UDim2.fromOffset(50, 18),
		Size = UDim2.new(1, -58, 0, 20),
		Text = def.label,
		Font = F.bold,
		TextSize = 13,
		ZIndex = 5,
	})
	local timeLabel = makeText({
		Parent = btn,
		Position = UDim2.fromOffset(50, 38),
		Size = UDim2.new(1, -58, 0, 16),
		Text = formatClock(def.time),
		TextSize = 11,
		TextColor3 = C.muted,
		ZIndex = 5,
	})

	local preset = { time = def.time, active = false }
	function preset:SetActive(active)
		self.active = active
		if active then
			stroke.Color = palette.c2
			stroke.Transparency = 0.2
			tile.BackgroundColor3 = palette.c1
			tile.BackgroundTransparency = 0.78
			glyph.TextColor3 = palette.c2
			timeLabel.TextColor3 = C.text
		else
			stroke.Color = C.white
			stroke.Transparency = 0.93
			tile.BackgroundColor3 = C.input
			tile.BackgroundTransparency = 0
			glyph.TextColor3 = C.muted
			timeLabel.TextColor3 = C.muted
		end
	end

	btn.MouseEnter:Connect(function()
		tween(presetScale, 0.18, { Scale = 1.04 }, Enum.EasingStyle.Back)
		if not preset.active then
			tween(stroke, 0.16, { Color = palette.c2, Transparency = 0.4 })
			glyph.TextColor3 = palette.c2
		end
	end)
	btn.MouseLeave:Connect(function()
		tween(presetScale, 0.18, { Scale = 1 })
		if not preset.active then
			tween(stroke, 0.16, { Color = C.white, Transparency = 0.93 })
			glyph.TextColor3 = C.muted
		end
	end)
	btn.Activated:Connect(function()
		controls.clock:Set(def.time, false)
		notify("Время суток", def.label .. " • " .. formatClock(def.time), "info", 2.4)
	end)

	presetCards[#presetCards + 1] = preset
end

local function refreshPresets()
	for _, preset in ipairs(presetCards) do
		local diff = math.abs((controls.clock.value % 24) - preset.time)
		preset:SetActive(diff < 0.001 or diff > 23.999)
	end
end

callbacks.syncPresets = refreshPresets
refreshPresets()
onAccent(function()
	refreshPresets()
end)

-- Скайбокс: включение, пресеты, тонкая настройка и свои текстуры
do
addSectionLabel(worldPage, "Скайбокс", 5)
local skyToggleCard = makeRowsCard(worldPage, 6, 1)
controls.skyEnabled = addToggleRow(skyToggleCard, 1, "Включить свой скайбокс", {
	value = skybox.enabled,
	onChanged = function(v)
		skybox.enabled = v
		callbacks.applySkybox()
		callbacks.refreshSkyPresetCards()
	end,
}, true)

addSectionLabel(worldPage, "Пресеты неба", 7)
local skyPresetsRow = make("Frame", {
	Parent = worldPage,
	Size = UDim2.new(0, CARD_W, 0, 142),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 8,
	ZIndex = 3,
})

local skyPresetCards = {}
local skyTextureBoxes = {}
do
	local SKY_PRESET_W = (CARD_W - 30) / 4
	for i, def in ipairs(SKY_PRESETS) do
		local col = (i - 1) % 4
		local row = math.floor((i - 1) / 4)
		local btn = makeButton({
			Name = "SkyPreset_" .. def.id,
			Parent = skyPresetsRow,
			Position = UDim2.fromOffset(col * (SKY_PRESET_W + 10), row * 76),
			Size = UDim2.fromOffset(SKY_PRESET_W, 66),
			BackgroundColor3 = C.card,
			BackgroundTransparency = 0.02,
			ZIndex = 4,
		})
		addCorner(btn, 14)
		addSurfaceGradient(btn, "cardTop", "cardBottom", 45, nil, "c2")
		local stroke = addStroke(btn, C.white, 0.93, 1)
		local presetScale = make("UIScale", { Scale = 1, Parent = btn })

		local tile = make("Frame", {
			Parent = btn,
			Position = UDim2.fromOffset(10, 19),
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = C.input,
			BorderSizePixel = 0,
			ZIndex = 5,
		})
		addCorner(tile, 9)
		local glyph = makeText({
			Parent = tile,
			Size = UDim2.fromScale(1, 1),
			Text = def.glyph,
			Font = F.bold,
			TextSize = 13,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 6,
		})
		makeText({
			Parent = btn,
			Position = UDim2.fromOffset(46, 12),
			Size = UDim2.new(1, -52, 0, 20),
			Text = def.label,
			Font = F.bold,
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		})
		local hint = makeText({
			Parent = btn,
			Position = UDim2.fromOffset(46, 32),
			Size = UDim2.new(1, -52, 0, 18),
			Text = def.hint,
			TextSize = 10,
			TextColor3 = C.muted,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		})

		local card = { id = def.id, active = false, btn = btn }
		function card:SetActive(active)
			self.active = active == true
			if self.active then
				stroke.Color = palette.c2
				stroke.Transparency = 0.2
				tile.BackgroundColor3 = palette.c1
				tile.BackgroundTransparency = 0.78
				glyph.TextColor3 = palette.c2
				hint.TextColor3 = C.text
			else
				stroke.Color = C.white
				stroke.Transparency = 0.93
				tile.BackgroundColor3 = C.input
				tile.BackgroundTransparency = 0
				glyph.TextColor3 = C.muted
				hint.TextColor3 = C.muted
			end
		end

		btn.MouseEnter:Connect(function()
			tween(presetScale, 0.18, { Scale = 1.04 }, Enum.EasingStyle.Back)
			if not card.active then
				tween(stroke, 0.16, { Color = palette.c2, Transparency = 0.4 })
				glyph.TextColor3 = palette.c2
			end
		end)
		btn.MouseLeave:Connect(function()
			tween(presetScale, 0.18, { Scale = 1 })
			if not card.active then
				tween(stroke, 0.16, { Color = C.white, Transparency = 0.93 })
				glyph.TextColor3 = C.muted
			end
		end)
		btn.Activated:Connect(function()
			if def.id == "custom" then
				for n, box in ipairs(skyTextureBoxes) do
					skybox.textures[n] = string.gsub(box:Get(), "%s+", "")
				end
			end
			callbacks.applySkyPreset(def.id, false)
		end)
		bindPressFeedback(btn, presetScale, function()
			return card.active and 1.04 or 1
		end)
		skyPresetCards[#skyPresetCards + 1] = card
	end
end

onAccent(function()
	for _, card in ipairs(skyPresetCards) do
		card:SetActive(card.active)
	end
end)

addSectionLabel(worldPage, "Тонкая настройка неба", 9)
local skyTuneCard = makeRowsCard(worldPage, 10, 8)

local function markSkyCustom()
	if skybox.preset ~= "custom" then
		skybox.preset = "custom"
		callbacks.refreshSkyPresetCards()
	end
end

local function onSkyTune()
	if skybox.enabled then
		callbacks.applySkybox()
	end
end

controls.skyStars = addSliderRow(skyTuneCard, 1, "Звёзды на небе", {
	value = skybox.stars,
	min = 0,
	max = 8000,
	step = 100,
	format = function(v)
		return string.format("%d", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		skybox.stars = v
		markSkyCustom()
		onSkyTune()
	end,
}, false)

controls.skyRotation = addSliderRow(skyTuneCard, 2, "Поворот неба", {
	value = skybox.rotation,
	min = 0,
	max = 360,
	step = 5,
	format = function(v)
		return string.format("%d°", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		skybox.rotation = v
		markSkyCustom()
		onSkyTune()
	end,
}, false)

controls.skyCelestial = addToggleRow(skyTuneCard, 3, "Солнце и луна", {
	value = skybox.celestial,
	onChanged = function(v)
		skybox.celestial = v
		markSkyCustom()
		onSkyTune()
	end,
}, false)

controls.skyClouds = addToggleRow(skyTuneCard, 4, "Облака", {
	value = skybox.clouds,
	onChanged = function(v)
		skybox.clouds = v
		markSkyCustom()
		onSkyTune()
	end,
}, false)

controls.skyCloudCover = addSliderRow(skyTuneCard, 5, "Покрытие облаков", {
	value = skybox.cloudCover * 100,
	min = 0,
	max = 100,
	step = 5,
	format = function(v)
		return string.format("%d%%", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		skybox.cloudCover = v / 100
		onSkyTune()
	end,
}, false)

controls.skyCloudDensity = addSliderRow(skyTuneCard, 6, "Плотность облаков", {
	value = skybox.cloudDensity * 100,
	min = 0,
	max = 100,
	step = 5,
	format = function(v)
		return string.format("%d%%", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		skybox.cloudDensity = v / 100
		onSkyTune()
	end,
}, false)

controls.skyCloudHue = addSliderRow(skyTuneCard, 7, "Оттенок облаков", {
	value = skybox.cloudHue,
	min = 0,
	max = 360,
	step = 5,
	format = function(v)
		return string.format("%d°", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		skybox.cloudHue = v
		onSkyTune()
	end,
}, false)

controls.skyCloudSat = addSliderRow(skyTuneCard, 8, "Насыщенность облаков", {
	value = skybox.cloudSat * 100,
	min = 0,
	max = 60,
	step = 4,
	format = function(v)
		return string.format("%d%%", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		skybox.cloudSat = v / 100
		onSkyTune()
	end,
}, true)

addSectionLabel(worldPage, "Свои текстуры скайбокса", 11)
local skyCustomCard = addCard(worldPage, 276, 12)
for i, prop in ipairs(SKY_FACES) do
	local col = (i - 1) % 2
	local row = math.floor((i - 1) / 2)
	local x = 18 + col * 292
	local y = 14 + row * 58
	makeText({
		Parent = skyCustomCard,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(278, 14),
		Text = SKY_FACE_LABELS[i] .. "  •  " .. prop,
		Font = F.bold,
		TextSize = 10,
		TextColor3 = C.muted,
		ZIndex = 5,
	})
	skyTextureBoxes[i] = createTextBox(skyCustomCard, {
		position = UDim2.fromOffset(x, y + 17),
		width = 278,
		height = 32,
		textSize = 11,
		placeholder = "rbxassetid://…",
	})
end
makeText({
	Parent = skyCustomCard,
	Position = UDim2.fromOffset(18, 192),
	Size = UDim2.new(1, -36, 0, 16),
	Text = "Вставьте ID шести граней (rbxassetid://…) — режим «Свой» включится автоматически",
	TextSize = 10,
	TextColor3 = C.faint,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 5,
})
createAccentButton(skyCustomCard, {
	text = "Применить текстуры",
	width = 190,
	height = 36,
	position = UDim2.fromOffset(18, 222),
	onClick = function()
		for i, box in ipairs(skyTextureBoxes) do
			skybox.textures[i] = string.gsub(box:Get(), "%s+", "")
		end
		skybox.enabled = true
		skybox.preset = "custom"
		callbacks.syncSkyboxControls()
		callbacks.refreshSkyPresetCards()
		callbacks.applySkybox()
		notify("Скайбокс", "Пользовательские текстуры применены", "success", 2.4)
	end,
})
createGhostButton(skyCustomCard, {
	text = "Сбросить ID",
	width = 126,
	height = 36,
	position = UDim2.fromOffset(218, 222),
	onClick = function()
		for i, box in ipairs(skyTextureBoxes) do
			box:Set("")
			skybox.textures[i] = ""
		end
		callbacks.applySkybox()
		notify("Скайбокс", "Текстуры сброшены к исходным", "info", 2.2)
	end,
})
createGhostButton(skyCustomCard, {
	text = "Выключить скайбокс",
	width = 176,
	height = 36,
	position = UDim2.fromOffset(354, 222),
	danger = true,
	onClick = function()
		skybox.enabled = false
		callbacks.syncSkyboxControls()
		callbacks.refreshSkyPresetCards()
		callbacks.applySkybox()
		notify("Скайбокс", "Скайбокс выключен, небо восстановлено", "info", 2.2)
	end,
})

callbacks.syncSkyboxControls = function()
	if not controls.skyEnabled then
		return
	end
	controls.skyEnabled:Set(skybox.enabled == true, true)
	controls.skyStars:Set(skybox.stars, true)
	controls.skyRotation:Set(skybox.rotation, true)
	controls.skyCelestial:Set(skybox.celestial == true, true)
	controls.skyClouds:Set(skybox.clouds == true, true)
	controls.skyCloudCover:Set(skybox.cloudCover * 100, true)
	controls.skyCloudDensity:Set(skybox.cloudDensity * 100, true)
	controls.skyCloudHue:Set(skybox.cloudHue, true)
	controls.skyCloudSat:Set(skybox.cloudSat * 100, true)
	for i, box in ipairs(skyTextureBoxes) do
		box:Set(skybox.textures[i] or "")
	end
end

callbacks.refreshSkyPresetCards = function()
	local activeId = skybox.enabled and skybox.preset or nil
	for _, card in ipairs(skyPresetCards) do
		card:SetActive(card.id == activeId)
	end
end

callbacks.refreshSkyPresetCards()
end

--------------------------------------------------------------------------------
-- СТРАНИЦА «БОЙ»
--------------------------------------------------------------------------------

-- Встроенные пресеты силы Aimbot: от максимального Full Rage до тихого Legit
local AIMBOT_PRESETS = {
	{
		id = "fullrage", label = "Full Rage", glyph = "☠", hint = "максимум",
		settings = {
			enabled = true, fovCircle = true, always = true, head = true, prediction = true,
			visibleOnly = false, teamCheck = true, npcs = true, sticky = true, rage = true,
			throughWalls = true, quickSwitch = true, priority = "fov",
			fov = 420, smooth = 0, range = 1200, lead = 100, projectile = 0, pingComp = 0,
			hitbox = 3, reaction = 0, jitter = 0,
		},
	},
	{
		id = "rage", label = "Rage", glyph = "✦", hint = "мгновенно",
		settings = {
			enabled = true, fovCircle = true, always = false, head = true, prediction = true,
			visibleOnly = false, teamCheck = true, npcs = true, sticky = true, rage = true,
			throughWalls = true, quickSwitch = true, priority = "fov",
			fov = 260, smooth = 0, range = 900, lead = 100, projectile = 0, pingComp = 0,
			hitbox = 2.5, reaction = 0, jitter = 0,
		},
	},
	{
		id = "semi", label = "Semi Rage", glyph = "◈", hint = "быстро и точно",
		settings = {
			enabled = true, fovCircle = true, always = false, head = true, prediction = true,
			visibleOnly = false, teamCheck = true, npcs = true, sticky = true, rage = false,
			throughWalls = true, quickSwitch = true, priority = "fov",
			fov = 190, smooth = 8, range = 750, lead = 100, projectile = 0, pingComp = 0,
			hitbox = 2, reaction = 0, jitter = 0,
		},
	},
	{
		id = "semilegit", label = "Semi Legit", glyph = "◉", hint = "плавно",
		settings = {
			enabled = true, fovCircle = true, always = false, head = true, prediction = true,
			visibleOnly = true, teamCheck = true, npcs = true, sticky = true, rage = false,
			throughWalls = false, quickSwitch = false, priority = "fov",
			fov = 95, smooth = 52, range = 420, lead = 100, projectile = 0, pingComp = 0,
			hitbox = 0.8, reaction = 90, jitter = 0.12,
		},
	},
	{
		id = "legit", label = "Legit", glyph = "○", hint = "тихо",
		settings = {
			enabled = true, fovCircle = true, always = false, head = true, prediction = true,
			visibleOnly = true, teamCheck = true, npcs = true, sticky = true, rage = false,
			throughWalls = false, quickSwitch = false, priority = "fov",
			fov = 48, smooth = 82, range = 300, lead = 100, projectile = 0, pingComp = 0,
			hitbox = 0.3, reaction = 210, jitter = 0.25,
		},
	},
}

do
local combatPage = pageObjects.combat.body
addSectionLabel(combatPage, "Aimbot", 1)
local aimTogglesCard = makeRowsCard(combatPage, 2, 13)

controls.aimEnabled = addToggleRow(aimTogglesCard, 1, "Включить Aimbot", {
	value = false,
	onChanged = function(v)
		aimbot.enabled = v
		refreshAimbotVisuals()
	end,
}, false)

controls.aimCircle = addToggleRow(aimTogglesCard, 2, "Круг захвата (FOV)", {
	value = true,
	onChanged = function(v)
		aimbot.fovCircle = v
		refreshAimbotVisuals()
	end,
}, false)

controls.aimAlways = addToggleRow(aimTogglesCard, 3, "Всегда включён", {
	value = false,
	onChanged = function(v)
		aimbot.always = v
	end,
}, false)

controls.aimHead = addToggleRow(aimTogglesCard, 4, "Целиться в голову", {
	value = true,
	onChanged = function(v)
		aimbot.head = v
	end,
}, false)

controls.aimPrediction = addToggleRow(aimTogglesCard, 5, "Упреждение движения", {
	value = true,
	onChanged = function(v)
		aimbot.prediction = v
	end,
}, false)

controls.aimVisible = addToggleRow(aimTogglesCard, 6, "Только видимые цели", {
	value = false,
	onChanged = function(v)
		aimbot.visibleOnly = v
	end,
}, false)

controls.aimTeam = addToggleRow(aimTogglesCard, 7, "Проверять команду", {
	value = true,
	onChanged = function(v)
		aimbot.teamCheck = v
	end,
}, false)

controls.aimNpc = addToggleRow(aimTogglesCard, 8, "Захватывать NPC", {
	value = true,
	onChanged = function(v)
		aimbot.npcs = v
	end,
}, false)

controls.aimSticky = addToggleRow(aimTogglesCard, 9, "Липкая цель", {
	value = true,
	onChanged = function(v)
		aimbot.sticky = v
		if not v then
			aimStickyChar = nil
		end
	end,
}, false)

controls.aimRage = addToggleRow(aimTogglesCard, 10, "Rage-режим (мгновенный snap)", {
	value = false,
	onChanged = function(v)
		aimbot.rage = v
		refreshAimbotVisuals()
	end,
}, false)

controls.aimThroughWalls = addToggleRow(aimTogglesCard, 11, "Игнорировать стены", {
	value = false,
	onChanged = function(v)
		aimbot.throughWalls = v
	end,
}, false)

controls.aimQuickSwitch = addToggleRow(aimTogglesCard, 12, "Быстрое переключение", {
	value = false,
	onChanged = function(v)
		aimbot.quickSwitch = v
	end,
}, false)

-- Приоритет цели: цикличная кнопка FOV → Дистанция → Здоровье
local AIM_PRIORITY_OPTIONS = {
	{ id = "fov", label = "FOV" },
	{ id = "distance", label = "Дистанция" },
	{ id = "health", label = "Здоровье" },
}
local aimPriorityIndex = 1
local aimPriorityRow = make("Frame", {
	Parent = aimTogglesCard,
	Size = UDim2.new(1, 0, 0, 64),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 13,
	ZIndex = 4,
})
makeText({
	Parent = aimPriorityRow,
	Position = UDim2.fromOffset(20, 0),
	Size = UDim2.new(1, -180, 1, 0),
	Text = "Приоритет цели",
	Font = F.medium,
	TextSize = 14,
	ZIndex = 5,
})
local _aimPriorityBtn, aimPriorityBtnLabel = createGhostButton(aimPriorityRow, {
	text = AIM_PRIORITY_OPTIONS[1].label,
	width = 128,
	height = 34,
	anchor = Vector2.new(1, 0.5),
	position = UDim2.new(1, -18, 0.5, 0),
	onClick = function()
		aimPriorityIndex = aimPriorityIndex % #AIM_PRIORITY_OPTIONS + 1
		local opt = AIM_PRIORITY_OPTIONS[aimPriorityIndex]
		aimbot.priority = opt.id
		aimbot.nearest = opt.id == "distance"
		aimPriorityBtnLabel.Text = opt.label
		callbacks.syncAimbotPresets()
	end,
})

-- Пресеты силы Aimbot
addSectionLabel(combatPage, "Пресеты силы", 3)
local aimPresetsRow = make("Frame", {
	Parent = combatPage,
	Size = UDim2.new(0, CARD_W, 0, 76),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 4,
	ZIndex = 3,
})

local aimPresetCards = {}
do
	local AIM_PRESET_W = (CARD_W - 40) / 5
	for i, def in ipairs(AIMBOT_PRESETS) do
		local btn = makeButton({
			Name = "AimPreset_" .. def.id,
			Parent = aimPresetsRow,
			Position = UDim2.fromOffset((i - 1) * (AIM_PRESET_W + 10), 0),
			Size = UDim2.fromOffset(AIM_PRESET_W, 66),
			BackgroundColor3 = C.card,
			BackgroundTransparency = 0.02,
			ZIndex = 4,
		})
		addCorner(btn, 14)
		addSurfaceGradient(btn, "cardTop", "cardBottom", 45, nil, "c2")
		local stroke = addStroke(btn, C.white, 0.93, 1)
		local presetScale = make("UIScale", { Scale = 1, Parent = btn })

		local tile = make("Frame", {
			Parent = btn,
			Position = UDim2.fromOffset(10, 20),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = C.input,
			BorderSizePixel = 0,
			ZIndex = 5,
		})
		addCorner(tile, 8)
		local glyph = makeText({
			Parent = tile,
			Size = UDim2.fromScale(1, 1),
			Text = def.glyph,
			Font = F.bold,
			TextSize = 12,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 6,
		})
		makeText({
			Parent = btn,
			Position = UDim2.fromOffset(42, 12),
			Size = UDim2.new(1, -48, 0, 20),
			Text = def.label,
			Font = F.bold,
			TextSize = 11,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		})
		local hint = makeText({
			Parent = btn,
			Position = UDim2.fromOffset(42, 32),
			Size = UDim2.new(1, -48, 0, 18),
			Text = def.hint,
			TextSize = 9,
			TextColor3 = C.muted,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		})

		local card = { id = def.id, active = false }
		function card:SetActive(active)
			self.active = active == true
			if self.active then
				stroke.Color = palette.c2
				stroke.Transparency = 0.2
				tile.BackgroundColor3 = palette.c1
				tile.BackgroundTransparency = 0.78
				glyph.TextColor3 = palette.c2
				hint.TextColor3 = C.text
			else
				stroke.Color = C.white
				stroke.Transparency = 0.93
				tile.BackgroundColor3 = C.input
				tile.BackgroundTransparency = 0
				glyph.TextColor3 = C.muted
				hint.TextColor3 = C.muted
			end
		end

		btn.MouseEnter:Connect(function()
			tween(presetScale, 0.18, { Scale = 1.04 }, Enum.EasingStyle.Back)
			if not card.active then
				tween(stroke, 0.16, { Color = palette.c2, Transparency = 0.4 })
				glyph.TextColor3 = palette.c2
			end
		end)
		btn.MouseLeave:Connect(function()
			tween(presetScale, 0.18, { Scale = 1 })
			if not card.active then
				tween(stroke, 0.16, { Color = C.white, Transparency = 0.93 })
				glyph.TextColor3 = C.muted
			end
		end)
		btn.Activated:Connect(function()
			if callbacks.applyAimbotPreset then
				callbacks.applyAimbotPreset(def.id)
			end
		end)
		bindPressFeedback(btn, presetScale, function()
			return card.active and 1.04 or 1
		end)
		aimPresetCards[#aimPresetCards + 1] = card
	end
end

onAccent(function()
	for _, card in ipairs(aimPresetCards) do
		card:SetActive(card.active)
	end
end)

callbacks.syncAimbotPresets = function()
	local current = "custom"
	for _, def in ipairs(AIMBOT_PRESETS) do
		local ok = true
		for key, val in pairs(def.settings) do
			local cur = aimbot[key]
			if type(val) == "number" then
				if type(cur) ~= "number" or math.abs(cur - val) > 1e-3 then
					ok = false
					break
				end
			elseif cur ~= val then
				ok = false
				break
			end
		end
		if ok then
			current = def.id
			break
		end
	end
	for _, card in ipairs(aimPresetCards) do
		card:SetActive(card.id == current)
	end
	for i, opt in ipairs(AIM_PRIORITY_OPTIONS) do
		if opt.id == aimbot.priority then
			aimPriorityIndex = i
			break
		end
	end
	if aimPriorityBtnLabel then
		aimPriorityBtnLabel.Text = AIM_PRIORITY_OPTIONS[aimPriorityIndex].label
	end
end

addSectionLabel(combatPage, "Параметры наведения", 5)
local aimParamsCard = makeRowsCard(combatPage, 6, 3)

controls.aimFov = addSliderRow(aimParamsCard, 1, "Радиус захвата (FOV)", {
	value = DEFAULTS.aimFov,
	min = 20,
	max = 800,
	step = 5,
	format = function(v)
		return string.format("%d", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		aimbot.fov = v
		refreshAimbotVisuals()
	end,
}, false)

controls.aimSmooth = addSliderRow(aimParamsCard, 2, "Плавность наведения", {
	value = DEFAULTS.aimSmooth,
	min = 0,
	max = 100,
	step = 1,
	format = function(v)
		if v <= 0 then
			return "Резко"
		end
		return string.format("%d%%", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		aimbot.smooth = v
	end,
}, false)

controls.aimRange = addSliderRow(aimParamsCard, 3, "Дальность захвата", {
	value = DEFAULTS.aimRange,
	min = 50,
	max = 3000,
	step = 10,
	format = function(v)
		return string.format("%d", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		aimbot.range = v
	end,
}, true)

addSectionLabel(combatPage, "Точность и предсказание", 7)
local aimPrecisionCard = makeRowsCard(combatPage, 8, 6)

controls.aimLead = addSliderRow(aimPrecisionCard, 1, "Сила упреждения", {
	value = DEFAULTS.aimLead,
	min = 0,
	max = 200,
	step = 5,
	format = function(v)
		return string.format("%d%%", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		aimbot.lead = v
	end,
}, false)

controls.aimProjectile = addSliderRow(aimPrecisionCard, 2, "Скорость снаряда (0 — хитскан)", {
	value = DEFAULTS.aimProjectile,
	min = 0,
	max = 3000,
	step = 50,
	format = function(v)
		if v <= 0 then
			return "Хитскан"
		end
		return string.format("%d", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		aimbot.projectile = v
	end,
}, false)

controls.aimPingComp = addSliderRow(aimPrecisionCard, 3, "Компенсация пинга", {
	value = DEFAULTS.aimPingComp,
	min = 0,
	max = 250,
	step = 5,
	format = function(v)
		return string.format("%d мс", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		aimbot.pingComp = v
	end,
}, false)

controls.aimHitbox = addSliderRow(aimPrecisionCard, 4, "Расширение хитбокса", {
	value = DEFAULTS.aimHitbox,
	min = 0,
	max = 8,
	step = 0.25,
	format = function(v)
		return string.format("%.2f", v)
	end,
	onChanged = function(v)
		aimbot.hitbox = v
	end,
}, false)

controls.aimReaction = addSliderRow(aimPrecisionCard, 5, "Задержка реакции", {
	value = DEFAULTS.aimReaction,
	min = 0,
	max = 400,
	step = 10,
	format = function(v)
		return string.format("%d мс", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		aimbot.reaction = v
	end,
}, false)

controls.aimJitter = addSliderRow(aimPrecisionCard, 6, "Микро-разброс (человечность)", {
	value = DEFAULTS.aimJitter,
	min = 0,
	max = 1.5,
	step = 0.05,
	format = function(v)
		return string.format("%.2f°", v)
	end,
	onChanged = function(v)
		aimbot.jitter = v
	end,
}, true)

local aimResetCard = makeRowsCard(combatPage, 9, 1)
addButtonRow(aimResetCard, 1, "Сбросить Aimbot", "Сбросить", 118, false, function()
	resetAimbotSettings(true)
end)

-- Любое изменение настроек Aimbot обновляет подсветку активного пресета
do
	local watched = {
		"aimEnabled", "aimCircle", "aimAlways", "aimHead", "aimPrediction", "aimVisible", "aimTeam",
		"aimNpc", "aimSticky", "aimRage", "aimThroughWalls", "aimQuickSwitch", "aimFov", "aimSmooth",
		"aimRange", "aimLead", "aimProjectile", "aimPingComp", "aimHitbox", "aimReaction", "aimJitter",
	}
	for _, key in ipairs(watched) do
		local ctrl = controls[key]
		if ctrl and ctrl.onChanged then
			local original = ctrl.onChanged
			ctrl.onChanged = function(v)
				original(v)
				callbacks.syncAimbotPresets()
			end
		end
	end
end

callbacks.syncAimbotPresets()
end

--------------------------------------------------------------------------------
-- СТРАНИЦА «ВИЗУАЛ»
--------------------------------------------------------------------------------

local visualsPage = pageObjects.visuals.body
addSectionLabel(visualsPage, "ESP", 1)
local espTogglesCard = makeRowsCard(visualsPage, 2, 10)

controls.espEnabled = addToggleRow(espTogglesCard, 1, "Включить ESP", {
	value = false,
	onChanged = function(v)
		visuals.enabled = v
		refreshEspSettings()
	end,
}, false)

controls.espPlayers = addToggleRow(espTogglesCard, 2, "Игроки", {
	value = true,
	onChanged = function(v)
		visuals.players = v
		refreshEspSettings()
	end,
}, false)

controls.espNpcs = addToggleRow(espTogglesCard, 3, "NPC", {
	value = true,
	onChanged = function(v)
		visuals.npcs = v
		refreshEspSettings()
	end,
}, false)

controls.espNames = addToggleRow(espTogglesCard, 4, "Имена", {
	value = true,
	onChanged = function(v)
		visuals.names = v
	end,
}, false)

controls.espDistance = addToggleRow(espTogglesCard, 5, "Дистанция", {
	value = true,
	onChanged = function(v)
		visuals.distance = v
	end,
}, false)

controls.espHealth = addToggleRow(espTogglesCard, 6, "Здоровье", {
	value = true,
	onChanged = function(v)
		visuals.health = v
	end,
}, false)

controls.espWalls = addToggleRow(espTogglesCard, 7, "Сквозь стены", {
	value = true,
	onChanged = function(v)
		visuals.throughWalls = v
		refreshEspSettings()
	end,
}, false)

controls.espBoxes = addToggleRow(espTogglesCard, 8, "Боксы", {
	value = true,
	onChanged = function(v)
		visuals.boxes = v
	end,
}, false)

controls.espBones = addToggleRow(espTogglesCard, 9, "Скелет (кости)", {
	value = true,
	onChanged = function(v)
		visuals.bones = v
	end,
}, false)

controls.espTracers = addToggleRow(espTogglesCard, 10, "Линии (трейсеры)", {
	value = false,
	onChanged = function(v)
		visuals.tracers = v
	end,
}, true)

addSectionLabel(visualsPage, "Параметры", 3)
local espParamsCard = makeRowsCard(visualsPage, 4, 2)

controls.espRange = addSliderRow(espParamsCard, 1, "Дальность ESP", {
	value = DEFAULTS.espRange,
	min = 100,
	max = 4000,
	step = 50,
	format = function(v)
		return string.format("%d", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		visuals.range = v
	end,
}, false)

controls.espFill = addSliderRow(espParamsCard, 2, "Заливка подсветки", {
	value = DEFAULTS.espFill,
	min = 0,
	max = 100,
	step = 5,
	format = function(v)
		return string.format("%d%%", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		visuals.fill = v
	end,
}, true)

local espResetCard = makeRowsCard(visualsPage, 5, 1)
addButtonRow(espResetCard, 1, "Сбросить ESP", "Сбросить", 118, false, function()
	resetEspSettings(true)
end)

--------------------------------------------------------------------------------
-- СТРАНИЦА «ЭФФЕКТЫ»
--------------------------------------------------------------------------------

local effectsPage = pageObjects.effects.body
addSectionLabel(effectsPage, "Шейдеры освещения", 1)
local shaderTogglesCard = makeRowsCard(effectsPage, 2, 7)

controls.bloom = addToggleRow(shaderTogglesCard, 1, "Bloom (свечение)", {
	value = false,
	onChanged = function()
		applyShaders()
	end,
}, false)

controls.blur = addToggleRow(shaderTogglesCard, 2, "Размытие", {
	value = false,
	onChanged = function()
		applyShaders()
	end,
}, false)

controls.ccEnabled = addToggleRow(shaderTogglesCard, 3, "Цветокоррекция", {
	value = false,
	onChanged = function()
		applyShaders()
	end,
}, false)

controls.sunRays = addToggleRow(shaderTogglesCard, 4, "Солнечные лучи", {
	value = false,
	onChanged = function()
		applyShaders()
	end,
}, false)

controls.dof = addToggleRow(shaderTogglesCard, 5, "Глубина резкости", {
	value = false,
	onChanged = function()
		applyShaders()
	end,
}, false)

controls.atmo = addToggleRow(shaderTogglesCard, 6, "Атмосферная дымка", {
	value = false,
	onChanged = function()
		applyShaders()
	end,
}, false)

controls.grade = addToggleRow(shaderTogglesCard, 7, "Киноплёнка (Retro)", {
	value = false,
	onChanged = function()
		applyShaders()
	end,
}, true)

-- Пресеты шейдеров: одним нажатием выставляют комбинацию эффектов и параметров
addSectionLabel(effectsPage, "Пресеты шейдеров", 3)
local shaderPresetsRow = make("Frame", {
	Parent = effectsPage,
	Size = UDim2.new(0, CARD_W, 0, 142),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 4,
	ZIndex = 3,
})

do
local SHADER_TOGGLE_KEYS = { "bloom", "blur", "ccEnabled", "sunRays", "dof", "atmo", "grade" }
local SHADER_PRESETS = {
	{
		id = "cinema", label = "Кино", glyph = "◉", hint = "кино-фокус",
		toggles = { bloom = true, blur = false, ccEnabled = true, sunRays = false, dof = true, atmo = true, grade = false },
		sliders = {
			bloomPower = 1.35, bloomSize = 30, bloomThreshold = 0.98, blurSize = 4,
			ccSaturation = 0.46, ccContrast = 0.14, ccBrightness = -0.01, ccTintMix = 0.2,
			sunRaysPower = 0.3, sunRaysSpread = 0.85,
			dofFocus = 75, dofFar = 0.62, dofNear = 0.14,
			atmoDensity = 0.34, atmoOffset = 0.18, atmoGlare = 0.55, atmoHaze = 0.85,
		},
		look = {
			tint = Color3.fromRGB(90, 165, 215),
			atmoColor = Color3.fromRGB(170, 200, 225),
			atmoDecay = Color3.fromRGB(40, 60, 85),
		},
	},
	{
		id = "neon", label = "Неон", glyph = "✦", hint = "яркий свет",
		toggles = { bloom = true, blur = false, ccEnabled = true, sunRays = true, dof = false, atmo = true, grade = false },
		sliders = {
			bloomPower = 2.3, bloomSize = 36, bloomThreshold = 0.78, blurSize = 6,
			ccSaturation = 0.86, ccContrast = 0.2, ccBrightness = 0.03, ccTintMix = 0.3,
			sunRaysPower = 0.68, sunRaysSpread = 1.05,
			dofFocus = 60, dofFar = 0.7, dofNear = 0.18,
			atmoDensity = 0.24, atmoOffset = 0.12, atmoGlare = 0.95, atmoHaze = 1.25,
		},
		look = {
			tint = Color3.fromRGB(190, 80, 255),
			atmoColor = Color3.fromRGB(120, 230, 255),
			atmoDecay = Color3.fromRGB(70, 20, 125),
		},
	},
	{
		id = "retro", label = "Ретро", glyph = "▣", hint = "плёнка и тон",
		toggles = { bloom = false, blur = true, ccEnabled = true, sunRays = false, dof = false, atmo = false, grade = true },
		sliders = {
			bloomPower = 1.0, bloomSize = 20, bloomThreshold = 1.0, blurSize = 2,
			ccSaturation = 0.16, ccContrast = 0.22, ccBrightness = -0.02, ccTintMix = 0.26,
			sunRaysPower = 0.3, sunRaysSpread = 0.85,
			dofFocus = 60, dofFar = 0.7, dofNear = 0.18,
			atmoDensity = 0.35, atmoOffset = 0.15, atmoGlare = 0.55, atmoHaze = 0.9,
		},
		look = {
			tint = Color3.fromRGB(255, 205, 140),
		},
	},
	{
		id = "dream", label = "Сон", glyph = "☁", hint = "мягкий фокус",
		toggles = { bloom = true, blur = true, ccEnabled = true, sunRays = true, dof = true, atmo = true, grade = false },
		sliders = {
			bloomPower = 1.9, bloomSize = 44, bloomThreshold = 0.94, blurSize = 3,
			ccSaturation = 0.52, ccContrast = 0.05, ccBrightness = 0.04, ccTintMix = 0.24,
			sunRaysPower = 0.36, sunRaysSpread = 1.2,
			dofFocus = 46, dofFar = 0.86, dofNear = 0.26,
			atmoDensity = 0.42, atmoOffset = 0.22, atmoGlare = 0.7, atmoHaze = 1.1,
		},
		look = {
			tint = Color3.fromRGB(255, 170, 215),
			atmoColor = Color3.fromRGB(255, 225, 240),
			atmoDecay = Color3.fromRGB(110, 80, 140),
		},
	},
	{
		id = "aurora", label = "Аврора", glyph = "✧", hint = "сияние неба",
		toggles = { bloom = true, blur = false, ccEnabled = true, sunRays = true, dof = false, atmo = true, grade = false },
		sliders = {
			bloomPower = 1.95, bloomSize = 32, bloomThreshold = 0.82, blurSize = 6,
			ccSaturation = 0.68, ccContrast = 0.12, ccBrightness = 0.01, ccTintMix = 0.3,
			sunRaysPower = 0.46, sunRaysSpread = 1.0,
			dofFocus = 60, dofFar = 0.7, dofNear = 0.18,
			atmoDensity = 0.3, atmoOffset = 0.16, atmoGlare = 0.85, atmoHaze = 1.65,
		},
		look = {
			tint = Color3.fromRGB(90, 230, 200),
			atmoColor = Color3.fromRGB(150, 245, 215),
			atmoDecay = Color3.fromRGB(60, 40, 130),
		},
	},
	{
		id = "sunset", label = "Закат", glyph = "◒", hint = "тёплый час",
		toggles = { bloom = true, blur = false, ccEnabled = true, sunRays = true, dof = false, atmo = true, grade = false },
		sliders = {
			bloomPower = 1.65, bloomSize = 28, bloomThreshold = 0.9, blurSize = 6,
			ccSaturation = 0.68, ccContrast = 0.13, ccBrightness = 0.01, ccTintMix = 0.28,
			sunRaysPower = 0.58, sunRaysSpread = 1.15,
			dofFocus = 60, dofFar = 0.7, dofNear = 0.18,
			atmoDensity = 0.3, atmoOffset = 0.2, atmoGlare = 0.75, atmoHaze = 1.35,
		},
		look = {
			tint = Color3.fromRGB(255, 150, 90),
			atmoColor = Color3.fromRGB(255, 200, 150),
			atmoDecay = Color3.fromRGB(150, 60, 90),
		},
	},
	{
		id = "crystal", label = "Кристалл", glyph = "❖", hint = "чистый холод",
		toggles = { bloom = true, blur = false, ccEnabled = true, sunRays = false, dof = true, atmo = true, grade = false },
		sliders = {
			bloomPower = 1.5, bloomSize = 26, bloomThreshold = 0.88, blurSize = 4,
			ccSaturation = 0.62, ccContrast = 0.16, ccBrightness = 0.0, ccTintMix = 0.22,
			sunRaysPower = 0.3, sunRaysSpread = 0.85,
			dofFocus = 85, dofFar = 0.55, dofNear = 0.1,
			atmoDensity = 0.28, atmoOffset = 0.12, atmoGlare = 0.5, atmoHaze = 0.8,
		},
		look = {
			tint = Color3.fromRGB(140, 205, 255),
			atmoColor = Color3.fromRGB(205, 235, 255),
			atmoDecay = Color3.fromRGB(70, 100, 150),
		},
	},
	{
		id = "off", label = "Выкл", glyph = "○", hint = "без шейдеров",
		toggles = { bloom = false, blur = false, ccEnabled = false, sunRays = false, dof = false, atmo = false, grade = false },
	},
}

local shaderPresetCards = {}

local function colorClose(a, b, eps)
	eps = eps or 0.01
	if a == nil and b == nil then
		return true
	end
	if a == nil or b == nil then
		return false
	end
	return math.abs(a.R - b.R) <= eps and math.abs(a.G - b.G) <= eps and math.abs(a.B - b.B) <= eps
end

local function shaderTogglesAllOff()
	for _, key in ipairs(SHADER_TOGGLE_KEYS) do
		local ctrl = controls[key]
		if ctrl and ctrl.value then
			return false
		end
	end
	return true
end

local function lookMatches(defLook)
	defLook = defLook or {}
	return colorClose(defLook.tint, shaderLook.tint)
		and colorClose(defLook.atmoColor, shaderLook.atmoColor)
		and colorClose(defLook.atmoDecay, shaderLook.atmoDecay)
end

local function detectShaderPreset()
	if shaderTogglesAllOff() then
		return "off"
	end
	for _, def in ipairs(SHADER_PRESETS) do
		local ok = true
		for key, val in pairs(def.toggles or {}) do
			local ctrl = controls[key]
			if not ctrl or ctrl.value ~= val then
				ok = false
				break
			end
		end
		if ok and def.sliders then
			for key, val in pairs(def.sliders) do
				local ctrl = controls[key]
				if not ctrl or math.abs(ctrl.value - val) > 1e-3 then
					ok = false
					break
				end
			end
		end
		if ok and not lookMatches(def.look) then
			ok = false
		end
		if ok then
			return def.id
		end
	end
	return "custom"
end

local function refreshShaderPresets()
	local current = detectShaderPreset()
	for _, card in ipairs(shaderPresetCards) do
		card:SetActive(card.id == current)
	end
end

callbacks.syncShaderPresets = refreshShaderPresets

local function applyShaderPreset(id)
	local def
	for _, d in ipairs(SHADER_PRESETS) do
		if d.id == id then
			def = d
			break
		end
	end
	if not def then
		return
	end
	for key, val in pairs(def.toggles or {}) do
		if controls[key] then
			controls[key]:Set(val, true)
		end
	end
	for key, val in pairs(def.sliders or {}) do
		if controls[key] then
			controls[key]:Set(val, true)
		end
	end
	local look = def.look or {}
	shaderLook.tint = look.tint
	shaderLook.atmoColor = look.atmoColor
	shaderLook.atmoDecay = look.atmoDecay
	applyShaders()
	refreshShaderPresets()
	if def.id == "off" then
		notify("Шейдеры", "Шейдеры выключены", "info", 2.0)
	else
		notify("Шейдеры", "Применён пресет «" .. def.label .. "»", "success", 2.2)
	end
end
callbacks.applyShaderPreset = applyShaderPreset
callbacks.detectShaderPreset = detectShaderPreset
callbacks.getShaderPresetDef = function(id)
	for _, d in ipairs(SHADER_PRESETS) do
		if d.id == id then
			return d
		end
	end
	return nil
end

local SHADER_PRESET_W = (CARD_W - 30) / 4
for i, def in ipairs(SHADER_PRESETS) do
	local col = (i - 1) % 4
	local row = math.floor((i - 1) / 4)
	local btn = makeButton({
		Name = "ShaderPreset_" .. def.id,
		Parent = shaderPresetsRow,
		Position = UDim2.fromOffset(col * (SHADER_PRESET_W + 10), row * 76),
		Size = UDim2.fromOffset(SHADER_PRESET_W, 66),
		BackgroundColor3 = C.card,
		BackgroundTransparency = 0.02,
		ZIndex = 4,
	})
	addCorner(btn, 14)
	addSurfaceGradient(btn, "cardTop", "cardBottom", 45, nil, "c2")
	local stroke = addStroke(btn, C.white, 0.93, 1)
	local presetScale = make("UIScale", { Scale = 1, Parent = btn })

	local tile = make("Frame", {
		Parent = btn,
		Position = UDim2.fromOffset(10, 19),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = C.input,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	addCorner(tile, 9)
	local glyph = makeText({
		Parent = tile,
		Size = UDim2.fromScale(1, 1),
		Text = def.glyph,
		Font = F.bold,
		TextSize = 13,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 6,
	})
	makeText({
		Parent = btn,
		Position = UDim2.fromOffset(46, 12),
		Size = UDim2.new(1, -52, 0, 20),
		Text = def.label,
		Font = F.bold,
		TextSize = 13,
		ZIndex = 5,
	})
	local hint = makeText({
		Parent = btn,
		Position = UDim2.fromOffset(46, 32),
		Size = UDim2.new(1, -52, 0, 18),
		Text = def.hint,
		TextSize = 10,
		TextColor3 = C.muted,
		ZIndex = 5,
	})

	local card = { id = def.id, active = false, btn = btn }
	function card:SetActive(active)
		self.active = active == true
		if self.active then
			stroke.Color = palette.c2
			stroke.Transparency = 0.2
			tile.BackgroundColor3 = palette.c1
			tile.BackgroundTransparency = 0.78
			glyph.TextColor3 = palette.c2
			hint.TextColor3 = C.text
		else
			stroke.Color = C.white
			stroke.Transparency = 0.93
			tile.BackgroundColor3 = C.input
			tile.BackgroundTransparency = 0
			glyph.TextColor3 = C.muted
			hint.TextColor3 = C.muted
		end
	end

	btn.MouseEnter:Connect(function()
		tween(presetScale, 0.18, { Scale = 1.04 }, Enum.EasingStyle.Back)
		if not card.active then
			tween(stroke, 0.16, { Color = palette.c2, Transparency = 0.4 })
			glyph.TextColor3 = palette.c2
		end
	end)
	btn.MouseLeave:Connect(function()
		tween(presetScale, 0.18, { Scale = 1 })
		if not card.active then
			tween(stroke, 0.16, { Color = C.white, Transparency = 0.93 })
			glyph.TextColor3 = C.muted
		end
	end)
	btn.Activated:Connect(function()
		applyShaderPreset(def.id)
	end)
	bindPressFeedback(btn, presetScale, function()
		return card.active and 1.04 or 1
	end)
	shaderPresetCards[#shaderPresetCards + 1] = card
end

onAccent(function()
	for _, card in ipairs(shaderPresetCards) do
		card:SetActive(card.active)
	end
end)
end

addSectionLabel(effectsPage, "Параметры шейдеров", 5)
local shaderParamsCard = makeRowsCard(effectsPage, 6, 17)

local function shaderFmtInt(v)
	return string.format("%d", math.floor(v + 0.5))
end

local function shaderFmtPct(v)
	return string.format("%d%%", math.floor(v * 100 + 0.5))
end

local function shaderFmt2(v)
	return string.format("%.2f", v)
end

local function addShaderSlider(order, title, key, minValue, maxValue, step, fmt, isLast)
	controls[key] = addSliderRow(shaderParamsCard, order, title, {
		value = DEFAULTS[key],
		min = minValue,
		max = maxValue,
		step = step,
		format = fmt,
		onChanged = function()
			applyShaders()
		end,
	}, isLast == true)
end

addShaderSlider(1, "Сила Bloom", "bloomPower", 0, 3, 0.1, function(v)
	return string.format("%.1f", v)
end, false)
addShaderSlider(2, "Размер Bloom", "bloomSize", 8, 56, 1, shaderFmtInt, false)
addShaderSlider(3, "Порог Bloom", "bloomThreshold", 0.5, 1.6, 0.02, shaderFmt2, false)
addShaderSlider(4, "Размер размытия", "blurSize", 0, 40, 1, shaderFmtInt, false)
addShaderSlider(5, "Насыщенность", "ccSaturation", 0, 1, 0.05, shaderFmtPct, false)
addShaderSlider(6, "Контрастность", "ccContrast", -0.3, 0.3, 0.02, function(v)
	return string.format("%+.2f", v)
end, false)
addShaderSlider(7, "Яркость (коррекция)", "ccBrightness", -0.3, 0.3, 0.02, function(v)
	return string.format("%+.2f", v)
end, false)
addShaderSlider(8, "Сила тонирования", "ccTintMix", 0, 0.6, 0.02, shaderFmtPct, false)
addShaderSlider(9, "Сила солнечных лучей", "sunRaysPower", 0, 1, 0.05, shaderFmtPct, false)
addShaderSlider(10, "Ширина солнечных лучей", "sunRaysSpread", 0.3, 1.5, 0.05, shaderFmt2, false)
addShaderSlider(11, "Дистанция фокуса", "dofFocus", 10, 300, 5, shaderFmtInt, false)
addShaderSlider(12, "Размытие вдали", "dofFar", 0, 1, 0.05, shaderFmtPct, false)
addShaderSlider(13, "Размытие вблизи", "dofNear", 0, 0.6, 0.02, shaderFmtPct, false)
addShaderSlider(14, "Плотность атмосферы", "atmoDensity", 0, 1, 0.05, shaderFmtPct, false)
addShaderSlider(15, "Высота атмосферы", "atmoOffset", 0, 1, 0.05, shaderFmtPct, false)
addShaderSlider(16, "Сияние атмосферы", "atmoGlare", 0, 2, 0.05, shaderFmtPct, false)
addShaderSlider(17, "Дымка атмосферы", "atmoHaze", 0, 3, 0.1, function(v)
	return string.format("%.1f", v)
end, true)

addSectionLabel(effectsPage, "Эффекты интерфейса", 7)
local fxTogglesCard = makeRowsCard(effectsPage, 8, 4)

controls.fxScanlines = addToggleRow(fxTogglesCard, 1, "Сканлайны", {
	value = false,
	onChanged = function()
		applyInterfaceFx()
	end,
}, false)

controls.fxShine = addToggleRow(fxTogglesCard, 2, "Блик по окну", {
	value = true,
	onChanged = function()
		applyInterfaceFx()
	end,
}, false)

controls.fxVignette = addToggleRow(fxTogglesCard, 3, "Виньетка", {
	value = true,
	onChanged = function()
		applyInterfaceFx()
	end,
}, false)

controls.fxNeon = addToggleRow(fxTogglesCard, 4, "Неоновая обводка", {
	value = true,
	onChanged = function()
		applyInterfaceFx()
	end,
}, true)

local fxResetCard = makeRowsCard(effectsPage, 9, 1)
addButtonRow(fxResetCard, 1, "Сбросить эффекты", "Сбросить", 118, false, function()
	resetEffectsSettings(true)
end)

if callbacks.syncShaderPresets then
	callbacks.syncShaderPresets()
end

--------------------------------------------------------------------------------
-- СТРАНИЦА «ТЕМЫ»
--------------------------------------------------------------------------------

local themesPage = pageObjects.themes.body
addSectionLabel(themesPage, "Тема оформления", 1)

local THEME_COLS = 3
local THEME_CARD_W = (CARD_W - (THEME_COLS - 1) * 12) / THEME_COLS
local THEME_CARD_H = 122
local THEME_ROWS = math.ceil(#THEMES / THEME_COLS)
local themesGrid = make("Frame", {
	Parent = themesPage,
	Size = UDim2.new(0, CARD_W, 0, THEME_ROWS * THEME_CARD_H + (THEME_ROWS - 1) * 12),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 2,
	ZIndex = 3,
})

-- Фон карточки темы: три стопа с лёгким вкраплением среднего акцента
local function themeCardBack(T, accentMix)
	local c3 = T.c3 or T.c2
	local mid = mixColor(T.bgTop, T.bgBottom, 0.48)
	return grade3(T.bgTop, mixColor(c3, mid, accentMix or 0.2), T.bgBottom)
end

for i, th in ipairs(THEMES) do
	local col = (i - 1) % THEME_COLS
	local row = math.floor((i - 1) / THEME_COLS)
	local accentGrade = themeGrade(th)
	local btn = makeButton({
		Name = "ThemeCard_" .. i,
		Parent = themesGrid,
		Position = UDim2.fromOffset(col * (THEME_CARD_W + 12), row * (THEME_CARD_H + 12)),
		Size = UDim2.fromOffset(THEME_CARD_W, THEME_CARD_H),
		BackgroundColor3 = th.bgBottom,
		ZIndex = 4,
	})
	addCorner(btn, 16)
	local cardGrad = addGradient(btn, th.bgTop, th.bgBottom, 45)
	cardGrad.Color = themeCardBack(th, 0.18)
	local stroke = addStroke(btn, C.white, 0.9, 1)
	local cardScale = make("UIScale", { Scale = 1, Parent = btn })

	-- Мини-превью окна в цветах темы
	local preview = make("Frame", {
		Parent = btn,
		Position = UDim2.fromOffset(10, 8),
		Size = UDim2.new(1, -20, 0, 76),
		BackgroundColor3 = th.bgBottom,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 5,
	})
	addCorner(preview, 10)
	local previewGrad = addGradient(preview, th.bgTop, th.bgBottom, 45)
	previewGrad.Color = themeCardBack(th, 0.3)
	addStroke(preview, C.white, 0.86, 1)

	-- Верхний блик стекла
	local mSheen = make("Frame", {
		Parent = preview,
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 8,
	})
	addGradient(mSheen, C.white, C.white, 0, NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(0.5, 0.85),
		NumberSequenceKeypoint.new(1, 0.35),
	}))

	local mSide = make("Frame", {
		Parent = preview,
		Size = UDim2.fromOffset(40, 76),
		BackgroundColor3 = th.sideTop,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	local mSideGrad = addGradient(mSide, th.sideTop, th.sideBottom, 90)
	mSideGrad.Color = grade3(th.sideTop, mixColor(th.c1, mixColor(th.sideTop, th.sideBottom, 0.5), 0.1), th.sideBottom)

	local mLogoGlow = make("Frame", {
		Parent = mSide,
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = th.c1,
		BackgroundTransparency = 0.78,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	addCorner(mLogoGlow, 999)

	local mLogo = make("Frame", {
		Parent = mSide,
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = th.c1,
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	addCorner(mLogo, 4)
	local mLogoGrad = addGradient(mLogo, th.c1, th.c2, 45)
	mLogoGrad.Color = accentGrade

	for n = 1, 3 do
		local navLine = make("Frame", {
			Parent = mSide,
			Position = UDim2.fromOffset(8, 27 + (n - 1) * 10),
			Size = UDim2.fromOffset(n == 1 and 24 or 18, 5),
			BackgroundColor3 = n == 1 and th.c2 or th.cardHi,
			BackgroundTransparency = n == 1 and 0.1 or 0,
			BorderSizePixel = 0,
			ZIndex = 7,
		})
		addCorner(navLine, 2)
	end

	local mOrb = make("Frame", {
		Parent = preview,
		Position = UDim2.fromOffset(104, -22),
		Size = UDim2.fromOffset(78, 78),
		BackgroundColor3 = th.c1,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	addCorner(mOrb, 999)
	local mOrbGrad = addGradient(mOrb, th.c1, th.c2, 45)
	mOrbGrad.Color = accentGrade

	local mOrbB = make("Frame", {
		Parent = preview,
		Position = UDim2.fromOffset(160, 0),
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = th.c2,
		BackgroundTransparency = 0.62,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	addCorner(mOrbB, 999)

	local mHero = make("Frame", {
		Parent = preview,
		Position = UDim2.fromOffset(48, 9),
		Size = UDim2.fromOffset(118, 24),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	addCorner(mHero, 7)
	local mHeroGrad = addGradient(mHero, th.c1, th.c2, 20)
	mHeroGrad.Color = accentGrade
	local mHeroLine = make("Frame", {
		Parent = mHero,
		Position = UDim2.fromOffset(8, 7),
		Size = UDim2.fromOffset(46, 4),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 8,
	})
	addCorner(mHeroLine, 2)
	local mHeroDot = make("Frame", {
		Parent = mHero,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = 8,
	})
	addCorner(mHeroDot, 999)

	for r = 1, 2 do
		for c = 1, 2 do
			local miniCard = make("Frame", {
				Parent = preview,
				Position = UDim2.fromOffset(48 + (c - 1) * 63, 39 + (r - 1) * 18),
				Size = UDim2.fromOffset(58, 13),
				BackgroundColor3 = th.cardHi,
				BorderSizePixel = 0,
				ZIndex = 7,
			})
			addCorner(miniCard, 5)
			local dot = make("Frame", {
				Parent = miniCard,
				Position = UDim2.fromOffset(5, 4),
				Size = UDim2.fromOffset(5, 5),
				BackgroundColor3 = ((r + c) % 2 == 0) and th.c2 or (th.c3 or th.c2),
				BackgroundTransparency = 0.2,
				BorderSizePixel = 0,
				ZIndex = 8,
			})
			addCorner(dot, 999)
			local line = make("Frame", {
				Parent = miniCard,
				Position = UDim2.fromOffset(14, 4),
				Size = UDim2.fromOffset(28, 4),
				BackgroundColor3 = C.white,
				BackgroundTransparency = 0.7,
				BorderSizePixel = 0,
				ZIndex = 8,
			})
			addCorner(line, 2)
		end
	end

	-- Акцентная полоса-индикатор внизу превью
	local mAccent = make("Frame", {
		Parent = preview,
		Position = UDim2.fromOffset(48, 71),
		Size = UDim2.fromOffset(118, 3),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 7,
	})
	addCorner(mAccent, 2)
	local mAccentGrad = addGradient(mAccent, th.c1, th.c2, 0)
	mAccentGrad.Color = accentGrade

	-- Подпись карточки
	local glyphTile = make("Frame", {
		Parent = btn,
		Position = UDim2.fromOffset(12, 90),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = th.c1,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 6,
	})
	addCorner(glyphTile, 8)
	local glyphTileGrad = addGradient(glyphTile, th.c1, th.c2, 45)
	glyphTileGrad.Color = accentGrade
	makeText({
		Parent = glyphTile,
		Size = UDim2.fromScale(1, 1),
		Text = th.glyph,
		Font = F.bold,
		TextSize = 12,
		TextColor3 = th.c2,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 7,
	})
	makeText({
		Parent = btn,
		Position = UDim2.fromOffset(44, 90),
		Size = UDim2.new(1, -56, 0, 24),
		Text = th.name,
		Font = F.bold,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
	})

	-- Галочка активной темы
	local check = make("Frame", {
		Parent = btn,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -6, 0, 6),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = th.c2,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 9,
	})
	addCorner(check, 999)
	addStroke(check, C.white, 0.55, 1)
	makeText({
		Parent = check,
		Size = UDim2.fromScale(1, 1),
		Text = "✓",
		Font = F.black,
		TextSize = 10,
		TextColor3 = C.white,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 10,
	})

	local entry = { btn = btn, stroke = stroke, check = check, scale = cardScale }
	themeCards[i] = entry

	btn.MouseEnter:Connect(function()
		tween(cardScale, 0.18, { Scale = 1.04 }, Enum.EasingStyle.Back)
		if themeIndex ~= i then
			tween(stroke, 0.16, { Color = th.c2, Transparency = 0.35 })
		end
	end)
	btn.MouseLeave:Connect(function()
		tween(cardScale, 0.18, { Scale = 1 })
		if themeIndex ~= i then
			tween(stroke, 0.16, { Color = C.white, Transparency = 0.9 })
		end
	end)
	btn.Activated:Connect(function()
		if callbacks.applyTheme then
			callbacks.applyTheme(i, true)
		end
	end)
end

onAccent(function(p, index)
	for i, entry in ipairs(themeCards) do
		local active = i == index
		entry.stroke.Color = active and p.c2 or C.white
		entry.stroke.Transparency = active and 0.05 or 0.9
		entry.check.Visible = active
		entry.check.BackgroundColor3 = p.c2
	end
end)

addSectionLabel(themesPage, "Подсветка", 3)
local glowCard = makeRowsCard(themesPage, 4, 3)

controls.glow = addSliderRow(glowCard, 1, "Сила свечения", {
	value = DEFAULTS.glow * 100,
	min = 0,
	max = 100,
	step = 5,
	format = function(v)
		return string.format("%d%%", math.floor(v + 0.5))
	end,
	onChanged = function(v)
		glowLevel = v / 100
	end,
}, false)

controls.cursorGlow = addToggleRow(glowCard, 2, "Шлейф за курсором", {
	value = true,
	onChanged = function(v)
		cursorGlowEnabled = v
	end,
}, false)

controls.bgAnim = addToggleRow(glowCard, 3, "Анимированный фон", {
	value = true,
	onChanged = function(v)
		bgAnimationEnabled = v
	end,
}, true)

--------------------------------------------------------------------------------
-- СТРАНИЦА «НАСТРОЙКИ»
--------------------------------------------------------------------------------

local settingsPage = pageObjects.settings.body
addSectionLabel(settingsPage, "Интерфейс", 1)
local settingsCard = makeRowsCard(settingsPage, 2, 3)

controls.anims = addToggleRow(settingsCard, 1, "Плавные анимации", {
	value = true,
	onChanged = function(v)
		animsEnabled = v
	end,
}, false)

controls.showFps = addToggleRow(settingsCard, 2, "Показывать FPS", {
	value = true,
	onChanged = function(v)
		fpsChip.Visible = v
	end,
}, false)

local themeRow = make("Frame", {
	Parent = settingsCard,
	Size = UDim2.new(1, 0, 0, 64),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 3,
	ZIndex = 4,
})
makeText({
	Parent = themeRow,
	Position = UDim2.fromOffset(20, 0),
	Size = UDim2.new(1, -180, 1, 0),
	Text = "Тема оформления",
	Font = F.medium,
	TextSize = 14,
	ZIndex = 5,
})

local themePreview = make("Frame", {
	Parent = themeRow,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -118, 0.5, 0),
	Size = UDim2.fromOffset(26, 26),
	BackgroundColor3 = C.white,
	BorderSizePixel = 0,
	ZIndex = 6,
})
addCorner(themePreview, 999)
local themePreviewGrad = addAccentGradient(themePreview, 45)

createGhostButton(themeRow, {
	text = "Все темы",
	width = 86,
	height = 34,
	anchor = Vector2.new(1, 0.5),
	position = UDim2.new(1, -18, 0.5, 0),
	onClick = function()
		if callbacks.switchPage then
			callbacks.switchPage("themes")
		end
	end,
})

onAccent(function(p)
	themePreviewGrad.Color = themeGrade(p)
end)

addSectionLabel(settingsPage, "Сброс", 3)
local settingsResetCard = makeRowsCard(settingsPage, 4, 1)
addButtonRow(settingsResetCard, 1, "Сбросить все настройки", "Сбросить всё", 128, true, function()
	if callbacks.resetAll then
		callbacks.resetAll(true)
	end
end)

addSectionLabel(settingsPage, "О приложении", 5)
local aboutCard = addCard(settingsPage, 92, 6)

local aboutLogo = make("Frame", {
	Parent = aboutCard,
	Position = UDim2.fromOffset(18, 25),
	Size = UDim2.fromOffset(42, 42),
	BackgroundColor3 = C.white,
	BorderSizePixel = 0,
	ZIndex = 4,
})
addCorner(aboutLogo, 13)
local aboutLogoGrad = addAccentGradient(aboutLogo, 45)
makeText({
	Parent = aboutLogo,
	Size = UDim2.fromScale(1, 1),
	Text = "T",
	Font = F.black,
	TextSize = 20,
	TextColor3 = C.white,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 5,
})
makeText({
	Parent = aboutCard,
	Position = UDim2.fromOffset(74, 18),
	Size = UDim2.new(1, -150, 0, 22),
	Text = "TetoVibecode",
	Font = F.bold,
	TextSize = 15,
	ZIndex = 4,
})
makeText({
	Parent = aboutCard,
	Position = UDim2.fromOffset(74, 40),
	Size = UDim2.new(1, -90, 0, 16),
	Text = "Aimbot, ESP, шейдеры, скайбокс и конфиги на чистом Luau.",
	TextSize = 11,
	TextColor3 = C.muted,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 4,
})
makeText({
	Parent = aboutCard,
	Position = UDim2.fromOffset(74, 58),
	Size = UDim2.new(1, -90, 0, 16),
	Text = string.format("%d тем  •  Aimbot, ESP, шейдеры и скайбокс  •  Конфиги с экспортом", #THEMES),
	TextSize = 10,
	TextColor3 = C.faint,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 4,
})

local aboutBadge = make("Frame", {
	Parent = aboutCard,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -18, 0, 19),
	Size = UDim2.fromOffset(46, 20),
	BackgroundColor3 = C.input,
	BorderSizePixel = 0,
	ZIndex = 4,
})
addCorner(aboutBadge, 10)
addStroke(aboutBadge, C.white, 0.9, 1)
local aboutBadgeText = makeText({
	Parent = aboutBadge,
	Size = UDim2.fromScale(1, 1),
	Text = "v5.0",
	Font = F.bold,
	TextSize = 9,
	TextColor3 = palette.c2,
	TextXAlignment = Enum.TextXAlignment.Center,
	ZIndex = 5,
})
onAccent(function(p)
	aboutLogoGrad.Color = themeGrade(p)
	aboutBadgeText.TextColor3 = p.c2
end)

--------------------------------------------------------------------------------
-- КОНФИГИ: сохранение в файлы, экспорт/импорт кодом, встроенные пресеты
--------------------------------------------------------------------------------

-- Отдельная функция даёт блоку собственный бюджет регистров Luau
-- (в главном чанке лимит 200 локальных переменных)
local function setupConfigPage()
local CONFIG_KIND = "teto-config"
local CONFIG_VERSION = 1
local CONFIG_FOLDER = "TetoVibecode/configs"
local MAX_CONFIG_CODE_BYTES = 120000
local CONFIG_ROW_H = 58

-- Какие контролы попадают в конфиг (всё, кроме персонажа, освещения-дублей и т.п.)
local CONFIG_TOGGLE_KEYS = {
	"shadows", "fullbright",
	"espEnabled", "espPlayers", "espNpcs", "espNames", "espDistance", "espHealth",
	"espWalls", "espBoxes", "espBones", "espTracers",
	"bloom", "blur", "ccEnabled", "sunRays", "dof", "atmo", "grade",
	"fxScanlines", "fxShine", "fxVignette", "fxNeon",
	"cursorGlow", "bgAnim", "anims", "showFps",
}
local CONFIG_SLIDER_KEYS = {
	"clock", "brightness", "fog",
	"espRange", "espFill",
	"bloomPower", "bloomSize", "bloomThreshold", "blurSize",
	"ccSaturation", "ccContrast", "ccBrightness", "ccTintMix",
	"sunRaysPower", "sunRaysSpread", "dofFocus", "dofFar", "dofNear",
	"atmoDensity", "atmoOffset", "atmoGlare", "atmoHaze",
	"glow",
}

-- Цвета в конфиге хранятся обычными таблицами {r, g, b}, чтобы JSON-кодирование
-- работало без Color3
local function colorToTable(color)
	if typeof(color) ~= "Color3" then
		return nil
	end
	return { r = color.R, g = color.G, b = color.B }
end

local function tableToColor(t)
	if typeof(t) == "Color3" then
		return t
	end
	if type(t) ~= "table" then
		return nil
	end
	local r = tonumber(t.r or t.R or t[1])
	local g = tonumber(t.g or t.G or t[2])
	local b = tonumber(t.b or t.B or t[3])
	if not r or not g or not b or r ~= r or g ~= g or b ~= b then
		return nil
	end
	return Color3.new(math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1))
end

local function rgb(r, g, b)
	return { r = r / 255, g = g / 255, b = b / 255 }
end

local function clampNumber(value, minValue, maxValue, fallback)
	local n = tonumber(value)
	if not n or n ~= n or n == math.huge or n == -math.huge then
		return fallback
	end
	return math.clamp(n, minValue, maxValue)
end

local function utf8Truncate(s, maxChars)
	local len = utf8.len(s)
	if not len or len <= maxChars then
		return s
	end
	local cut = utf8.offset(s, maxChars + 1)
	if not cut then
		return s
	end
	return string.sub(s, 1, cut - 1)
end

local function sanitizeName(name)
	if type(name) ~= "string" then
		return "Мой конфиг"
	end
	local s = string.match(name, "^%s*(.-)%s*$") or ""
	s = string.gsub(s, "%c", " ")
	s = string.match(s, "^%s*(.-)%s*$") or ""
	if s == "" then
		s = "Мой конфиг"
	end
	return utf8Truncate(s, 40)
end

local function shortErr(e)
	local s = tostring(e or "ошибка")
	if #s > 96 then
		s = string.sub(s, 1, 96) .. "…"
	end
	return s
end

local function deepMerge(base, override)
	local out = {}
	for k, v in pairs(base or {}) do
		if type(v) == "table" then
			out[k] = deepMerge(v, {})
		else
			out[k] = v
		end
	end
	for k, v in pairs(override or {}) do
		if type(v) == "table" then
			if type(out[k]) == "table" then
				out[k] = deepMerge(out[k], v)
			else
				out[k] = deepMerge(v, {})
			end
		else
			out[k] = v
		end
	end
	return out
end

-- ============================================================================
-- ОПРЕДЕЛЕНИЕ ФАЙЛОВОГО API (writefile/readfile/… доступны не везде)
-- ============================================================================

local function pickGlobal(env, name)
	local value = nil
	if type(env) == "table" then
		local ok, res = pcall(function()
			return env[name]
		end)
		if ok then
			value = res
		end
	end
	if type(value) ~= "function" then
		local ok, res = pcall(function()
			return _G[name]
		end)
		if ok and type(res) == "function" then
			value = res
		end
	end
	return type(value) == "function" and value or nil
end

local fsApi = (function()
	local env = nil
	pcall(function()
		if type(getfenv) == "function" then
			env = getfenv(1)
		end
	end)
	if type(env) ~= "table" then
		pcall(function()
			env = getfenv(0)
		end)
	end
	return {
		writefile = pickGlobal(env, "writefile"),
		readfile = pickGlobal(env, "readfile"),
		isfile = pickGlobal(env, "isfile"),
		isfolder = pickGlobal(env, "isfolder"),
		listfiles = pickGlobal(env, "listfiles"),
		delfile = pickGlobal(env, "delfile"),
		makefolder = pickGlobal(env, "makefolder"),
		setclipboard = pickGlobal(env, "setclipboard"),
		getclipboard = pickGlobal(env, "getclipboard"),
	}
end)()

local fsAvailable = fsApi.writefile ~= nil
	and fsApi.readfile ~= nil
	and fsApi.isfile ~= nil
	and fsApi.listfiles ~= nil
	and fsApi.delfile ~= nil
	and fsApi.makefolder ~= nil

local function ensureConfigFolder()
	if not fsAvailable then
		return false
	end
	if fsApi.isfolder then
		local ok, exists = pcall(fsApi.isfolder, CONFIG_FOLDER)
		if ok and exists == true then
			return true
		end
	end
	pcall(fsApi.makefolder, CONFIG_FOLDER)
	if fsApi.isfolder then
		local ok, exists = pcall(fsApi.isfolder, CONFIG_FOLDER)
		if ok and exists == true then
			return true
		end
	else
		return true
	end
	-- Некоторые среды не создают вложенные папки за один вызов
	pcall(fsApi.makefolder, "TetoVibecode")
	pcall(fsApi.makefolder, CONFIG_FOLDER)
	if fsApi.isfolder then
		local ok, exists = pcall(fsApi.isfolder, CONFIG_FOLDER)
		if ok and exists == true then
			return true
		end
	else
		return true
	end
	return false
end

local function configFileExists(path)
	if not fsAvailable or not fsApi.isfile then
		return false
	end
	local ok, res = pcall(fsApi.isfile, path)
	return ok and res == true
end

local function readConfigFile(path)
	if not fsAvailable then
		return nil
	end
	local ok, res = pcall(fsApi.readfile, path)
	if ok and type(res) == "string" then
		return res
	end
	return nil
end

local function writeConfigFile(path, content)
	if not fsAvailable then
		return false, "Файловый API недоступен"
	end
	if not ensureConfigFolder() then
		return false, "Не удалось создать папку конфигов"
	end
	local ok, err = pcall(fsApi.writefile, path, content)
	if ok then
		return true
	end
	return false, shortErr(err)
end

local function deleteConfigFile(path)
	if not fsAvailable then
		return false
	end
	local ok = pcall(fsApi.delfile, path)
	return ok
end

local TRANSLIT = {
	["а"] = "a", ["б"] = "b", ["в"] = "v", ["г"] = "g", ["д"] = "d", ["е"] = "e", ["ё"] = "e",
	["ж"] = "zh", ["з"] = "z", ["и"] = "i", ["й"] = "y", ["к"] = "k", ["л"] = "l", ["м"] = "m",
	["н"] = "n", ["о"] = "o", ["п"] = "p", ["р"] = "r", ["с"] = "s", ["т"] = "t", ["у"] = "u",
	["ф"] = "f", ["х"] = "h", ["ц"] = "c", ["ч"] = "ch", ["ш"] = "sh", ["щ"] = "sch", ["ъ"] = "",
	["ы"] = "y", ["ь"] = "", ["э"] = "e", ["ю"] = "yu", ["я"] = "ya",
}

local function transliterate(str)
	local s = string.lower(tostring(str or ""))
	local parts = {}
	local ok = pcall(function()
		for _, code in utf8.codes(s) do
			local ch = utf8.char(code)
			parts[#parts + 1] = TRANSLIT[ch] or ch
		end
	end)
	if not ok then
		return "config"
	end
	local res = table.concat(parts)
	res = string.gsub(res, "[^%w]+", "_")
	res = string.gsub(res, "^_+", "")
	res = string.gsub(res, "_+$", "")
	if res == "" then
		res = "config"
	end
	if #res > 24 then
		res = string.sub(res, 1, 24)
	end
	return res
end

local function makeConfigFileName(name)
	local base = "cfg_" .. transliterate(name)
	local path = CONFIG_FOLDER .. "/" .. base .. ".json"
	if not configFileExists(path) then
		return path
	end
	for i = 1, 99 do
		local candidate = CONFIG_FOLDER .. "/" .. base .. "_" .. i .. ".json"
		if not configFileExists(candidate) then
			return candidate
		end
	end
	return CONFIG_FOLDER .. "/" .. base .. "_" .. tostring(os.time()) .. ".json"
end

-- ============================================================================
-- КОДИРОВАНИЕ / ДЕКОДИРОВАНИЕ КОНФИГА
-- ============================================================================

local function encodePayload(name, data)
	local payload = {
		kind = CONFIG_KIND,
		version = CONFIG_VERSION,
		name = sanitizeName(name),
		created = os.time(),
		data = data,
	}
	local ok, raw = pcall(function()
		return HttpService:JSONEncode(payload)
	end)
	if not ok then
		return nil, "Не удалось собрать JSON: " .. shortErr(raw)
	end
	if type(raw) ~= "string" or #raw > MAX_CONFIG_CODE_BYTES then
		return nil, "Конфиг получился слишком большим"
	end
	return raw
end

local function decodeConfig(raw)
	if type(raw) ~= "string" then
		return nil, nil, "Пустой код конфига"
	end
	local text = string.match(raw, "^%s*(.-)%s*$") or ""
	if text == "" then
		return nil, nil, "Пустой код конфига"
	end
	if #text > MAX_CONFIG_CODE_BYTES then
		return nil, nil, "Код конфига слишком большой"
	end
	-- Терпимо относимся к обёртке: берём от первой «{» до последней «}»
	local first = string.find(text, "{", 1, true)
	local last = nil
	for i = #text, 1, -1 do
		if string.sub(text, i, i) == "}" then
			last = i
			break
		end
	end
	if not first or not last or last < first then
		return nil, nil, "Это не похоже на код конфига (нет JSON-объекта)"
	end
	if first > 1 or last < #text then
		text = string.sub(text, first, last)
	end
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(text)
	end)
	if not ok or type(decoded) ~= "table" then
		return nil, nil, "Не удалось прочитать JSON конфига"
	end
	local payload = decoded
	if payload.kind ~= CONFIG_KIND then
		-- Допускаем «сырой» снимок настроек без шапки
		if payload.kind == nil and (type(payload.controls) == "table" or type(payload.skybox) == "table" or type(payload.aimbot) == "table" or type(payload.themeName) == "string") then
			payload = {
				kind = CONFIG_KIND,
				version = CONFIG_VERSION,
				name = sanitizeName(payload.name or "Импорт"),
				data = decoded,
			}
		else
			return nil, nil, "Неизвестный формат конфига (kind ≠ " .. CONFIG_KIND .. ")"
		end
	else
		local ver = tonumber(payload.version) or 1
		if ver > CONFIG_VERSION then
			return nil, nil, "Конфиг создан более новой версией TetoVibecode"
		end
		if type(payload.data) ~= "table" then
			return nil, nil, "В конфиге нет данных настроек"
		end
		payload.name = sanitizeName(payload.name)
	end
	return payload, payload.data, nil
end

-- ============================================================================
-- СОСТОЯНИЕ КОНФИГА: СНИМОК И ПРИМЕНЕНИЕ
-- ============================================================================

local function makeDefaultAimbotState()
	return {
		enabled = false, fovCircle = true, always = false, head = true, prediction = true,
		visibleOnly = false, teamCheck = true, npcs = true, sticky = true, nearest = false,
		priority = "fov", rage = false, throughWalls = false, quickSwitch = false,
		fov = DEFAULTS.aimFov, smooth = DEFAULTS.aimSmooth, range = DEFAULTS.aimRange,
		lead = DEFAULTS.aimLead, projectile = DEFAULTS.aimProjectile, pingComp = DEFAULTS.aimPingComp,
		hitbox = DEFAULTS.aimHitbox, reaction = DEFAULTS.aimReaction, jitter = DEFAULTS.aimJitter,
	}
end

-- Базовый снимок «как при первом запуске». Aimbot сюда не входит: встроенные
-- конфиги меняют только оформление, мир, шейдеры и интерфейс.
local function makeDefaultConfigState()
	return {
		themeName = THEMES[DEFAULTS.theme].name,
		theme = DEFAULTS.theme,
		controls = {
			clock = DEFAULTS.clock,
			brightness = DEFAULTS.brightness,
			fog = DEFAULTS.fog,
			shadows = DEFAULTS.shadows == true,
			fullbright = false,
			espEnabled = false, espPlayers = true, espNpcs = true, espNames = true,
			espDistance = true, espHealth = true, espWalls = true, espBoxes = true,
			espBones = true, espTracers = false,
			espRange = DEFAULTS.espRange, espFill = DEFAULTS.espFill,
			bloom = false, blur = false, ccEnabled = false, sunRays = false,
			dof = false, atmo = false, grade = false,
			bloomPower = DEFAULTS.bloomPower, bloomSize = DEFAULTS.bloomSize,
			bloomThreshold = DEFAULTS.bloomThreshold, blurSize = DEFAULTS.blurSize,
			ccSaturation = DEFAULTS.ccSaturation, ccContrast = DEFAULTS.ccContrast,
			ccBrightness = DEFAULTS.ccBrightness, ccTintMix = DEFAULTS.ccTintMix,
			sunRaysPower = DEFAULTS.sunRaysPower, sunRaysSpread = DEFAULTS.sunRaysSpread,
			dofFocus = DEFAULTS.dofFocus, dofFar = DEFAULTS.dofFar, dofNear = DEFAULTS.dofNear,
			atmoDensity = DEFAULTS.atmoDensity, atmoOffset = DEFAULTS.atmoOffset,
			atmoGlare = DEFAULTS.atmoGlare, atmoHaze = DEFAULTS.atmoHaze,
			fxScanlines = false, fxShine = true, fxVignette = true, fxNeon = true,
			glow = DEFAULTS.glow * 100, cursorGlow = true, bgAnim = true, anims = true, showFps = true,
		},
		shaderLook = {},
		skybox = {
			enabled = false, preset = "standard",
			textures = { "", "", "", "", "", "" },
			stars = 3000, celestial = true, rotation = 0, clouds = false,
			cloudCover = 0.55, cloudDensity = 0.45, cloudHue = 0, cloudSat = 0.08,
		},
	}
end

local function makeDefaultSkybox()
	return {
		enabled = false, preset = "standard",
		textures = { "", "", "", "", "", "" },
		stars = 3000, celestial = true, rotation = 0, clouds = false,
		cloudCover = 0.55, cloudDensity = 0.45, cloudHue = 0, cloudSat = 0.08,
	}
end

local BUILTIN_CONFIGS = {
	{
		id = "neon", name = "Киберпанк Неон", glyph = "⚡", hint = "неон + ночной город",
		overrides = {
			themeName = "Киберпанк",
			controls = {
				clock = 0.5, brightness = 2, fog = 1400,
				bloom = true, blur = false, ccEnabled = true, sunRays = true, dof = false, atmo = true, grade = false,
				bloomPower = 2.3, bloomSize = 36, bloomThreshold = 0.78, blurSize = 6,
				ccSaturation = 0.86, ccContrast = 0.2, ccBrightness = 0.03, ccTintMix = 0.3,
				sunRaysPower = 0.68, sunRaysSpread = 1.05,
				atmoDensity = 0.24, atmoOffset = 0.12, atmoGlare = 0.95, atmoHaze = 1.25,
				fxScanlines = true, fxShine = true, fxVignette = true, fxNeon = true,
				glow = 90,
			},
			shaderLook = {
				tint = rgb(190, 80, 255),
				atmoColor = rgb(120, 230, 255),
				atmoDecay = rgb(70, 20, 125),
			},
			skybox = {
				enabled = true, preset = "starry",
				stars = 6000, celestial = true, rotation = 0, clouds = false,
				cloudCover = 0.55, cloudDensity = 0.45, cloudHue = 0, cloudSat = 0.08,
			},
		},
	},
	{
		id = "sakura", name = "Сакура · Сон", glyph = "✿", hint = "мягкий розовый сон",
		overrides = {
			themeName = "Сакура",
			controls = {
				clock = 17.5, brightness = 2.2, fog = 1800,
				bloom = true, blur = true, ccEnabled = true, sunRays = true, dof = true, atmo = true, grade = false,
				bloomPower = 1.9, bloomSize = 44, bloomThreshold = 0.94, blurSize = 3,
				ccSaturation = 0.52, ccContrast = 0.05, ccBrightness = 0.04, ccTintMix = 0.24,
				sunRaysPower = 0.36, sunRaysSpread = 1.2,
				dofFocus = 46, dofFar = 0.86, dofNear = 0.26,
				atmoDensity = 0.42, atmoOffset = 0.22, atmoGlare = 0.7, atmoHaze = 1.1,
				fxScanlines = false, fxShine = true, fxVignette = true, fxNeon = true,
				glow = 80,
			},
			shaderLook = {
				tint = rgb(255, 170, 215),
				atmoColor = rgb(255, 225, 240),
				atmoDecay = rgb(110, 80, 140),
			},
			skybox = {
				enabled = true, preset = "sunset",
				stars = 2200, celestial = true, rotation = 0, clouds = true,
				cloudCover = 0.48, cloudDensity = 0.42, cloudHue = 330, cloudSat = 0.3,
			},
		},
	},
	{
		id = "aurora", name = "Аврора", glyph = "✧", hint = "сияние ночного неба",
		overrides = {
			themeName = "Аврора",
			controls = {
				clock = 0.2, brightness = 2, fog = 2000,
				bloom = true, blur = false, ccEnabled = true, sunRays = true, dof = false, atmo = true, grade = false,
				bloomPower = 1.95, bloomSize = 32, bloomThreshold = 0.82, blurSize = 6,
				ccSaturation = 0.68, ccContrast = 0.12, ccBrightness = 0.01, ccTintMix = 0.3,
				sunRaysPower = 0.46, sunRaysSpread = 1.0,
				atmoDensity = 0.3, atmoOffset = 0.16, atmoGlare = 0.85, atmoHaze = 1.65,
				fxScanlines = false, fxShine = true, fxVignette = true, fxNeon = true,
				glow = 95,
			},
			shaderLook = {
				tint = rgb(90, 230, 200),
				atmoColor = rgb(150, 245, 215),
				atmoDecay = rgb(60, 40, 130),
			},
			skybox = {
				enabled = true, preset = "cosmos",
				stars = 8000, celestial = true, rotation = 15, clouds = true,
				cloudCover = 0.38, cloudDensity = 0.34, cloudHue = 150, cloudSat = 0.34,
			},
		},
	},
	{
		id = "sunset", name = "Тёплый Закат", glyph = "◒", hint = "золотой час",
		overrides = {
			themeName = "Закат",
			controls = {
				clock = 18, brightness = 2.3, fog = 1500,
				bloom = true, blur = false, ccEnabled = true, sunRays = true, dof = false, atmo = true, grade = false,
				bloomPower = 1.65, bloomSize = 28, bloomThreshold = 0.9, blurSize = 6,
				ccSaturation = 0.68, ccContrast = 0.13, ccBrightness = 0.01, ccTintMix = 0.28,
				sunRaysPower = 0.58, sunRaysSpread = 1.15,
				atmoDensity = 0.3, atmoOffset = 0.2, atmoGlare = 0.75, atmoHaze = 1.35,
				fxScanlines = false, fxShine = true, fxVignette = true, fxNeon = true,
				glow = 75,
			},
			shaderLook = {
				tint = rgb(255, 150, 90),
				atmoColor = rgb(255, 200, 150),
				atmoDecay = rgb(150, 60, 90),
			},
			skybox = {
				enabled = true, preset = "sunset",
				stars = 2200, celestial = true, rotation = 0, clouds = true,
				cloudCover = 0.48, cloudDensity = 0.42, cloudHue = 18, cloudSat = 0.34,
			},
		},
	},
	{
		id = "frost", name = "Ледяной Кристалл", glyph = "❄", hint = "чистый холод",
		overrides = {
			themeName = "Лёд",
			controls = {
				clock = 12.5, brightness = 2.2, fog = 1600,
				bloom = true, blur = false, ccEnabled = true, sunRays = false, dof = true, atmo = true, grade = false,
				bloomPower = 1.5, bloomSize = 26, bloomThreshold = 0.88, blurSize = 4,
				ccSaturation = 0.62, ccContrast = 0.16, ccBrightness = 0.0, ccTintMix = 0.22,
				dofFocus = 85, dofFar = 0.55, dofNear = 0.1,
				atmoDensity = 0.28, atmoOffset = 0.12, atmoGlare = 0.5, atmoHaze = 0.8,
				fxScanlines = false, fxShine = true, fxVignette = true, fxNeon = true,
				glow = 70,
			},
			shaderLook = {
				tint = rgb(140, 205, 255),
				atmoColor = rgb(205, 235, 255),
				atmoDecay = rgb(70, 100, 150),
			},
			skybox = {
				enabled = true, preset = "frost",
				stars = 4800, celestial = true, rotation = 0, clouds = true,
				cloudCover = 0.4, cloudDensity = 0.35, cloudHue = 195, cloudSat = 0.22,
			},
		},
	},
}

local builtinEntries = {}
for i, def in ipairs(BUILTIN_CONFIGS) do
	builtinEntries[i] = {
		id = "builtin:" .. def.id,
		builtin = true,
		name = def.name,
		glyph = def.glyph,
		info = "Встроенный · " .. def.hint,
		data = deepMerge(makeDefaultConfigState(), def.overrides),
	}
end

local configEntries = {}
local configSerial = 0
local configActiveId = nil

local function snapshotAimbot()
	if callbacks.getAimbotState then
		local ok, s = pcall(callbacks.getAimbotState)
		if ok and type(s) == "table" then
			return s
		end
	end
	return makeDefaultAimbotState()
end

local function captureConfigState()
	local state = {
		themeName = THEMES[themeIndex] and THEMES[themeIndex].name or THEMES[1].name,
		theme = themeIndex,
		controls = {},
		shaderLook = {},
		skybox = {},
	}
	if callbacks.detectShaderPreset then
		local ok, presetId = pcall(callbacks.detectShaderPreset)
		if ok and type(presetId) == "string" then
			state.shaderPreset = presetId
		end
	end
	for _, key in ipairs(CONFIG_TOGGLE_KEYS) do
		local ctrl = controls[key]
		if ctrl and type(ctrl.value) == "boolean" then
			state.controls[key] = ctrl.value
		end
	end
	for _, key in ipairs(CONFIG_SLIDER_KEYS) do
		local ctrl = controls[key]
		if ctrl and type(ctrl.value) == "number" then
			state.controls[key] = ctrl.value
		end
	end
	local tint = colorToTable(shaderLook.tint)
	local atmoColor = colorToTable(shaderLook.atmoColor)
	local atmoDecay = colorToTable(shaderLook.atmoDecay)
	if tint then
		state.shaderLook.tint = tint
	end
	if atmoColor then
		state.shaderLook.atmoColor = atmoColor
	end
	if atmoDecay then
		state.shaderLook.atmoDecay = atmoDecay
	end
	local sky = state.skybox
	sky.enabled = skybox.enabled == true
	sky.preset = tostring(skybox.preset or "standard")
	sky.textures = {}
	for i = 1, 6 do
		sky.textures[i] = tostring(skybox.textures[i] or "")
	end
	sky.stars = skybox.stars
	sky.celestial = skybox.celestial == true
	sky.rotation = skybox.rotation
	sky.clouds = skybox.clouds == true
	sky.cloudCover = skybox.cloudCover
	sky.cloudDensity = skybox.cloudDensity
	sky.cloudHue = skybox.cloudHue
	sky.cloudSat = skybox.cloudSat
	state.aimbot = snapshotAimbot()
	return state
end

local function isValidSkyPreset(presetId)
	for _, def in ipairs(SKY_PRESETS) do
		if def.id == presetId then
			return true
		end
	end
	return false
end

local function findThemeIndexByName(state)
	local name = state.themeName
	if type(name) == "string" then
		local want = string.lower(string.match(name, "^%s*(.-)%s*$") or name)
		for i, T in ipairs(THEMES) do
			if string.lower(T.name) == want then
				return i
			end
		end
	end
	local idx = tonumber(state.theme)
	if idx and idx == idx then
		idx = math.floor(idx)
		if THEMES[idx] then
			return idx
		end
	end
	return nil
end

local function applyConfigState(state)
	if type(state) ~= "table" then
		return false, "Некорректные данные конфига"
	end
	local cs = type(state.controls) == "table" and state.controls or {}

	-- 1. Тема оформления (сначала, чтобы шейдеры и интерфейс красились уже под неё)
	local tIdx = findThemeIndexByName(state)
	if tIdx and callbacks.applyTheme then
		callbacks.applyTheme(tIdx, false)
	end

	-- 2. Переключатели (не-тихий Set сам обновляет состояние через onChanged)
	for _, key in ipairs(CONFIG_TOGGLE_KEYS) do
		local ctrl = controls[key]
		if ctrl and type(cs[key]) == "boolean" then
			ctrl:Set(cs[key], false)
		end
	end

	-- 3. Слайдеры: валидация, выравнивание по шагу и ограничение диапазона
	for _, key in ipairs(CONFIG_SLIDER_KEYS) do
		local ctrl = controls[key]
		local v = tonumber(cs[key])
		if ctrl and v and v == v and v ~= math.huge and v ~= -math.huge then
			local step = ctrl.step or 0
			if step > 0 then
				v = math.floor(v / step + 0.5) * step
			end
			v = math.clamp(v, ctrl.min, ctrl.max)
			ctrl:Set(v, false)
		end
	end

	-- 4. Цветовой лок шейдеров: из конфига или от активной темы
	local look = type(state.shaderLook) == "table" and state.shaderLook or nil
	shaderLook.tint = look and tableToColor(look.tint) or nil
	shaderLook.atmoColor = look and tableToColor(look.atmoColor) or nil
	shaderLook.atmoDecay = look and tableToColor(look.atmoDecay) or nil
	applyShaders()
	applyInterfaceFx()
	applyLighting()

	-- 5. Скайбокс
	local sky = type(state.skybox) == "table" and state.skybox or nil
	if sky then
		skybox.enabled = sky.enabled == true
		local preset = type(sky.preset) == "string" and sky.preset or "standard"
		skybox.preset = isValidSkyPreset(preset) and preset or "custom"
		local tex = type(sky.textures) == "table" and sky.textures or {}
		for i = 1, 6 do
			local s = type(tex[i]) == "string" and tex[i] or ""
			s = string.gsub(s, "%s+", "")
			if #s > 200 then
				s = string.sub(s, 1, 200)
			end
			skybox.textures[i] = s
		end
		skybox.stars = clampNumber(sky.stars, 0, 8000, 3000)
		skybox.celestial = sky.celestial ~= false
		skybox.rotation = clampNumber(sky.rotation, 0, 360, 0)
		skybox.clouds = sky.clouds == true
		skybox.cloudCover = clampNumber(sky.cloudCover, 0, 1, 0.55)
		skybox.cloudDensity = clampNumber(sky.cloudDensity, 0, 1, 0.45)
		skybox.cloudHue = clampNumber(sky.cloudHue, 0, 360, 0)
		skybox.cloudSat = clampNumber(sky.cloudSat, 0, 1, 0.08)
		if callbacks.syncSkyboxControls then
			callbacks.syncSkyboxControls()
		end
		if callbacks.refreshSkyPresetCards then
			callbacks.refreshSkyPresetCards()
		end
		if callbacks.applySkybox then
			callbacks.applySkybox()
		end
	end

	-- 6. Aimbot (встроенные конфиги его не содержат и не трогают)
	if type(state.aimbot) == "table" and callbacks.applyAimbotState then
		callbacks.applyAimbotState(state.aimbot)
	end

	if callbacks.syncShaderPresets then
		callbacks.syncShaderPresets()
	end
	if callbacks.syncAimbotPresets then
		callbacks.syncAimbotPresets()
	end
	return true
end

-- ============================================================================
-- СТРАНИЦА «КОНФИГИ» (интерфейс)
-- ============================================================================

-- Форвард-объявления операций: на них ссылаются кнопки интерфейса
local refreshConfigList = nil
local refreshBuiltinCards = nil
local loadConfigEntry = nil
local exportConfigEntry = nil
local deleteConfigEntry = nil
local saveCurrentConfig = nil

local configsPage = pageObjects.configs.body
local builtinCards = {}
local configListCard = nil
local configNameBox = nil
local configCodeBox = nil

-- Встроенные конфиги: 5 карточек в сетке 2 колонки
addSectionLabel(configsPage, "Встроенные конфиги", 1)
local builtinCols = 2
local BUILTIN_CARD_W = (CARD_W - 10) / 2
local builtinRows = math.ceil(#builtinEntries / builtinCols)
local builtinGrid = make("Frame", {
	Parent = configsPage,
	Size = UDim2.new(0, CARD_W, 0, builtinRows * 72 - 8),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	LayoutOrder = 2,
	ZIndex = 3,
})
do
	for i, entry in ipairs(builtinEntries) do
		local col = (i - 1) % builtinCols
		local row = math.floor((i - 1) / builtinCols)
		local btn = makeButton({
			Name = "BuiltinConfig_" .. i,
			Parent = builtinGrid,
			Position = UDim2.fromOffset(col * (BUILTIN_CARD_W + 10), row * 72),
			Size = UDim2.fromOffset(BUILTIN_CARD_W, 64),
			BackgroundColor3 = C.card,
			BackgroundTransparency = 0.02,
			ZIndex = 4,
		})
		addCorner(btn, 14)
		addSurfaceGradient(btn, "cardTop", "cardBottom", 45, nil, "c2")
		local stroke = addStroke(btn, C.white, 0.93, 1)
		local cardScale = make("UIScale", { Scale = 1, Parent = btn })

		local tile = make("Frame", {
			Parent = btn,
			Position = UDim2.fromOffset(10, 17),
			Size = UDim2.fromOffset(30, 30),
			BackgroundColor3 = C.input,
			BorderSizePixel = 0,
			ZIndex = 5,
		})
		addCorner(tile, 9)
		local glyph = makeText({
			Parent = tile,
			Size = UDim2.fromScale(1, 1),
			Text = entry.glyph,
			Font = F.bold,
			TextSize = 13,
			TextColor3 = C.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 6,
		})
		makeText({
			Parent = btn,
			Position = UDim2.fromOffset(50, 12),
			Size = UDim2.new(1, -60, 0, 20),
			Text = entry.name,
			Font = F.bold,
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		})
		local hint = makeText({
			Parent = btn,
			Position = UDim2.fromOffset(50, 32),
			Size = UDim2.new(1, -60, 0, 16),
			Text = entry.info,
			TextSize = 10,
			TextColor3 = C.muted,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		})

		local card = { id = entry.id, active = false }
		function card:SetActive(active)
			self.active = active == true
			if self.active then
				stroke.Color = palette.c2
				stroke.Transparency = 0.2
				tile.BackgroundColor3 = palette.c1
				tile.BackgroundTransparency = 0.78
				glyph.TextColor3 = palette.c2
				hint.TextColor3 = C.text
			else
				stroke.Color = C.white
				stroke.Transparency = 0.93
				tile.BackgroundColor3 = C.input
				tile.BackgroundTransparency = 0
				glyph.TextColor3 = C.muted
				hint.TextColor3 = C.muted
			end
		end

		btn.MouseEnter:Connect(function()
			tween(cardScale, 0.18, { Scale = 1.03 }, Enum.EasingStyle.Back)
			if not card.active then
				tween(stroke, 0.16, { Color = palette.c2, Transparency = 0.4 })
				glyph.TextColor3 = palette.c2
			end
		end)
		btn.MouseLeave:Connect(function()
			tween(cardScale, 0.18, { Scale = 1 })
			if not card.active then
				tween(stroke, 0.16, { Color = C.white, Transparency = 0.93 })
				glyph.TextColor3 = C.muted
			end
		end)
		btn.Activated:Connect(function()
			if loadConfigEntry then
				loadConfigEntry(entry)
			end
		end)
		bindPressFeedback(btn, cardScale, function()
			return card.active and 1.03 or 1
		end)
		builtinCards[#builtinCards + 1] = card
	end
end

-- Мои конфиги: динамический список
addSectionLabel(configsPage, "Мои конфиги", 3)
configListCard = addCard(configsPage, 58, 4)

-- Сохранение текущих настроек
addSectionLabel(configsPage, "Сохранить текущие настройки", 5)
do
	local saveCard = addCard(configsPage, 120, 6)
	makeText({
		Parent = saveCard,
		Position = UDim2.fromOffset(18, 12),
		Size = UDim2.new(1, -36, 0, 16),
		Text = "Название конфига",
		Font = F.bold,
		TextSize = 10,
		TextColor3 = C.muted,
		ZIndex = 5,
	})
	configNameBox = createTextBox(saveCard, {
		name = "ConfigName",
		position = UDim2.fromOffset(18, 32),
		width = 330,
		height = 38,
		placeholder = "Например: Мой неон",
		textSize = 12,
	})
	createAccentButton(saveCard, {
		text = "Сохранить конфиг",
		width = 210,
		height = 38,
		position = UDim2.fromOffset(360, 32),
		onClick = function()
			if saveCurrentConfig then
				saveCurrentConfig()
			end
		end,
	})
	makeText({
		Parent = saveCard,
		Position = UDim2.fromOffset(18, 84),
		Size = UDim2.new(1, -36, 0, 28),
		Text = "Сохраняет тему, освещение, ESP, шейдеры, эффекты интерфейса, скайбокс и настройки Aimbot.",
		TextSize = 10,
		TextColor3 = C.faint,
		TextWrapped = true,
		ZIndex = 5,
	})
end

-- Импорт и экспорт кодом
addSectionLabel(configsPage, "Импорт и экспорт", 7)
do
	local ioCard = addCard(configsPage, 264, 8)
	makeText({
		Parent = ioCard,
		Position = UDim2.fromOffset(18, 12),
		Size = UDim2.new(1, -36, 0, 16),
		Text = "Код конфига (JSON) — скопируйте и передайте другому человеку",
		Font = F.bold,
		TextSize = 10,
		TextColor3 = C.muted,
		ZIndex = 5,
	})
	configCodeBox = createTextBox(ioCard, {
		name = "ConfigCode",
		position = UDim2.fromOffset(18, 34),
		width = 570,
		height = 130,
		multiLine = true,
		font = Enum.Font.Code,
		placeholder = "Вставьте сюда код конфига и нажмите «Загрузить из кода»…",
		textSize = 10,
		radius = 12,
	})
	createGhostButton(ioCard, {
		text = "Экспорт текущих",
		width = 140,
		height = 34,
		position = UDim2.fromOffset(18, 176),
		onClick = function()
			local typed = configNameBox and configNameBox:Get() or ""
			local name = sanitizeName(typed)
			if string.match(typed or "", "^%s*$") then
				name = "Текущие настройки"
			end
			local raw, err = encodePayload(name, captureConfigState())
			if not raw then
				notify("Конфиги", tostring(err or "Не удалось получить код"), "error", 2.6)
				return
			end
			configCodeBox:Set(raw)
			local copied = false
			if fsApi.setclipboard then
				copied = pcall(fsApi.setclipboard, raw)
			end
			if copied then
				notify("Конфиги", "Код текущих настроек скопирован в буфер и поле выше", "success", 2.8)
			else
				notify("Конфиги", "Код текущих настроек помещён в поле выше", "success", 2.8)
			end
		end,
	})
	createAccentButton(ioCard, {
		text = "Загрузить из кода",
		width = 150,
		height = 34,
		position = UDim2.fromOffset(168, 176),
		onClick = function()
			local raw = configCodeBox:Get()
			local payload, data, err = decodeConfig(raw)
			if not payload or not data then
				notify("Конфиги", tostring(err or "Не удалось прочитать код"), "error", 2.8)
				return
			end
			local ok, applyErr = applyConfigState(data)
			if not ok then
				notify("Конфиги", tostring(applyErr or "Не удалось применить конфиг"), "error", 2.8)
				return
			end
			-- Импортированный конфиг кладём в сессионный список (или обновляем по имени)
			local entry = nil
			for _, e in ipairs(configEntries) do
				if e.session and e.name == payload.name then
					entry = e
					break
				end
			end
			if entry then
				entry.data = data
				entry.info = "Сессия · импорт"
			else
				configSerial = configSerial + 1
				entry = {
					id = "session:" .. tostring(configSerial),
					session = true,
					builtin = false,
					name = payload.name,
					data = data,
					info = "Сессия · импорт",
				}
				configEntries[#configEntries + 1] = entry
			end
			configActiveId = entry.id
			if refreshConfigList then
				refreshConfigList(false)
			end
			notify("Конфиги", "Конфиг «" .. payload.name .. "» импортирован и применён", "success", 3.0)
		end,
	})
	if fsApi.getclipboard then
		createGhostButton(ioCard, {
			text = "Из буфера",
			width = 120,
			height = 34,
			position = UDim2.fromOffset(328, 176),
			onClick = function()
				local ok, text = pcall(fsApi.getclipboard)
				if not ok or type(text) ~= "string" then
					notify("Конфиги", "Не удалось прочитать буфер обмена", "error", 2.4)
					return
				end
				configCodeBox:Set(text)
				if string.find(text, "{", 1, true) then
					notify("Конфиги", "Код вставлен — нажмите «Загрузить из кода»", "info", 2.4)
				else
					notify("Конфиги", "В буфере обмена нет кода конфига", "info", 2.4)
				end
			end,
		})
		createGhostButton(ioCard, {
			text = "Очистить",
			width = 110,
			height = 34,
			position = UDim2.fromOffset(458, 176),
			onClick = function()
				configCodeBox:Set("")
			end,
		})
	else
		createGhostButton(ioCard, {
			text = "Очистить поле",
			width = 130,
			height = 34,
			position = UDim2.fromOffset(328, 176),
			onClick = function()
				configCodeBox:Set("")
			end,
		})
	end
	local hintText
	if fsAvailable then
		hintText = "Файлы: " .. CONFIG_FOLDER .. " — сохранённые конфиги появляются в списке выше."
	else
		hintText = "Файловый API недоступен (обычный Roblox Studio) — конфиги живут до перезапуска. Обмен настройками работает через код JSON."
	end
	if fsApi.setclipboard then
		hintText = hintText .. " Кнопки «Экспорт» и «Код» копируют JSON в буфер обмена."
	else
		hintText = hintText .. " Чтобы скопировать код, выделите его в поле выше и нажмите Ctrl+C."
	end
	makeText({
		Parent = ioCard,
		Position = UDim2.fromOffset(18, 220),
		Size = UDim2.new(1, -36, 0, 34),
		Text = hintText,
		TextSize = 10,
		TextColor3 = C.faint,
		TextWrapped = true,
		ZIndex = 5,
	})
end

-- ============================================================================
-- ОПЕРАЦИИ СОХРАНЕНИЯ, ЗАГРУЗКИ, ЭКСПОРТА
-- ============================================================================

local function scanConfigFiles()
	for i = #configEntries, 1, -1 do
		if configEntries[i].file then
			table.remove(configEntries, i)
		end
	end
	if not fsAvailable then
		return
	end
	ensureConfigFolder()
	local ok, files = pcall(fsApi.listfiles, CONFIG_FOLDER)
	if not ok or type(files) ~= "table" then
		return
	end
	local added = {}
	for _, item in ipairs(files) do
		if type(item) == "string" then
			local path = item
			if not string.find(path, "/", 1, true) and not string.find(path, "\\", 1, true) then
				path = CONFIG_FOLDER .. "/" .. path
			end
			path = string.gsub(path, "\\", "/")
			if string.sub(path, -5) == ".json" and not added[path] and configFileExists(path) then
				added[path] = true
				local entry = {
					id = "file:" .. path,
					file = path,
					builtin = false,
					name = "Конфиг",
					info = "Файл",
					data = nil,
				}
				local raw = readConfigFile(path)
				if raw then
					local payload, data, err = decodeConfig(raw)
					if payload and data then
						entry.name = payload.name
						entry.data = data
						entry.info = string.format("Файл · %.1f КБ", #raw / 1024)
					else
						entry.name = "Повреждённый файл"
						entry.info = "Файл · " .. shortErr(err or "ошибка чтения")
						entry.broken = true
					end
				else
					entry.name = "Недоступный файл"
					entry.info = "Файл не читается"
					entry.broken = true
				end
				configEntries[#configEntries + 1] = entry
			end
		end
	end
end

refreshBuiltinCards = function()
	for _, card in ipairs(builtinCards) do
		card:SetActive(configActiveId == card.id)
	end
end

refreshConfigList = function(doScan)
	if doScan ~= false then
		scanConfigFiles()
	end
	for _, child in ipairs(configListCard:GetChildren()) do
		if child:IsA("GuiObject") and string.sub(child.Name, 1, 6) == "CfgRow" then
			child:Destroy()
		end
	end
	local n = #configEntries
	if n == 0 then
		makeText({
			Name = "CfgRowEmpty",
			Parent = configListCard,
			Position = UDim2.fromOffset(18, 20),
			Size = UDim2.new(1, -36, 0, 18),
			Text = "Пока пусто — сохраните текущие настройки или импортируйте код ниже.",
			TextSize = 11,
			TextColor3 = C.muted,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		})
		configListCard.Size = UDim2.new(0, CARD_W, 0, 58)
		refreshBuiltinCards()
		return
	end
	configListCard.Size = UDim2.new(0, CARD_W, 0, 12 + n * CONFIG_ROW_H)
	for i, entry in ipairs(configEntries) do
		local active = configActiveId == entry.id
		local row = make("Frame", {
			Name = "CfgRow" .. i,
			Parent = configListCard,
			Position = UDim2.fromOffset(12, 8 + (i - 1) * CONFIG_ROW_H),
			Size = UDim2.new(1, -24, 0, CONFIG_ROW_H - 4),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 4,
		})
		if active then
			local bar = make("Frame", {
				Parent = row,
				Position = UDim2.fromOffset(0, 9),
				Size = UDim2.fromOffset(3, 36),
				BackgroundColor3 = palette.c2,
				BorderSizePixel = 0,
				ZIndex = 5,
			})
			addCorner(bar, 2)
			addAccentGradient(bar, 90)
		end
		local nameLabel = makeText({
			Parent = row,
			Position = UDim2.fromOffset(14, 7),
			Size = UDim2.new(1, -250, 0, 18),
			Text = entry.name,
			Font = F.bold,
			TextSize = 13,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		})
		if active then
			nameLabel.TextColor3 = palette.c2
		end
		makeText({
			Parent = row,
			Position = UDim2.fromOffset(14, 28),
			Size = UDim2.new(1, -250, 0, 16),
			Text = (active and "Активен · " or "") .. (entry.info or ""),
			TextSize = 10,
			TextColor3 = active and C.text or C.muted,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
		})
		if i < n then
			make("Frame", {
				Parent = row,
				Position = UDim2.new(0, 8, 1, 0),
				Size = UDim2.new(1, -16, 0, 1),
				BackgroundColor3 = C.white,
				BackgroundTransparency = 0.94,
				BorderSizePixel = 0,
				ZIndex = 4,
			})
		end
		createGhostButton(row, {
			text = "Удалить",
			width = 68,
			height = 30,
			textSize = 11,
			danger = true,
			anchor = Vector2.new(1, 0.5),
			position = UDim2.new(1, -6, 0.5, 0),
			onClick = function()
				if deleteConfigEntry then
					deleteConfigEntry(entry)
				end
			end,
		})
		createGhostButton(row, {
			text = "Код",
			width = 52,
			height = 30,
			textSize = 11,
			anchor = Vector2.new(1, 0.5),
			position = UDim2.new(1, -80, 0.5, 0),
			onClick = function()
				if exportConfigEntry then
					exportConfigEntry(entry)
				end
			end,
		})
		createGhostButton(row, {
			text = "Загрузить",
			width = 84,
			height = 30,
			textSize = 11,
			anchor = Vector2.new(1, 0.5),
			position = UDim2.new(1, -138, 0.5, 0),
			onClick = function()
				if loadConfigEntry then
					loadConfigEntry(entry)
				end
			end,
		})
	end
	refreshBuiltinCards()
end

deleteConfigEntry = function(entry)
	if not entry or entry.builtin then
		return
	end
	if entry.file then
		if not deleteConfigFile(entry.file) then
			notify("Конфиги", "Не удалось удалить файл конфига", "error", 2.4)
			return
		end
	end
	for i = #configEntries, 1, -1 do
		local e = configEntries[i]
		if e == entry or (entry.id and e.id == entry.id) or (entry.file and e.file == entry.file) then
			table.remove(configEntries, i)
		end
	end
	if configActiveId == entry.id then
		configActiveId = nil
	end
	refreshConfigList(false)
	notify("Конфиги", "Конфиг «" .. tostring(entry.name) .. "» удалён", "info", 2.2)
end

loadConfigEntry = function(entry)
	if not entry then
		return
	end
	local data = entry.data
	if type(data) ~= "table" and entry.file then
		local raw = readConfigFile(entry.file)
		local payload, decoded, err = decodeConfig(raw)
		if payload and decoded then
			data = decoded
			entry.data = decoded
			entry.name = payload.name
			entry.info = string.format("Файл · %.1f КБ", #raw / 1024)
			entry.broken = nil
		else
			notify("Конфиги", "Не удалось прочитать файл: " .. tostring(err or "ошибка"), "error", 2.8)
			return
		end
	end
	if type(data) ~= "table" then
		notify("Конфиги", "В конфиге нет данных настроек", "error", 2.4)
		return
	end
	local ok, err = applyConfigState(data)
	if not ok then
		notify("Конфиги", tostring(err or "Не удалось применить конфиг"), "error", 2.8)
		return
	end
	configActiveId = entry.id
	refreshConfigList(false)
	notify("Конфиги", "Загружен конфиг «" .. tostring(entry.name) .. "»", "success", 2.8)
end

exportConfigEntry = function(entry)
	if not entry then
		return
	end
	local raw, err = nil, nil
	if entry.file and type(entry.data) ~= "table" then
		raw = readConfigFile(entry.file)
		if not raw then
			err = "Файл не читается"
		elseif #raw > MAX_CONFIG_CODE_BYTES then
			raw = nil
			err = "Код конфига слишком большой"
		end
	elseif type(entry.data) == "table" then
		raw, err = encodePayload(entry.name, entry.data)
	else
		err = "Нет данных конфига"
	end
	if not raw then
		notify("Конфиги", tostring(err or "Не удалось получить код"), "error", 2.6)
		return
	end
	configCodeBox:Set(raw)
	local copied = false
	if fsApi.setclipboard then
		copied = pcall(fsApi.setclipboard, raw)
	end
	if copied then
		notify("Конфиги", "Код «" .. tostring(entry.name) .. "» скопирован в буфер и поле экспорта", "success", 2.8)
	else
		notify("Конфиги", "Код «" .. tostring(entry.name) .. "» помещён в поле импорта/экспорта", "success", 2.8)
	end
end

saveCurrentConfig = function()
	local name = sanitizeName(configNameBox:Get())
	local state = captureConfigState()
	local raw, err = encodePayload(name, state)
	if not raw then
		notify("Конфиги", tostring(err or "Не удалось собрать конфиг"), "error", 2.6)
		return
	end
	if fsAvailable then
		local path = makeConfigFileName(name)
		local ok, writeErr = writeConfigFile(path, raw)
		if ok then
			for i = #configEntries, 1, -1 do
				if configEntries[i].file == path then
					table.remove(configEntries, i)
				end
			end
			local entry = {
				id = "file:" .. path,
				file = path,
				builtin = false,
				name = name,
				info = string.format("Файл · %.1f КБ", #raw / 1024),
				data = state,
			}
			configEntries[#configEntries + 1] = entry
			configActiveId = entry.id
			configNameBox:Set("")
			refreshConfigList(false)
			notify("Конфиги", "Сохранено в файл: " .. path, "success", 3.0)
			return
		end
		-- Не получилось записать файл — падаем в сессионное сохранение
		err = writeErr
	end
	local entry = nil
	for _, e in ipairs(configEntries) do
		if e.session and e.name == name then
			entry = e
			break
		end
	end
	if entry then
		entry.data = state
		entry.info = "Сессия · обновлён"
	else
		configSerial = configSerial + 1
		entry = {
			id = "session:" .. tostring(configSerial),
			session = true,
			builtin = false,
			name = name,
			data = state,
			info = "Сессия",
		}
		configEntries[#configEntries + 1] = entry
	end
	configActiveId = entry.id
	configNameBox:Set("")
	refreshConfigList(false)
	if fsAvailable then
		notify("Конфиги", "Файл не записан (" .. tostring(err) .. ") — конфиг сохранён в сессии", "info", 3.0)
	else
		notify("Конфиги", "Сохранено в сессию: «" .. name .. "»", "success", 2.6)
	end
end

callbacks.clearConfigActive = function()
	configActiveId = nil
	if refreshConfigList then
		refreshConfigList(false)
	end
end

onAccent(function()
	for _, card in ipairs(builtinCards) do
		card:SetActive(card.active)
	end
	if refreshConfigList then
		refreshConfigList(false)
	end
end)

refreshConfigList(true)
end

setupConfigPage()

--------------------------------------------------------------------------------
-- СМЕНА ТЕМЫ, ВСПЫШКА И СБРОС
--------------------------------------------------------------------------------

applyThemeVisuals = function(T, index, silent)
	themePulse = 1
	if silent then
		themeFlash.BackgroundTransparency = 1
		return
	end
	themeFlash.BackgroundColor3 = T.c1
	themeFlash.BackgroundTransparency = 0.88
	haloB.Size = UDim2.new(1, 100, 1, 96)
	haloB.BackgroundTransparency = 0.8
	if animsEnabled then
		TweenService:Create(
			themeFlash,
			TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundTransparency = 1 }
		):Play()
		TweenService:Create(
			haloB,
			TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Size = UDim2.new(1, 82, 1, 78) }
		):Play()
		popScale.Scale = 1.012
		TweenService:Create(
			popScale,
			TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = 1 }
		):Play()
	else
		themeFlash.BackgroundTransparency = 1
		haloB.Size = UDim2.new(1, 82, 1, 78)
		haloB.BackgroundTransparency = 0.9
	end
end

callbacks.applyTheme = function(index, announce)
	if not THEMES[index] then
		index = 1
	end
	setTheme(index, false)
	if announce then
		notify("Тема оформления", "Применена тема «" .. THEMES[themeIndex].name .. "»", "success", 2.6)
	end
end

callbacks.resetAll = function(showToast)
	animsEnabled = true
	controls.anims:Set(true, true)
	controls.showFps:Set(true, true)
	fpsChip.Visible = true

	controls.speed:Set(DEFAULTS.speed, true)
	controls.jump:Set(DEFAULTS.jump, true)
	controls.fov:Set(DEFAULTS.fov, true)
	controls.infJump:Set(false, true)
	infiniteJump = false
	controls.ghost:Set(false, true)
	characterTouched = true
	applyCharacter()
	applyCameraFov()
	applyGhost()

	controls.fullbright:Set(false, true)
	controls.fog:Set(DEFAULTS.fog, true)
	controls.clock:Set(DEFAULTS.clock, true)
	controls.brightness:Set(DEFAULTS.brightness, true)
	controls.shadows:Set(DEFAULTS.shadows, true)
	applyLighting()
	refreshPresets()

	controls.glow:Set(DEFAULTS.glow * 100, true)
	glowLevel = DEFAULTS.glow
	controls.cursorGlow:Set(true, true)
	cursorGlowEnabled = true
	controls.bgAnim:Set(true, true)
	bgAnimationEnabled = true

	resetAimbotSettings(false)
	resetEspSettings(false)
	resetEffectsSettings(false)

	-- Скайбокс: возвращаем исходное небо
	skybox.enabled = false
	skybox.preset = "standard"
	skybox.textures = { "", "", "", "", "", "" }
	skybox.stars = 3000
	skybox.celestial = true
	skybox.rotation = 0
	skybox.clouds = false
	skybox.cloudCover = 0.55
	skybox.cloudDensity = 0.45
	skybox.cloudHue = 0
	skybox.cloudSat = 0.08
	if callbacks.syncSkyboxControls then
		callbacks.syncSkyboxControls()
	end
	if callbacks.refreshSkyPresetCards then
		callbacks.refreshSkyPresetCards()
	end
	if callbacks.applySkybox then
		callbacks.applySkybox()
	end

	if callbacks.clearConfigActive then
		callbacks.clearConfigActive()
	end

	setTheme(DEFAULTS.theme, false)

	if showToast then
		notify("Сброс", "Все настройки возвращены к исходным", "success")
	end
end

--------------------------------------------------------------------------------
-- AIMBOT И ESP
--------------------------------------------------------------------------------

do
local AIM_BIND_NAME = "TetoVibecode_Aimbot"
local aimBound = false
local updateAimbot
local aimReactChar = nil
local aimReactTime = 0

-- Соответствие полей состояния aimbot контролам интерфейса
local AIM_TOGGLE_CONTROLS = {
	enabled = "aimEnabled",
	fovCircle = "aimCircle",
	always = "aimAlways",
	head = "aimHead",
	prediction = "aimPrediction",
	visibleOnly = "aimVisible",
	teamCheck = "aimTeam",
	npcs = "aimNpc",
	sticky = "aimSticky",
	rage = "aimRage",
	throughWalls = "aimThroughWalls",
	quickSwitch = "aimQuickSwitch",
}
local AIM_SLIDER_CONTROLS = {
	fov = "aimFov",
	smooth = "aimSmooth",
	range = "aimRange",
	lead = "aimLead",
	projectile = "aimProjectile",
	pingComp = "aimPingComp",
	hitbox = "aimHitbox",
	reaction = "aimReaction",
	jitter = "aimJitter",
}
local AIM_PRIORITY_IDS = { fov = true, distance = true, health = true }
local AIM_STATE_SNAPSHOT_KEYS = {
	"enabled", "fovCircle", "always", "head", "prediction", "visibleOnly", "teamCheck",
	"npcs", "sticky", "nearest", "priority", "rage", "throughWalls", "quickSwitch",
	"fov", "smooth", "range", "lead", "projectile", "pingComp", "hitbox", "reaction", "jitter",
}

local function isSameTeam(plr)
	if not aimbot.teamCheck then
		return false
	end
	local myTeam = player.Team
	if myTeam == nil or plr.Team == nil then
		return false
	end
	return plr.Team == myTeam
end

local function getAimParts(char, preferHead)
	local parts = {}
	if not char then
		return parts
	end
	local seen = {}
	local function add(part)
		if part and part:IsA("BasePart") and not seen[part] then
			seen[part] = true
			parts[#parts + 1] = part
		end
	end
	local head = char:FindFirstChild("Head")
	local upper = char:FindFirstChild("UpperTorso")
	local torso = char:FindFirstChild("Torso")
	local lower = char:FindFirstChild("LowerTorso")
	local root = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
	if preferHead then
		add(head)
		add(upper)
		add(torso)
		add(lower)
		add(root)
	else
		add(upper)
		add(torso)
		add(lower)
		add(root)
		add(head)
	end
	return parts
end

local function makeRayParams(char)
	if RaycastParams == nil then
		return nil
	end
	local ok, res = pcall(function()
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = {}
		if player.Character then
			table.insert(ignore, player.Character)
		end
		if char then
			table.insert(ignore, char)
		end
		rp.FilterDescendantsInstances = ignore
		rp.IgnoreWater = true
		return rp
	end)
	if ok then
		return res
	end
	return nil
end

local function hasLineOfSight(char, origin, targetPos)
	local params = makeRayParams(char)
	if not params then
		return true
	end
	local ok, hit = pcall(function()
		return Workspace:Raycast(origin, targetPos - origin, params)
	end)
	if not ok or hit == nil then
		return true
	end
	local inst = hit.Instance or hit.instance
	if inst == nil then
		return true
	end
	if char and inst:IsDescendantOf(char) then
		return true
	end
	return false
end

-- Отслеживание фактической скорости частей: страхует от нулевого AssemblyLinearVelocity
-- у anchored-моделей и персонажей, движимых TweenService/контроллерами.
local motionTrack = {}
local motionPruneAt = 0
local MOTION_MAX_AGE = 0.35
local MOTION_MAX_SPEED = 600
local ZERO_VEC3 = Vector3.new(0, 0, 0)

local function getTrackedVelocity(part, hum, now)
	local vel = ZERO_VEC3
	pcall(function()
		vel = part.AssemblyLinearVelocity or ZERO_VEC3
	end)
	if not vel or vel.Magnitude ~= vel.Magnitude then
		vel = ZERO_VEC3
	end
	local pos = part.Position
	local tr = motionTrack[part]
	if not tr then
		tr = {
			lastPos = pos,
			changedT = now,
			measured = ZERO_VEC3,
			measuredT = -10,
		}
		motionTrack[part] = tr
	else
		local moved = (pos - tr.lastPos).Magnitude
		if moved > 0.002 then
			local dtMove = now - tr.changedT
			if dtMove > 1e-4 and dtMove < MOTION_MAX_AGE then
				local m = (pos - tr.lastPos) / dtMove
				if m.Magnitude < MOTION_MAX_SPEED then
					tr.measured = m
					tr.measuredT = now
				end
			end
			tr.lastPos = pos
			tr.changedT = now
		elseif now - tr.changedT > 0.06 and tr.measured.Magnitude > 0 then
			tr.measured = ZERO_VEC3
		end
	end
	local measured = nil
	if now - tr.measuredT <= MOTION_MAX_AGE and tr.measured.Magnitude > 1 then
		measured = tr.measured
	end
	local v = vel
	if measured then
		local vm = v.Magnitude
		local mm = measured.Magnitude
		if vm < 1 then
			v = measured
		elseif mm > vm * 1.3 then
			v = v * 0.2 + measured * 0.8
		else
			v = v * 0.75 + measured * 0.25
		end
	end
	if v.Magnitude < 1 and hum then
		local md = hum.MoveDirection
		if md and md.Magnitude > 0.01 then
			v = md * (hum.WalkSpeed or 16)
		end
	end
	if v.Magnitude > MOTION_MAX_SPEED then
		v = v.Unit * MOTION_MAX_SPEED
	end
	return v
end

-- Предсказание позиции части на момент выстрела:
--   * линейная скорость (AssemblyLinearVelocity + измеренная скорость + MoveDirection);
--   * гравитация для персонажа в воздухе;
--   * итеративное решение времени полёта снаряда t = |p(t) - camPos| / speed.
local function predictPartPos(part, hum, camPos, baseLead, leadFactor, projectileSpeed, now, gravity)
	local origin = part.Position
	local vel = getTrackedVelocity(part, hum, now)
	local airborne = false
	if hum and not part.Anchored then
		local okState, state = pcall(function()
			return hum.FloorMaterial == Enum.Material.Air
		end)
		airborne = okState and state == true
	end
	local function at(t)
		local p = origin + vel * t
		if airborne and gravity > 0 and t > 0 then
			p = p + Vector3.new(0, -0.5 * gravity * t * t, 0)
		end
		return p
	end
	local lead = baseLead * leadFactor
	if projectileSpeed and projectileSpeed > 0 then
		local dist0 = (origin - camPos).Magnitude
		local t = lead + dist0 / projectileSpeed
		for _ = 1, 4 do
			local p = at(t)
			t = lead + (p - camPos).Magnitude / projectileSpeed
		end
		t = math.clamp(t, 0, 1.5)
		return at(t), t
	end
	lead = math.clamp(lead, 0, 1.0)
	return at(lead), lead
end

-- Ищет подходящую точку цели: голова → корпус → корень (или корпус → корень → голова).
-- FOV считается по расширенному хитбоксу: круг захвата «касается» цели, даже если
-- перекрестие рядом с её краем. Для «только видимые цели» проверяется прямая видимость.
local function resolveAimPos(char, camPos, center, fovLimit, focalPx, baseLead, leadFactor, projectileSpeed, now, gravity)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return nil
	end
	local rage = aimbot.rage == true
	local parts = getAimParts(char, aimbot.head or rage)
	local range = aimbot.range
	local ignoreWalls = (not aimbot.visibleOnly) or aimbot.throughWalls or rage
	local hitbox = math.max(tonumber(aimbot.hitbox) or 0, 0)
	for _, part in ipairs(parts) do
		local rawDist = (part.Position - camPos).Magnitude
		if rawDist <= range and rawDist >= 0.5 then
			local pos = part.Position
			if aimbot.prediction then
				pos = predictPartPos(part, hum, camPos, baseLead, leadFactor, projectileSpeed, now, gravity)
			end
			local dist = (pos - camPos).Magnitude
			if dist <= range and dist >= 0.5 then
				local screen = camera:WorldToViewportPoint(pos)
				if screen and screen.Z > 0 then
					local dx = screen.X - center.X
					local dy = screen.Y - center.Y
					local fovDist = math.sqrt(dx * dx + dy * dy)
					local radius = 0
					pcall(function()
						local sz = part.Size
						radius = math.max(sz.X, sz.Y, sz.Z) * 0.5
					end)
					local expandedRadius = radius * 0.9 + hitbox
					local radiusPx = focalPx * expandedRadius / math.max(dist, 1)
					local effFov = math.max(0, fovDist - radiusPx)
					if effFov <= fovLimit then
						if ignoreWalls or hasLineOfSight(char, camPos, pos) then
							return pos, dist, fovDist, effFov
						end
					end
				end
			end
		end
	end
	return nil
end

local npcCache = {}
local npcCacheTime = -10
local NPC_CACHE_TTL = 0.5

local function collectAimbotNpcs()
	local now = os.clock()
	if now - npcCacheTime < NPC_CACHE_TTL then
		return npcCache
	end
	npcCacheTime = now
	local list = {}
	local playerChars = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character then
			playerChars[plr.Character] = true
		end
	end
	if player.Character then
		playerChars[player.Character] = true
	end
	local ok, children = pcall(function()
		return Workspace:GetChildren()
	end)
	if ok then
		for _, obj in ipairs(children) do
			if obj:IsA("Model") and not playerChars[obj] then
				local hum = obj:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					list[#list + 1] = obj
				end
			end
		end
	end
	npcCache = list
	return list
end

local function pickAimbotTarget(camPos, center, stickyChar, baseLead, leadFactor, projectileSpeed, now, gravity, focalPx)
	local fov = aimbot.fov
	local quick = aimbot.quickSwitch or aimbot.rage
	local priority = aimbot.priority or (aimbot.nearest and "distance" or "fov")
	local candidates = {}
	local seen = {}
	local npcs = {}
	if aimbot.npcs then
		npcs = collectAimbotNpcs()
	end

	local function addCandidate(char)
		if not char or seen[char] then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then
			return
		end
		seen[char] = true
		candidates[#candidates + 1] = char
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and not isSameTeam(plr) then
			addCandidate(plr.Character)
		end
	end
	for _, char in ipairs(npcs) do
		addCandidate(char)
	end

	local function scoreOf(dist, fovDist, effFov, hum)
		if priority == "distance" then
			return dist
		elseif priority == "health" then
			local hp = (hum and hum.Health) or 100
			return math.max(hp, 0) + effFov * 0.002
		end
		return fovDist + dist * 0.01
	end

	-- Липкая цель удерживается, пока находится в расширенном радиусе FOV × 1.35
	if aimbot.sticky and stickyChar then
		local stickyPos, stickyScore = nil, nil
		for _, char in ipairs(candidates) do
			if char == stickyChar then
				local pos, dist, fovDist, effFov = resolveAimPos(char, camPos, center, fov * 1.35, focalPx, baseLead, leadFactor, projectileSpeed, now, gravity)
				if pos then
					local hum = char:FindFirstChildOfClass("Humanoid")
					stickyPos = pos
					stickyScore = scoreOf(dist, fovDist, effFov, hum)
				end
				break
			end
		end
		if stickyPos then
			-- Быстрое переключение / Rage: если другая цель заметно выгоднее — меняем захват сразу
			if quick then
				local altPos, altChar, altScore = nil, nil, math.huge
				for _, char in ipairs(candidates) do
					if char ~= stickyChar then
						local pos, dist, fovDist, effFov = resolveAimPos(char, camPos, center, fov, focalPx, baseLead, leadFactor, projectileSpeed, now, gravity)
						if pos then
							local hum = char:FindFirstChildOfClass("Humanoid")
							local sc = scoreOf(dist, fovDist, effFov, hum)
							if sc < altScore then
								altPos, altChar, altScore = pos, char, sc
							end
						end
					end
				end
				if altPos and altScore < stickyScore * 0.6 then
					return altPos, altChar
				end
			end
			return stickyPos, stickyChar
		end
	end

	local bestPos, bestChar, bestScore = nil, nil, math.huge
	for _, char in ipairs(candidates) do
		local pos, dist, fovDist, effFov = resolveAimPos(char, camPos, center, fov, focalPx, baseLead, leadFactor, projectileSpeed, now, gravity)
		if pos then
			local hum = char:FindFirstChildOfClass("Humanoid")
			local sc = scoreOf(dist, fovDist, effFov, hum)
			if sc < bestScore then
				bestScore = sc
				bestPos = pos
				bestChar = char
			end
		end
	end
	return bestPos, bestChar
end

updateAimbot = function(dt)
	local step = dt
	if type(step) ~= "number" or step ~= step or step <= 0 then
		step = 1 / 60
	end
	step = math.clamp(step, 1 / 240, 0.1)
	if not aimbot.enabled then
		aimStickyChar = nil
		aimReactChar = nil
		setAimLocked(false)
		return
	end
	local cam = Workspace.CurrentCamera
	if cam then
		camera = cam
	end
	local vp = camera.ViewportSize
	if vp.X <= 0 or vp.Y <= 0 then
		return
	end
	local center = Vector2.new(vp.X / 2, vp.Y / 2)
	local diameter = math.max(8, aimbot.fov * 2)
	fovWrap.Size = UDim2.fromOffset(diameter, diameter)
	fovWrap.Position = UDim2.fromOffset(center.X, center.Y)
	fovWrap.Visible = aimbot.fovCircle

	local held = aimbot.always
	if not held then
		local ok, down = pcall(function()
			return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
		end)
		held = ok and down == true
	end
	if not held then
		local ok, down = pcall(function()
			return UserInputService:IsKeyDown(Enum.KeyCode.E)
		end)
		held = ok and down == true
	end
	if not held then
		aimStickyChar = nil
		aimReactChar = nil
		setAimLocked(false)
		return
	end

	local camCF = camera.CFrame
	if not camCF then
		setAimLocked(false)
		return
	end
	local now = os.clock()
	local camPos = camCF.Position

	-- Rage — мгновенный snap. Для плавного режима компенсируем инерцию
	-- экспоненциального сглаживания: ведём прицел вперёд на время реакции фильтра
	-- (lead = dt / (exp(rate * dt) - 1)), поэтому движущаяся цель не «недополучает» упреждение.
	local rage = aimbot.rage == true
	local smooth = math.clamp((tonumber(aimbot.smooth) or 0) / 100, 0, 1)
	local rate = 0
	local smoothLead = 0
	if not rage then
		rate = 2 + (1 - smooth) * (1 - smooth) * 80
		local x = rate * step
		if x < 12 then
			smoothLead = step / (math.exp(x) - 1)
		end
	end
	local baseLead = smoothLead + math.clamp((tonumber(aimbot.pingComp) or 0) / 1000, 0, 1)
	local leadFactor = math.clamp((tonumber(aimbot.lead) or 100) / 100, 0, 2)
	local projectileSpeed = math.max(tonumber(aimbot.projectile) or 0, 0)
	local gravity = 0
	pcall(function()
		gravity = Workspace.Gravity or 0
	end)
	local fovRad = math.rad(camera.FieldOfView or 70)
	local focalPx = (vp.Y * 0.5) / math.max(math.tan(fovRad * 0.5), 0.05)

	if now - motionPruneAt > 3 then
		motionPruneAt = now
		for part, tr in pairs(motionTrack) do
			if now - tr.changedT > 2 then
				motionTrack[part] = nil
			end
		end
	end

	local targetPos, targetChar = pickAimbotTarget(camPos, center, aimbot.sticky and aimStickyChar or nil, baseLead, leadFactor, projectileSpeed, now, gravity, focalPx)
	if not targetPos then
		aimStickyChar = nil
		aimReactChar = nil
		setAimLocked(false)
		return
	end
	if aimbot.sticky and targetChar then
		aimStickyChar = targetChar
	else
		aimStickyChar = nil
	end

	-- Задержка реакции при смене цели (человечность)
	local reaction = math.clamp((tonumber(aimbot.reaction) or 0) / 1000, 0, 1)
	if targetChar ~= aimReactChar then
		aimReactChar = targetChar
		aimReactTime = now
	end
	if reaction > 0 and now - aimReactTime < reaction then
		setAimLocked(true)
		return
	end

	-- Микро-разброс: плавный детерминированный шум в угловых долях
	local jitterDeg = math.clamp(tonumber(aimbot.jitter) or 0, 0, 5)
	if jitterDeg > 0 then
		local dx = (math.sin(now * 6.3) + math.sin(now * 11.7 + 1.3) * 0.5) / 1.5
		local dy = (math.sin(now * 8.9 + 2.1) + math.sin(now * 14.3 + 0.7) * 0.5) / 1.5
		local dist = (targetPos - camPos).Magnitude
		local scale = math.tan(math.rad(jitterDeg)) * dist
		targetPos = targetPos + camCF.RightVector * (dx * scale) + camCF.UpVector * (dy * scale)
	end

	local okLook, desired = pcall(function()
		return CFrame.lookAt(camPos, targetPos)
	end)
	if not okLook or not desired then
		setAimLocked(false)
		return
	end
	setAimLocked(true)
	if rage then
		camera.CFrame = desired
	else
		local alpha = 1 - math.exp(-rate * step)
		local newCF = camCF:Lerp(desired, alpha)
		-- Доводка при минимальном угле, чтобы прицел не «зависал» рядом с целью
		if camCF.LookVector:Dot(desired.LookVector) > 0.999999 then
			newCF = desired
		end
		camera.CFrame = newCF
	end
end

refreshAimbotVisuals = function()
	aimStickyChar = nil
	aimReactChar = nil
	setAimLocked(false)
	refreshAimLockColors()
	fovWrap.Size = UDim2.fromOffset(aimbot.fov * 2, aimbot.fov * 2)
	if aimbot.enabled then
		fovWrap.Visible = aimbot.fovCircle
		if not aimBound then
			aimBound = true
			local ok = pcall(function()
				RunService:BindToRenderStep(AIM_BIND_NAME, Enum.RenderPriority.Camera.Value + 2, updateAimbot)
			end)
			if not ok then
				aimBound = false
			end
		end
	else
		if aimBound then
			aimBound = false
			pcall(function()
				RunService:UnbindFromRenderStep(AIM_BIND_NAME)
			end)
		end
		fovWrap.Visible = false
	end
end

-- Применяет снимок состояния Aimbot (пресет или конфиг), синхронизируя контролы
local function applyAimbotState(state)
	if type(state) ~= "table" then
		return false
	end
	for key, ctrlName in pairs(AIM_TOGGLE_CONTROLS) do
		if type(state[key]) == "boolean" then
			aimbot[key] = state[key]
			local ctrl = controls[ctrlName]
			if ctrl then
				ctrl:Set(state[key], true)
			end
		end
	end
	for key, ctrlName in pairs(AIM_SLIDER_CONTROLS) do
		local ctrl = controls[ctrlName]
		if ctrl then
			local v = tonumber(state[key])
			if v and v == v then
				v = math.clamp(v, ctrl.min, ctrl.max)
				aimbot[key] = v
				ctrl:Set(v, true)
			end
		end
	end
	local prio = state.priority
	if type(prio) == "string" and AIM_PRIORITY_IDS[prio] then
		aimbot.priority = prio
	elseif type(state.nearest) == "boolean" then
		aimbot.priority = state.nearest and "distance" or "fov"
	end
	aimbot.nearest = aimbot.priority == "distance"
	aimStickyChar = nil
	aimReactChar = nil
	refreshAimbotVisuals()
	if callbacks.syncAimbotPresets then
		callbacks.syncAimbotPresets()
	end
	return true
end

callbacks.applyAimbotPreset = function(id)
	local def
	for _, d in ipairs(AIMBOT_PRESETS) do
		if d.id == id then
			def = d
			break
		end
	end
	if not def then
		return
	end
	applyAimbotState(def.settings)
	notify("Aimbot", "Применён пресет «" .. def.label .. "»", "success", 2.2)
end

callbacks.getAimbotState = function()
	local state = {}
	for _, key in ipairs(AIM_STATE_SNAPSHOT_KEYS) do
		state[key] = aimbot[key]
	end
	return state
end
callbacks.applyAimbotState = applyAimbotState

resetAimbotSettings = function(showToast)
	aimbot.enabled = false
	aimbot.fovCircle = true
	aimbot.always = false
	aimbot.head = true
	aimbot.prediction = true
	aimbot.visibleOnly = false
	aimbot.teamCheck = true
	aimbot.npcs = true
	aimbot.sticky = true
	aimbot.nearest = false
	aimbot.priority = "fov"
	aimbot.rage = false
	aimbot.throughWalls = false
	aimbot.quickSwitch = false
	aimbot.fov = DEFAULTS.aimFov
	aimbot.smooth = DEFAULTS.aimSmooth
	aimbot.range = DEFAULTS.aimRange
	aimbot.lead = DEFAULTS.aimLead
	aimbot.projectile = DEFAULTS.aimProjectile
	aimbot.pingComp = DEFAULTS.aimPingComp
	aimbot.hitbox = DEFAULTS.aimHitbox
	aimbot.reaction = DEFAULTS.aimReaction
	aimbot.jitter = DEFAULTS.aimJitter
	aimStickyChar = nil
	aimReactChar = nil
	motionTrack = {}
	if controls.aimEnabled then
		controls.aimEnabled:Set(false, true)
		controls.aimCircle:Set(true, true)
		controls.aimAlways:Set(false, true)
		controls.aimHead:Set(true, true)
		controls.aimPrediction:Set(true, true)
		controls.aimVisible:Set(false, true)
		controls.aimTeam:Set(true, true)
		controls.aimNpc:Set(true, true)
		controls.aimSticky:Set(true, true)
		controls.aimRage:Set(false, true)
		controls.aimThroughWalls:Set(false, true)
		controls.aimQuickSwitch:Set(false, true)
		controls.aimFov:Set(DEFAULTS.aimFov, true)
		controls.aimSmooth:Set(DEFAULTS.aimSmooth, true)
		controls.aimRange:Set(DEFAULTS.aimRange, true)
		controls.aimLead:Set(DEFAULTS.aimLead, true)
		controls.aimProjectile:Set(DEFAULTS.aimProjectile, true)
		controls.aimPingComp:Set(DEFAULTS.aimPingComp, true)
		controls.aimHitbox:Set(DEFAULTS.aimHitbox, true)
		controls.aimReaction:Set(DEFAULTS.aimReaction, true)
		controls.aimJitter:Set(DEFAULTS.aimJitter, true)
	end
	refreshAimbotVisuals()
	if callbacks.syncAimbotPresets then
		callbacks.syncAimbotPresets()
	end
	if showToast then
		notify("Aimbot", "Настройки Aimbot сброшены", "success", 2.4)
	end
end
end

-- ESP: подсветка Highlight и подписи на экране
local espEntries = {}
local espList = {}
local espDirty = true
local espLastScan = -10
local ESP_SCAN_INTERVAL = 0.25

local function getEntityColor(plr, npc)
	if plr then
		local tc = plr.TeamColor
		if tc and tc.Color then
			return tc.Color
		end
		local team = plr.Team
		if team and team.TeamColor and team.TeamColor.Color then
			return team.TeamColor.Color
		end
		return palette.c2
	end
	if npc then
		return C.yellow
	end
	return palette.c2
end

local ESP_BONE_PAIRS_R15 = {
	{ "Head", "UpperTorso" },
	{ "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" },
	{ "LeftUpperArm", "LeftLowerArm" },
	{ "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" },
	{ "RightUpperArm", "RightLowerArm" },
	{ "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" },
	{ "LeftUpperLeg", "LeftLowerLeg" },
	{ "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" },
	{ "RightUpperLeg", "RightLowerLeg" },
	{ "RightLowerLeg", "RightFoot" },
}

local ESP_BONE_PAIRS_R6 = {
	{ "Head", "Torso" },
	{ "Torso", "Left Arm" },
	{ "Torso", "Right Arm" },
	{ "Torso", "Left Leg" },
	{ "Torso", "Right Leg" },
}

local function getEspBonePairs(char)
	if char:FindFirstChild("UpperTorso") and char:FindFirstChild("LowerTorso") then
		return ESP_BONE_PAIRS_R15
	end
	if char:FindFirstChild("Torso") then
		return ESP_BONE_PAIRS_R6
	end
	return nil
end

local function hideEspBones(entry)
	for i = 1, entry.boneCount do
		entry.bones[i].Visible = false
	end
end

local function getEspBoneFrame(entry, index)
	local frame = entry.bones[index]
	if not frame then
		frame = make("Frame", {
			Name = "EspBone",
			Parent = espLayer,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = palette.c2,
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 2,
		})
		entry.bones[index] = frame
		entry.gui[#entry.gui + 1] = frame
	end
	if index > entry.boneCount then
		entry.boneCount = index
	end
	return frame
end

local function updateEspBones(entry, char)
	local pairsList = getEspBonePairs(char)
	if not pairsList then
		hideEspBones(entry)
		return
	end
	local count = 0
	for _, pair in ipairs(pairsList) do
		local p1 = char:FindFirstChild(pair[1])
		local p2 = char:FindFirstChild(pair[2])
		if p1 and p2 and p1:IsA("BasePart") and p2:IsA("BasePart") then
			local s1, on1 = camera:WorldToViewportPoint(p1.Position)
			local s2, on2 = camera:WorldToViewportPoint(p2.Position)
			if s1 and s2 and s1.Z > 0 and s2.Z > 0 and on1 ~= false and on2 ~= false then
				local dx = s2.X - s1.X
				local dy = s2.Y - s1.Y
				local length = math.sqrt(dx * dx + dy * dy)
				if length >= 0.5 then
					count += 1
					local frame = getEspBoneFrame(entry, count)
					frame.Visible = true
					frame.Position = UDim2.fromOffset(s1.X, s1.Y)
					frame.Size = UDim2.fromOffset(length, 2)
					frame.Rotation = math.deg(math.atan2(dy, dx))
					frame.BackgroundColor3 = entry.color or palette.c2
					frame.BackgroundTransparency = 0.2
				end
			end
		end
	end
	for i = count + 1, entry.boneCount do
		entry.bones[i].Visible = false
	end
end

local function destroyEspEntry(char)
	local entry = espEntries[char]
	if not entry then
		return
	end
	espEntries[char] = nil
	local hl = entry.highlight
	if hl then
		hl.Enabled = false
		hl.Adornee = nil
		hl:Destroy()
	end
	for _, obj in ipairs(entry.gui) do
		obj:Destroy()
	end
end

local function clearEsp()
	for char in pairs(espEntries) do
		destroyEspEntry(char)
	end
	espList = {}
	espDirty = true
end

local function createEspEntry(char, label)
	local hl = Instance.new("Highlight")
	hl.Name = "TetoESP_Highlight"
	hl.Adornee = char
	hl.FillColor = palette.c1
	hl.OutlineColor = palette.c2
	hl.FillTransparency = 1 - math.clamp(visuals.fill / 100, 0, 1)
	hl.OutlineTransparency = 0
	hl.DepthMode = visuals.throughWalls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
	hl.Enabled = false
	hl.Parent = Workspace

	local tracer = make("Frame", {
		Name = "EspTracer",
		Parent = espLayer,
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = palette.c2,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 1,
	})

	local box = make("Frame", {
		Name = "EspBox",
		Parent = espLayer,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
	})
	local boxStroke = addStroke(box, palette.c2, 0.1, 1.5)

	local healthBg = make("Frame", {
		Name = "EspHealthBg",
		Parent = espLayer,
		BackgroundColor3 = C.black,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 4,
	})
	local healthFill = make("Frame", {
		Name = "EspHealthFill",
		Parent = healthBg,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = C.green,
		BorderSizePixel = 0,
		ZIndex = 5,
	})

	local nameLabel = makeText({
		Name = "EspName",
		Parent = espLayer,
		AnchorPoint = Vector2.new(0.5, 1),
		Text = label,
		Font = F.bold,
		TextSize = 13,
		TextColor3 = C.white,
		TextStrokeTransparency = 0.25,
		TextStrokeColor3 = C.black,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
		ZIndex = 6,
	})

	local distLabel = makeText({
		Name = "EspDistance",
		Parent = espLayer,
		AnchorPoint = Vector2.new(0.5, 0),
		Text = "",
		Font = F.medium,
		TextSize = 11,
		TextColor3 = C.text,
		TextStrokeTransparency = 0.3,
		TextStrokeColor3 = C.black,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
		ZIndex = 6,
	})

	espEntries[char] = {
		highlight = hl,
		tracer = tracer,
		box = box,
		boxStroke = boxStroke,
		healthBg = healthBg,
		healthFill = healthFill,
		nameLabel = nameLabel,
		distLabel = distLabel,
		bones = {},
		boneCount = 0,
		color = palette.c2,
		gui = { tracer, box, healthBg, nameLabel, distLabel },
	}
	return espEntries[char]
end

local function collectEspCandidates()
	local list = {}
	local seen = {}
	local allPlayers = Players:GetPlayers()
	if visuals.players then
		for _, plr in ipairs(allPlayers) do
			if plr ~= player then
				local char = plr.Character
				if char and not seen[char] then
					local hum = char:FindFirstChildOfClass("Humanoid")
					if hum and hum.Health > 0 then
						seen[char] = true
						list[#list + 1] = {
							plr = plr,
							char = char,
							hum = hum,
							label = plr.DisplayName or plr.Name,
							npc = false,
						}
					end
				end
			end
		end
	end
	if visuals.npcs then
		local playerChars = {}
		for _, plr in ipairs(allPlayers) do
			if plr.Character then
				playerChars[plr.Character] = true
			end
		end
		if player.Character then
			playerChars[player.Character] = true
		end
		local ok, children = pcall(function()
			return Workspace:GetChildren()
		end)
		if ok then
			for _, obj in ipairs(children) do
				if obj:IsA("Model") and not playerChars[obj] and not seen[obj] then
					local hum = obj:FindFirstChildOfClass("Humanoid")
					if hum and hum.Health > 0 then
						seen[obj] = true
						list[#list + 1] = {
							plr = nil,
							char = obj,
							hum = hum,
							label = obj.Name,
							npc = true,
						}
					end
				end
			end
		end
	end
	return list
end

local function refreshEspColors(entry, color)
	entry.highlight.FillColor = color
	entry.highlight.OutlineColor = color
	entry.highlight.FillTransparency = 1 - math.clamp(visuals.fill / 100, 0, 1)
	entry.highlight.OutlineTransparency = 0
	entry.highlight.DepthMode = visuals.throughWalls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
	entry.boxStroke.Color = color
	entry.tracer.BackgroundColor3 = color
	entry.nameLabel.TextColor3 = color
	entry.color = color
end

local function updateEspFrame(dt)
	if not visuals.enabled then
		return
	end
	local cam = Workspace.CurrentCamera
	if cam then
		camera = cam
	end

	local now = os.clock()
	if espDirty or (now - espLastScan) >= ESP_SCAN_INTERVAL then
		espDirty = false
		espLastScan = now
		local candidates = collectEspCandidates()
		local aliveSet = {}
		for _, item in ipairs(candidates) do
			aliveSet[item.char] = true
			local entry = espEntries[item.char]
			if not entry then
				entry = createEspEntry(item.char, item.label)
			else
				entry.nameLabel.Text = item.label
			end
			refreshEspColors(entry, getEntityColor(item.plr, item.npc))
		end
		for char in pairs(espEntries) do
			if not aliveSet[char] then
				destroyEspEntry(char)
			end
		end
		espList = candidates
	end

	local vp = camera.ViewportSize
	local camCF = camera.CFrame
	local camPos = camCF and camCF.Position or Vector3.new(0, 0, 0)
	local range = visuals.range
	local targetX, targetY = vp.X / 2, vp.Y

	for _, item in ipairs(espList) do
		local entry = espEntries[item.char]
		if entry then
			local char = item.char
			local hum = item.hum
			local okBB, bbCF, bbSize = pcall(function()
				return char:GetBoundingBox()
			end)
			local visible = false
			local cx, cy, minX, maxX, minY, maxY, dist = 0, 0, 0, 0, 0, 0, 0
			if okBB and bbCF and bbSize and hum and hum.Health > 0 then
				local center = bbCF.Position
				dist = (center - camPos).Magnitude
				if dist <= range then
					local hx, hy, hz = bbSize.X / 2, bbSize.Y / 2, bbSize.Z / 2
					local anyBehind = false
					local minSX, maxSX, minSY, maxSY = math.huge, -math.huge, math.huge, -math.huge
					for _, sx in ipairs({ -1, 1 }) do
						for _, sy in ipairs({ -1, 1 }) do
							for _, sz in ipairs({ -1, 1 }) do
								local corner = Vector3.new(center.X + sx * hx, center.Y + sy * hy, center.Z + sz * hz)
								local sp, onScr = camera:WorldToViewportPoint(corner)
								if not sp or sp.Z <= 0 or onScr == false then
									anyBehind = true
								else
									if sp.X < minSX then
										minSX = sp.X
									end
									if sp.X > maxSX then
										maxSX = sp.X
									end
									if sp.Y < minSY then
										minSY = sp.Y
									end
									if sp.Y > maxSY then
										maxSY = sp.Y
									end
								end
							end
						end
					end
					if not anyBehind then
						visible = true
						minX, maxX, minY, maxY = minSX, maxSX, minSY, maxSY
						cx = (minX + maxX) / 2
						cy = (minY + maxY) / 2
					end
				end
			end

			entry.highlight.Enabled = visible
			if not visible then
				entry.box.Visible = false
				entry.healthBg.Visible = false
				entry.nameLabel.Visible = false
				entry.distLabel.Visible = false
				entry.tracer.Visible = false
				hideEspBones(entry)
			else
				local boxW = math.max(2, maxX - minX)
				local boxH = math.max(2, maxY - minY)

				entry.box.Visible = visuals.boxes
				if visuals.boxes then
					entry.box.Position = UDim2.fromOffset(minX, minY)
					entry.box.Size = UDim2.fromOffset(boxW, boxH)
				end

				local health = 1
				if hum then
					local maxH = hum.MaxHealth
					if not maxH or maxH <= 0 then
						maxH = 100
					end
					health = math.clamp(hum.Health / maxH, 0, 1)
				end
				entry.healthBg.Visible = visuals.health
				if visuals.health then
					entry.healthBg.Position = UDim2.fromOffset(minX - 8, minY)
					entry.healthBg.Size = UDim2.fromOffset(4, boxH)
					entry.healthFill.Size = UDim2.new(1, 0, math.max(health, 0.02), 0)
					if health > 0.5 then
						entry.healthFill.BackgroundColor3 = C.green
					elseif health > 0.25 then
						entry.healthFill.BackgroundColor3 = C.yellow
					else
						entry.healthFill.BackgroundColor3 = C.red
					end
				end

				entry.nameLabel.Visible = visuals.names
				if visuals.names then
					entry.nameLabel.Position = UDim2.fromOffset(cx, minY - 4)
					entry.nameLabel.Size = UDim2.fromOffset(180, 18)
				end

				entry.distLabel.Visible = visuals.distance
				if visuals.distance then
					entry.distLabel.Position = UDim2.fromOffset(cx, maxY + 4)
					entry.distLabel.Size = UDim2.fromOffset(120, 16)
					entry.distLabel.Text = string.format("%d ст.", math.floor(dist + 0.5))
				end

				entry.tracer.Visible = visuals.tracers
				if visuals.tracers then
					local dx = cx - targetX
					local dy = maxY - targetY
					local length = math.sqrt(dx * dx + dy * dy)
					entry.tracer.Position = UDim2.fromOffset(targetX, targetY)
					entry.tracer.Size = UDim2.fromOffset(length, 2)
					entry.tracer.Rotation = math.deg(math.atan2(dy, dx))
				end

				if visuals.bones then
					updateEspBones(entry, char)
				else
					hideEspBones(entry)
				end
			end
		end
	end
end

refreshEspSettings = function()
	espDirty = true
	if not visuals.enabled then
		clearEsp()
	end
end

resetEspSettings = function(showToast)
	visuals.enabled = false
	visuals.players = true
	visuals.npcs = true
	visuals.names = true
	visuals.distance = true
	visuals.health = true
	visuals.throughWalls = true
	visuals.boxes = true
	visuals.bones = true
	visuals.tracers = false
	visuals.range = DEFAULTS.espRange
	visuals.fill = DEFAULTS.espFill
	if controls.espEnabled then
		controls.espEnabled:Set(false, true)
		controls.espPlayers:Set(true, true)
		controls.espNpcs:Set(true, true)
		controls.espNames:Set(true, true)
		controls.espDistance:Set(true, true)
		controls.espHealth:Set(true, true)
		controls.espWalls:Set(true, true)
		controls.espBoxes:Set(true, true)
		controls.espBones:Set(true, true)
		controls.espTracers:Set(false, true)
		controls.espRange:Set(DEFAULTS.espRange, true)
		controls.espFill:Set(DEFAULTS.espFill, true)
	end
	clearEsp()
	refreshEspSettings()
	if showToast then
		notify("ESP", "Настройки ESP сброшены", "success", 2.4)
	end
end

onAccent(function()
	espDirty = true
end)

RunService.RenderStepped:Connect(function(dt)
	if visuals.enabled then
		updateEspFrame(dt)
	end
end)

--------------------------------------------------------------------------------
-- ГОРЯЧИЕ КЛАВИШИ И ПЕРСОНАЖ
--------------------------------------------------------------------------------

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if input.KeyCode == Enum.KeyCode.RightControl and not gameProcessed then
		callbacks.toggleWindow()
		return
	end
	if infiniteJump and not gameProcessed and input.KeyCode == Enum.KeyCode.Space then
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			local state = hum:GetState()
			if state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping then
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end
	end
end)

local function bindCharacterFx(char)
	if not char then
		return
	end
	char.DescendantAdded:Connect(function(desc)
		if controls.ghost and controls.ghost.value then
			task.defer(function()
				applyGhostPart(desc, true)
			end)
		end
	end)
end

bindCharacterFx(player.Character)

player.CharacterAdded:Connect(function(char)
	bindCharacterFx(char)
	if not characterTouched then
		if controls.ghost and controls.ghost.value then
			task.defer(applyGhost)
		end
		return
	end
	local hum = char:WaitForChild("Humanoid", 8)
	if hum then
		task.defer(function()
			if characterTouched then
				applyCharacter()
				applyCameraFov()
			end
			applyGhost()
		end)
	end
end)

--------------------------------------------------------------------------------
-- ПЕРЕТАСКИВАНИЕ ОКНА
--------------------------------------------------------------------------------

local function clampOffset(offset)
	local vp = camera.ViewportSize
	local scaledW = BASE_W * uiScaleTarget
	local scaledH = BASE_H * uiScaleTarget
	local maxX = math.max(0, (vp.X - scaledW) / 2)
	local maxY = math.max(0, (vp.Y - scaledH) / 2)
	return Vector2.new(math.clamp(offset.X, -maxX, maxX), math.clamp(offset.Y, -maxY, maxY))
end

local dragActive = false
local dragIsTouch = false
local dragTouchInput = nil
local dragStartPos = Vector2.zero
local dragStartOffset = Vector2.zero

topbar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragActive = true
		dragIsTouch = input.UserInputType == Enum.UserInputType.Touch
		dragTouchInput = dragIsTouch and input or nil
		dragStartPos = Vector2.new(input.Position.X, input.Position.Y)
		dragStartOffset = dragOffset
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragActive then
		return
	end
	local isMouseMove = not dragIsTouch and input.UserInputType == Enum.UserInputType.MouseMovement
	local isTouchMove = dragIsTouch and input == dragTouchInput
	if isMouseMove or isTouchMove then
		local pos = Vector2.new(input.Position.X, input.Position.Y)
		dragOffset = clampOffset(dragStartOffset + (pos - dragStartPos))
		scaler.Position = UDim2.new(0.5, dragOffset.X, 0.5, dragOffset.Y)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if not dragActive then
		return
	end
	if not dragIsTouch and input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragActive = false
	elseif dragIsTouch and input == dragTouchInput then
		dragActive = false
		dragTouchInput = nil
	end
end)

--------------------------------------------------------------------------------
-- АДАПТИВНОСТЬ
--------------------------------------------------------------------------------

local function updateViewport()
	local cam = Workspace.CurrentCamera
	if cam then
		camera = cam
	end
	local vp = camera.ViewportSize
	uiScaleTarget = computeScale(vp)
	scaler.Size = UDim2.fromOffset(BASE_W * uiScaleTarget, BASE_H * uiScaleTarget)
	windowScale.Scale = uiScaleTarget
	dragOffset = clampOffset(dragOffset)
	scaler.Position = UDim2.new(0.5, dragOffset.X, 0.5, dragOffset.Y)
end

updateViewport()
camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateViewport)
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	local cam = Workspace.CurrentCamera
	if cam then
		camera = cam
		cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateViewport)
		updateViewport()
		if characterTouched then
			applyCameraFov()
		end
	end
end)

--------------------------------------------------------------------------------
-- ЖИВАЯ ПОДСВЕТКА, ОРБЫ, ИСКРЫ И СВЕЧЕНИЕ ЗА КУРСОРОМ
--------------------------------------------------------------------------------

onAccent(function(p)
	for _, s in ipairs(sparkles) do
		s.obj.BackgroundColor3 = s.accent and p.c2 or C.white
	end
end)

local cursorTrailState = {
	x = -400,
	y = -400,
	vx = 0,
	vy = 0,
	alpha = 0,
	ready = false,
}

local function applyGlowFrame(dt)
	animTime += dt
	themePulse = math.max(0, themePulse - dt * 1.5)

	local g = math.clamp(glowLevel, 0, 1)
	local pulse = 0.5 + 0.5 * math.sin(animTime * 2.2)
	local boost = 0.3 + 0.7 * g
	local move = bgAnimationEnabled and animsEnabled

	-- Неоновая обводка окна: пульс прозрачности и вращение градиента
	local neonOn = controls.fxNeon and controls.fxNeon.value
	if neonOn then
		windowStroke.Transparency = math.clamp(0.62 - 0.24 * pulse * (0.45 + 0.55 * g) - 0.22 * themePulse, 0.16, 0.86)
		if move then
			windowStrokeGrad.Rotation = (45 + animTime * 22) % 360
		end
	else
		windowStroke.Transparency = 0.55
	end

	-- Гало вокруг окна
	local haloAAlpha = (0.04 + 0.1 * pulse) * boost + 0.3 * themePulse
	local haloBAlpha = (0.02 + 0.055 * pulse) * boost + 0.2 * themePulse
	haloA.BackgroundTransparency = 1 - math.clamp(haloAAlpha, 0, 1)
	haloB.BackgroundTransparency = 1 - math.clamp(haloBAlpha, 0, 1)

	-- Орбы
	local orbAPos, orbBPos, orbCPos
	if move then
		local t = animTime
		orbAPos = UDim2.new(1, -290 + 26 * math.sin(t * 0.35), 0, -240 + 20 * math.cos(t * 0.28))
		orbBPos = UDim2.new(1, -140 + 18 * math.sin(t * 0.5 + 1.2), 0, -80 + 16 * math.cos(t * 0.42))
		orbCPos = UDim2.new(0, 150 + 30 * math.sin(t * 0.3 + 2), 1, -190 + 22 * math.cos(t * 0.37))
	else
		orbAPos = UDim2.new(1, -290, 0, -240)
		orbBPos = UDim2.new(1, -140, 0, -80)
		orbCPos = UDim2.new(0, 150, 1, -190)
	end
	orbA.Position = orbAPos
	orbB.Position = orbBPos
	orbC.Position = orbCPos

	local orbAPulse = move and pulse or 0.5
	orbA.BackgroundTransparency = 1 - math.clamp((0.085 + 0.05 * orbAPulse) * boost + 0.2 * themePulse, 0, 1)
	orbB.BackgroundTransparency = 1 - math.clamp((0.12 + 0.06 * orbAPulse) * boost + 0.22 * themePulse, 0, 1)
	orbC.BackgroundTransparency = 1 - math.clamp((0.06 + 0.04 * orbAPulse) * boost + 0.15 * themePulse, 0, 1)

	-- Пульс свечения логотипа
	logoGlow.BackgroundTransparency = 1 - math.clamp((0.1 + 0.07 * pulse) * boost + 0.2 * themePulse, 0, 1)

	-- Диагональный блик, плавно заметающий окно
	if move and controls.fxShine and controls.fxShine.value then
		local sweep = (animTime % 5.5) / 5.5
		fxNodes.shine.Position = UDim2.new(-0.35 + sweep * 1.7, 0, 0.5, 0)
	end

	-- Живые элементы hero-карточки: блик, орб и кольца
	if move then
		heroShine.Position = UDim2.fromScale(0.76 + 0.09 * math.sin(animTime * 0.7), 0.08 + 0.05 * math.cos(animTime * 0.55))
		heroShine.Rotation = -24 + 5 * math.sin(animTime * 0.6)
		heroOrb.Position = UDim2.new(1, -155 + 14 * math.sin(animTime * 0.9), 0.5, -44 + 10 * math.cos(animTime * 0.75))
		heroOrb.BackgroundTransparency = 0.92 - 0.04 * pulse
		ring1.Position = UDim2.new(1, -70 + 6 * math.sin(animTime * 0.5), 0.5, -34 + 5 * math.cos(animTime * 0.45))
		ring2.Position = UDim2.new(1, -30 + 4 * math.sin(animTime * 0.62 + 1), 0.5, 58 + 4 * math.cos(animTime * 0.5))
	end
	ring1Stroke.Transparency = 0.76 - 0.22 * pulse
	ring2Stroke.Transparency = 0.8 - 0.2 * (0.5 + 0.5 * math.sin(animTime * 2.8 + 1.2))

	-- Искры
	for _, s in ipairs(sparkles) do
		if move then
			local y = (s.y - animTime * s.rise) % 580
			local x = s.x + math.sin(animTime * s.speed + s.phase) * s.drift
			s.obj.Position = UDim2.fromOffset(x, y)
			local tw = 0.5 + 0.5 * math.sin(animTime * 2.1 + s.phase * 3)
			local alpha = (0.18 + 0.52 * tw) * (0.25 + 0.75 * g)
			s.obj.BackgroundTransparency = 1 - math.clamp(alpha, 0, 1)
		else
			s.obj.Position = UDim2.fromOffset(s.x, s.y)
			s.obj.BackgroundTransparency = 1 - math.clamp(0.3 * (0.25 + 0.75 * g), 0, 1)
		end
	end

	-- Шлейф-аврора за курсором
	local active = cursorGlowEnabled and g > 0
	local targetX, targetY = nil, nil
	if active and main.AbsolutePosition and main.AbsoluteSize and main.AbsoluteSize.X > 0 then
		local mouse = UserInputService:GetMouseLocation()
		-- GetMouseLocation() возвращает Screen space (с учётом GUI Inset), а окно лежит
		-- в ScreenGui с IgnoreGuiInset = true (Viewport space) — выравниваем координаты.
		local okInset, inset = pcall(function()
			return GuiService:GetGuiInset()
		end)
		if not okInset or not inset then
			inset = Vector2.zero
		end
		local mouseX = mouse.X - (inset.X or 0)
		local mouseY = mouse.Y - (inset.Y or 0)
		local scale = main.AbsoluteSize.X / BASE_W
		local mx = (mouseX - main.AbsolutePosition.X) / scale
		local my = (mouseY - main.AbsolutePosition.Y) / scale
		if mx >= 0 and mx <= BASE_W and my >= 0 and my <= BASE_H then
			targetX, targetY = mx, my
		end
	end
	local onTarget = targetX ~= nil
	if onTarget and not cursorTrailState.ready then
		-- Мгновенный снап при входе курсора в окно: шлейф не летит через весь интерфейс
		cursorTrailState.ready = true
		cursorTrailState.x = targetX
		cursorTrailState.y = targetY
		cursorTrailState.vx = 0
		cursorTrailState.vy = 0
		for _, t in ipairs(aura.trails) do
			t.x = targetX
			t.y = targetY
		end
	end
	local safeDt = math.max(dt, 0.0001)
	local k = 1 - math.exp(-dt * 14)
	if onTarget then
		local nx = cursorTrailState.x + (targetX - cursorTrailState.x) * k
		local ny = cursorTrailState.y + (targetY - cursorTrailState.y) * k
		cursorTrailState.vx = (nx - cursorTrailState.x) / safeDt
		cursorTrailState.vy = (ny - cursorTrailState.y) / safeDt
		cursorTrailState.x = nx
		cursorTrailState.y = ny
	else
		local damp = math.exp(-dt * 9)
		cursorTrailState.vx = cursorTrailState.vx * damp
		cursorTrailState.vy = cursorTrailState.vy * damp
	end
	local visK = 1 - math.exp(-dt * (onTarget and 14 or 6))
	cursorTrailState.alpha += ((onTarget and 1 or 0) - cursorTrailState.alpha) * visK
	if not onTarget and cursorTrailState.alpha < 0.02 then
		cursorTrailState.ready = false
		cursorTrailState.alpha = 0
		cursorTrailState.vx = 0
		cursorTrailState.vy = 0
	end
	local auraAlpha = cursorTrailState.alpha * (0.35 + 0.65 * g)
	local cx, cy = cursorTrailState.x, cursorTrailState.y
	local speed = math.sqrt(cursorTrailState.vx * cursorTrailState.vx + cursorTrailState.vy * cursorTrailState.vy)
	local dirAngle = speed > 14 and math.atan2(cursorTrailState.vy, cursorTrailState.vx) or (animTime * 0.4)
	local trailPulse = move and pulse or 0.5

	-- Многослойные мягкие гало вокруг курсора
	for i, h in ipairs(aura.halos) do
		local breathe = 0.5 + 0.5 * math.sin(animTime * (1.5 + i * 0.35) + h.phase)
		local size = h.baseSize * (0.9 + 0.16 * breathe + 0.1 * trailPulse)
		h.obj.Size = UDim2.fromOffset(size, size)
		h.obj.Position = UDim2.fromOffset(cx, cy)
		local ha = auraAlpha * h.alpha * (0.7 + 0.6 * breathe)
		h.obj.BackgroundTransparency = 1 - math.clamp(ha, 0, 1)
	end

	-- Аврора-ленты
	for i, r in ipairs(aura.ribbons) do
		local sway = math.sin(animTime * (0.8 + i * 0.16) + r.phase) * 0.4
		local ang = dirAngle + sway + (i - 2) * 0.26
		local rx = cx - math.cos(ang) * (i * 9)
		local ry = cy - math.sin(ang) * (i * 9)
		r.obj.Position = UDim2.fromOffset(rx, ry)
		r.obj.Rotation = math.deg(ang) * 0.3 + math.sin(animTime * 1.1 + r.phase) * 10
		local w = r.baseW * (0.86 + 0.14 * math.sin(animTime * 0.9 + r.phase))
		local h = r.baseH * (0.86 + 0.18 * math.cos(animTime * 0.7 + r.phase))
		r.obj.Size = UDim2.fromOffset(w, h)
		local ra = auraAlpha * (0.15 - i * 0.028) * (0.65 + 0.35 * trailPulse) + auraAlpha * 0.12 * themePulse
		r.obj.BackgroundTransparency = 1 - math.clamp(ra, 0, 1)
	end

	-- Вращающиеся кольца-дуги
	for i, ring in ipairs(aura.rings) do
		local rs = ring.baseSize * (1 + 0.08 * math.sin(animTime * 1.7 + ring.phase) + 0.05 * trailPulse)
		ring.obj.Size = UDim2.fromOffset(rs, rs)
		ring.obj.Position = UDim2.fromOffset(cx, cy)
		ring.obj.Rotation = (animTime * ring.speed + ring.phase * 40) % 360
		local ra = auraAlpha * (0.42 + 0.24 * trailPulse) * (0.7 + 0.3 * math.sin(animTime * 2.4 + ring.phase))
		ring.stroke.Transparency = 1 - math.clamp(ra, 0, 0.95)
	end

	-- Расходящаяся волна от курсора
	local rippleT = (animTime % 1.6) / 1.6
	local rippleSize = 18 + rippleT * 66
	aura.ripple.Size = UDim2.fromOffset(rippleSize, rippleSize)
	aura.ripple.Position = UDim2.fromOffset(cx, cy)
	aura.rippleStroke.Transparency = 1 - math.clamp(auraAlpha * (1 - rippleT) * 0.5, 0, 1)

	-- Цепочка светящихся сфер-хвост
	local px, py = cx, cy
	local trailK = 1 - math.exp(-dt * 22)
	for i, t in ipairs(aura.trails) do
		local follow = math.clamp(trailK * (1.6 - i * 0.04), 0.06, 0.92)
		t.x += (px - t.x) * follow
		t.y += (py - t.y) * follow
		local wob = math.sin(animTime * 2.3 + i * 0.85)
		local wobY = math.cos(animTime * 1.8 + i * 0.7)
		t.obj.Position = UDim2.fromOffset(t.x + wob * (0.6 + i * 0.14), t.y + wobY * (0.5 + i * 0.1))
		local tw = 0.5 + 0.5 * math.sin(animTime * 2.5 - i * 0.55)
		local ta = auraAlpha * t.weight * (0.1 + 0.13 * tw) * (0.55 + 0.45 * trailPulse)
		t.obj.BackgroundTransparency = 1 - math.clamp(ta, 0, 1)
		px, py = t.x, t.y
	end

	-- Световые нити между соседними сферами хвоста
	for i, s in ipairs(aura.streaks) do
		local a = aura.trails[i]
		local b = aura.trails[i + 1]
		if a and b then
			local dx = b.obj.Position.X.Offset - a.obj.Position.X.Offset
			local dy = b.obj.Position.Y.Offset - a.obj.Position.Y.Offset
			local len = math.sqrt(dx * dx + dy * dy)
			s.obj.Position = a.obj.Position
			s.obj.Size = UDim2.fromOffset(math.max(1, len), math.max(1, s.thickness * (0.85 + 0.3 * trailPulse)))
			s.obj.Rotation = math.deg(math.atan2(dy, dx))
			local sa = auraAlpha * s.alpha * (0.6 + 0.4 * trailPulse)
			s.obj.BackgroundTransparency = 1 - math.clamp(sa, 0, 1)
		end
	end

	-- Искры-спутники
	for i, s in ipairs(aura.sparkles) do
		local orbit = animTime * s.speed + s.phase
		local rad = s.radius + 6 * math.sin(animTime * 1.3 + s.phase)
		local sx = cx + math.cos(orbit) * rad
		local sy = cy + math.sin(orbit * 1.2) * rad * 0.8
		s.obj.Position = UDim2.fromOffset(sx, sy)
		local tw = 0.5 + 0.5 * math.sin(animTime * 3.6 + s.phase * 2)
		local sa = auraAlpha * (0.22 + 0.5 * tw) * 0.85
		s.obj.BackgroundTransparency = 1 - math.clamp(sa, 0, 1)
	end

	-- Звезда, ядро и свечение ядра
	local starPulse = 0.5 + 0.5 * math.sin(animTime * 3.1)
	local starSize = 20 + starPulse * 10
	aura.starA.Position = UDim2.fromOffset(cx, cy)
	aura.starB.Position = UDim2.fromOffset(cx, cy)
	aura.starA.Size = UDim2.fromOffset(starSize, 2.5)
	aura.starB.Size = UDim2.fromOffset(2.5, starSize)
	local starRot = math.deg(dirAngle) + 45 + math.sin(animTime * 1.7) * 14
	aura.starA.Rotation = starRot
	aura.starB.Rotation = starRot
	local starAlpha = auraAlpha * (0.32 + 0.34 * starPulse)
	aura.starA.BackgroundTransparency = 1 - math.clamp(starAlpha, 0, 1)
	aura.starB.BackgroundTransparency = aura.starA.BackgroundTransparency
	aura.core.Position = UDim2.fromOffset(cx, cy)
	local coreSize = 6 + 3 * starPulse + math.min(6, speed * 0.02)
	aura.core.Size = UDim2.fromOffset(coreSize, coreSize)
	aura.core.BackgroundTransparency = 1 - math.clamp(auraAlpha * (0.58 + 0.3 * starPulse), 0, 1)
	aura.coreGlow.Position = UDim2.fromOffset(cx, cy)
	local glowSize = 18 + 10 * starPulse + math.min(14, speed * 0.03)
	aura.coreGlow.Size = UDim2.fromOffset(glowSize, glowSize)
	aura.coreGlow.BackgroundTransparency = 1 - math.clamp(auraAlpha * (0.16 + 0.14 * starPulse), 0, 1)

	-- Пульс активного пункта меню
	for _, item in ipairs(navItems) do
		if item.active then
			local alpha = (0.18 + 0.09 * pulse) * (0.4 + 0.6 * g) + 0.25 * themePulse
			item.glow.BackgroundTransparency = 1 - math.clamp(alpha, 0, 1)
		end
	end

	-- Пульс свечения ползунков
	for _, entry in ipairs(sliderGlowEntries) do
		local sp = 0.5 + 0.5 * math.sin(animTime * 2.6 + entry.phase)
		entry.glow.BackgroundTransparency = 1 - math.clamp((0.1 + 0.09 * sp) * (0.35 + 0.65 * g), 0, 1)
	end

	-- Дыхание круга захвата
	if fovWrap.Visible then
		local fp = 0.5 + 0.5 * math.sin(animTime * 3.2)
		fovGlowStroke.Transparency = 0.84 - 0.2 * fp
		fovStroke.Transparency = 0.44 - 0.16 * fp
		local dot = 4 + 2.5 * fp
		fovDot.Size = UDim2.fromOffset(dot, dot)
	end

	-- Прогресс-бары уведомлений
	for _, toast in ipairs(activeToasts) do
		if toast.progress and not toast.closing then
			local remaining = 1 - math.clamp((animTime - toast.startedAt) / math.max(toast.duration, 0.1), 0, 1)
			toast.progress.Size = UDim2.fromScale(remaining, 1)
		end
	end
end

RunService.RenderStepped:Connect(applyGlowFrame)

--------------------------------------------------------------------------------
-- СТАТИСТИКА И ЧАСЫ
--------------------------------------------------------------------------------

do
	local function runStatsLoop()
		local sessionStart = os.time()
		local frameCount = 0
		local frameTime = 0

		RunService.RenderStepped:Connect(function(dt)
			frameCount += 1
			frameTime += dt
			if frameTime >= 0.5 then
				local fps = math.floor(frameCount / frameTime + 0.5)
				frameCount = 0
				frameTime = 0
				local fpsText = tostring(fps)
				fpsChipValue.Text = fpsText
				statFps.Text = fpsText
			end
		end)

		task.spawn(function()
			while gui.Parent do
				topClockValue.Text = os.date("%H:%M")

				local elapsed = math.max(0, os.time() - sessionStart)
				local hours = math.floor(elapsed / 3600)
				local minutes = math.floor((elapsed % 3600) / 60)
				local seconds = elapsed % 60
				statSession.Text = string.format("%02d:%02d:%02d", hours, minutes, seconds)

				local ok, pingStr = pcall(function()
					return Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
				end)
				if ok and pingStr then
					local num = string.match(tostring(pingStr), "(%d+%.?%d*)")
					if num and tonumber(num) then
						statPing.Text = string.format("%d мс", math.floor(tonumber(num) + 0.5))
					else
						statPing.Text = tostring(pingStr)
					end
				else
					statPing.Text = "—"
				end

				task.wait(1)
			end
		end)
	end

	runStatsLoop()
end

--------------------------------------------------------------------------------
-- ЗАПУСК
--------------------------------------------------------------------------------

setPage("home", true)

