local function mk(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props) do i[k] = v end
	i.Parent = parent
	return i
end

local function attach(gui)
	local hosts = {}
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and h then hosts[#hosts + 1] = h end
	end
	local okc, cg = pcall(function() return game:GetService("CoreGui") end)
	if okc and cg then hosts[#hosts + 1] = cg end
	local okp, pg = pcall(function()
		return game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
	end)
	if okp and pg then hosts[#hosts + 1] = pg end
	for _, h in ipairs(hosts) do
		local ok = pcall(function() gui.Parent = h end)
		if ok and gui.Parent ~= nil then return true end
	end
	return false
end

-- instant feedback: proves the script is running
local boot
pcall(function()
	boot = Instance.new("ScreenGui")
	boot.Name = "VoltBoot"
	boot.ResetOnSpawn = false
	boot.DisplayOrder = 1000
	boot.IgnoreGuiInset = true
	local l = mk("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.new(0, 150, 0, 24),
		BackgroundColor3 = Color3.fromRGB(20, 16, 28),
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = Color3.fromRGB(176, 140, 255),
		Text = "Volt: loading...",
	}, boot)
	mk("UICorner", { CornerRadius = UDim.new(0, 8) }, l)
	attach(boot)
end)
local function clearBoot()
	if boot then pcall(function() boot:Destroy() end) end
end

local function showFatal(title, message)
	message = tostring(message)
	clearBoot()
	pcall(warn, "[Volt] " .. title .. ": " .. message)
	pcall(function()
		local gui = Instance.new("ScreenGui")
		gui.Name = "VoltError"
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 1000
		gui.IgnoreGuiInset = true
		local frame = mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, 440, 0, 230),
			BackgroundColor3 = Color3.fromRGB(20, 16, 28),
			BorderSizePixel = 0,
		}, gui)
		mk("UICorner", { CornerRadius = UDim.new(0, 10) }, frame)
		mk("UIStroke", { Color = Color3.fromRGB(255, 92, 104), Thickness = 2 }, frame)
		local cam = workspace.CurrentCamera
		local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
		if vp.X < 300 or vp.Y < 200 then vp = Vector2.new(1280, 720) end
		mk("UIScale", { Scale = math.max(0.4, math.min(1, (vp.X - 20) / 440, (vp.Y - 20) / 230)) }, frame)
		mk("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 14, 0, 8),
			Size = UDim2.new(1, -28, 0, 22),
			Font = Enum.Font.GothamBold,
			TextSize = 15,
			TextColor3 = Color3.fromRGB(255, 92, 104),
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "Volt couldn't start - " .. title,
		}, frame)
		mk("TextBox", {
			Position = UDim2.new(0, 14, 0, 36),
			Size = UDim2.new(1, -28, 1, -88),
			BackgroundColor3 = Color3.fromRGB(12, 10, 18),
			BorderSizePixel = 0,
			Font = Enum.Font.Code,
			TextSize = 11,
			TextColor3 = Color3.fromRGB(235, 235, 245),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			MultiLine = true,
			ClearTextOnFocus = false,
			TextEditable = false,
			Text = message,
		}, frame)
		local function btn(text, x)
			local b = mk("TextButton", {
				Position = UDim2.new(1, x, 1, -42),
				Size = UDim2.new(0, 90, 0, 30),
				BackgroundColor3 = Color3.fromRGB(138, 93, 246),
				BorderSizePixel = 0,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextColor3 = Color3.new(1, 1, 1),
				Text = text,
			}, frame)
			mk("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
			return b
		end
		local copyBtn, closeBtn = btn("Copy", -200), btn("Close", -104)
		copyBtn.MouseButton1Click:Connect(function()
			if type(setclipboard) == "function" then
				pcall(setclipboard, message)
				copyBtn.Text = "Copied"
			else
				copyBtn.Text = "No clipboard"
			end
		end)
		closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)
		attach(gui)
	end)
end

-- ---------- start: the script is stored as plain text, so there is nothing to unpack ----------
local SOURCE, EXPECT_LEN

local function start()
	if #SOURCE ~= EXPECT_LEN then
		return showFatal("damaged copy", "The script was cut off or changed while copying (got " .. #SOURCE .. " of " .. EXPECT_LEN .. " bytes). Copy the whole file again.")
	end
	if type(loadstring) ~= "function" then
		return showFatal("no loadstring", "This executor does not provide loadstring, which Volt needs in order to start.")
	end
	local fn, err = loadstring(SOURCE, "Volt")
	if not fn then return showFatal("compile error", err) end
	local ok, e = xpcall(fn, function(m) return debug.traceback(tostring(m), 2) end)
	if ok then clearBoot() else showFatal("runtime error", e) end
end

EXPECT_LEN = 291512
SOURCE = [=====[
-- Volt Executor - full source (v2.1: Credits, Discord, Diagnostics, run selection, custom toggle key, device mode, floating Execute).
-- Upload THIS file somewhere that gives a RAW link (GitHub, Gist, Pastebin), then use VoltLoader.lua.
-- (You can also run it directly, but a huge paste may get cut off in some executors.)

local X = {} -- hooks published by blocks for the add-on blocks
local Players, UIS, TweenService, RunService, HttpService, TeleportService, LogService, Workspace, lp, VERSION, DEX_URL, IY_URL, W, H, TITLE_H
local NAV_H, STATUS_H, BODY_Y, BODY_H, PAD, CW, FOLDER, SCRIPTS_DIR, WORKSPACE_FILE, SLOTS, THEMES, ACCENTS, GOTHAM, GOTHAM_B, GOTHAM_K
local FONT_FAMILIES, EDITOR_FONTS, SIZE_MULT, SIZE_NAMES, CORNER_NAMES, CORNER_FACTOR, HUB_COUNTS, FILTER_NAMES, FIT_NAMES, TOGGLE_KEYS, START_PAGES, BTN_STYLE_NAMES, BTN_SHAPE_NAMES, DEFAULTS, settings
local C, clampSettings, applyThemeColors, conns, connect, new, round, stroke, tween, accentHooks, hook, acc, nextOrder, isPress, isMove
local compile, getAsset, lastNetError, fetch, fetchBinary, esc, hashStr, ensureDir, ensureFolder, readJson, writeJson, debouncer, saveSettings, execName, b64decode
local b64encode, logoAsset, makeLogo, highlight
do
-- Volt Executor UI v5
-- Tabs: Editor / Hub / Home / Console (Executor + Output) / Settings
-- 22 themes, custom background image, editor with syntax highlighting, ScriptBlox hub with images.
-- Mouse + touch. Re-running replaces the old window.

Players = game:GetService("Players")
UIS = game:GetService("UserInputService")
TweenService = game:GetService("TweenService")
RunService = game:GetService("RunService")
HttpService = game:GetService("HttpService")
TeleportService = game:GetService("TeleportService")
LogService = game:GetService("LogService")
Workspace = game:GetService("Workspace")
lp = Players.LocalPlayer

VERSION = "4.4"
DEX_URL = "https://scriptblox.com/raw/Universal-Script-Dex-PlusPlus-Decompiler-Fix-206651"
IY_URL = "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"

-- layout
REPLICA = ((getgenv and getgenv()) or _G).__VoltMode == "replica"
SIDE = REPLICA and 120 or 0
W, H = 580 + SIDE, REPLICA and 400 or 320
TITLE_H, NAV_H, STATUS_H = 28, REPLICA and 0 or 30, 22
BODY_Y = TITLE_H + NAV_H
BODY_H = H - BODY_Y - STATUS_H
PAD = 10
CW = W - SIDE - PAD * 2

FOLDER = "VoltUI"
SCRIPTS_DIR = FOLDER .. "/scripts"
local SETTINGS_FILE = FOLDER .. "/settings.json"
WORKSPACE_FILE = FOLDER .. "/workspace.json"

-- Volt logo (128px PNG). Written to VoltUI/logo.png at startup when the executor allows file access.
local LOGO_B64 = [[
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
]]

-- ---------- themes ----------
SLOTS = { "bg", "editor", "surface", "surface2", "surface3", "border", "track", "text", "sub", "dim", "accent" }

local function c255(x) return math.clamp(math.floor(x + 0.5), 0, 255) end
local function shade(rgb, d) return Color3.fromRGB(c255(rgb[1] + d), c255(rgb[2] + d), c255(rgb[3] + d)) end
local function mix(a, b, t)
	return Color3.fromRGB(c255(a[1] + (b[1] - a[1]) * t), c255(a[2] + (b[2] - a[2]) * t), c255(a[3] + (b[3] - a[3]) * t))
end

-- name, background rgb, accent rgb, (optional) text rgb
local THEME_DEFS = {
	{ "Volt Purple", { 13, 11, 20 },  { 138, 93, 246 } },
	{ "Amethyst",    { 18, 14, 28 },  { 178, 125, 255 } },
	{ "Royal",       { 12, 10, 30 },  { 110, 80, 255 } },
	{ "Orchid",      { 24, 12, 30 },  { 214, 100, 240 } },
	{ "Midnight",    { 10, 14, 26 },  { 88, 130, 255 } },
	{ "Ocean",       { 8, 18, 24 },   { 30, 190, 210 } },
	{ "Ice",         { 12, 18, 28 },  { 140, 205, 255 } },
	{ "Forest",      { 10, 20, 14 },  { 60, 200, 120 } },
	{ "Matcha",      { 16, 20, 12 },  { 150, 205, 100 } },
	{ "Cyber",       { 6, 12, 8 },    { 0, 235, 120 }, { 205, 255, 225 } },
	{ "Gold",        { 20, 17, 10 },  { 240, 190, 60 } },
	{ "Sunset",      { 24, 14, 12 },  { 255, 140, 60 } },
	{ "Crimson",     { 22, 10, 12 },  { 230, 60, 70 } },
	{ "Rose",        { 26, 14, 18 },  { 244, 143, 177 } },
	{ "Sakura",      { 24, 16, 22 },  { 255, 175, 205 } },
	{ "Nord",        { 46, 52, 64 },  { 136, 192, 208 } },
	{ "Dracula",     { 40, 42, 54 },  { 189, 147, 249 } },
	{ "Gruvbox",     { 40, 40, 40 },  { 250, 189, 47 } },
	{ "Slate",       { 30, 34, 42 },  { 120, 160, 220 } },
	{ "Mocha",       { 30, 22, 20 },  { 210, 150, 110 } },
	{ "Graphite",    { 18, 18, 21 },  { 170, 170, 182 } },
	{ "AMOLED",      { 0, 0, 0 },     { 160, 130, 255 } },
}

local function buildTheme(def)
	local bg, ac = def[2], def[3]
	local text = def[4] or { 236, 236, 246 }
	local sf = def[5] or { bg[1] + 8, bg[2] + 8, bg[3] + 8 }
	local th = {
		name = def[1],
		bg = shade(bg, 0), editor = shade(bg, 3), surface = shade(sf, 0), surface2 = shade(sf, 8),
		surface3 = shade(sf, 19), border = shade(sf, 29), track = shade(sf, 40),
		text = Color3.fromRGB(text[1], text[2], text[3]),
		sub = mix(text, bg, 0.42), dim = mix(text, bg, 0.66),
		accent = Color3.fromRGB(ac[1], ac[2], ac[3]),
	}
	-- every slot must be a unique color (the theme switcher maps old slots to new ones by value)
	local seen = {}
	for _, k in ipairs(SLOTS) do
		local c = th[k]
		local r, g, b = c255(c.R * 255), c255(c.G * 255), c255(c.B * 255)
		local guard = 0
		while seen[r .. "," .. g .. "," .. b] and guard < 30 do
			b = math.min(255, b + 1)
			guard += 1
		end
		seen[r .. "," .. g .. "," .. b] = true
		th[k] = Color3.fromRGB(r, g, b)
	end
	return th
end

if REPLICA then THEME_DEFS[1] = { "Volt", { 12, 12, 16 }, { 150, 75, 255 }, { 215, 215, 230 } } end
THEMES = {}
THEME_DEFS[#THEME_DEFS + 1] = { "Aurora", { 10, 18, 24 }, { 64, 224, 190 } }
THEME_DEFS[#THEME_DEFS + 1] = { "Ember", { 24, 14, 12 }, { 255, 110, 50 } }
THEME_DEFS[#THEME_DEFS + 1] = { "Candy Cane", { 26, 14, 18 }, { 235, 60, 80 } }
THEME_DEFS[#THEME_DEFS + 1] = { "Delta", { 23, 23, 25 }, { 142, 209, 252 }, { 244, 246, 250 }, { 34, 34, 38 } }
THEME_DEFS[#THEME_DEFS + 1] = { "Solara", { 17, 17, 19 }, { 155, 135, 220 }, { 236, 236, 242 }, { 38, 42, 50 } }
THEME_DEFS[#THEME_DEFS + 1] = { "Xeno", { 10, 13, 24 }, { 57, 139, 255 }, { 232, 237, 245 }, { 27, 34, 49 } }
THEME_DEFS[#THEME_DEFS + 1] = { "Wave", { 6, 10, 28 }, { 0, 220, 255 }, { 232, 243, 255 }, { 13, 26, 58 } }
THEME_DEFS[#THEME_DEFS + 1] = { "Codex", { 20, 20, 20 }, { 170, 85, 144 }, { 242, 240, 242 }, { 32, 32, 32 } }
THEME_DEFS[#THEME_DEFS + 1] = { "Arceus X", { 9, 8, 13 }, { 139, 92, 246 }, { 242, 238, 255 }, { 27, 18, 42 } }
THEME_DEFS[#THEME_DEFS + 1] = { "Hydrogen", { 11, 12, 13 }, { 40, 205, 225 }, { 232, 238, 240 }, { 30, 33, 36 } }
THEME_DEFS[#THEME_DEFS + 1] = { "Fluxus", { 28, 27, 32 }, { 145, 95, 250 }, { 238, 236, 242 }, { 43, 34, 56 } }
THEME_DEFS[#THEME_DEFS + 1] = { "Krnl", { 25, 25, 25 }, { 112, 108, 230 }, { 232, 232, 236 }, { 37, 37, 37 } }
THEME_DEFS[#THEME_DEFS + 1] = { "Synapse X", { 16, 16, 16 }, { 46, 204, 113 }, { 244, 246, 244 }, { 27, 27, 27 } }
THEME_DEFS[#THEME_DEFS + 1] = { "Velocity", { 23, 23, 26 }, { 255, 92, 52 }, { 244, 242, 242 }, { 35, 39, 47 } }
THEME_DEFS[#THEME_DEFS + 1] = { "My theme", { 16, 14, 24 }, { 138, 93, 246 } }
for i, d in ipairs(THEME_DEFS) do THEMES[i] = buildTheme(d) end
SKINS = {
	["Delta"] = { font = 1, corner = 1.2, border = 1, glow = 0.45, alpha = 1.0, tint = { 190,205,235 }, second = { 255, 255, 255 } },
	["Solara"] = { font = 2, corner = 0.7, border = 1, glow = 0.25, alpha = 1.0, tint = { 225,220,240 }, second = { 192, 198, 208 } },
	["Xeno"] = { font = 6, corner = 0.35, border = 1, glow = 0.3, alpha = 1.0, tint = { 255,255,255 }, second = { 95, 160, 120 } },
	["Wave"] = { font = 7, corner = 1.4, border = 2, glow = 0.6, alpha = 1.0, tint = { 150,200,255 }, second = { 30, 120, 210 } },
	["Codex"] = { font = 5, corner = 1.6, border = 1, glow = 0.35, alpha = 1.0, tint = { 235,240,250 }, second = { 220, 150, 205 } },
	["Arceus X"] = { font = 5, corner = 1.6, border = 2, glow = 0.5, alpha = 0.86, tint = { 205,185,235 }, second = { 182, 154, 255 } },
	["Hydrogen"] = { font = 4, corner = 0.8, border = 1, glow = 0.15, alpha = 1.0, tint = { 255,255,255 }, second = { 170, 220, 240 } },
	["Fluxus"] = { font = 3, corner = 1.0, border = 2, glow = 0.7, alpha = 1.0, tint = { 175,140,225 }, second = { 232, 75, 200 } },
	["Krnl"] = { font = 2, corner = 0.4, border = 1, glow = 0.6, alpha = 1.0, tint = { 240,240,240 }, second = { 196, 196, 202 } },
	["Synapse X"] = { font = 4, corner = 0.0, border = 1, glow = 0.9, alpha = 1.0, tint = { 255,255,255 }, second = { 255, 255, 255 } },
	["Velocity"] = { font = 7, corner = 0.9, border = 1, glow = 0.45, alpha = 1.0, tint = { 215,215,225 }, second = { 255, 255, 255 } },
}
function activeSkin()
	local th = settings and THEMES[settings.theme]
	return th and SKINS[th.name]
end
function hexRGB(h)
	local r, g, b = tostring(h):match("^%s*#?(%x%x)(%x%x)(%x%x)%s*$")
	if r then return { tonumber(r, 16), tonumber(g, 16), tonumber(b, 16) } end
end
function buildCustom(bg, ac, tx)
	bg, ac, tx = hexRGB(bg), hexRGB(ac), hexRGB(tx)
	if not (bg and ac and tx) then return false end
	THEMES[#THEMES] = buildTheme({ "My theme", bg, ac, tx })
	return true
end

ACCENTS = {
	{ "Purple", Color3.fromRGB(138, 93, 246) },
	{ "Blue",   Color3.fromRGB(88, 130, 255) },
	{ "Green",  Color3.fromRGB(50, 200, 120) },
	{ "Red",    Color3.fromRGB(236, 70, 84) },
	{ "Orange", Color3.fromRGB(255, 150, 60) },
	{ "Cyan",   Color3.fromRGB(40, 190, 230) },
	{ "Pink",   Color3.fromRGB(255, 100, 170) },
	{ "Yellow", Color3.fromRGB(250, 205, 70) },
}

-- fonts: role "r" regular, "b" bold, "k" black. Missing enum names fall back to Gotham.
local function enumFont(name, fallback)
	local ok, f = pcall(function() return Enum.Font[name] end)
	if ok and f then return f end
	return fallback
end
GOTHAM, GOTHAM_B, GOTHAM_K = Enum.Font.Gotham, Enum.Font.GothamBold, Enum.Font.GothamBlack
FONT_FAMILIES = {
	{ "Gotham", GOTHAM, GOTHAM_B, GOTHAM_K },
	{ "Source Sans", enumFont("SourceSans", GOTHAM), enumFont("SourceSansBold", GOTHAM_B), enumFont("SourceSansBold", GOTHAM_K) },
	{ "Ubuntu", enumFont("Ubuntu", GOTHAM), enumFont("Ubuntu", GOTHAM_B), enumFont("Ubuntu", GOTHAM_K) },
	{ "Roboto", enumFont("Roboto", GOTHAM), enumFont("Roboto", GOTHAM_B), enumFont("Roboto", GOTHAM_K) },
	{ "Nunito", enumFont("Nunito", GOTHAM), enumFont("Nunito", GOTHAM_B), enumFont("Nunito", GOTHAM_K) },
	{ "Arial", enumFont("Arial", GOTHAM), enumFont("ArialBold", GOTHAM_B), enumFont("ArialBold", GOTHAM_K) },
	{ "Titillium", enumFont("TitilliumWeb", GOTHAM), enumFont("TitilliumWeb", GOTHAM_B), enumFont("TitilliumWeb", GOTHAM_K) },
	{ "Jura", enumFont("Jura", GOTHAM), enumFont("Jura", GOTHAM_B), enumFont("Jura", GOTHAM_K) },
}
EDITOR_FONTS = {
	{ "Code", Enum.Font.Code },
	{ "Roboto Mono", enumFont("RobotoMono", Enum.Font.Code) },
	{ "Source Sans", enumFont("SourceSans", Enum.Font.Code) },
}

-- option lists used by the settings
SIZE_MULT = { 0.75, 0.9, 1.1 }
SIZE_NAMES = { "Small", "Medium", "Large" }
CORNER_NAMES = { "Rounded", "Soft", "Sharp", "Extra round" }
CORNER_FACTOR = { 1, 0.5, 0, 1.6 }
HUB_COUNTS = { 5, 10, 15, 20 }
FILTER_NAMES = { "All messages", "Warnings + errors", "Errors only" }
FIT_NAMES = { "Fill", "Fit", "Stretch" }
TOGGLE_KEYS = { "RightShift", "RightControl", "Insert", "Delete", "Home", "End", "Backquote" }
START_PAGES = { "Editor", "Search", "Home", "Console", "Diagnostics", "Settings", "Credits", "Utility" }
BTN_STYLE_NAMES = { "Volt logo", "Letter V", "Custom image" }
BTN_SHAPE_NAMES = { "Circle", "Rounded", "Square" }

-- ---------- settings ----------
DEFAULTS = {
	-- appearance
	theme = 1, accentOverride = 1, size = 2, opacity = 1, corners = 1, uiFont = 1,
	animations = true, windowBorder = true, showVersion = true,
	-- background
	bgEnabled = true, bgUrl = "", bgStrength = 0.55, bgPanel = 0.35, bgFit = 1,
	-- editor
	highlight = true, lineNumbers = true, wordWrap = false, restoreTabs = true, confirmClose = true,
	cursorInfo = true, hlLimit = 12000, fontSize = 12, editorFont = 1,
	-- execute
	clearOnExecute = false, execTime = true, spawnThread = true, hideOnExecute = false,
	-- hub
	thumbs = true, autoLoadHub = true, hubResults = 4, hideKey = false, hidePaid = false,
	verifiedOnly = false, confirmHub = false,
	-- console
	captureOutput = true, timestamps = true, newestFirst = true, maxLines = 150, outFilter = 1,
	consoleFontSize = 11,
	-- interface
	toasts = true, toastTime = 3, toastMax = 3, floatBtn = true, toggleKey = 1, lockWindow = false,
	rememberPos = true, posX = 0, posY = 0, startMinimized = false, startPage = 1, statsBar = true,
	toggleKeyName = "RightShift", deviceMode = 1, modeApplied = false, floatExec = false,
	execBtnX = 12, execBtnY = 60, execRunsSelection = true,
	-- open / close button
	btnStyle = 1, btnImage = "", btnSize = 40, btnOpacity = 1, btnShape = 1, btnBorder = true,
	btnLock = false, larp = 1, larpLogo = "", larpSaved = "", queueOnTp = false, breakMins = 1, borderSize = 1, borderGlow = 0.4, customBg = "#100E18", customAccent = "#8A5DF6", customText = "#ECECF6", btnRemember = true, btnX = 12, btnY = -20,
	-- extras
	fxDim = 0, fxBlur = false, fxBlurSize = 12, wmOn = false, wmCorner = 2, wmFps = true, wmPlayers = false, wmTime = true, wm24 = true,
	chOn = false, chSize = 8, chGap = 4, chThick = 2, chColor = 1, chDot = false,
	larpTheme = true, customName = "",
	pfxStyle = 1, pfxCount = 30, pfxSpeed = 1, pfxSize = 3, pfxAlpha = 0.4, pfxAccent = false,
	keysOn = false, keysCorner = 3, keysSize = 26, graphOn = false, graphCorner = 4,
	wmSize = 12, wmPing = false, wmSession = false, chAlpha = 1, chSpin = 0,
	cfOn = false, cfSat = 0, cfCon = 0, cfBright = 0, cfTint = 1, barsOn = false, barsSize = 50,
	wmText = "", keysAlpha = 1, keysCps = false, graphScale = 1,
	privAsk = true, privAskAll = false,
	-- privacy
	privacyMode = false, privHwid = true, privIdentity = true, privWebhooks = true, privIp = true, privClipboard = true,
	-- game
	fpsUnlock = false, fpsCap = 240, antiAfk = false,
	animSpeed = 2, pageAnim = 1, hoverFx = true, openAnim = true, rgbBorder = false, gradAngle = 90, scrollSize = 3,
	ovOn = false, ovCorner = 2, ovAlpha = 0.1, ovFps = true, ovLow = true, ovPing = true, ovMem = true,
	ovPlayers = true, ovSession = true, ovServer = false, ovClock = true, ovPos = false,
	edSuggest = true, edIndent = true, edPairs = true, edCheck = true,
}
settings = {}
for k, v in pairs(DEFAULTS) do settings[k] = v end

C = { good = Color3.fromRGB(80, 214, 140), bad = Color3.fromRGB(255, 92, 104), warn = Color3.fromRGB(255, 190, 80) }

function clampSettings()
	settings.theme = math.clamp(math.floor(settings.theme), 1, #THEMES)
	settings.accentOverride = math.clamp(math.floor(settings.accentOverride), 1, #ACCENTS + 1)
	settings.size = math.clamp(math.floor(settings.size), 1, #SIZE_MULT)
	settings.corners = math.clamp(math.floor(settings.corners), 1, #CORNER_FACTOR)
	settings.uiFont = math.clamp(math.floor(settings.uiFont), 1, #FONT_FAMILIES)
	settings.editorFont = math.clamp(math.floor(settings.editorFont), 1, #EDITOR_FONTS)
	settings.hubResults = math.clamp(math.floor(settings.hubResults), 1, #HUB_COUNTS)
	settings.outFilter = math.clamp(math.floor(settings.outFilter), 1, #FILTER_NAMES)
	settings.bgFit = math.clamp(math.floor(settings.bgFit), 1, #FIT_NAMES)
	settings.toggleKey = math.clamp(math.floor(settings.toggleKey), 1, #TOGGLE_KEYS)
	settings.startPage = math.clamp(math.floor(settings.startPage), 1, #START_PAGES)
	settings.opacity = math.clamp(settings.opacity, 0.5, 1)
	settings.bgStrength = math.clamp(settings.bgStrength, 0.1, 1)
	settings.bgPanel = math.clamp(settings.bgPanel, 0, 0.9)
	settings.fontSize = math.clamp(math.floor(settings.fontSize), 10, 20)
	settings.consoleFontSize = math.clamp(math.floor(settings.consoleFontSize), 9, 16)
	settings.hlLimit = math.clamp(math.floor(settings.hlLimit), 2000, 30000)
	settings.maxLines = math.clamp(math.floor(settings.maxLines), 50, 500)
	settings.toastTime = math.clamp(settings.toastTime, 1, 8)
	settings.toastMax = math.clamp(math.floor(settings.toastMax), 1, 5)
	settings.fpsCap = math.clamp(math.floor(settings.fpsCap), 30, 500)
	settings.btnStyle = math.clamp(math.floor(settings.btnStyle), 1, #BTN_STYLE_NAMES)
	settings.btnShape = math.clamp(math.floor(settings.btnShape), 1, #BTN_SHAPE_NAMES)
	settings.btnSize = math.clamp(math.floor(settings.btnSize), 28, 72)
	settings.btnOpacity = math.clamp(settings.btnOpacity, 0.3, 1)
end

function applyThemeColors()
	local th = THEMES[settings.theme] or THEMES[1]
	for _, k in ipairs(SLOTS) do C[k] = th[k] end
	if settings.accentOverride > 1 then C.accent = ACCENTS[settings.accentOverride - 1][2] end
end

-- ---------- helpers ----------
conns = {}
function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(conns, c)
	return c
end

function new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	inst.Parent = parent
	return inst
end

function round(inst, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 6) }, inst)
end

function stroke(inst, color, transparency, thickness)
	return new("UIStroke", {
		Color = color or C.border,
		Transparency = transparency or 0,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, inst)
end

function tween(inst, t, props)
	TweenService:Create(inst, TweenInfo.new(settings.animations and t * (({ 1.7, 1, 0.55 })[settings.animSpeed] or 1) or 0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

-- accent-colored things register here so accent/theme changes recolor them live
accentHooks = {}
function hook(fn)
	table.insert(accentHooks, fn)
	fn()
end
function acc(inst, prop)
	hook(function() if inst.Parent then inst[prop] = C.accent end end)
	return inst
end

local orderCounters = {}
function nextOrder(parent)
	orderCounters[parent] = (orderCounters[parent] or 0) + 1
	return orderCounters[parent]
end

function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1
		or i.UserInputType == Enum.UserInputType.Touch
end
function isMove(i)
	return i.UserInputType == Enum.UserInputType.MouseMovement
		or i.UserInputType == Enum.UserInputType.Touch
end

function compile(src)
	if type(loadstring) ~= "function" then
		return nil, "loadstring is not available in this executor"
	end
	local fn, err = loadstring(src)
	local genv = (getgenv and getgenv()) or _G
	local state = genv.__VoltPrivacyState
	if fn and state and state.identity and getfenv and setfenv then
		pcall(function()
			local base = getfenv(fn)
			local function blocked() return "Blocked", "" end
			setfenv(fn, setmetatable({ identifyexecutor = blocked, getexecutorname = blocked }, { __index = base, __newindex = base }))
		end)
	end
	return fn, err
end

local req = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
getAsset = getcustomasset or getsynasset

local BROWSER_HEADERS = {
	["User-Agent"] = "Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36",
	["Accept"] = "application/json, image/*, text/plain, */*",
	["Referer"] = "https://scriptblox.com/",
}
lastNetError = ""

-- one place for every download: the executor's request() first (browser-like headers),
-- then game:HttpGet. lastNetError explains the failure when it returns nil.
local function httpRequest(url)
	local errs = {}
	if type(req) == "function" then
		local ok, r = pcall(req, { Url = url, Method = "GET", Headers = BROWSER_HEADERS })
		if ok and type(r) == "table" then
			local code = r.StatusCode
			if (code == nil or code == 200) and type(r.Body) == "string" and #r.Body > 0 then
				lastNetError = ""
				return r.Body
			end
			errs[#errs + 1] = "HTTP " .. tostring(code or "?")
		elseif not ok then
			errs[#errs + 1] = "request: " .. string.sub(tostring(r), 1, 60)
		end
	end
	local ok, res = pcall(function() return game:HttpGet(url) end)
	if ok and type(res) == "string" and #res > 0 then
		lastNetError = ""
		return res
	end
	if not ok then errs[#errs + 1] = string.sub(tostring(res), 1, 80) end
	lastNetError = table.concat(errs, " | ")
	return nil
end
function fetch(url) return httpRequest(url) end
function fetchBinary(url) return httpRequest(url) end

function esc(s)
	return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

function hashStr(s)
	local h = 5381
	for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
	return string.format("%08x", h)
end

function ensureDir(path)
	pcall(function()
		if isfolder and makefolder and not isfolder(path) then makefolder(path) end
	end)
end
function ensureFolder() ensureDir(FOLDER) end

function readJson(path)
	local ok, data = pcall(function()
		if type(readfile) == "function" and type(isfile) == "function" and isfile(path) then
			return HttpService:JSONDecode(readfile(path))
		end
	end)
	if ok then return data end
	return nil
end

voltShredded = false
function writeJson(path, tbl)
	if voltShredded or type(writefile) ~= "function" then return false end
	ensureFolder()
	return (pcall(function() writefile(path, HttpService:JSONEncode(tbl)) end))
end

function debouncer(delay, fn)
	local token = 0
	return function()
		token += 1
		local t = token
		task.delay(delay, function() if t == token then fn() end end)
	end
end

-- load saved settings, then pick the theme colors
do
	local d = readJson(SETTINGS_FILE)
	if type(d) == "table" then
		for k, v in pairs(d) do
			if DEFAULTS[k] ~= nil and type(v) == type(DEFAULTS[k]) then settings[k] = v end
		end
	end
	buildCustom(settings.customBg, settings.customAccent, settings.customText)
	clampSettings()
	applyThemeColors()
end
saveSettings = debouncer(0.6, function() writeJson(SETTINGS_FILE, settings) end)

execName = "Unknown executor"
pcall(function()
	if type(identifyexecutor) == "function" then
		local n, v = identifyexecutor()
		if n then execName = tostring(n) .. (v and (" " .. tostring(v)) or "") end
	end
end)

-- base64 -> bytes (for the embedded logo)
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
function b64decode(s)
	s = s:gsub("%s", "")
	local lookup = {}
	for i = 1, #B64 do lookup[B64:byte(i)] = i - 1 end
	local out = {}
	for i = 1, #s, 4 do
		local c1, c2, c3, c4 = s:byte(i, i + 3)
		local v1, v2, v3, v4 = lookup[c1], lookup[c2], lookup[c3], lookup[c4]
		if not (v1 and v2) then break end
		local n = bit32.lshift(v1, 18) + bit32.lshift(v2, 12) + bit32.lshift(v3 or 0, 6) + (v4 or 0)
		out[#out + 1] = string.char(bit32.band(bit32.rshift(n, 16), 255))
		if v3 then out[#out + 1] = string.char(bit32.band(bit32.rshift(n, 8), 255)) end
		if v4 then out[#out + 1] = string.char(bit32.band(n, 255)) end
	end
	return table.concat(out)
end

function b64encode(s)
	local out = {}
	for i = 1, #s, 3 do
		local a, b, c = s:byte(i, i + 2)
		local v = a * 65536 + (b or 0) * 256 + (c or 0)
		local c1 = math.floor(v / 262144) % 64
		local c2 = math.floor(v / 4096) % 64
		local c3 = math.floor(v / 64) % 64
		local c4 = v % 64
		out[#out + 1] = B64:sub(c1 + 1, c1 + 1) .. B64:sub(c2 + 1, c2 + 1)
			.. (b and B64:sub(c3 + 1, c3 + 1) or "=") .. (c and B64:sub(c4 + 1, c4 + 1) or "=")
	end
	return table.concat(out)
end

-- (declared above) logoAsset
X.execLogos, X.logoErrors = {}, {}
X.execB64 = {
		["Fluxus"] = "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",
		["Krnl"] = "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",
		["Hydrogen"] = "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",
		["Arceus X"] = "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",
		["Velocity"] = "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",
		["Wave"] = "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",
		["Xeno"] = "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",
		["Codex"] = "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",
		["Delta"] = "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",
		["Solara"] = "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",
		["Synapse X"] = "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",
	}
do
	-- used for the Volt logo and every executor logo: write the file, then load it
	local function loadLogo(name, data)
		if type(writefile) ~= "function" or type(getAsset) ~= "function" then return nil end
		local path = FOLDER .. "/" .. name .. ".png"
		local ok, result = pcall(function()
			writefile(path, b64decode(data))
			return getAsset(path)
		end)
		if ok and result then return result end
		table.insert(X.logoErrors, name .. " failed: " .. tostring(result))
	end
	ensureFolder()
	logoAsset = loadLogo("logo", LOGO_B64)
	for n, data in pairs(X.execB64) do
		X.execLogos[n] = loadLogo("logo_" .. (n:gsub("%s", "_")) .. "_v2", data)
	end
end

-- logo image, or a tinted "V" tile when the executor can't load custom images
function makeLogo(parent, size, pos, corner)
	X.logos = X.logos or {}
	if logoAsset then
		local img = new("ImageLabel", {
			Size = size,
			Position = pos,
			BackgroundColor3 = Color3.fromRGB(23, 23, 23),
			BorderSizePixel = 0,
			Image = logoAsset,
			ScaleType = Enum.ScaleType.Fit,
		}, parent)
		img:SetAttribute("NoTheme", true)
		round(img, corner)
		table.insert(X.logos, img)
		return img
	end
	local f = new("Frame", { Size = size, Position = pos, BorderSizePixel = 0 }, parent)
	acc(f, "BackgroundColor3")
	round(f, corner)
	new("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "V",
		Font = Enum.Font.GothamBlack,
		TextSize = 14,
		TextColor3 = Color3.new(1, 1, 1),
	}, f)
	table.insert(X.logos, f)
	return f
end

-- ---------- syntax highlighting ----------
local function hex(c)
	return string.format("#%02x%02x%02x",
		math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local SYN = {
	keyword = hex(Color3.fromRGB(199, 146, 234)),
	builtin = hex(Color3.fromRGB(130, 170, 255)),
	string  = hex(Color3.fromRGB(195, 232, 141)),
	number  = hex(Color3.fromRGB(247, 140, 108)),
	comment = hex(Color3.fromRGB(92, 99, 112)),
}
local function toSet(list)
	local s = {}
	for _, k in ipairs(list) do s[k] = true end
	return s
end
local KEYWORDS = toSet({
	"and", "break", "do", "else", "elseif", "end", "false", "for", "function", "goto", "if", "in",
	"local", "nil", "not", "or", "repeat", "return", "then", "true", "until", "while", "continue",
})
local BUILTINS = toSet({
	"game", "workspace", "script", "print", "warn", "error", "pcall", "xpcall", "loadstring", "require",
	"pairs", "ipairs", "next", "select", "type", "typeof", "tostring", "tonumber", "setmetatable",
	"getmetatable", "rawget", "rawset", "task", "string", "table", "math", "os", "coroutine", "Instance",
	"Vector3", "Vector2", "CFrame", "Color3", "UDim2", "UDim", "Enum", "getgenv", "getrenv", "Drawing",
	"wait", "spawn", "delay", "tick", "shared", "_G",
})

function highlight(src)
	local out, buf = {}, {}
	local function flush()
		if #buf > 0 then
			out[#out + 1] = esc(table.concat(buf))
			buf = {}
		end
	end
	local function colored(text, color)
		flush()
		out[#out + 1] = '<font color="' .. color .. '">' .. esc(text) .. "</font>"
	end

	local i, len = 1, #src
	while i <= len do
		local c = src:sub(i, i)
		if c == "-" and src:sub(i + 1, i + 1) == "-" then
			local lvl = src:match("^%-%-%[(=*)%[", i)
			local e
			if lvl then
				local _, ce = src:find("]" .. lvl .. "]", i, true)
				e = ce or len
			else
				local nl = src:find("\n", i, true)
				e = nl and (nl - 1) or len
			end
			colored(src:sub(i, e), SYN.comment)
			i = e + 1
		elseif c == '"' or c == "'" then
			local j = i + 1
			while j <= len do
				local d = src:sub(j, j)
				if d == "\\" then
					j += 2
				elseif d == c then
					break
				elseif d == "\n" then
					j -= 1
					break
				else
					j += 1
				end
			end
			if j > len then j = len end
			colored(src:sub(i, j), SYN.string)
			i = j + 1
		elseif c == "[" and src:match("^%[(=*)%[", i) then
			local lvl = src:match("^%[(=*)%[", i)
			local _, ce = src:find("]" .. lvl .. "]", i, true)
			local e = ce or len
			colored(src:sub(i, e), SYN.string)
			i = e + 1
		elseif c:match("%d") then
			local s, e = src:find("^0[xX]%x+", i)
			if not s then s, e = src:find("^%d+%.?%d*[eE]?[%+%-]?%d*", i) end
			colored(src:sub(i, e), SYN.number)
			i = e + 1
		elseif c:match("[%a_]") then
			local _, e = src:find("^[%a_][%w_]*", i)
			local word = src:sub(i, e)
			local prev = src:sub(i - 1, i - 1)
			if KEYWORDS[word] then
				colored(word, SYN.keyword)
			elseif BUILTINS[word] and prev ~= "." and prev ~= ":" then
				colored(word, SYN.builtin)
			else
				buf[#buf + 1] = word
			end
			i = e + 1
		else
			buf[#buf + 1] = c
			i += 1
		end
	end
	flush()
	return table.concat(out)
end


end

local gui, cam, vp, fitScale, root, rootStroke, uiScale, bgImage, makeDraggable, verChip, closeBtn, maxBtn, minBtn, windowYShift, navBar
local body, statusBar, statsLabel, setStatus, execEntries, outEntries, consolePlain, execLabel, execScroll, outLabel, outScroll, renderConsole, log, addOutput, runSource
local makeButton, button, label, sectionHeader, ensureHubLoaded, refreshHome, showPage, addPage
do
-- ---------- root gui ----------
local function candidateHosts()
	local list = {}
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and h then list[#list + 1] = h end
	end
	local ok, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok and cg then list[#list + 1] = cg end
	local pg = lp:FindFirstChildOfClass("PlayerGui")
	if pg then list[#list + 1] = pg end
	return list
end
local hosts = candidateHosts()
for _, h in ipairs(hosts) do
	pcall(function()
		local old = h:FindFirstChild("VoltExecutor")
		if old then old:Destroy() end
	end)
end

gui = new("ScreenGui", {
	Name = "VoltExecutor",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999,
	IgnoreGuiInset = true,
}, nil)
local attached = false
for _, h in ipairs(hosts) do
	local ok = pcall(function() gui.Parent = h end)
	if ok and gui.Parent ~= nil then
		attached = true
		break
	end
end
if not attached then error("Volt couldn't attach its window to the game (no usable GUI container)") end

cam = Workspace.CurrentCamera
vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
if vp.X < 300 or vp.Y < 200 then vp = Vector2.new(1280, 720) end
function fitScale(m)
	-- same footprint as the Delta reskin; "Medium" matches it
	local tw = math.clamp(math.floor(vp.X * 0.82), 460, 820)
	local th = math.clamp(math.floor(vp.Y * 0.86), 280, 560)
	local fit = math.min(tw / W, th / H) * (m / 0.9)
	return math.max(0.4, math.min(fit, (vp.X - 16) / W, (vp.Y - 16) / H))
end

root = new("Frame", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, settings.rememberPos and settings.posX or 0, 0.5, settings.rememberPos and settings.posY or 0),
	Size = UDim2.new(0, W, 0, H),
	BackgroundColor3 = C.bg,
	BorderSizePixel = 0,
	Active = true,
	ClipsDescendants = true,
}, gui)
round(root, 10)
rootStroke = stroke(root, C.accent, 0.7)
acc(rootStroke, "Color")
uiScale = new("UIScale", { Scale = fitScale(SIZE_MULT[settings.size]) }, root)

-- custom background image (set up in Settings > Background)
bgImage = new("ImageLabel", {
	Name = "Background",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Image = "",
	ScaleType = Enum.ScaleType.Crop,
	ImageTransparency = 0.45,
	Visible = false,
	ZIndex = 0,
}, root)
round(bgImage, 10)

-- drag helper (title bar drags the window, floating button drags itself)
function makeDraggable(handle, target, onTap, onEnd, isLocked)
	local dragging, startInput, startPos = false, nil, nil
	local locked = false
	connect(handle.InputBegan, function(i)
		if isPress(i) then
			locked = (isLocked and isLocked()) and true or false
			dragging = true
			startInput = i.Position
			startPos = target.Position
		end
	end)
	connect(UIS.InputChanged, function(i)
		if dragging and not locked and isMove(i) then
			local d = i.Position - startInput
			target.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y
			)
		end
	end)
	connect(UIS.InputEnded, function(i)
		if dragging and isPress(i) then
			dragging = false
			if onTap and (i.Position - startInput).Magnitude < 6 then onTap() end
			if onEnd and not locked then onEnd() end
		end
	end)
end

-- ---------- title bar ----------
local topbar = new("Frame", {
	Name = "topbar",
	Size = UDim2.new(1, 0, 0, TITLE_H),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
}, root)
round(topbar, 10)
new("Frame", {
	Name = "fill",
	Position = UDim2.new(0, 0, 1, -10),
	Size = UDim2.new(1, 0, 0, 10),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
}, topbar)

makeLogo(topbar, UDim2.new(0, 20, 0, 20), UDim2.new(0, 8, 0, 4), 5)
new("TextLabel", {
	Position = UDim2.new(0, 34, 0, 0),
	Size = UDim2.new(0, 44, 1, 0),
	BackgroundTransparency = 1,
	Text = "Volt",
	Font = Enum.Font.GothamBlack,
	TextSize = 14,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
}, topbar)
verChip = new("TextLabel", {
	Position = UDim2.new(0, 72, 0.5, -8),
	Size = UDim2.new(0, 32, 0, 16),
	BackgroundColor3 = C.surface2,
	BorderSizePixel = 0,
	Text = "v" .. VERSION,
	Font = Enum.Font.GothamBold,
	TextSize = 10,
	TextColor3 = C.sub,
}, topbar)
round(verChip, 8)

local function winButton(text, xFromRight, hoverColor)
	local b = new("TextButton", {
		Position = UDim2.new(1, -xFromRight, 0.5, -10),
		Size = UDim2.new(0, 28, 0, 20),
		BackgroundColor3 = hoverColor or C.surface3,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = C.sub,
	}, topbar)
	round(b, 5)
	b.MouseEnter:Connect(function() tween(b, 0.12, { BackgroundTransparency = 0, TextColor3 = C.text }) end)
	b.MouseLeave:Connect(function() tween(b, 0.12, { BackgroundTransparency = 1, TextColor3 = C.sub }) end)
	return b
end
closeBtn = winButton("x", 34, C.bad)
maxBtn = winButton("+", 66)
minBtn = winButton("-", 98)

windowYShift = 0 -- how far minimizing moved the window's center (so the saved position is the open one)
local saveWindowPos = debouncer(0.5, function()
	settings.posX = root.Position.X.Offset
	settings.posY = root.Position.Y.Offset - windowYShift
	saveSettings()
end)
makeDraggable(topbar, root, nil, function()
	if settings.rememberPos then saveWindowPos() end
end, function() return settings.lockWindow end)

-- ---------- nav bar (top tabs) ----------
navBar = new("Frame", {
	Position = UDim2.new(0, 0, 0, TITLE_H),
	Size = REPLICA and UDim2.new(0, SIDE, 0, BODY_H) or UDim2.new(1, 0, 0, NAV_H),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
}, root)
new("Frame", {
	Position = REPLICA and UDim2.new(1, -1, 0, 0) or UDim2.new(0, 0, 1, -1),
	Size = REPLICA and UDim2.new(0, 1, 1, 0) or UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = C.border,
	BorderSizePixel = 0,
}, navBar)
local navIndicator = new("Frame", {
	Position = REPLICA and UDim2.new(0, 4, 0, 13) or UDim2.new(0, PAD + 10, 1, -2),
	Size = REPLICA and UDim2.new(0, 3, 0, 18) or UDim2.new(0, 58, 0, 2),
	BorderSizePixel = 0,
}, navBar)
acc(navIndicator, "BackgroundColor3")
round(navIndicator, 1)

body = new("Frame", {
	Position = UDim2.new(0, SIDE, 0, BODY_Y),
	Size = UDim2.new(1, -SIDE, 0, BODY_H),
	BackgroundTransparency = 1,
}, root)

-- ---------- status bar ----------
statusBar = new("Frame", {
	Position = UDim2.new(0, 0, 1, -STATUS_H),
	Size = UDim2.new(1, 0, 0, STATUS_H),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
}, root)
round(statusBar, 10)
new("Frame", {
	Name = "fill",
	Size = UDim2.new(1, 0, 0, 10),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
}, statusBar)
new("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = C.border,
	BorderSizePixel = 0,
}, statusBar)

local statusDot = new("Frame", {
	Position = UDim2.new(0, PAD, 0.5, -3),
	Size = UDim2.new(0, 6, 0, 6),
	BackgroundColor3 = C.good,
	BorderSizePixel = 0,
}, statusBar)
round(statusDot, 3)
local statusText = new("TextLabel", {
	Position = UDim2.new(0, PAD + 12, 0, 0),
	Size = UDim2.new(0, 250, 1, 0),
	BackgroundTransparency = 1,
	Text = "Ready",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = C.sub,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, statusBar)
statsLabel = new("TextLabel", {
	Position = UDim2.new(1, -PAD - 292, 0, 0),
	Size = UDim2.new(0, 260, 1, 0),
	BackgroundTransparency = 1,
	Text = "",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = C.dim,
	TextXAlignment = Enum.TextXAlignment.Right,
	TextTruncate = Enum.TextTruncate.AtEnd,
}, statusBar)

local frames, lastT = 0, os.clock()
connect(RunService.RenderStepped, function()
	frames += 1
	local now = os.clock()
	if now - lastT >= 0.5 then
		statsLabel.Text = string.format("FPS %d   |   %s   |   Place %s",
			math.floor(frames / (now - lastT) + 0.5), execName, tostring(game.PlaceId))
		frames, lastT = 0, now
	end
end)

-- ---------- toasts ----------
local toastHost = new("Frame", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -PAD, 1, -STATUS_H - 8),
	Size = UDim2.new(0, 250, 0, 170),
	BackgroundTransparency = 1,
	ZIndex = 50,
}, root)
toastHost:SetAttribute("NoLarp", true)
new("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
}, toastHost)

local toastCount = 0
local function toast(msg, kind)
	if not settings.toasts then return end
	toastCount += 1
	local color = (kind == "err" and C.bad) or (kind == "ok" and C.good) or C.accent

	local live = {}
	for _, ch in ipairs(toastHost:GetChildren()) do
		if ch:IsA("Frame") then table.insert(live, ch) end
	end
	while #live >= settings.toastMax do
		table.remove(live, 1):Destroy()
	end

	local t = new("Frame", {
		Size = UDim2.new(0, 250, 0, 34),
		BackgroundColor3 = C.surface2,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = toastCount,
	}, toastHost)
	round(t, 8)
	local st = stroke(t, C.border, 1)
	local bar = new("Frame", {
		Position = UDim2.new(0, 6, 0, 6),
		Size = UDim2.new(0, 3, 1, -12),
		BackgroundColor3 = color,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, t)
	round(bar, 2)
	local txt = new("TextLabel", {
		Position = UDim2.new(0, 16, 0, 0),
		Size = UDim2.new(1, -22, 1, 0),
		BackgroundTransparency = 1,
		Text = tostring(msg),
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = C.text,
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, t)

	tween(t, 0.2, { BackgroundTransparency = 0 })
	tween(st, 0.2, { Transparency = 0.3 })
	tween(bar, 0.2, { BackgroundTransparency = 0 })
	tween(txt, 0.2, { TextTransparency = 0 })

	task.delay(settings.toastTime, function()
		if not t.Parent then return end
		tween(t, 0.25, { BackgroundTransparency = 1 })
		tween(st, 0.25, { Transparency = 1 })
		tween(bar, 0.25, { BackgroundTransparency = 1 })
		tween(txt, 0.25, { TextTransparency = 1 })
		task.delay(0.3, function() if t.Parent then t:Destroy() end end)
	end)
end

-- ---------- status + the two consoles ----------
function setStatus(text, kind)
	statusText.Text = tostring(text)
	statusDot.BackgroundColor3 = (kind == "err" and C.bad) or (kind == "busy" and C.warn) or C.good
end

execEntries, outEntries = {}, {}
consolePlain = { exec = "", out = "" }
-- (declared above) execLabel, execScroll, outLabel, outScroll
local renderQueued = { exec = false, out = false }

function renderConsole(which)
	local list = (which == "exec") and execEntries or outEntries
	local lbl = (which == "exec") and execLabel or outLabel
	local scr = (which == "exec") and execScroll or outScroll
	if not lbl then return end
	local rich, plain = {}, {}
	local minLevel = (which == "out") and settings.outFilter or 1
	for i = #list, 1, -1 do
		local e = list[i]
		if e.level >= minLevel then
			local ts = settings.timestamps and ('<font color="#5a5a78">' .. e.t .. "</font>  ") or ""
			rich[#rich + 1] = ts .. '<font color="' .. e.color .. '">' .. esc(e.text) .. "</font>"
			plain[#plain + 1] = (settings.timestamps and (e.t .. "  ") or "") .. e.text
			if #rich >= settings.maxLines then break end
		end
	end
	if not settings.newestFirst then
		local n = #rich
		for a = 1, math.floor(n / 2) do
			rich[a], rich[n - a + 1] = rich[n - a + 1], rich[a]
			plain[a], plain[n - a + 1] = plain[n - a + 1], plain[a]
		end
	end
	lbl.Text = table.concat(rich, "\n")
	consolePlain[which] = table.concat(plain, "\n")
	if settings.newestFirst then
		scr.CanvasPosition = Vector2.new(0, 0)
	else
		task.defer(function()
			if scr.Parent then scr.CanvasPosition = Vector2.new(0, math.max(0, scr.AbsoluteCanvasSize.Y)) end
		end)
	end
end

local function queueRender(which)
	if renderQueued[which] then return end
	renderQueued[which] = true
	task.delay(0.1, function()
		renderQueued[which] = false
		renderConsole(which)
	end)
end

local function addEntry(which, text, color, level)
	local list = (which == "exec") and execEntries or outEntries
	list[#list + 1] = { t = os.date("%H:%M:%S"), text = string.sub(tostring(text), 1, 400), color = color, level = level }
	if #list > 500 then table.remove(list, 1) end
	queueRender(which)
end

-- Executor console: everything Volt does (runs, errors, saves, downloads)
function log(msg, kind)
	msg = tostring(msg)
	local color = (kind == "err" and "#ff5c68") or (kind == "ok" and "#50d68c") or "#9a9ab8"
	addEntry("exec", msg, color, kind == "err" and 3 or 1)
	setStatus(msg, kind)
	if kind then toast(msg, kind) end
end

-- Output console: Roblox's own output (print / warn / error) via LogService
function addOutput(msg, mtype)
	local color, level = "#d0d0e2", 1
	if mtype == Enum.MessageType.MessageWarning then
		color, level = "#ffbe50", 2
	elseif mtype == Enum.MessageType.MessageError then
		color, level = "#ff5c68", 3
	elseif mtype == Enum.MessageType.MessageInfo then
		color = "#5aa0ff"
	end
	addEntry("out", msg, color, level)
end

function runSource(name, src)
	local fn, err = compile(src)
	if not fn then return log(name .. ": " .. tostring(err), "err") end
	if settings.clearOnExecute then
		table.clear(execEntries)
		renderConsole("exec")
	end
	setStatus("Executing " .. name .. "...", "busy")
	local function go()
		local t0 = os.clock()
		local ok, e = pcall(fn)
		local ms = math.floor((os.clock() - t0) * 1000 + 0.5)
		if ok then
			log(name .. " executed" .. (settings.execTime and (" in " .. ms .. " ms") or ""), "ok")
			if settings.hideOnExecute and settings.floatBtn then root.Visible = false end
		else
			log(name .. ": " .. tostring(e), "err")
		end
	end
	if settings.spawnThread then task.spawn(go) else go() end
end

-- ---------- UI building blocks ----------
-- variants: "primary" (accent), "secondary", "danger"
function makeButton(parent, text, pos, size, variant)
	variant = variant or "secondary"
	local primary = (variant == "primary")
	local b = new("TextButton", {
		Position = pos,
		Size = size,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = primary and Color3.new(1, 1, 1) or (variant == "danger" and C.bad or C.text),
	}, parent)
	round(b, 6)
	if not primary then stroke(b, C.border, 0.3) end
	local function base() return primary and C.accent or C.surface2 end
	local function hov() return primary and C.accent:Lerp(Color3.new(1, 1, 1), 0.18) or C.surface3 end
	local over = false
	b.MouseEnter:Connect(function() over = true; tween(b, 0.12, { BackgroundColor3 = hov() }) end)
	b.MouseLeave:Connect(function() over = false; tween(b, 0.12, { BackgroundColor3 = base() }) end)
	hook(function() if b.Parent then b.BackgroundColor3 = over and hov() or base() end end)
	return b
end

function button(parent, text, x, y, w, h, variant)
	return makeButton(parent, text, UDim2.new(0, x, 0, y), UDim2.new(0, w, 0, h), variant)
end

function label(parent, text, x, y, w, h, size, color, font, align)
	return new("TextLabel", {
		Position = UDim2.new(0, x, 0, y),
		Size = UDim2.new(0, w, 0, h),
		BackgroundTransparency = 1,
		Text = text,
		Font = font or Enum.Font.GothamBold,
		TextSize = size or 12,
		TextColor3 = color or C.sub,
		TextXAlignment = align or Enum.TextXAlignment.Left,
	}, parent)
end

function sectionHeader(parent, text)
	local h = new("TextLabel", {
		Size = UDim2.new(1, -8, 0, 16),
		BackgroundTransparency = 1,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = C.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = nextOrder(parent),
	}, parent)
	h:SetAttribute("VoltHeader", true)
	return h
end

-- ---------- pages ----------
local pages, navItems = {}, {}
X.pageList = pages
local currentPage = "Editor"
-- (declared above) ensureHubLoaded, refreshHome
local NAV_W = 69

local function refreshNav()
	for n, it in pairs(navItems) do
		it.btn.TextColor3 = (n == currentPage) and C.text or C.sub
	end
end

function showPage(name)
	currentPage = name
	for n, p in pairs(pages) do p.Visible = (n == name) end
	refreshNav()
	local it = navItems[name]
	if it then
		tween(navIndicator, 0.18, {
			Position = REPLICA and UDim2.new(0, 4, 0, it.y + 7) or UDim2.new(0, it.x + 10, 1, -2),
			Size = REPLICA and UDim2.new(0, 3, 0, 18) or UDim2.new(0, NAV_W - 20, 0, 2),
		})
	end
	if name == "Search" and ensureHubLoaded then ensureHubLoaded() end
	if name == "Home" and refreshHome then refreshHome() end
end

function addPage(name, order, scrolling)
	local x = PAD + (order - 1) * (NAV_W + 2)
	local b = new("TextButton", {
		Position = REPLICA and UDim2.new(0, 16, 0, 6 + (order - 1) * 32) or UDim2.new(0, x, 0, 0),
		Size = REPLICA and UDim2.new(1, -20, 0, 32) or UDim2.new(0, NAV_W, 0, NAV_H - 1),
		TextXAlignment = REPLICA and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = name,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = C.sub,
	}, navBar)
	b.MouseEnter:Connect(function() if currentPage ~= name then tween(b, 0.12, { TextColor3 = C.text }) end end)
	b.MouseLeave:Connect(function() if currentPage ~= name then tween(b, 0.12, { TextColor3 = C.sub }) end end)
	navItems[name] = { btn = b, x = x, y = 6 + (order - 1) * 32 }

	local page
	if scrolling then
		page = new("ScrollingFrame", {
			Position = UDim2.new(0, PAD, 0, 6),
			Size = UDim2.new(0, CW, 0, BODY_H - 12),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
		}, body)
		acc(page, "ScrollBarImageColor3")
		new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	else
		page = new("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Visible = false,
		}, body)
	end
	pages[name] = page
	connect(b.MouseButton1Click, function() showPage(name) end)
	return page
end


end

local infoLabel, applyEditorFonts, applyEditorLayout, applyHighlight, saveWorkspaceNow, newScriptTab, fsOK
do
-- ======================================================
-- EDITOR PAGE
-- ======================================================
local editorPage = addPage("Editor", 1, false)

local tabStrip = new("ScrollingFrame", {
	Position = UDim2.new(0, PAD, 0, 6),
	Size = UDim2.new(0, CW - 148, 0, 24),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	ScrollingDirection = Enum.ScrollingDirection.X,
}, editorPage)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 4),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, tabStrip)

local editorFrame = new("ScrollingFrame", {
	Name = "scriptbox",
	Position = UDim2.new(0, PAD, 0, 34),
	Size = UDim2.new(0, REPLICA and CW - 136 or CW, 0, REPLICA and BODY_H - 164 or 164),
	BackgroundColor3 = C.editor,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.XY,
	ScrollingDirection = Enum.ScrollingDirection.XY,
}, editorPage)
acc(editorFrame, "ScrollBarImageColor3")
round(editorFrame, 6)
stroke(editorFrame, C.border, 0.2)

local EDITOR_FONT = EDITOR_FONTS[settings.editorFont][2]

local gutter = new("TextLabel", {
	Size = UDim2.new(0, 32, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Text = "1",
	Font = EDITOR_FONT,
	TextSize = settings.fontSize,
	TextColor3 = C.dim,
	TextXAlignment = Enum.TextXAlignment.Right,
	TextYAlignment = Enum.TextYAlignment.Top,
}, editorFrame)
new("UIPadding", { PaddingTop = UDim.new(0, 5), PaddingRight = UDim.new(0, 6) }, gutter)

-- highlighted copy of the text, drawn behind the (invisible-text) TextBox
local hlLabel = new("TextLabel", {
	Position = UDim2.new(0, 38, 0, 0),
	Size = UDim2.new(0, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundTransparency = 1,
	RichText = true,
	TextWrapped = false,
	Text = "",
	Font = EDITOR_FONT,
	TextSize = settings.fontSize,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Visible = false,
	ZIndex = 1,
}, editorFrame)
new("UIPadding", { PaddingTop = UDim.new(0, 5) }, hlLabel)

local box = new("TextBox", {
	Position = UDim2.new(0, 38, 0, 0),
	Size = UDim2.new(1, -42, 0, 160),
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundTransparency = 1,
	MultiLine = true,
	ClearTextOnFocus = false,
	TextWrapped = false,
	Text = "",
	PlaceholderText = "-- paste a script here, or pick one from Search",
	PlaceholderColor3 = C.dim,
	Font = EDITOR_FONT,
	TextSize = settings.fontSize,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 2,
}, editorFrame)
new("UIPadding", { PaddingTop = UDim.new(0, 5) }, box)

-- (declared above) infoLabel
X.box, X.editorFrame, X.editorPage = box, editorFrame, editorPage

local function updateHighlight()
	hlLabel.Visible = false
	box.TextTransparency = 0
end

local function updateInfo()
	if not infoLabel then return end
	local txt = box.Text
	local lines = select(2, txt:gsub("\n", "")) + 1
	local pos = box.CursorPosition
	if pos and pos > 0 and #txt <= 200000 then
		local before = txt:sub(1, pos - 1)
		local line = select(2, before:gsub("\n", "")) + 1
		local lastNl = before:match(".*()\n")
		local col = pos - (lastNl or 0)
		infoLabel.Text = string.format("Ln %d, Col %d\n%d lines", line, col, lines)
	else
		infoLabel.Text = string.format("%d lines\n%d chars", lines, #txt)
	end
end

-- editor / console fonts and sizes (settings)
function applyEditorFonts()
	local f = EDITOR_FONTS[settings.editorFont][2]
	box.Font, hlLabel.Font, gutter.Font = f, f, f
	box.TextSize, hlLabel.TextSize, gutter.TextSize = settings.fontSize, settings.fontSize, settings.fontSize
	for _, l in ipairs({ execLabel, outLabel }) do
		if l then
			l.Font = f
			l.TextSize = settings.consoleFontSize
		end
	end
end

-- line numbers + word wrap
function applyEditorLayout()
	local showGutter = settings.lineNumbers and not settings.wordWrap
	gutter.Visible = showGutter
	local x = showGutter and 38 or 8
	local wrap = settings.wordWrap
	box.Position = UDim2.new(0, x, 0, 0)
	hlLabel.Position = UDim2.new(0, x, 0, 0)
	box.TextWrapped = wrap
	hlLabel.TextWrapped = wrap
	if wrap then
		box.AutomaticSize = Enum.AutomaticSize.Y
		box.Size = UDim2.new(1, -(x + 6), 0, 160)
		hlLabel.AutomaticSize = Enum.AutomaticSize.Y
		hlLabel.Size = UDim2.new(1, -(x + 6), 0, 0)
		editorFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		editorFrame.ScrollingDirection = Enum.ScrollingDirection.Y
	else
		box.AutomaticSize = Enum.AutomaticSize.XY
		box.Size = UDim2.new(1, -(x + 4), 0, 160)
		hlLabel.AutomaticSize = Enum.AutomaticSize.XY
		hlLabel.Size = UDim2.new(0, 0, 0, 0)
		editorFrame.AutomaticCanvasSize = Enum.AutomaticSize.XY
		editorFrame.ScrollingDirection = Enum.ScrollingDirection.XY
	end
end

function applyHighlight() updateHighlight() end

-- ---------- script tabs (restored between sessions) ----------
local scriptTabs = { { name = "Script 1", text = "", saved = "" } }
local currentTab, tabCounter = 1, 1
local renderTabs

function saveWorkspaceNow()
	if not settings.restoreTabs then return end
	local out = {}
	for i, s in ipairs(scriptTabs) do
		out[i] = { name = s.name, text = (i == currentTab) and box.Text or s.text, saved = s.saved }
	end
	writeJson(WORKSPACE_FILE, { tabs = out, current = currentTab })
end
local saveWorkspace = debouncer(1, saveWorkspaceNow)

if settings.restoreTabs then
	local d = readJson(WORKSPACE_FILE)
	if type(d) == "table" and type(d.tabs) == "table" and #d.tabs > 0 then
		local restored = {}
		for _, s in ipairs(d.tabs) do
			if type(s) == "table" and type(s.name) == "string" and type(s.text) == "string" then
				table.insert(restored, {
					name = s.name,
					text = s.text,
					saved = (type(s.saved) == "string") and s.saved or s.text,
				})
			end
		end
		if #restored > 0 then
			scriptTabs = restored
			currentTab = math.clamp(math.floor(tonumber(d.current) or 1), 1, #restored)
			tabCounter = #restored
		end
	end
end

local function switchTab(i)
	scriptTabs[currentTab].text = box.Text
	currentTab = i
	box.Text = scriptTabs[i].text
	renderTabs()
	saveWorkspace()
end

function newScriptTab(name, text)
	scriptTabs[currentTab].text = box.Text
	tabCounter += 1
	text = text or ""
	table.insert(scriptTabs, { name = name or ("Script " .. tabCounter), text = text, saved = text })
	currentTab = #scriptTabs
	box.Text = text
	renderTabs()
	saveWorkspace()
	task.defer(function()
		tabStrip.CanvasPosition = Vector2.new(tabStrip.AbsoluteCanvasSize.X, 0)
	end)
end

local function closeScriptTab(i)
	local t = scriptTabs[i]
	local dirty = (i == currentTab and box.Text or t.text) ~= t.saved
	if dirty and settings.confirmClose and not t.confirmClose then
		t.confirmClose = true
		renderTabs()
		task.delay(2.5, function()
			if t.confirmClose then
				t.confirmClose = false
				renderTabs()
			end
		end)
		return
	end
	if #scriptTabs == 1 then
		t.text, t.saved, t.confirmClose = "", "", false
		box.Text = ""
		renderTabs()
		saveWorkspace()
		return
	end
	scriptTabs[currentTab].text = box.Text
	table.remove(scriptTabs, i)
	if currentTab > #scriptTabs then
		currentTab = #scriptTabs
	elseif i < currentTab then
		currentTab -= 1
	end
	box.Text = scriptTabs[currentTab].text
	renderTabs()
	saveWorkspace()
end

function renderTabs()
	for _, ch in ipairs(tabStrip:GetChildren()) do
		if ch:IsA("GuiObject") then ch:Destroy() end
	end
	for i, t in ipairs(scriptTabs) do
		local active = (i == currentTab)
		local tb = new("TextButton", {
			Size = UDim2.new(0, 116, 1, 0),
			BackgroundColor3 = active and C.surface3 or C.surface2,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = t.renaming and "" or t.name,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = active and C.text or C.sub,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = i,
		}, tabStrip)
		round(tb, 6)
		new("UIPadding", {
			PaddingLeft = UDim.new(0, 9),
			PaddingRight = UDim.new(0, 24),
		}, tb)
		if active then
			local line = new("Frame", {
				Position = UDim2.new(0, -3, 1, -2),
				Size = UDim2.new(1, 21, 0, 2),
				BorderSizePixel = 0,
			}, tb)
			acc(line, "BackgroundColor3")
		end

		local x = new("TextButton", {
			Position = UDim2.new(1, 2, 0.5, -9),
			Size = UDim2.new(0, 18, 0, 18),
			BackgroundTransparency = 1,
			Text = t.confirmClose and "?" or "x",
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = t.confirmClose and C.bad or C.dim,
		}, tb)

		if t.renaming and active then
			local rb = new("TextBox", {
				Position = UDim2.new(0, -5, 0, 3),
				Size = UDim2.new(1, 5, 1, -6),
				BackgroundColor3 = C.editor,
				BorderSizePixel = 0,
				Text = t.name,
				ClearTextOnFocus = false,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextColor3 = C.text,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, tb)
			round(rb, 4)
			task.defer(function() if rb.Parent then rb:CaptureFocus() end end)
			rb.FocusLost:Connect(function()
				local n = rb.Text:gsub("^%s+", ""):gsub("%s+$", "")
				if n ~= "" then t.name = string.sub(n, 1, 20) end
				t.renaming = false
				renderTabs()
				saveWorkspace()
			end)
		end

		tb.MouseButton1Click:Connect(function()
			if i ~= currentTab then
				switchTab(i)
			elseif not t.renaming then
				t.renaming = true -- tap the active tab again to rename it
				renderTabs()
			end
		end)
		x.MouseButton1Click:Connect(function() closeScriptTab(i) end)
	end

	local plus = new("TextButton", {
		Size = UDim2.new(0, 26, 1, 0),
		BackgroundColor3 = C.surface2,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "+",
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = C.text,
		LayoutOrder = 9999,
	}, tabStrip)
	round(plus, 6)
	plus.MouseButton1Click:Connect(function() newScriptTab() end)
end
hook(renderTabs)

-- editor text changes: gutter, highlight, info, dirty marker, workspace autosave
connect(box:GetPropertyChangedSignal("Text"), function()
	local n = select(2, box.Text:gsub("\n", "")) + 1
	local nums = table.create(n)
	for i = 1, n do nums[i] = i end
	gutter.Text = table.concat(nums, "\n")
	updateHighlight()
	updateInfo()

	local t = scriptTabs[currentTab]
	if t and t.text ~= box.Text then
		local wasDirty = t.text ~= t.saved
		t.text = box.Text
		if wasDirty ~= (t.text ~= t.saved) then renderTabs() end
		saveWorkspace()
	end
end)
connect(box:GetPropertyChangedSignal("CursorPosition"), updateInfo)

-- ---------- toolbar ----------
local TB_Y = BODY_H - (REPLICA and 126 or 36)
local execBtn  = button(editorPage, "Execute", PAD, TB_Y, 96, 30, "primary")
local clearBtn = button(editorPage, "Clear", PAD + 102, TB_Y, 62, 30)
local pasteBtn = button(editorPage, "Paste", PAD + 170, TB_Y, 62, 30)
local copyBtn  = button(editorPage, "Copy", PAD + 238, TB_Y, 62, 30)
local saveBtn  = button(editorPage, "Save", PAD + 306, TB_Y, 62, 30)
local openBtn  = button(editorPage, "Open", PAD + 374, TB_Y, 62, 30)
if REPLICA then (function()
	-- saved scripts panel, right of the editor
	local side = new("ScrollingFrame", { Position = UDim2.new(0, PAD + CW - 130, 0, 34), Size = UDim2.new(0, 130, 0, TB_Y - 40), BackgroundColor3 = C.surface, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y }, editorPage)
	round(side, 6)
	new("UIListLayout", { Padding = UDim.new(0, 2) }, side)
	local function row(text, fn)
		local b = new("TextButton", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text, Text = text, TextTruncate = Enum.TextTruncate.AtEnd }, side)
		b.Activated:Connect(fn)
	end
	local function refresh()
		for _, c in ipairs(side:GetChildren()) do if c:IsA("TextButton") and c.Name ~= "Tool" then c:Destroy() end end
		row("Scripts  (refresh)", refresh)
		pcall(function()
			for _, path in ipairs(listfiles(SCRIPTS_DIR)) do
				local name = path:match("[^/\\\\]+$")
				row(name, function() newScriptTab((name:gsub("%.lua$", "")), readfile(path)) end)
			end
		end)
	end
	refresh()
	-- docked output console
	local out = new("ScrollingFrame", { Position = UDim2.new(0, PAD, 0, TB_Y + 36), Size = UDim2.new(0, CW, 0, BODY_H - TB_Y - 42), BackgroundColor3 = C.surface, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y }, editorPage)
	round(out, 6)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, out)
	local n = 0
	connect(LogService.MessageOut, function(msg)
		n += 1
		new("TextLabel", { Size = UDim2.new(1, -8, 0, 14), BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = 11, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "  " .. msg, LayoutOrder = n }, out)
		local first = out:FindFirstChildOfClass("TextLabel")
		if n > 60 and first then first:Destroy() end
		out.CanvasPosition = Vector2.new(0, 1e5)
	end)
	-- editor styling: gutter strip, current-line band, Run label
	execBtn.Text = "▶  Run"
	new("Frame", { Size = UDim2.new(0, 34, 1, 0), BackgroundColor3 = C.accent, BackgroundTransparency = 0.93, BorderSizePixel = 0, ZIndex = 1 }, editorFrame)
	local lines = {}
	connect(LogService.MessageOut, function(msg)
		lines[#lines + 1] = msg
		if #lines > 60 then table.remove(lines, 1) end
	end)
	side:FindFirstChildOfClass("UIListLayout").SortOrder = Enum.SortOrder.LayoutOrder
	local find = new("TextBox", { Size = UDim2.new(1, 0, 0, 24), LayoutOrder = -3, BackgroundColor3 = C.surface2, BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text, PlaceholderText = "Find in script", Text = "", ClearTextOnFocus = false }, side)
	round(find, 6)
	local from = 1
	connect(find.FocusLost, function(enter)
		if not enter or find.Text == "" then return end
		local hay, needle = box.Text:lower(), find.Text:lower()
		local at = hay:find(needle, from, true) or hay:find(needle, 1, true)
		if not at then return end
		from = at + 1
		box:CaptureFocus()
		box.SelectionStart, box.CursorPosition = at, at + #needle
	end)
	local function tool(text, order, fn)
		local b = new("TextButton", { Name = "Tool", Size = UDim2.new(1, 0, 0, 22), LayoutOrder = order, BackgroundColor3 = C.surface2, BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text, Text = text }, side)
		round(b, 6)
		b.Activated:Connect(fn)
	end
	tool("Copy console", -2, function()
		if setclipboard then setclipboard(table.concat(lines, "\n")) end
	end)
	tool("Clear console", -1, function()
		table.clear(lines)
		for _, c in ipairs(out:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
	end)
	-- polish: window depth, accent line, sidebar pill, framed panels, rounder buttons
	local body = editorPage.Parent
	local window = body.Parent
	rootStroke.Transparency = 0.4
	for _, panel in ipairs({ side, out }) do
		panel.BackgroundColor3 = C.editor
		stroke(panel, C.accent, 0.75)
		new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, panel)
	end
	for _, b in ipairs(editorPage:GetChildren()) do
		if b:IsA("TextButton") then
			local corner = b:FindFirstChildOfClass("UICorner")
			if corner then corner.CornerRadius = UDim.new(0, 8) else round(b, 8) end
			if not b:FindFirstChildOfClass("UIStroke") then stroke(b, C.accent, 0.7) end
		end
	end
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(175, 160, 215)) }, execBtn)
	for _, nav in ipairs(window:GetChildren()) do
		for _, mark in ipairs(nav:GetChildren()) do
			if mark:IsA("Frame") and mark.Size.X.Offset == 3 then
				local pill = new("Frame", { Size = UDim2.new(1, -18, 0, 28), BackgroundColor3 = C.accent, BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 1 }, nav)
				round(pill, 8)
				local function follow()
					pill.Position = UDim2.new(0, 10, 0, mark.Position.Y.Offset - 5)
				end
				connect(mark:GetPropertyChangedSignal("Position"), follow)
				follow()
			end
		end
	end
end)() end
infoLabel = label(editorPage, "", PAD + 444, TB_Y, CW - 444, 30, 11, C.dim, Enum.Font.Gotham, Enum.TextXAlignment.Right)

fsOK = type(writefile) == "function" and type(readfile) == "function"
	and type(listfiles) == "function" and type(delfile) == "function" and type(isfile) == "function"

local function safeName(s)
	s = tostring(s):gsub("[^%w%-_ ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
	if s == "" then s = "script" end
	return s
end

local selCache = {}
local function cacheSel()
	local a, b = box.SelectionStart, box.CursorPosition
	if a and b and a > 0 and b > 0 then
		if a ~= b then
			selCache.lo, selCache.hi, selCache.text = math.min(a, b), math.max(a, b), box.Text
		else
			selCache.text = nil -- the selection collapsed, so Execute should run everything again
		end
	end
end
connect(box:GetPropertyChangedSignal("SelectionStart"), cacheSel)
connect(box:GetPropertyChangedSignal("CursorPosition"), cacheSel)
local function getSelection()
	if selCache.text == box.Text and selCache.lo and selCache.hi > selCache.lo then
		return box.Text:sub(selCache.lo, selCache.hi - 1)
	end
end
local function executeCurrent()
	local src, name = box.Text, scriptTabs[currentTab].name
	local sel = settings.execRunsSelection ~= false and getSelection()
	if sel and sel:gsub("%s", "") ~= "" then src, name = sel, name .. " (selection)" end
	if src:gsub("%s", "") == "" then return log("Nothing to execute", "err") end
	runSource(name, src)
end
if REPLICA then
	connect(UIS.InputBegan, function(input)
		if input.KeyCode == Enum.KeyCode.Return and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then executeCurrent() end
	end)
end

local function saveCurrent()
	if not fsOK then return log("Saving needs file functions your executor doesn't have", "err") end
	local t = scriptTabs[currentTab]
	t.text = box.Text
	local name = safeName(t.name)
	ensureFolder()
	ensureDir(SCRIPTS_DIR)
	local ok = pcall(writefile, SCRIPTS_DIR .. "/" .. name .. ".lua", t.text)
	if ok then
		t.saved = t.text
		renderTabs()
		saveWorkspace()
		log("Saved " .. name .. ".lua", "ok")
	else
		log("Could not save the script", "err")
	end
end

connect(execBtn.MouseButton1Click, executeCurrent)
connect(saveBtn.MouseButton1Click, saveCurrent)
connect(openBtn.MouseButton1Click, function() showPage("Home") end)

connect(clearBtn.MouseButton1Click, function()
	box.Text = ""
	setStatus("Editor cleared")
end)

connect(copyBtn.MouseButton1Click, function()
	if type(setclipboard) ~= "function" then
		return log("setclipboard not supported by your executor", "err")
	end
	setclipboard(box.Text)
	log("Copied to clipboard", "ok")
end)

connect(pasteBtn.MouseButton1Click, function()
	if type(getclipboard) ~= "function" then
		return log("No getclipboard here - long-press the editor and paste", "err")
	end
	local ok, clip = pcall(getclipboard)
	if ok and type(clip) == "string" then
		box.Text = clip
		log("Pasted", "ok")
	else
		log("Could not read clipboard", "err")
	end
end)

-- keyboard shortcuts: F5 = execute, Ctrl+S = save
local function shortcut(i)
	if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
	if i.KeyCode == Enum.KeyCode.F5 then
		executeCurrent()
	elseif i.KeyCode == Enum.KeyCode.S
		and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
		saveCurrent()
	end
end
connect(box.InputBegan, shortcut)
connect(UIS.InputBegan, function(i, processed)
	if not processed then shortcut(i) end
end)

X.executeCurrent = executeCurrent
do
	local dup = button(editorPage, "Copy tab", PAD + CW - 144, 6, 70, 24)
	local undo = button(editorPage, "Undo clear", PAD + CW - 70, 6, 70, 24)
	local previous, cleared = box.Text, nil
	connect(box:GetPropertyChangedSignal("Text"), function()
		if box.Text == "" and previous ~= "" then cleared = previous end
		previous = box.Text
	end)
	connect(dup.MouseButton1Click, function() newScriptTab(string.sub(scriptTabs[currentTab].name, 1, 14) .. " copy", box.Text) end)
	connect(undo.MouseButton1Click, function()
		if cleared and box.Text == "" then box.Text = cleared else log("Nothing to restore in an empty tab", "err") end
	end)
end

-- initial editor state
box.Text = scriptTabs[currentTab].text
applyEditorLayout()
applyEditorFonts()
updateHighlight()
updateInfo()


end

local makeSlider, makeSwitch, makeCycle, buttonRow, imgCache, imgKind, searchId
do
-- ======================================================
-- reusable setting rows
-- ======================================================
-- opts: title, min, max, default, fmt(value)->string, onChange(value)
function makeSlider(parent, opts)
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 50),
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(parent),
	}, parent)
	round(row, 8)
	stroke(row, C.border, 0.3)
	label(row, opts.title, 12, 5, 260, 18, 12, C.text)
	local valueLabel = label(row, "", 200, 5, 100, 18, 11, C.sub, Enum.Font.Gotham, Enum.TextXAlignment.Right)
	valueLabel.Position = UDim2.new(0, 200, 0, 5)
	valueLabel.Size = UDim2.new(1, -212, 0, 18)

	local state = { value = opts.default }
	local hit = new("Frame", {
		Position = UDim2.new(0, 12, 0, 26),
		Size = UDim2.new(1, -24, 0, 20),
		BackgroundTransparency = 1,
		Active = true,
	}, row)
	local track = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 5),
		BackgroundColor3 = C.track,
		BorderSizePixel = 0,
	}, hit)
	round(track, 3)
	local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, track)
	round(fill, 3)

	local function render()
		local r = math.clamp((state.value - opts.min) / (opts.max - opts.min), 0, 1)
		fill.Size = UDim2.new(r, 0, 1, 0)
		valueLabel.Text = opts.fmt and opts.fmt(state.value) or tostring(math.floor(state.value + 0.5))
		fill.BackgroundColor3 = C.accent
	end
	hook(render)

	local function setFromX(x)
		local r = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		state.value = opts.min + (opts.max - opts.min) * r
		render()
		opts.onChange(state.value)
	end

	local dragging = false
	connect(hit.InputBegan, function(i)
		if isPress(i) then dragging = true; setFromX(i.Position.X) end
	end)
	connect(UIS.InputChanged, function(i)
		if dragging and isMove(i) then setFromX(i.Position.X) end
	end)
	connect(UIS.InputEnded, function(i)
		if isPress(i) then dragging = false end
	end)

	return { set = function(v) state.value = v; render() end }
end

function makeSwitch(parent, title, desc, default, onChange)
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 42),
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(parent),
	}, parent)
	round(row, 8)
	stroke(row, C.border, 0.3)
	label(row, title, 12, 4, 400, 16, 12, C.text)
	label(row, desc, 12, 21, 440, 14, 10, C.sub, Enum.Font.Gotham)
	local sw = new("TextButton", {
		Position = UDim2.new(1, -58, 0.5, -9),
		Size = UDim2.new(0, 46, 0, 18),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = C.text,
	}, row)
	round(sw, 9)
	local on = default
	local function render()
		sw.Text = on and "ON" or "OFF"
		sw.BackgroundColor3 = on and C.accent or C.track
	end
	hook(render)
	connect(sw.MouseButton1Click, function()
		on = not on
		render()
		onChange(on)
	end)
	return { set = function(v) on = v; render() end }
end

-- tap to cycle through options
function makeCycle(parent, title, desc, options, index, onChange)
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 42),
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(parent),
	}, parent)
	round(row, 8)
	stroke(row, C.border, 0.3)
	label(row, title, 12, 4, 340, 16, 12, C.text)
	label(row, desc, 12, 21, 340, 14, 10, C.sub, Enum.Font.Gotham)
	local btn = makeButton(row, "", UDim2.new(1, -140, 0.5, -11), UDim2.new(0, 130, 0, 22))
	local function render() btn.Text = tostring(options[index]) end
	connect(btn.MouseButton1Click, function()
		index = index % #options + 1
		render()
		onChange(index)
	end)
	render()
	return { set = function(i) index = i; render() end }
end

-- a row of plain buttons: defs = { {text, fn}, ... }
function buttonRow(parent, defs)
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 32),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(parent),
	}, parent)
	for i, d in ipairs(defs) do
		local b = button(row, d[1], (i - 1) * 172, 1, 164, 30)
		connect(b.MouseButton1Click, d[2])
	end
end

-- ======================================================
-- SEARCH PAGE (ScriptBlox, pinned IY + Dex, image cards, page arrows)
-- ======================================================
local searchPage = addPage("Search", 2, false)

local searchBox = new("TextBox", {
	Position = UDim2.new(0, PAD, 0, 6),
	Size = UDim2.new(0, CW - 78, 0, 26),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
	Text = "",
	PlaceholderText = "Search ScriptBlox by script or game name...",
	PlaceholderColor3 = C.dim,
	ClearTextOnFocus = false,
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
}, searchPage)
round(searchBox, 6)
stroke(searchBox, C.border, 0.2)
new("UIPadding", { PaddingLeft = UDim.new(0, 10) }, searchBox)

local searchBtn = button(searchPage, "Search", PAD + CW - 70, 6, 70, 26, "primary")

local hubInfo = label(searchPage, "", PAD, 36, CW - 124, 14, 10, C.dim, Enum.Font.GothamBold)

-- page arrows: [<]  1 / 10  [>]
local pagerX = PAD + CW - 112
local prevBtn = button(searchPage, "<", pagerX, 34, 26, 18)
local pageLabel = label(searchPage, "1", pagerX + 28, 34, 56, 18, 11, C.sub, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
local nextBtn = button(searchPage, ">", pagerX + 86, 34, 26, 18)

local grid = new("ScrollingFrame", {
	Position = UDim2.new(0, PAD, 0, 80),
	Size = UDim2.new(0, CW, 0, BODY_H - 84),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, searchPage)
acc(grid, "ScrollBarImageColor3")
new("UIGridLayout", {
	CellSize = UDim2.new(0, 134, 0, 142),
	CellPadding = UDim2.new(0, 8, 0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, grid)

-- shown instead of the grid when ScriptBlox can't be reached
local errorPanel = new("Frame", {
	Position = UDim2.new(0, PAD, 0, 80),
	Size = UDim2.new(0, CW, 0, BODY_H - 84),
	BackgroundColor3 = C.surface,
	BorderSizePixel = 0,
	Visible = false,
}, searchPage)
round(errorPanel, 8)
stroke(errorPanel, C.border, 0.3)
local errorTitle = label(errorPanel, "Couldn't load scripts", 0, 20, CW, 20, 14, C.text, Enum.Font.GothamBlack, Enum.TextXAlignment.Center)
local errorText = new("TextLabel", {
	Position = UDim2.new(0, 24, 0, 44),
	Size = UDim2.new(1, -48, 0, 52),
	BackgroundTransparency = 1,
	Text = "",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = C.sub,
	TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top,
}, errorPanel)
local retryBtn = button(errorPanel, "Retry", math.floor(CW / 2) - 45, 104, 90, 28, "primary")

local function showHubError(title, detail)
	grid.Visible = false
	errorPanel.Visible = true
	errorTitle.Text = title
	errorText.Text = detail
end
local function hideHubError()
	errorPanel.Visible = false
	grid.Visible = true
end

-- image banner card: [image] / title / game / Run + Edit
local function card(title, sub, order, tile, badge, getSrc)
	local f = new("Frame", {
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
		LayoutOrder = order,
	}, grid)
	round(f, 8)
	stroke(f, C.border, 0.3)

	local thumb = new("Frame", {
		Position = UDim2.new(0, 4, 0, 4),
		Size = UDim2.new(1, -8, 0, 71),
		BackgroundColor3 = C.surface3,
		BorderSizePixel = 0,
	}, f)
	round(thumb, 6)
	local letter = new("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = tile,
		Font = Enum.Font.GothamBlack,
		TextSize = 24,
	}, thumb)
	acc(letter, "TextColor3")
	local img = new("ImageLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Visible = false,
		ZIndex = 2,
	}, thumb)
	round(img, 6)
	if badge then
		local bd = new("TextLabel", {
			Name = "badge",
			Position = UDim2.new(0, 4, 0, 4),
			Size = UDim2.new(0, 0, 0, 13),
			AutomaticSize = Enum.AutomaticSize.X,
			BorderSizePixel = 0,
			Text = "  " .. badge .. "  ",
			Font = Enum.Font.GothamBold,
			TextSize = 8,
			TextColor3 = Color3.new(1, 1, 1),
			ZIndex = 3,
		}, thumb)
		acc(bd, "BackgroundColor3")
		round(bd, 4)
	end

	new("TextLabel", {
		Position = UDim2.new(0, 6, 0, 78),
		Size = UDim2.new(1, -12, 0, 14),
		BackgroundTransparency = 1,
		Text = title,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, f)
	new("TextLabel", {
		Position = UDim2.new(0, 6, 0, 93),
		Size = UDim2.new(1, -12, 0, 12),
		BackgroundTransparency = 1,
		Text = sub,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextColor3 = C.sub,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, f)

	local run = makeButton(f, "Run", UDim2.new(0, 4, 0, 111), UDim2.new(0.5, -6, 0, 25), "primary")
	local edit = makeButton(f, "Edit", UDim2.new(0.5, 2, 0, 111), UDim2.new(0.5, -6, 0, 25))

	local runArmed = false
	run.MouseButton1Click:Connect(function()
		if settings.confirmHub and not runArmed then
			runArmed = true
			run.Text = "Sure?"
			task.delay(3, function()
				if run.Parent then runArmed = false; run.Text = "Run" end
			end)
			return
		end
		runArmed = false
		run.Text = "Run"
		setStatus("Loading " .. title .. "...", "busy")
		task.spawn(function()
			local src = getSrc(true)
			if not src then return log(title .. ": download failed", "err") end
			runSource(title, src)
		end)
	end)
	edit.MouseButton1Click:Connect(function()
		setStatus("Loading " .. title .. "...", "busy")
		task.spawn(function()
			local src = getSrc()
			if not src then return log(title .. ": download failed", "err") end
			newScriptTab(string.sub(title, 1, 16), src)
			showPage("Editor")
			log("Opened " .. title .. " in the editor", "ok")
		end)
	end)
	return f, img
end

-- pinned (shown first on page 1)
local pinnedCards = {
	(card("Infinite Yield", "Admin commands", 1, "IY", "PINNED", function() return fetch(IY_URL) end)),
	(card("Dex++", "Explorer / decompiler", 2, "D++", "PINNED", function() return fetch(DEX_URL) end)),
}

-- thumbnails: download -> writefile -> getcustomasset
local hasImgFiles = type(writefile) == "function"
	and type(isfile) == "function"
	and type(getAsset) == "function"
imgCache = {}
local warnedNoImg = false

local function absoluteUrl(u)
	if type(u) ~= "string" or u == "" then return nil end
	if u:sub(1, 4) == "http" then return u end
	if u:sub(1, 1) ~= "/" then u = "/" .. u end
	return "https://scriptblox.com" .. u -- e.g. /images/script/<id>.jpg
end

function imgKind(d)
	local b1, b2 = d:byte(1, 2)
	if b1 == 0xFF and b2 == 0xD8 then return "jpg" end
	if b1 == 0x89 and b2 == 0x50 then return "png" end
	if d:sub(1, 4) == "GIF8" then return "gif" end
	if d:sub(1, 4) == "RIFF" and d:sub(9, 12) == "WEBP" then return "webp" end
	return nil
end

local function getThumb(rawUrl)
	local url = absoluteUrl(rawUrl)
	if not url then return nil end
	if imgCache[url] ~= nil then return imgCache[url] or nil end
	ensureFolder()
	local base = FOLDER .. "/img_" .. hashStr(url)
	for _, ext in ipairs({ "jpg", "png" }) do
		if isfile(base .. "." .. ext) then
			local ok, a = pcall(getAsset, base .. "." .. ext)
			if ok and a then imgCache[url] = a; return a end
		end
	end
	local data = fetchBinary("https://wsrv.nl/?w=256&h=144&fit=cover&output=jpg&url=" .. HttpService:UrlEncode(url))
	if not (data and imgKind(data)) then data = fetchBinary(url) end
	local kind = data and imgKind(data)
	if kind ~= "jpg" and kind ~= "png" then -- gif / webp can't be shown by Roblox
		imgCache[url] = false
		return nil
	end
	local path = base .. "." .. kind
	if not pcall(writefile, path, data) then imgCache[url] = false; return nil end
	local ok, a = pcall(getAsset, path)
	if ok and a then imgCache[url] = a; return a end
	imgCache[url] = false
	return nil
end

local results = {}
searchId = 0

local function clearResults()
	for _, r in ipairs(results) do r:Destroy() end
	results = {}
end

local function getEntrySource(e)
	if type(e.script) == "string" and #e.script > 0 then return e.script end
	if e.slug then return fetch("https://scriptblox.com/raw/" .. e.slug) end
	return nil
end

-- paging state
local hubMode, hubQuery, hubPageNum = "latest", "", 1
local hubTotal, hubHasNext = nil, false

local function buildUrl()
	local per = HUB_COUNTS[settings.hubResults]
	if hubMode == "search" then
		return "https://scriptblox.com/api/script/search?max=" .. per .. "&page=" .. hubPageNum
			.. "&q=" .. HttpService:UrlEncode(hubQuery)
	end
	return "https://scriptblox.com/api/script/fetch?max=" .. per .. "&page=" .. hubPageNum
end

local function pagerFlags()
	local canPrev = hubPageNum > 1
	local canNext
	if hubTotal then canNext = hubPageNum < hubTotal else canNext = hubHasNext end
	return canPrev, canNext
end

local function updatePager()
	pageLabel.Text = hubTotal and (hubPageNum .. " / " .. hubTotal) or tostring(hubPageNum)
	local canPrev, canNext = pagerFlags()
	prevBtn.TextColor3 = canPrev and C.text or C.dim
	nextBtn.TextColor3 = canNext and C.text or C.dim
	for _, p in ipairs(pinnedCards) do p.Visible = (hubPageNum == 1) end
end

function short(n)
	if n >= 1e6 then return string.format("%.1fM", n / 1e6) end
	if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
	return tostring(n)
end

-- ScriptBlox execution counter: take whichever numeric field is about executions
execCache = {}
function findExec(t)
	for k, v in pairs(t) do
		if type(k) == "string" and tonumber(v) and k:lower():find("exec") then return tonumber(v) end
	end
	for _, v in pairs(t) do
		if type(v) == "table" then
			local n = findExec(v)
			if n then return n end
		end
	end
end
function counts(e, runs)
	return "  " .. short(tonumber(e.views) or 0) .. " views | " .. (runs and short(runs) or "?") .. " runs  "
end
warned = false

local function loadHubPage()
	searchId += 1
	local id = searchId
	clearResults()
	hideHubError()
	grid.CanvasPosition = Vector2.new(0, 0)
	hubInfo.Text = "Loading..."
	updatePager()

	task.spawn(function()
		local bodyText = fetch(buildUrl())
		if id ~= searchId then return end
		if not bodyText then
			hubInfo.Text = "Request failed."
			showHubError("Couldn't reach ScriptBlox",
				"No reply" .. (lastNetError ~= "" and (" (" .. lastNetError .. ")") or "")
				.. ". Check your connection, or your executor may be blocking web requests.")
			return log("ScriptBlox request failed " .. lastNetError, "err")
		end
		local ok, data = pcall(function() return HttpService:JSONDecode(bodyText) end)
		local result = ok and type(data) == "table" and data.result
		local scripts = result and result.scripts
		if type(scripts) ~= "table" then
			hubInfo.Text = "Unexpected reply."
			if bodyText:sub(1, 1) == "<" then
				showHubError("ScriptBlox blocked the request",
					"It answered with a web page instead of data (usually Cloudflare protection). Wait a minute and press Retry.")
			else
				showHubError("ScriptBlox sent something unreadable",
					"The reply wasn't the data Volt expected: " .. string.sub(bodyText, 1, 90))
			end
			return log("Bad response from ScriptBlox", "err")
		end

		hubTotal = tonumber(result.totalPages)
		hubHasNext = #scripts >= HUB_COUNTS[settings.hubResults]
		updatePager()

		if #scripts == 0 then
			hubInfo.Text = (hubPageNum > 1) and "No more results." or "No results."
			return
		end
		hubInfo.Text = (hubMode == "search") and ('Results for "' .. hubQuery .. '"') or "Latest scripts"

		local pending = {}
		for i, e in ipairs(scripts) do
			local hidden = (settings.hideKey and e.key)
				or (settings.hidePaid and e.scriptType == "paid")
				or (settings.verifiedOnly and not e.verified)
			if not hidden then
				local title = tostring(e.title or "Untitled")
				local g = type(e.game) == "table" and e.game or nil
				local tags = {}
				if e.verified then table.insert(tags, "verified") end
				if e.key then table.insert(tags, "KEY") end
				if e.scriptType == "paid" then table.insert(tags, "paid") end
				local sub = (g and g.name) or "Universal"
				if #tags > 0 then sub = sub .. " | " .. table.concat(tags, ", ") end

				local f, img
				f, img = card(title, sub, 10 + i, string.upper(string.sub(title, 1, 1)),
					"...",
					function() return getEntrySource(e) end)
				local bd = f:FindFirstChild("badge", true)
				if bd then
					local known = findExec(e) or execCache[e.slug]
					bd.Text = counts(e, known)
					if not known and e.slug then
						task.delay(i * 0.2, function()
							if not bd.Parent then return end
							local body = fetch("https://scriptblox.com/api/script/" .. e.slug)
							local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
							local n = ok and type(data) == "table" and findExec(data)
							if n then
								execCache[e.slug] = n
								bd.Text = counts(e, n)
							elseif ok and type(data) == "table" and not warned then
								warned = true
								local keys = {}
								for k in pairs(data.script or data) do keys[#keys + 1] = tostring(k) end
								log("No execution count found. Fields: " .. table.concat(keys, ", "), "err")
							end
						end)
					end
				end
				table.insert(results, f)
				local urls = {}
				for _, u in ipairs(table.pack(e.image or false, e.img or false, e.imageUrl or false, e.thumbnail or false, (g and g.imageUrl) or false, (g and g.image) or false)) do
					if type(u) == "string" and u ~= "" then urls[#urls + 1] = u end
				end
				table.insert(pending, { img = img, urls = urls })
				if settings.thumbs and g and tonumber(g.gameId) and tonumber(g.gameId) > 0 then
					img.Image = "rbxthumb://type=Asset&id=" .. g.gameId .. "&w=150&h=150"
					img.Visible = true
				end
			end
		end
		if #pending == 0 then hubInfo.Text = hubInfo.Text .. "  (all hidden by your filters)" end

		if not settings.thumbs then return end
		if not hasImgFiles then
			if not warnedNoImg then
				warnedNoImg = true
				log("Thumbnails need writefile + getcustomasset (not available here)", "err")
			end
			return
		end

		-- images fill in one by one, silently (a message only appears if none could be downloaded)
		local nextItem = 0
		local function worker()
			while id == searchId do
				nextItem += 1
				local item = pending[nextItem]
				if not item then return end
				for _, u in ipairs(item.urls) do
					local asset = getThumb(u)
					for try = 1, 2 do
						if asset or id ~= searchId then break end
						task.wait(try)
						imgCache[absoluteUrl(u) or u] = nil
						asset = getThumb(u)
					end
					if id ~= searchId then return end
					if asset and item.img.Parent then
						local top = item.img:Clone()
						top.Name = "custom"
						top.Image = asset
						top.Visible = true
						top.Parent = item.img.Parent
						break
					end
				end
			end
		end
		for _ = 1, 6 do task.spawn(worker) end
	end)
end

local function search()
	local q = searchBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
	hubPageNum = 1
	if q == "" then
		hubMode, hubQuery = "latest", ""
	else
		hubMode, hubQuery = "search", q
	end
	loadHubPage()
end

local hubLoaded = false
function ensureHubLoaded()
	if hubLoaded then return end
	hubLoaded = true
	if settings.autoLoadHub then
		loadHubPage()
	else
		hubInfo.Text = "Search above to browse scripts"
	end
end

connect(prevBtn.MouseButton1Click, function()
	local canPrev = pagerFlags()
	if canPrev then
		hubPageNum -= 1
		loadHubPage()
	end
end)
connect(nextBtn.MouseButton1Click, function()
	local _, canNext = pagerFlags()
	if canNext then
		hubPageNum += 1
		loadHubPage()
	end
end)
connect(searchBtn.MouseButton1Click, search)
local chips = {}
local function paintChips()
	for key, b in pairs(chips) do
		b.BackgroundColor3 = settings[key] and C.accent or C.surface2
		b.TextColor3 = settings[key] and Color3.new(1, 1, 1) or C.sub
	end
end
for i, f in ipairs({ { "hideKey", "No key" }, { "hidePaid", "Free only" }, { "verifiedOnly", "Verified only" } }) do
	local b = new("TextButton", { Position = UDim2.new(0, PAD + (i - 1) * 102, 0, 55), Size = UDim2.new(0, 96, 0, 20), BorderSizePixel = 0,
		AutoButtonColor = false, Text = f[2], Font = Enum.Font.GothamBold, TextSize = 11 }, searchPage)
	b:SetAttribute("NoTheme", true)
	round(b, 6)
	chips[f[1]] = b
	connect(b.MouseButton1Click, function()
		settings[f[1]] = not settings[f[1]]
		saveSettings()
		paintChips()
		if hubLoaded then loadHubPage() end
	end)
end
hook(paintChips)
connect(searchPage:GetPropertyChangedSignal("Visible"), paintChips)
local thisGame = button(searchPage, "This game", PAD + 306, 55, 90, 20)
local latest = button(searchPage, "Latest", PAD + 402, 55, 70, 20)
connect(thisGame.MouseButton1Click, function()
	task.spawn(function()
		local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
		if not ok then return log("Couldn't read this game's name", "err") end
		searchBox.Text = info.Name
		search()
	end)
end)
connect(latest.MouseButton1Click, function() searchBox.Text = "" search() end)
connect(retryBtn.MouseButton1Click, function() loadHubPage() end)
connect(searchBox.FocusLost, function(enter) if enter then search() end end)


end


do
-- ======================================================
-- HOME PAGE (welcome + saved scripts)
-- ======================================================
local homePage = addPage("Home", 3, true)
X.home = homePage

do
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 56),
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(homePage),
	}, homePage)
	round(row, 8)
	stroke(row, C.border, 0.3)
	makeLogo(row, UDim2.new(0, 36, 0, 36), UDim2.new(0, 10, 0, 10), 9)
	label(row, "Welcome back, " .. lp.DisplayName, 56, 9, 266, 18, 13, C.text, Enum.Font.GothamBlack)
	label(row, "Volt v" .. VERSION .. "   |   " .. execName, 56, 29, 266, 14, 10, C.sub, Enum.Font.Gotham)
	local newBtn = makeButton(row, "New script", UDim2.new(1, -222, 0.5, -12), UDim2.new(0, 100, 0, 24), "primary")
	local findBtn = makeButton(row, "Search scripts", UDim2.new(1, -116, 0.5, -12), UDim2.new(0, 106, 0, 24))
	connect(newBtn.MouseButton1Click, function()
		newScriptTab()
		showPage("Editor")
	end)
	connect(findBtn.MouseButton1Click, function() showPage("Search") end)
end

sectionHeader(homePage, "Saved Scripts")
local savedInfo = new("TextLabel", {
	Size = UDim2.new(1, -6, 0, 16),
	BackgroundTransparency = 1,
	Text = "",
	Font = Enum.Font.GothamBold,
	TextSize = 10,
	TextColor3 = C.sub,
	TextXAlignment = Enum.TextXAlignment.Left,
	LayoutOrder = nextOrder(homePage),
}, homePage)

local savedRows = {}

function refreshHome()
	for _, r in ipairs(savedRows) do r:Destroy() end
	savedRows = {}
	if not fsOK then
		savedInfo.Text = "Your executor doesn't support file functions, so saving is unavailable."
		return
	end
	ensureFolder()
	ensureDir(SCRIPTS_DIR)
	local ok, files = pcall(listfiles, SCRIPTS_DIR)
	if not ok or type(files) ~= "table" then
		savedInfo.Text = "Couldn't read the saved scripts folder."
		return
	end
	local list = {}
	for _, p in ipairs(files) do
		local low = p:lower()
		if low:match("%.lua$") or low:match("%.txt$") then table.insert(list, p) end
	end
	table.sort(list)
	if #list == 0 then
		savedInfo.Text = "Nothing saved yet. Write a script in the Editor and press Save."
		return
	end
	savedInfo.Text = #list .. " saved script(s)"

	for i, path in ipairs(list) do
		local file = path:match("([^/\\]+)$") or path
		local display = file:gsub("%.lua$", ""):gsub("%.txt$", "")
		local row = new("Frame", {
			Size = UDim2.new(1, -6, 0, 34),
			BackgroundColor3 = C.surface,
			BorderSizePixel = 0,
			LayoutOrder = 10 + i,
		}, homePage)
		row:SetAttribute("NoLarp", true)
		round(row, 8)
		stroke(row, C.border, 0.3)
		new("TextLabel", {
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(1, -210, 1, 0),
			BackgroundTransparency = 1,
			Text = display,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = C.text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)

		local run = makeButton(row, "Run", UDim2.new(1, -192, 0.5, -12), UDim2.new(0, 58, 0, 24), "primary")
		local open = makeButton(row, "Edit", UDim2.new(1, -130, 0.5, -12), UDim2.new(0, 58, 0, 24))
		local del = makeButton(row, "Delete", UDim2.new(1, -68, 0.5, -12), UDim2.new(0, 60, 0, 24), "danger")

		local function readSrc()
			local okr, src = pcall(readfile, path)
			if okr and type(src) == "string" then return src end
			log("Could not read " .. display, "err")
			return nil
		end
		run.MouseButton1Click:Connect(function()
			local src = readSrc()
			if src then runSource(display, src) end
		end)
		open.MouseButton1Click:Connect(function()
			local src = readSrc()
			if src then
				newScriptTab(string.sub(display, 1, 16), src)
				showPage("Editor")
				log("Opened " .. display, "ok")
			end
		end)
		local armed = false
		del.MouseButton1Click:Connect(function()
			if not armed then
				armed = true
				del.Text = "Sure?"
				task.delay(3, function()
					if del.Parent then armed = false; del.Text = "Delete" end
				end)
				return
			end
			pcall(delfile, path)
			log("Deleted " .. display, "ok")
			refreshHome()
		end)
		table.insert(savedRows, row)
	end
end

-- ======================================================
-- CONSOLE PAGE: Executor console + Roblox Output console
-- ======================================================
local consolePage = addPage("Console", 4, false)
local PW = math.floor((CW - 8) / 2)

local function makeConsole(x, title, which)
	local panel = new("Frame", {
		Position = UDim2.new(0, x, 0, 6),
		Size = UDim2.new(0, PW, 0, BODY_H - 12),
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
	}, consolePage)
	round(panel, 8)
	stroke(panel, C.border, 0.3)

	label(panel, title, 10, 5, 140, 16, 11, C.text)
	local clear = makeButton(panel, "Clear", UDim2.new(1, -94, 0, 4), UDim2.new(0, 42, 0, 18))
	local copy = makeButton(panel, "Copy", UDim2.new(1, -48, 0, 4), UDim2.new(0, 42, 0, 18))
	clear.TextSize, copy.TextSize = 10, 10
	local save = makeButton(panel, "Save", UDim2.new(1, -140, 0, 4), UDim2.new(0, 42, 0, 18))
	save.TextSize = 10
	connect(save.MouseButton1Click, function()
		if type(writefile) ~= "function" then return log("Saving needs writefile", "err") end
		ensureFolder()
		local ok = pcall(writefile, FOLDER .. "/" .. which .. "_log.txt", consolePlain[which])
		log(ok and ("Saved " .. which .. "_log.txt") or "Couldn't save the log", ok and "ok" or "err")
	end)
	new("Frame", {
		Position = UDim2.new(0, 0, 0, 26),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = C.border,
		BorderSizePixel = 0,
	}, panel)

	local scr = new("ScrollingFrame", {
		Position = UDim2.new(0, 0, 0, 28),
		Size = UDim2.new(1, 0, 1, -28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, panel)
	acc(scr, "ScrollBarImageColor3")
	local lbl = new("TextLabel", {
		Position = UDim2.new(0, 8, 0, 4),
		Size = UDim2.new(1, -16, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		RichText = true,
		TextWrapped = true,
		Text = "",
		Font = EDITOR_FONTS[settings.editorFont][2],
		TextSize = settings.consoleFontSize,
		TextColor3 = C.sub,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	}, scr)

	connect(clear.MouseButton1Click, function()
		table.clear((which == "exec") and execEntries or outEntries)
		renderConsole(which)
	end)
	connect(copy.MouseButton1Click, function()
		if type(setclipboard) ~= "function" then
			return log("setclipboard not supported by your executor", "err")
		end
		setclipboard(consolePlain[which])
		log(title .. " copied to clipboard", "ok")
	end)
	return scr, lbl
end

execScroll, execLabel = makeConsole(PAD, "Executor", "exec")
outScroll, outLabel = makeConsole(PAD + PW + 8, "Output (Roblox)", "out")

-- Roblox output: recent history, then live messages
pcall(function()
	local history = LogService:GetLogHistory()
	for i = math.max(1, #history - 99), #history do
		addOutput(history[i].message, history[i].messageType)
	end
end)
connect(LogService.MessageOut, function(message, mtype)
	if settings.captureOutput then addOutput(message, mtype) end
end)

renderConsole("exec")
renderConsole("out")


end

local settingsPage, float, applyButton, big, refreshers, appliers, changed, refreshControls, applyScale, considerPanel, fetchImageAsset, bgToken, loadBackground, cornerBase, applyCorner
local applyFontTo, applyFps, rerenderConsoles, applyAll, maxBtnRef, resetAll, buildSettingsCode, applySettingsCode
do
-- ======================================================
-- SETTINGS ENGINE: themes, background, corners, fonts, game utilities
-- ======================================================
settingsPage = addPage("Settings", 6, false)

-- (declared above) float
-- (declared above) applyButton
big = false
refreshers, appliers = {}, {}

function changed(key)
	saveSettings()
	local f = appliers[key]
	if f then f() end
end
function refreshControls()
	for _, f in ipairs(refreshers) do f() end
end

function applyScale(animate)
	local target = fitScale(SIZE_MULT[settings.size] * (big and 1.25 or 1))
	if animate then
		tween(uiScale, 0.2, { Scale = target })
	else
		uiScale.Scale = target
	end
end
local function applyOpacity() root.BackgroundTransparency = 1 - math.min(settings.opacity, (activeSkin() or {}).alpha or 1) end
X.opacity = applyOpacity

-- ---------- themes ----------
-- Switching a theme maps every old theme color on screen to the matching new one (by value).
-- Anything tagged NoTheme (theme previews, the logo) is skipped.
local function themed(d)
	local p = d
	while p and p ~= gui do
		if p:GetAttribute("NoTheme") then return false end
		p = p.Parent
	end
	return true
end

local function remapColor(c, old)
	for _, k in ipairs(SLOTS) do
		if old[k] == c then return C[k] end
	end
	return c
end

local function retheme(old)
	for _, d in ipairs(gui:GetDescendants()) do
		if themed(d) then
			if d:IsA("GuiObject") then
				local nc = remapColor(d.BackgroundColor3, old)
				if nc ~= d.BackgroundColor3 then d.BackgroundColor3 = nc end
			end
			if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
				local nc = remapColor(d.TextColor3, old)
				if nc ~= d.TextColor3 then d.TextColor3 = nc end
			end
			if d:IsA("TextBox") then
				local nc = remapColor(d.PlaceholderColor3, old)
				if nc ~= d.PlaceholderColor3 then d.PlaceholderColor3 = nc end
			end
			if d:IsA("ScrollingFrame") then
				local nc = remapColor(d.ScrollBarImageColor3, old)
				if nc ~= d.ScrollBarImageColor3 then d.ScrollBarImageColor3 = nc end
			end
			if d:IsA("UIStroke") then
				local nc = remapColor(d.Color, old)
				if nc ~= d.Color then d.Color = nc end
			end
		end
	end
end

local function applyTheme()
	local old = {}
	for _, k in ipairs(SLOTS) do old[k] = C[k] end
	applyThemeColors()
	retheme(old)
	for _, h in ipairs(accentHooks) do pcall(h) end
end
appliers.theme = applyTheme
appliers.accentOverride = applyTheme

-- ---------- panel transparency (so a background image shows through) ----------
local panelSet = setmetatable({}, { __mode = "k" })
local panelActive, panelAlpha = false, 0

local function isPanelColor(c)
	return c == C.surface or c == C.surface2 or c == C.editor
end
function considerPanel(d)
	if not panelActive or not d:IsA("GuiObject") then return end
	if d.Name == "fill" or d.Name == "topbar" or d == statusBar then return end -- overlapping bars stay solid
	if not panelSet[d] and d.BackgroundTransparency == 0 and isPanelColor(d.BackgroundColor3) and themed(d) then
		panelSet[d] = true
		d.BackgroundTransparency = panelAlpha
	end
end
local function setPanelAlpha(a)
	panelAlpha = a
	if a > 0 then
		if not panelActive then
			panelActive = true
			for _, d in ipairs(gui:GetDescendants()) do considerPanel(d) end
		end
		for d in pairs(panelSet) do
			if d.Parent then d.BackgroundTransparency = a end
		end
	else
		panelActive = false
		for d in pairs(panelSet) do
			if d.Parent then d.BackgroundTransparency = 0 end
		end
		panelSet = setmetatable({}, { __mode = "k" })
	end
end

-- ---------- background image ----------
local FIT_TYPES = { Enum.ScaleType.Crop, Enum.ScaleType.Fit, Enum.ScaleType.Stretch }

local function applyBgVisual()
	bgImage.ImageTransparency = 1 - settings.bgStrength
	bgImage.ScaleType = FIT_TYPES[settings.bgFit]
	local active = settings.bgEnabled and bgImage.Image ~= ""
	bgImage.Visible = active
	setPanelAlpha(active and settings.bgPanel or 0)
end

-- downloads (or reads from the workspace folder) a PNG/JPG and returns a usable asset, or nil + the reason
function fetchImageAsset(src, tag)
	if not (type(writefile) == "function" and type(getAsset) == "function") then
		return nil, "images need writefile + getcustomasset (not available here)"
	end
	local data
	if src:match("^https?://") then
		data = fetchBinary(src)
	else
		pcall(function()
			if isfile and isfile(src) then data = readfile(src) end
		end)
	end
	if not data then return nil, "couldn't load that image (check the link or file name)" end
	local kind = imgKind(data)
	if kind == "gif" then return nil, "Roblox can't display GIFs - use a PNG or JPG instead" end
	if kind == "webp" then return nil, "Roblox can't display WebP - use a PNG or JPG instead" end
	if kind ~= "jpg" and kind ~= "png" then return nil, "that isn't a PNG or JPG image" end
	ensureFolder()
	local path = FOLDER .. "/" .. tag .. "_" .. hashStr(src) .. "." .. kind
	if not pcall(writefile, path, data) then return nil, "couldn't save the image" end
	local ok, asset = pcall(getAsset, path)
	if not ok or not asset then return nil, "couldn't load the image" end
	return asset
end

bgToken = 0
function loadBackground(src)
	bgToken += 1
	local my = bgToken
	src = tostring(src or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if src == "" then
		bgImage.Image = ""
		applyBgVisual()
		return
	end
	setStatus("Loading background...", "busy")
	task.spawn(function()
		local asset, why = fetchImageAsset(src, "bg")
		if my ~= bgToken then return end
		if not asset then return log("Background: " .. why, "err") end
		bgImage.Image = asset
		applyBgVisual()
		log("Background applied", "ok")
	end)
end

appliers.bgStrength = applyBgVisual
appliers.bgPanel = applyBgVisual
appliers.bgFit = applyBgVisual
appliers.bgEnabled = function()
	if settings.bgEnabled and bgImage.Image == "" and settings.bgUrl ~= "" then
		loadBackground(settings.bgUrl)
	else
		applyBgVisual()
	end
end

-- ---------- corners ----------
cornerBase = setmetatable({}, { __mode = "k" })
function applyCorner(u)
	local base = cornerBase[u]
	if not base then
		base = u.CornerRadius.Offset
		cornerBase[u] = base
	end
	if (base >= 5 and base <= 8) or base == 10 then -- panels and buttons; window, pills and dots keep their shape
		u.CornerRadius = UDim.new(0, math.floor(base * (base == 10 and math.min(1, ((activeSkin() or {}).corner or CORNER_FACTOR[settings.corners])) or ((activeSkin() or {}).corner or CORNER_FACTOR[settings.corners])) + 0.5))
	end
end
local function applyCorners()
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("UICorner") then applyCorner(d) end
	end
end
appliers.corners = applyCorners

-- ---------- interface font ----------
function applyFontTo(d)
	if not (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) then return end
	local role = d:GetAttribute("fr")
	if not role then
		local f = d.Font
		if f == GOTHAM then role = "r"
		elseif f == GOTHAM_B then role = "b"
		elseif f == GOTHAM_K then role = "k"
		else role = "x" end
		d:SetAttribute("fr", role)
	end
	if role == "x" then return end
	local fam = FONT_FAMILIES[(activeSkin() or {}).font or settings.uiFont] or FONT_FAMILIES[1]
	d.Font = (role == "r" and fam[2]) or (role == "b" and fam[3]) or fam[4]
end
local function applyUiFont()
	for _, d in ipairs(gui:GetDescendants()) do applyFontTo(d) end
end
appliers.uiFont = applyUiFont

-- ---------- game utilities ----------
function applyFps()
	if type(setfpscap) ~= "function" then
		if settings.fpsUnlock then
			settings.fpsUnlock = false
			refreshControls()
			log("setfpscap not supported by your executor", "err")
		end
		return
	end
	setfpscap(settings.fpsUnlock and settings.fpsCap or 60)
end

local afkConn
local function applyAntiAfk()
	if afkConn then
		afkConn:Disconnect()
		afkConn = nil
	end
	if settings.antiAfk then
		local ok, vu = pcall(function() return game:GetService("VirtualUser") end)
		if ok and vu then
			afkConn = lp.Idled:Connect(function()
				pcall(function()
					vu:CaptureController()
					vu:ClickButton2(Vector2.new())
				end)
			end)
			table.insert(conns, afkConn)
		end
	end
end

-- ---------- simple appliers ----------
appliers.opacity = applyOpacity
appliers.size = function() applyScale(true) end
appliers.windowBorder = function() rootStroke.Enabled = settings.windowBorder end
appliers.showVersion = function() verChip.Visible = settings.showVersion end
appliers.highlight = applyHighlight
appliers.hlLimit = applyHighlight
appliers.lineNumbers = applyEditorLayout
appliers.wordWrap = applyEditorLayout
appliers.cursorInfo = function() infoLabel.Visible = settings.cursorInfo end
appliers.fontSize = applyEditorFonts
appliers.editorFont = applyEditorFonts
appliers.consoleFontSize = applyEditorFonts
function rerenderConsoles()
	renderConsole("exec")
	renderConsole("out")
end
appliers.timestamps = rerenderConsoles
appliers.newestFirst = rerenderConsoles
appliers.maxLines = rerenderConsoles
appliers.outFilter = rerenderConsoles
appliers.floatBtn = function() if applyButton then applyButton() end end
appliers.borderSize = function() rootStroke.Thickness = (activeSkin() or {}).border or settings.borderSize end
appliers.borderGlow = function() rootStroke.Transparency = 1 - ((activeSkin() or {}).glow or settings.borderGlow) end
appliers.statsBar = function() statsLabel.Visible = settings.statsBar end
appliers.fpsUnlock = applyFps
appliers.fpsCap = applyFps
appliers.antiAfk = applyAntiAfk

function applyAll()
	applyScale(false)
	applyOpacity()
	applyCorners()
	applyUiFont()
	rootStroke.Enabled = settings.windowBorder
	appliers.borderSize()
	appliers.borderGlow()
	verChip.Visible = settings.showVersion
	applyEditorLayout()
	applyEditorFonts()
	applyHighlight()
	infoLabel.Visible = settings.cursorInfo
	statsLabel.Visible = settings.statsBar
	if applyButton then applyButton(true) end
	rerenderConsoles()
	applyAntiAfk()
end

-- ---------- reset / export / import ----------
-- (declared above) maxBtnRef

function resetAll()
	for k, v in pairs(DEFAULTS) do settings[k] = v end
	big = false
	if maxBtnRef then maxBtnRef.Text = "+" end
	applyTheme()
	applyAll()
	bgToken += 1
	bgImage.Image = ""
	applyBgVisual()
	if type(setfpscap) == "function" then pcall(setfpscap, 60) end
	refreshControls()
	saveSettings()
	log("Settings reset", "ok")
end

-- settings code: plain text you can copy / paste anywhere (no executor clipboard needed)
local CODE_PREFIX = "Volt1:"

function buildSettingsCode()
	local ok, json = pcall(function() return HttpService:JSONEncode(settings) end)
	if not ok then return "" end
	return CODE_PREFIX .. b64encode(json)
end

function applySettingsCode(text)
	text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if text == "" then return log("Paste a settings code first", "err") end
	local json
	if text:sub(1, #CODE_PREFIX) == CODE_PREFIX then
		json = b64decode((text:sub(#CODE_PREFIX + 1):gsub("%s", "")))
	elseif text:sub(1, 1) == "{" then
		json = text
	else
		return log("That isn't a Volt settings code", "err")
	end
	local ok, data = pcall(function() return HttpService:JSONDecode(json) end)
	if not ok or type(data) ~= "table" then
		return log("That settings code is damaged or incomplete", "err")
	end
	local n = 0
	for k, v in pairs(data) do
		if DEFAULTS[k] ~= nil and type(v) == type(DEFAULTS[k]) then
			settings[k] = v
			n += 1
		end
	end
	if n == 0 then return log("No Volt settings found in that code", "err") end
	clampSettings()
	applyTheme()
	applyAll()
	if settings.bgEnabled and settings.bgUrl ~= "" then
		loadBackground(settings.bgUrl)
	else
		bgToken += 1
		bgImage.Image = ""
		applyBgVisual()
	end
	refreshControls()
	saveSettings()
	log("Imported " .. n .. " settings", "ok")
end

end

local refreshExportCode, loadButtonImage, showCat, addCat, bindSwitch, bindSlider, bindCycle, pct, accentNames, fontNames, editorFontNames, hubCountNames
do
-- ======================================================
-- SETTINGS PAGE (categories)
-- ======================================================
local CATS = { "Appearance", "Background", "Editor", "Execute", "Search", "Console", "Interface", "Game", "Data" }

local catBar = new("ScrollingFrame", {
	Position = UDim2.new(0, PAD, 0, 6),
	Size = UDim2.new(0, CW, 0, 24),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	ScrollingDirection = Enum.ScrollingDirection.X,
}, settingsPage)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 4),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, catBar)

local catPages, catChips = {}, {}
local currentCat = "Appearance"
-- (declared above) refreshExportCode
-- (declared above) loadButtonImage

local function refreshCats()
	for n, b in pairs(catChips) do
		local a = (n == currentCat)
		b.BackgroundColor3 = a and C.accent or C.surface2
		b.TextColor3 = a and Color3.new(1, 1, 1) or C.sub
	end
end
hook(refreshCats)

function showCat(name)
	currentCat = name
	for n, p in pairs(catPages) do p.Visible = (n == name) end
	refreshCats()
	if name == "Data" and refreshExportCode then refreshExportCode() end
end

function addCat(name, order)
	local chip = new("TextButton", {
		Size = UDim2.new(0, #name * 7 + 22, 1, 0),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = name,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		LayoutOrder = order,
	}, catBar)
	round(chip, 6)
	local page = new("ScrollingFrame", {
		Position = UDim2.new(0, PAD, 0, 34),
		Size = UDim2.new(0, CW, 0, BODY_H - 40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
	}, settingsPage)
	acc(page, "ScrollBarImageColor3")
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	catPages[name], catChips[name] = page, chip
	connect(chip.MouseButton1Click, function() showCat(name) end)
	return page
end

-- controls bound to a settings key
function bindSwitch(parent, key, title, desc)
	local s = makeSwitch(parent, title, desc, settings[key], function(on)
		settings[key] = on
		changed(key)
	end)
	table.insert(refreshers, function() s.set(settings[key]) end)
end

function bindSlider(parent, key, title, min, max, step, fmt)
	local s
	s = makeSlider(parent, {
		title = title, min = min, max = max, default = settings[key], fmt = fmt,
		onChange = function(v)
			if step then
				v = math.floor(v / step + 0.5) * step
				s.set(v)
			end
			settings[key] = v
			changed(key)
		end,
	})
	table.insert(refreshers, function() s.set(settings[key]) end)
end

function bindCycle(parent, key, title, desc, options)
	local c = makeCycle(parent, title, desc, options, settings[key], function(i)
		settings[key] = i
		changed(key)
	end)
	table.insert(refreshers, function() c.set(settings[key]) end)
end

function pct(v) return math.floor(v * 100 + 0.5) .. "%" end

-- option name lists
accentNames = { "Theme default" }
for _, a in ipairs(ACCENTS) do table.insert(accentNames, a[1]) end
fontNames, editorFontNames, hubCountNames = {}, {}, {}
for _, f in ipairs(FONT_FAMILIES) do table.insert(fontNames, f[1]) end
for _, f in ipairs(EDITOR_FONTS) do table.insert(editorFontNames, f[1]) end
for _, n in ipairs(HUB_COUNTS) do table.insert(hubCountNames, tostring(n)) end


end


do
-- ---------- Appearance ----------
local pAppear = addCat("Appearance", 1)
X.appear = pAppear
sectionHeader(pAppear, "Theme")

local gallery = new("Frame", {
	Size = UDim2.new(1, -6, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	LayoutOrder = nextOrder(pAppear),
}, pAppear)
gallery:SetAttribute("NoTheme", true)
new("UIGridLayout", {
	CellSize = UDim2.new(0, 132, 0, 38),
	CellPadding = UDim2.new(0, 8, 0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, gallery)

local themeStrokes = {}
for i, th in ipairs(THEMES) do
	local b = new("TextButton", {
		BackgroundColor3 = th.bg,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = i,
	}, gallery)
	round(b, 8)
	b.Name = "theme" .. i
	themeStrokes[i] = new("UIStroke", {
		Color = th.border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, b)
	local mini = new("Frame", {
		Position = UDim2.new(0, 5, 0, 5),
		Size = UDim2.new(0, 34, 1, -10),
		BackgroundColor3 = th.surface2,
		BorderSizePixel = 0,
	}, b)
	round(mini, 5)
	local bar = new("Frame", {
		Position = UDim2.new(0, 5, 0, 5),
		Size = UDim2.new(1, -10, 0, 6),
		BackgroundColor3 = th.accent,
		BorderSizePixel = 0,
	}, mini)
	round(bar, 3)
	new("TextLabel", {
		Position = UDim2.new(0, 46, 0, 0),
		Size = UDim2.new(1, -50, 1, 0),
		BackgroundTransparency = 1,
		Text = th.name,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = th.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, b):SetAttribute("NoLarp", true)
	connect(b.MouseButton1Click, function()
		settings.theme = i
		if SKINS[th.name] then settings.accentOverride = 1 end
		changed("theme")
	end)
end
hook(function()
	for i, st in ipairs(themeStrokes) do
		local sel = (i == settings.theme)
		st.Color = sel and C.accent or THEMES[i].border
		st.Thickness = sel and 2 or 1
	end
end)

sectionHeader(pAppear, "Make Your Own Theme (hex colors)")
do
	local boxes = {}
	for _, f in ipairs({ { "Background", "customBg" }, { "Accent", "customAccent" }, { "Text", "customText" } }) do
		local row = new("Frame", { Size = UDim2.new(1, -6, 0, 34), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = nextOrder(pAppear) }, pAppear)
		round(row, 8)
		stroke(row, C.border, 0.3)
		label(row, f[1], 12, 0, 120, 34, 12, C.text)
		local swatch = new("Frame", { Position = UDim2.new(1, -134, 0.5, -10), Size = UDim2.new(0, 20, 0, 20), BorderSizePixel = 0 }, row)
		swatch:SetAttribute("NoTheme", true)
		round(swatch, 6)
		stroke(swatch, C.border, 0.2)
		local box = new("TextBox", { Position = UDim2.new(1, -106, 0.5, -12), Size = UDim2.new(0, 96, 0, 24), BackgroundColor3 = C.editor, BorderSizePixel = 0,
			Text = settings[f[2]], ClearTextOnFocus = false, Font = Enum.Font.Code, TextSize = 12, TextColor3 = C.text }, row)
		round(box, 6)
		local function paint()
			local c = hexRGB(box.Text)
			if c then swatch.BackgroundColor3 = Color3.fromRGB(c[1], c[2], c[3]) end
		end
		paint()
		connect(box:GetPropertyChangedSignal("Text"), paint)
		boxes[f[2]] = box
	end
	buttonRow(pAppear, { { "Apply my theme", function()
		local bg, ac, tx = boxes.customBg.Text, boxes.customAccent.Text, boxes.customText.Text
		if not buildCustom(bg, ac, tx) then return log("Use hex colors like #8A5DF6", "err") end
		settings.customBg, settings.customAccent, settings.customText = bg, ac, tx
		settings.theme, settings.accentOverride = #THEMES, 1
		local card = pAppear:FindFirstChild("theme" .. #THEMES, true)
		if card then card.BackgroundColor3 = THEMES[#THEMES].bg end
		changed("theme")
		refreshControls()
	end } })
end

buttonRow(pAppear, { { "Random theme", function()
	settings.theme = (settings.theme - 1 + math.random(1, #THEMES - 1)) % #THEMES + 1
	changed("theme")
end } })

sectionHeader(pAppear, "Colors And Layout")
bindCycle(pAppear, "accentOverride", "Accent color", "Override the theme's accent color", accentNames)
bindCycle(pAppear, "size", "UI size", "Shrinks on small screens", SIZE_NAMES)
bindSlider(pAppear, "opacity", "Window opacity", 0.5, 1, nil, pct)
bindCycle(pAppear, "corners", "Corner style", "Rounded, soft or sharp edges", CORNER_NAMES)
bindCycle(pAppear, "uiFont", "Interface font", "Font for the whole UI", fontNames)
bindSwitch(pAppear, "animations", "Animations", "Hover effects and tab transitions")
bindSwitch(pAppear, "windowBorder", "Window border", "Accent outline around the window")
bindSlider(pAppear, "borderSize", "Border thickness", 1, 4, 1, nil)
bindSlider(pAppear, "borderGlow", "Border brightness", 0.1, 1, nil, pct)
bindSwitch(pAppear, "showVersion", "Version badge", "Next to the title")

-- ---------- Background ----------
local pBg = addCat("Background", 2)
sectionHeader(pBg, "Custom Background")
bindSwitch(pBg, "bgEnabled", "Use background image", "Behind the whole window")

local bgBox
do
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 70),
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(pBg),
	}, pBg)
	round(row, 8)
	stroke(row, C.border, 0.3)
	label(row, "Image link or file", 12, 4, 300, 16, 12, C.text)
	label(row, "A PNG/JPG link, or a file name in your executor's workspace folder", 12, 20, 460, 14, 10, C.sub, Enum.Font.Gotham)
	bgBox = new("TextBox", {
		Position = UDim2.new(0, 12, 0, 38),
		Size = UDim2.new(1, -24, 0, 24),
		BackgroundColor3 = C.editor,
		BorderSizePixel = 0,
		Text = settings.bgUrl,
		PlaceholderText = "https://example.com/wallpaper.png",
		PlaceholderColor3 = C.dim,
		ClearTextOnFocus = false,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	round(bgBox, 6)
	stroke(bgBox, C.border, 0.2)
	new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, bgBox)
	table.insert(refreshers, function() bgBox.Text = settings.bgUrl end)
end
buttonRow(pBg, {
	{ "Apply image", function()
		local url = bgBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
		settings.bgUrl = url
		settings.bgEnabled = url ~= ""
		saveSettings()
		refreshControls()
		loadBackground(url)
	end },
	{ "Remove image", function()
		settings.bgUrl = ""
		bgBox.Text = ""
		saveSettings()
		loadBackground("")
	end },
})
new("TextLabel", {
	Size = UDim2.new(1, -6, 0, 28),
	BackgroundTransparency = 1,
	Text = "Roblox can't display GIF or WebP files, so animated backgrounds aren't possible. PNG and JPG work.",
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = C.dim,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	LayoutOrder = nextOrder(pBg),
}, pBg)
bindSlider(pBg, "bgStrength", "Image brightness", 0.1, 1, nil, pct)
bindSlider(pBg, "bgPanel", "Panel transparency", 0, 0.9, nil, pct)
bindCycle(pBg, "bgFit", "Image fit", "How the image fills the window", FIT_NAMES)

-- ---------- Button (open / close button) ----------
local pBtn = addCat("Button", 3)
sectionHeader(pBtn, "Open / Close Button")
bindSwitch(pBtn, "floatBtn", "Show the button", "Shows or hides the window")
bindCycle(pBtn, "btnStyle", "Icon", "Volt logo, a plain V, or your own image", BTN_STYLE_NAMES)

local btnBox
do
	local row = new("Frame", {
		Size = UDim2.new(1, -6, 0, 70),
		BackgroundColor3 = C.surface,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(pBtn),
	}, pBtn)
	round(row, 8)
	stroke(row, C.border, 0.3)
	label(row, "Custom icon", 12, 4, 300, 16, 12, C.text)
	label(row, "A PNG/JPG link, or a file name in your executor's workspace folder", 12, 20, 460, 14, 10, C.sub, Enum.Font.Gotham)
	btnBox = new("TextBox", {
		Position = UDim2.new(0, 12, 0, 38),
		Size = UDim2.new(1, -24, 0, 24),
		BackgroundColor3 = C.editor,
		BorderSizePixel = 0,
		Text = settings.btnImage,
		PlaceholderText = "https://example.com/icon.png",
		PlaceholderColor3 = C.dim,
		ClearTextOnFocus = false,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, row)
	round(btnBox, 6)
	stroke(btnBox, C.border, 0.2)
	new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, btnBox)
	table.insert(refreshers, function() btnBox.Text = settings.btnImage end)
end
buttonRow(pBtn, {
	{ "Apply icon", function()
		local url = btnBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
		settings.btnImage = url
		if url ~= "" then settings.btnStyle = 3 end
		saveSettings()
		refreshControls()
		loadButtonImage(url)
	end },
	{ "Remove icon", function()
		settings.btnImage = ""
		btnBox.Text = ""
		if settings.btnStyle == 3 then settings.btnStyle = 1 end
		saveSettings()
		refreshControls()
		loadButtonImage("")
	end },
})
bindSlider(pBtn, "btnSize", "Button size", 28, 72, 2, nil)
bindSlider(pBtn, "btnOpacity", "Button opacity", 0.3, 1, nil, pct)
bindCycle(pBtn, "btnShape", "Shape", "Circle, rounded square or square", BTN_SHAPE_NAMES)
bindSwitch(pBtn, "btnBorder", "Accent border", "A colored ring around the button")
bindSwitch(pBtn, "btnLock", "Lock button position", "No dragging")
bindSwitch(pBtn, "btnRemember", "Remember button position", "Keeps its spot")
buttonRow(pBtn, {
	{ "Reset button position", function()
		settings.btnX, settings.btnY = DEFAULTS.btnX, DEFAULTS.btnY
		applyButton(true)
		saveSettings()
		log("Button position reset", "ok")
	end },
})


end


do
-- ---------- Editor ----------
local pEditor = addCat("Editor", 4)
sectionHeader(pEditor, "Display")
bindSwitch(pEditor, "lineNumbers", "Line numbers", "Off while word wrap is on")
bindSwitch(pEditor, "wordWrap", "Word wrap", "Wrap long lines")
bindSwitch(pEditor, "cursorInfo", "Cursor info", "Line and column")
bindSlider(pEditor, "fontSize", "Editor font size", 10, 20, 1, nil)
bindCycle(pEditor, "editorFont", "Editor font", "Editor and consoles", editorFontNames)
sectionHeader(pEditor, "Tabs")
bindSwitch(pEditor, "restoreTabs", "Restore tabs on launch", "Reopens your script tabs next time")
bindSwitch(pEditor, "confirmClose", "Confirm closing unsaved tabs", "Ask before closing")

-- ---------- Execute ----------
sectionHeader(pEditor, "Running Scripts")
bindSwitch(pEditor, "execRunsSelection", "Execute runs the selection", "Run only selected text")
bindSwitch(pEditor, "spawnThread", "Run in a new thread", "UI stays responsive")
bindSwitch(pEditor, "execTime", "Show run time", "Time in the console")
bindSwitch(pEditor, "clearOnExecute", "Clear Executor console on run", "Clear on each run")
bindSwitch(pEditor, "hideOnExecute", "Hide window after running", "Reopen with button or key")

-- ---------- Search ----------
local pSearch = addCat("Search", 6)
sectionHeader(pSearch, "Script Search")
bindSwitch(pSearch, "thumbs", "Script thumbnails", "Applies to next page")
bindSwitch(pSearch, "autoLoadHub", "Load latest scripts on open", "Fill the Search tab")
bindCycle(pSearch, "hubResults", "Scripts per page", "How many scripts each page loads", hubCountNames)
bindSwitch(pSearch, "confirmHub", "Confirm before running", "Asks for a second tap on Run")
buttonRow(pSearch, {
	{ "Clear image cache", function()
		imgCache = {}
		if type(listfiles) ~= "function" or type(delfile) ~= "function" then
			return log("listfiles/delfile not supported by your executor", "err")
		end
		local n = 0
		pcall(function()
			for _, f in ipairs(listfiles(FOLDER)) do
				if f:find("img_", 1, true) then
					pcall(delfile, f)
					n += 1
				end
			end
		end)
		log("Cleared " .. n .. " cached images", "ok")
	end },
})

-- ---------- Console ----------
local pConsole = addCat("Console", 7)
sectionHeader(pConsole, "Consoles")
bindSwitch(pConsole, "captureOutput", "Capture Roblox output", "print, warn and errors")
bindCycle(pConsole, "outFilter", "Output filter", "Which Output messages to show", FILTER_NAMES)
bindSwitch(pConsole, "timestamps", "Timestamps", "Time on each line")
bindSwitch(pConsole, "newestFirst", "Newest first", "Newest at the top")
bindSlider(pConsole, "maxLines", "Lines shown", 50, 500, 25, nil)
bindSlider(pConsole, "consoleFontSize", "Console font size", 9, 16, 1, nil)
buttonRow(pConsole, {
	{ "Clear both consoles", function()
		table.clear(execEntries)
		table.clear(outEntries)
		rerenderConsoles()
	end },
})


end


do
-- ---------- Interface ----------
local pUi = addCat("Interface", 8)
sectionHeader(pUi, "Notifications")
bindSwitch(pUi, "toasts", "Notifications", "Results and errors")
bindSlider(pUi, "toastTime", "Notification time", 1, 8, 0.5, function(v) return string.format("%.1fs", v) end)
bindSlider(pUi, "toastMax", "Notifications on screen", 1, 5, 1, nil)
sectionHeader(pUi, "Window")
local toggleKeyBtn
do
	local row = new("Frame", { Size = UDim2.new(1, -6, 0, 42), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = nextOrder(pUi) }, pUi)
	round(row, 8)
	stroke(row, C.border, 0.3)
	label(row, "Show / hide key", 12, 4, 340, 16, 12, C.text)
	label(row, "Tap the button, then press any key (Esc cancels)", 12, 21, 340, 14, 10, C.sub, Enum.Font.Gotham)
	toggleKeyBtn = makeButton(row, "", UDim2.new(1, -140, 0.5, -11), UDim2.new(0, 130, 0, 22))
	local function render() toggleKeyBtn.Text = X.capturing and "Press a key..." or (settings.toggleKeyName or TOGGLE_KEYS[settings.toggleKey] or "RightShift") end
	render()
	table.insert(refreshers, render)
	connect(toggleKeyBtn.MouseButton1Click, function() X.capturing = true render() end)
	connect(UIS.InputBegan, function(i)
		if X.capturing and i.UserInputType == Enum.UserInputType.Keyboard then
			if i.KeyCode ~= Enum.KeyCode.Escape then
				settings.toggleKeyName = i.KeyCode.Name
				saveSettings()
			end
			X.capturing = false
			X.hold = true
			task.defer(function() X.hold = false end)
			render()
		end
	end)
end
bindCycle(pUi, "deviceMode", "Device mode", "Auto, PC or Mobile", { "Auto", "PC", "Mobile" })
bindSwitch(pUi, "floatExec", "Floating Execute button", "Run the current tab anytime")
bindSwitch(pUi, "lockWindow", "Lock window position", "Stops the title bar from dragging")
bindSwitch(pUi, "rememberPos", "Remember window position", "Opens where you left it")
bindSwitch(pUi, "statsBar", "Status bar stats", "FPS, executor and place in the status bar")
sectionHeader(pUi, "Startup")
bindCycle(pUi, "startPage", "Start page", "Tab shown when Volt opens", START_PAGES)
bindSwitch(pUi, "startMinimized", "Start minimized", "Opens as just the title bar")

-- ---------- Game ----------
local pGame = addCat("Game", 9)
sectionHeader(pGame, "Performance")
bindSwitch(pGame, "fpsUnlock", "Unlock FPS", "Needs setfpscap")
bindSlider(pGame, "fpsCap", "FPS limit", 30, 500, 10, nil)
sectionHeader(pGame, "Utilities")
bindSwitch(pGame, "antiAfk", "Anti-AFK", "No idle kick")
-- ---------- Data ----------
;(function()
	local pFx = addCat("Extras", 5)
	local COLORS = { "Accent", "White", "Green", "Red", "Cyan", "Yellow", "Rainbow" }
	local RGB = { false, Color3.new(1, 1, 1), Color3.fromRGB(70, 255, 110), Color3.fromRGB(255, 70, 80), Color3.fromRGB(60, 225, 255), Color3.fromRGB(255, 220, 60) }

	sectionHeader(pFx, "Behind The Window")
	bindSlider(pFx, "fxDim", "Dim the game", 0, 0.8, nil, pct)
	bindSwitch(pFx, "fxBlur", "Blur the game", "While Volt is open")
	bindSlider(pFx, "fxBlurSize", "Blur strength", 4, 40, 2, nil)

	sectionHeader(pFx, "Watermark")
	bindSwitch(pFx, "wmOn", "Show watermark", "Small info tag on screen")
	bindCycle(pFx, "wmCorner", "Corner", "Where it sits", { "Top left", "Top right", "Bottom left", "Bottom right" })
	bindSwitch(pFx, "wmFps", "Show FPS", "In the watermark")
	bindSwitch(pFx, "wmPlayers", "Show players", "In the watermark")
	bindSwitch(pFx, "wmTime", "Show time", "In the watermark")
	bindSwitch(pFx, "wm24", "24 hour time", "Off for AM and PM")
	bindSlider(pFx, "wmSize", "Watermark text size", 10, 20, 1, nil)
	bindSwitch(pFx, "wmPing", "Watermark ping", "Network delay")
	bindSwitch(pFx, "wmSession", "Watermark session time", "Time since Volt opened")

	sectionHeader(pFx, "Crosshair")
	bindSwitch(pFx, "chOn", "Show crosshair", "Center of the screen")
	bindCycle(pFx, "chColor", "Color", "Crosshair color", COLORS)
	bindSlider(pFx, "chSize", "Length", 2, 30, 1, nil)
	bindSlider(pFx, "chGap", "Gap", 0, 20, 1, nil)
	bindSlider(pFx, "chThick", "Thickness", 1, 6, 1, nil)
	bindSwitch(pFx, "chDot", "Center dot", "Dot in the middle")
	bindSlider(pFx, "chAlpha", "Opacity", 0.2, 1, nil, pct)
	bindSlider(pFx, "chSpin", "Spin speed", 0, 360, 15, nil)

	sectionHeader(pFx, "Window Effects")
	bindCycle(pFx, "pfxStyle", "Effect", "Moves across the window", { "Off", "Snow", "Rain", "Bubbles", "Stars" })
	bindSlider(pFx, "pfxCount", "Amount", 5, 80, 5, nil)
	bindSlider(pFx, "pfxSpeed", "Speed", 0.2, 3, nil, pct)
	bindSlider(pFx, "pfxSize", "Particle size", 2, 8, 1, nil)
	bindSlider(pFx, "pfxAlpha", "Strength", 0.1, 0.9, nil, pct)
	bindSwitch(pFx, "pfxAccent", "Use accent color", "Off for white")

	sectionHeader(pFx, "On Screen Tools")
	bindSwitch(pFx, "keysOn", "Keystrokes", "Shows W A S D, Space and clicks")
	bindCycle(pFx, "keysCorner", "Keystrokes corner", "Where they sit", { "Top left", "Top right", "Bottom left", "Bottom right" })
	bindSlider(pFx, "keysSize", "Key size", 18, 44, 2, nil)
	bindSwitch(pFx, "graphOn", "FPS graph", "Live frame rate chart")
	bindCycle(pFx, "graphCorner", "Graph corner", "Where it sits", { "Top left", "Top right", "Bottom left", "Bottom right" })

	sectionHeader(pFx, "Screen Color Filter")
	bindSwitch(pFx, "cfOn", "Color filter", "Only on your screen")
	bindSlider(pFx, "cfSat", "Saturation", -1, 1, nil, pct)
	bindSlider(pFx, "cfCon", "Contrast", -0.5, 0.5, nil, pct)
	bindSlider(pFx, "cfBright", "Brightness", -0.3, 0.3, nil, pct)
	bindCycle(pFx, "cfTint", "Tint", "Color wash", { "None", "Warm", "Cool", "Purple", "Green" })
	bindSwitch(pFx, "barsOn", "Movie bars", "Black bars top and bottom")
	bindSlider(pFx, "barsSize", "Bar height", 20, 140, 5, nil)

	sectionHeader(pFx, "Extra Detail")
	local own = new("TextBox", { Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = nextOrder(pFx),
		Text = settings.wmText, PlaceholderText = "Extra watermark text", PlaceholderColor3 = C.dim, ClearTextOnFocus = false,
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text }, pFx)
	round(own, 8)
	connect(own.FocusLost, function() settings.wmText = own.Text:sub(1, 30) saveSettings() end)
	bindSlider(pFx, "keysAlpha", "Keystroke opacity", 0.2, 1, nil, pct)
	bindSwitch(pFx, "keysCps", "Clicks per second", "Shown on the LMB key")
	bindSlider(pFx, "graphScale", "Graph size", 0.8, 2, nil, pct)

	sectionHeader(pFx, "Setting Profiles")
	local function profilePath(n) return FOLDER .. "/profile" .. n .. ".txt" end
	local function save(n)
		return function()
			local ok = writefile and pcall(function() ensureFolder() writefile(profilePath(n), buildSettingsCode()) end)
			log(ok and ("Saved profile " .. n) or "Couldn't save the profile", ok and "ok" or "err")
		end
	end
	local function load(n)
		return function()
			local ok, code = pcall(function() return readfile(profilePath(n)) end)
			if ok and code then applySettingsCode(code) else log("Profile " .. n .. " is empty", "err") end
		end
	end
	buttonRow(pFx, { { "Save 1", save(1) }, { "Save 2", save(2) }, { "Save 3", save(3) } })
	buttonRow(pFx, { { "Load 1", load(1) }, { "Load 2", load(2) }, { "Load 3", load(3) } })

	sectionHeader(pFx, "Presets")
	local function preset(values)
		return function()
			for k, v in pairs(values) do settings[k] = v end
			saveSettings()
			refreshControls()
		end
	end
	buttonRow(pFx, {
		{ "Winter", preset({ pfxStyle = 2, pfxCount = 45, pfxSpeed = 0.8, pfxAccent = false, fxDim = 0.3 }) },
		{ "Gamer", preset({ keysOn = true, graphOn = true, wmOn = true, wmPing = true, chOn = true, chColor = 7 }) },
		{ "All off", preset({ pfxStyle = 1, fxDim = 0, fxBlur = false, wmOn = false, chOn = false, keysOn = false, graphOn = false }) },
	})

	local genv = (getgenv and getgenv()) or _G
	for _, old in ipairs(genv.__VoltExtras or {}) do pcall(function() old:Destroy() end) end
	local hud = new("ScreenGui", { Name = "VoltHud", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = gui.DisplayOrder - 1 })
	local ok = pcall(function() hud.Parent = gui.Parent end)
	if not ok then return end
	local blur = new("BlurEffect", { Name = "VoltBlur", Enabled = false })
	pcall(function() blur.Parent = game:GetService("Lighting") end)
	local filter = new("ColorCorrectionEffect", { Name = "VoltFilter", Enabled = false })
	pcall(function() filter.Parent = game:GetService("Lighting") end)
	genv.__VoltExtras = { hud, blur, filter }
	gui.Destroying:Connect(function() hud:Destroy() blur:Destroy() filter:Destroy() end)
	local topBar = new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Visible = false }, hud)
	local lowBar = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Visible = false }, hud)
	local TINTS = { Color3.new(1, 1, 1), Color3.fromRGB(255, 232, 205), Color3.fromRGB(205, 228, 255), Color3.fromRGB(232, 215, 255), Color3.fromRGB(215, 255, 220) }
	local clicks, wasDown = {}, false

	local dim = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Visible = false }, hud)
	local mark = new("TextLabel", { Size = UDim2.new(0, 0, 0, 24), AutomaticSize = Enum.AutomaticSize.X, BorderSizePixel = 0,
		BackgroundTransparency = 0.15, Font = Enum.Font.GothamBold, TextSize = 12, Visible = false, ZIndex = 5 }, hud)
	new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, mark)
	round(mark, 6)
	local bars = {}
	for n = 1, 5 do
		bars[n] = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Visible = false, ZIndex = 6 }, hud)
	end

	local function place(inst, corner, lift)
		local right = corner == 2 or corner == 4
		local bottom = corner >= 3
		inst.AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0)
		inst.Position = UDim2.new(right and 1 or 0, right and -10 or 10, bottom and 1 or 0, bottom and -lift or lift)
	end

	local keyFrame = new("Frame", { BackgroundTransparency = 1, Visible = false }, hud)
	local keys = {}
	for _, k in ipairs({ { "W", 1, 0, 1 }, { "A", 0, 1, 1 }, { "S", 1, 1, 1 }, { "D", 2, 1, 1 }, { "LMB", 0, 2, 1.5 }, { "RMB", 1.5, 2, 1.5 }, { "Space", 0, 3, 3 } }) do
		local cap = new("TextLabel", { Text = k[1], Font = Enum.Font.GothamBold, TextSize = 11, BorderSizePixel = 0 }, keyFrame)
		round(cap, 5)
		keys[#keys + 1] = { cap = cap, id = k[1], x = k[2], y = k[3], w = k[4] }
	end

	local graph = new("Frame", { Size = UDim2.new(0, 124, 0, 52), BorderSizePixel = 0, BackgroundTransparency = 0.2, Visible = false }, hud)
	round(graph, 6)
	local graphText = new("TextLabel", { Position = UDim2.new(0, 6, 0, 2), Size = UDim2.new(1, -12, 0, 14), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Text = "FPS" }, graph)
	local columns, history = {}, {}
	for n = 1, 28 do
		columns[n] = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6 + (n - 1) * 4, 1, -4),
			Size = UDim2.new(0, 3, 0, 1), BorderSizePixel = 0 }, graph)
		history[n] = 0
	end

	local layer = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 40, Visible = false }, root)
	layer:SetAttribute("NoTheme", true)
	local dots = {}
	local function particles(dt)
		local style = settings.pfxStyle
		layer.Visible = style > 1
		if style <= 1 then return end
		while #dots < settings.pfxCount do
			local dot = new("Frame", { BorderSizePixel = 0, ZIndex = 40 }, layer)
			dot:SetAttribute("NoTheme", true)
			dots[#dots + 1] = { f = dot, corner = new("UICorner", {}, dot), x = math.random(), y = math.random(), v = 0.6 + math.random() * 0.8 }
		end
		local color = settings.pfxAccent and C.accent or Color3.new(1, 1, 1)
		local size = settings.pfxSize
		for n, d in ipairs(dots) do
			local on = n <= settings.pfxCount
			d.f.Visible = on
			if on then
				local rate = ({ 0, 0.12, 0.9, -0.1, 0 })[style] * d.v * settings.pfxSpeed
				d.y += rate * dt
				if d.y > 1.05 then d.y, d.x = -0.05, math.random() elseif d.y < -0.05 then d.y, d.x = 1.05, math.random() end
				local sway = style == 3 and 0 or math.sin(os.clock() * d.v * 2 + n) * 0.012
				d.f.Position = UDim2.new(d.x + sway, 0, d.y, 0)
				d.f.Size = style == 3 and UDim2.new(0, 1, 0, size * 4) or UDim2.new(0, size, 0, size)
				d.f.BackgroundColor3 = color
				local alpha = settings.pfxAlpha
				if style == 5 then alpha = alpha * (0.3 + 0.7 * math.abs(math.sin(os.clock() * d.v * settings.pfxSpeed + n))) end
				d.f.BackgroundTransparency = 1 - alpha
				d.corner.CornerRadius = UDim.new(1, 0)
			end
		end
	end

	local started = os.clock()
	local angle = 0
	local frames, since = 0, 0
	local lastFps = 0
	connect(game:GetService("RunService").RenderStepped, function(dt)
		particles(dt)

		keyFrame.Visible = settings.keysOn
		if settings.keysOn then
			local u = settings.keysSize
			keyFrame.Size = UDim2.new(0, u * 3 + 6, 0, u * 4 + 9)
			place(keyFrame, settings.keysCorner, 100)
			local input = game:GetService("UserInputService")
			for _, k in ipairs(keys) do
				local down
				if k.id == "LMB" then down = input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
				elseif k.id == "RMB" then down = input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
				else down = input:IsKeyDown(Enum.KeyCode[k.id]) end
				k.cap.Position = UDim2.new(0, k.x * (u + 3), 0, k.y * (u + 3))
				k.cap.Size = UDim2.new(0, k.w * u + (k.w - 1) * 3, 0, u)
				k.cap.BackgroundColor3 = down and C.accent or C.surface
				k.cap.TextColor3 = C.text
				k.cap.BackgroundTransparency = 1 - settings.keysAlpha
				k.cap.TextTransparency = 1 - settings.keysAlpha
				if k.id == "LMB" then
					local now = os.clock()
					if down and not wasDown then clicks[#clicks + 1] = now end
					wasDown = down
					while clicks[1] and now - clicks[1] > 1 do table.remove(clicks, 1) end
					k.cap.Text = settings.keysCps and (#clicks .. " CPS") or "LMB"
				end
			end
		end

		local rainbow = settings.chColor == 7 and Color3.fromHSV((os.clock() * 0.25) % 1, 0.8, 1)
		angle = (angle + settings.chSpin * dt) % 360
		local rad = math.rad(angle)
		local len, gap, th = settings.chSize, settings.chGap, settings.chThick
		local away = gap + len / 2
		local layout = { { 0, -away, th, len }, { 0, away, th, len }, { -away, 0, len, th }, { away, 0, len, th }, { 0, 0, th + 1, th + 1 } }
		for n, bar in ipairs(bars) do
			local x, y, w, h = table.unpack(layout[n])
			bar.Position = UDim2.new(0.5, x * math.cos(rad) - y * math.sin(rad), 0.5, x * math.sin(rad) + y * math.cos(rad))
			bar.Rotation = angle
			bar.Size = UDim2.new(0, w, 0, h)
			bar.BackgroundColor3 = rainbow or RGB[settings.chColor] or C.accent
			bar.BackgroundTransparency = 1 - settings.chAlpha
			bar.Visible = settings.chOn and (n < 5 or settings.chDot)
		end

		frames += 1
		since += dt
		if since < 0.25 then return end
		local fps = math.floor(frames / since + 0.5)
		frames, since = 0, 0
		lastFps = fps

		graph.Visible = settings.graphOn
		filter.Enabled = settings.cfOn
		filter.Saturation, filter.Contrast, filter.Brightness = settings.cfSat, settings.cfCon, settings.cfBright
		filter.TintColor = TINTS[settings.cfTint] or TINTS[1]
		topBar.Visible, lowBar.Visible = settings.barsOn, settings.barsOn
		topBar.Size = UDim2.new(1, 0, 0, settings.barsSize)
		lowBar.Size = topBar.Size
		table.remove(history, 1)
		history[#history + 1] = fps
		if settings.graphOn then
			place(graph, settings.graphCorner, 100)
			graph.BackgroundColor3 = C.surface
			local zoom = graph:FindFirstChildOfClass("UIScale") or new("UIScale", {}, graph)
			zoom.Scale = settings.graphScale
			graphText.TextColor3 = C.text
			graphText.Text = "FPS " .. fps
			local top = 60
			for _, v in ipairs(history) do top = math.max(top, v) end
			for n, col in ipairs(columns) do
				col.Size = UDim2.new(0, 3, 0, math.max(1, math.floor(history[n] / top * 30)))
				col.BackgroundColor3 = C.accent
			end
		end

		local open = gui.Enabled and root.Visible
		dim.Visible = open and settings.fxDim > 0
		dim.BackgroundTransparency = 1 - settings.fxDim
		blur.Enabled = open and settings.fxBlur
		blur.Size = settings.fxBlurSize

		mark.Visible = settings.wmOn
		if settings.wmOn then
			local parts = { "Volt" }
			if settings.wmFps then parts[#parts + 1] = fps .. " FPS" end
			if settings.wmPlayers then parts[#parts + 1] = #game:GetService("Players"):GetPlayers() .. " players" end
			if settings.wmTime then parts[#parts + 1] = os.date(settings.wm24 and "%H:%M" or "%I:%M %p") end
			local names = { "Volt", "Delta", "Solara", "Xeno", "Wave", "Codex", "Arceus X", "Hydrogen", "Fluxus", "Krnl", "Synapse X", "Velocity" }
			parts[1] = names[settings.larp] or "Volt"
			if settings.customName ~= "" then parts[1] = settings.customName end
			if settings.wmPing then
				local okPing, ping = pcall(function() return lp:GetNetworkPing() end)
				if okPing then parts[#parts + 1] = math.floor(ping * 2000 + 0.5) .. " ms" end
			end
			if settings.wmSession then
				local t = math.floor(os.clock() - started)
				parts[#parts + 1] = string.format("%02d:%02d", math.floor(t / 60), t % 60)
			end
			if settings.wmText ~= "" then parts[#parts + 1] = settings.wmText end
			mark.TextSize = settings.wmSize
			mark.Size = UDim2.new(0, 0, 0, settings.wmSize + 12)
			mark.Text = table.concat(parts, "  |  ")
			mark.BackgroundColor3 = C.surface
			mark.TextColor3 = C.text
			local right = settings.wmCorner == 2 or settings.wmCorner == 4
			local bottom = settings.wmCorner >= 3
			mark.AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0)
			mark.Position = UDim2.new(right and 1 or 0, right and -10 or 10, bottom and 1 or 0, bottom and -10 or 64)
		end

	end)
end)()

local pData = addCat("Data", 10)
sectionHeader(pData, "Settings Code")
local exportBox, importBox
do
	local function codeBox(title, desc, placeholder)
		local row = new("Frame", {
			Size = UDim2.new(1, -6, 0, 70),
			BackgroundColor3 = C.surface,
			BorderSizePixel = 0,
			LayoutOrder = nextOrder(pData),
		}, pData)
		round(row, 8)
		stroke(row, C.border, 0.3)
		label(row, title, 12, 4, 300, 16, 12, C.text)
		label(row, desc, 12, 20, 470, 14, 10, C.sub, Enum.Font.Gotham)
		local tb = new("TextBox", {
			Position = UDim2.new(0, 12, 0, 38),
			Size = UDim2.new(1, -24, 0, 24),
			BackgroundColor3 = C.editor,
			BorderSizePixel = 0,
			Text = "",
			PlaceholderText = placeholder,
			PlaceholderColor3 = C.dim,
			ClearTextOnFocus = false,
			Font = Enum.Font.Code,
			TextSize = 11,
			TextColor3 = C.text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		round(tb, 6)
		stroke(tb, C.border, 0.2)
		new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, tb)
		return tb
	end
	exportBox = codeBox("Export code", "Press and hold the code to select it, then Copy. Paste it anywhere to keep a backup.", "Your settings code appears here")
	importBox = codeBox("Import code", "Paste a Volt code here, then tap Apply import", "Paste a Volt code here")
end
function refreshExportCode() exportBox.Text = buildSettingsCode() end
table.insert(refreshers, refreshExportCode)
buttonRow(pData, {
	{ "Update code", function()
		refreshExportCode()
		setStatus("Export code updated", nil)
	end },
	{ "Copy code", function()
		refreshExportCode()
		if type(setclipboard) == "function" then
			setclipboard(exportBox.Text)
			log("Settings code copied", "ok")
		else
			log("No clipboard here - press and hold the code box to copy it", "err")
		end
	end },
})
buttonRow(pData, {
	{ "Apply import", function() applySettingsCode(importBox.Text) end },
	{ "Clear box", function() importBox.Text = "" end },
})
sectionHeader(pData, "Storage")
buttonRow(pData, {
	{ "Forget saved tabs", function()
		if type(delfile) == "function" and type(isfile) == "function" and isfile(WORKSPACE_FILE) then
			pcall(delfile, WORKSPACE_FILE)
		end
		log("Saved tabs forgotten", "ok")
	end },
})
sectionHeader(pData, "Reset")
buttonRow(pData, {
	{ "Reset all settings", resetAll },
})


end


do
-- ======================================================
-- window controls
-- ======================================================
-- open / close button: icon, size, shape, opacity, border and position are all settings
float = new("TextButton", {
	Position = UDim2.new(0, settings.btnX, 0.5, settings.btnY),
	Size = UDim2.new(0, settings.btnSize, 0, settings.btnSize),
	BackgroundColor3 = Color3.fromRGB(23, 23, 23),
	BorderSizePixel = 0,
	Text = "",
	AutoButtonColor = false,
	ZIndex = 5,
}, gui)
float:SetAttribute("NoTheme", true)
local floatCorner = new("UICorner", { CornerRadius = UDim.new(0, 20) }, float)
cornerBase[floatCorner] = 99 -- keep the corner-style setting away from these
local floatStroke = stroke(float, C.accent, 0, 2)
acc(floatStroke, "Color")

local btnLogo = makeLogo(float, UDim2.new(1, -6, 1, -6), UDim2.new(0, 3, 0, 3), 17)
local btnLogoCorner = btnLogo:FindFirstChildOfClass("UICorner")
if btnLogoCorner then cornerBase[btnLogoCorner] = 99 end
local btnLetter = new("TextLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = "V",
	Font = Enum.Font.GothamBlack,
	TextSize = 20,
	Visible = false,
}, float)
acc(btnLetter, "TextColor3")
local btnCustom = new("ImageLabel", {
	Position = UDim2.new(0, 3, 0, 3),
	Size = UDim2.new(1, -6, 1, -6),
	BackgroundTransparency = 1,
	Image = "",
	ScaleType = Enum.ScaleType.Crop,
	Visible = false,
}, float)
local btnCustomCorner = new("UICorner", { CornerRadius = UDim.new(0, 17) }, btnCustom)
cornerBase[btnCustomCorner] = 99

function applyButton(forcePos)
	local size = settings.btnSize
	float.Visible = settings.floatBtn
	float.Size = UDim2.new(0, size, 0, size)
	if forcePos then float.Position = UDim2.new(0, settings.btnX, 0.5, settings.btnY) end

	-- shape: circle / rounded square / square
	local outer = (settings.btnShape == 1 and size / 2) or (settings.btnShape == 2 and size * 0.28) or 0
	local inner = math.max(0, outer - 3)
	floatCorner.CornerRadius = UDim.new(0, math.floor(outer + 0.5))
	if btnLogoCorner then btnLogoCorner.CornerRadius = UDim.new(0, math.floor(inner + 0.5)) end
	btnCustomCorner.CornerRadius = UDim.new(0, math.floor(inner + 0.5))

	-- opacity + border
	local a = 1 - settings.btnOpacity
	float.BackgroundTransparency = a
	floatStroke.Enabled = settings.btnBorder
	floatStroke.Transparency = a * 0.8
	if btnLogo:IsA("ImageLabel") then btnLogo.ImageTransparency = a else btnLogo.BackgroundTransparency = a end
	btnLetter.TextTransparency = a
	btnCustom.ImageTransparency = a
	btnLetter.TextSize = math.floor(size * 0.5)

	-- which icon
	local showCustom = settings.btnStyle == 3 and btnCustom.Image ~= ""
	local showLetter = settings.btnStyle == 2 and settings.larp == 1
	btnLogo.Visible = not showCustom and not showLetter
	btnLetter.Visible = showLetter
	btnCustom.Visible = showCustom
end

local btnToken = 0
function loadButtonImage(src)
	btnToken += 1
	local my = btnToken
	src = tostring(src or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if src == "" then
		btnCustom.Image = ""
		applyButton()
		return
	end
	task.spawn(function()
		local asset, why = fetchImageAsset(src, "btn")
		if my ~= btnToken then return end
		if not asset then return log("Button icon: " .. why, "err") end
		btnCustom.Image = asset
		applyButton()
		log("Button icon applied", "ok")
	end)
end

for _, key in ipairs({ "btnStyle", "btnSize", "btnOpacity", "btnShape", "btnBorder" }) do
	appliers[key] = function() applyButton() end
end

local saveBtnPos = debouncer(0.5, function()
	settings.btnX = float.Position.X.Offset
	settings.btnY = float.Position.Y.Offset
	saveSettings()
end)
makeDraggable(float, float, function() root.Visible = not root.Visible end, function()
	if settings.btnRemember then saveBtnPos() end
end, function() return settings.btnLock end)

connect(UIS.InputBegan, function(i, processed)
	if processed or X.capturing or X.hold then return end
	local ok, kc = pcall(function() return Enum.KeyCode[settings.toggleKeyName or TOGGLE_KEYS[settings.toggleKey]] end)
	if ok and kc and i.KeyCode == kc then root.Visible = not root.Visible end
end)

-- minimize: the bottom of the window slides up to meet the title bar (the top edge never moves)
local minimized, minBusy = false, false
local function setMinimized(v, instant)
	if v == minimized or minBusy then return end
	minimized = v
	minBusy = true
	local shift = (H - TITLE_H) * uiScale.Scale / 2
	local pos = root.Position
	local newPos = UDim2.new(pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset + (v and -shift or shift))
	local newSize = v and UDim2.new(0, W, 0, TITLE_H) or UDim2.new(0, W, 0, H)
	windowYShift = v and -shift or 0
	local dur = (instant or not settings.animations) and 0 or 0.28

	if v then
		statusBar.Visible = false -- it would ride up over the title bar
	else
		navBar.Visible = true
		body.Visible = true
	end
	local function finish()
		minBtn.Parent.fill.Visible = not v -- keeps the minimized bar rounded
		if v then
			navBar.Visible = false
			body.Visible = false
		else
			statusBar.Visible = true
		end
		minBusy = false
	end
	if dur == 0 then
		root.Size, root.Position = newSize, newPos
		finish()
	else
		TweenService:Create(root, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = newSize, Position = newPos }):Play()
		task.delay(dur + 0.02, finish)
	end
end
connect(minBtn.MouseButton1Click, function() setMinimized(not minimized) end)

maxBtnRef = maxBtn
connect(maxBtn.MouseButton1Click, function()
	if minimized or minBusy then return end
	big = not big
	applyScale(true)
	maxBtn.Text = big and "-" or "+"
end)

connect(closeBtn.MouseButton1Click, function()
	searchId += 1
	bgToken += 1
	saveWorkspaceNow()
	for _, c in ipairs(conns) do c:Disconnect() end
	gui:Destroy()
end)

-- ======================================================
-- start up
-- ======================================================
showCat("Appearance")
applyAll()
refreshExportCode()
if settings.btnImage ~= "" then loadButtonImage(settings.btnImage) end
if settings.fpsUnlock then applyFps() end
if settings.bgEnabled and settings.bgUrl ~= "" then loadBackground(settings.bgUrl) end

if cam then
	connect(cam:GetPropertyChangedSignal("ViewportSize"), function()
		local v = cam.ViewportSize
		if v.X >= 300 and v.Y >= 200 then
			vp = v
			applyScale(false)
		end
	end)
end

-- anything created from now on picks up the current font, corner style and panel transparency
connect(gui.DescendantAdded, function(d)
	if d:IsA("UICorner") then
		applyCorner(d)
		return
	end
	applyFontTo(d)
	considerPanel(d)
end)

log("Volt ready." .. (logoAsset and "" or "  (logo needs writefile + getcustomasset)"))
showPage(START_PAGES[settings.startPage])
if settings.startMinimized then setMinimized(true, true) end

end


-- ======================================================
-- DIAGNOSTICS TAB (add-on)
-- ======================================================
do
local okAll, errAll = pcall(function()
	local diagPage = addPage("Diagnostics", 5, true)
	local function has(f) return type(f) == "function" end
	local CHECKS = {
		{ "Run scripts", "loadstring", function() return has(loadstring) end, "Needed to run anything", true },
		{ "Web requests", "request / HttpGet", function()
			local ok, v = pcall(function() return game.HttpGet end)
			return has(request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)) or (ok and v ~= nil)
		end, "Search, downloads, loader", true },
		{ "Save files", "writefile + readfile + isfile", function() return has(writefile) and has(readfile) and has(isfile) end, "Saved scripts, settings, tabs", false },
		{ "Folders and delete", "makefolder + listfiles + delfile", function() return has(makefolder) and has(listfiles) and has(delfile) end, "Home list, delete", false },
		{ "Custom images", "getcustomasset / getsynasset", function() return has(getAsset) end, "Thumbnails, backgrounds, icons", false },
		{ "Copy to clipboard", "setclipboard", function() return has(setclipboard) end, "Copy buttons (boxes still work by hand)", false },
		{ "Paste from clipboard", "getclipboard", function() return has(getclipboard) end, "Paste button (long-press also works)", false },
		{ "FPS control", "setfpscap", function() return has(setfpscap) end, "Unlock FPS", false },
		{ "Hidden UI container", "gethui", function() return has(gethui) end, "Keeps Volt away from game scripts", false },
		{ "Executor info", "identifyexecutor", function() return has(identifyexecutor) end, "Shown in the status bar", false },
		{ "Output console", "LogService", function() return (pcall(function() return LogService.MessageOut end)) end, "Roblox Output panel", false },
		{ "Anti-AFK", "VirtualUser", function() return (pcall(function() return game:GetService("VirtualUser") end)) end, "Anti-AFK setting", false },
	}
	local results, statusLabels, testLines = {}, {}, {}
	local uncText, runUnc = ""
	local mobile = (UIS.TouchEnabled and not UIS.KeyboardEnabled) and true or false

	sectionHeader(diagPage, "Executor")
	new("TextLabel", {
		Size = UDim2.new(1, -6, 0, 18), BackgroundTransparency = 1, LayoutOrder = nextOrder(diagPage), Font = Enum.Font.Gotham, TextSize = 11,
		TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, Text = execName .. "   |   Volt v" .. VERSION .. "   |   " .. (mobile and "touch device" or "keyboard device"),
	}, diagPage)
	sectionHeader(diagPage, "Features")
	for i, ck in ipairs(CHECKS) do
		local row = new("Frame", { Size = UDim2.new(1, -6, 0, 34), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = nextOrder(diagPage) }, diagPage)
		round(row, 8)
		stroke(row, C.border, 0.3)
		label(row, ck[1], 12, 3, 220, 16, 12, C.text)
		label(row, ck[2] .. "  -  " .. ck[4], 12, 19, 360, 12, 9, C.dim, Enum.Font.Gotham)
		statusLabels[i] = label(row, "", 0, 0, CW - 24, 34, 11, C.sub, Enum.Font.GothamBold, Enum.TextXAlignment.Right)
	end
	sectionHeader(diagPage, "Live Tests")
	local testOut = new("TextLabel", {
		Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrder(diagPage),
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.sub, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top, Text = "No tests run yet. Tap Run all tests.",
	}, diagPage)
	local function setTest(name, ok, detail)
		testLines[name] = (ok and "Ok    " or "Fail  ") .. name .. ": " .. detail
		local out = {}
		for _, n in ipairs({ "ScriptBlox", "Saving", "Images" }) do if testLines[n] then out[#out + 1] = testLines[n] end end
		testOut.Text = table.concat(out, "\n")
	end
	local function testNet()
		local t0 = os.clock()
		local body = fetch("https://scriptblox.com/api/script/fetch?max=1")
		if not body then return setTest("ScriptBlox", false, "no reply (" .. tostring(lastNetError or "blocked?") .. ")") end
		if body:sub(1, 1) == "<" then return setTest("ScriptBlox", false, "blocked by a web page (Cloudflare)") end
		setTest("ScriptBlox", true, "reachable in " .. math.floor((os.clock() - t0) * 1000) .. " ms")
	end
	local function testSave()
		if not (has(writefile) and has(readfile) and has(delfile)) then return setTest("Saving", false, "needs writefile / readfile / delfile") end
		ensureFolder()
		local path = FOLDER .. "/diag.tmp"
		local ok = pcall(writefile, path, "volt")
		local okr, back = pcall(readfile, path)
		pcall(delfile, path)
		local good = ok and okr and back == "volt"
		setTest("Saving", good, good and "write, read and delete all worked" or "could not write/read a test file")
	end
	local function testImages()
		if not (has(writefile) and has(getAsset)) then return setTest("Images", false, "needs writefile + getcustomasset") end
		if not logoAsset then return setTest("Images", false, "the Volt logo could not be turned into an image") end
		local status
		local ok = pcall(function()
			local probe = Instance.new("ImageLabel")
			probe.Image = logoAsset
			game:GetService("ContentProvider"):PreloadAsync({ probe }, function(_, st) status = st end)
			probe:Destroy()
		end)
		if ok and (status == nil or status == Enum.AssetFetchStatus.Success) then
			setTest("Images", true, "custom images work (thumbnails and backgrounds should show)")
		else
			setTest("Images", false, "the engine refused the image (" .. tostring(status) .. ")")
		end
	end
	local function runChecks()
		for i, ck in ipairs(CHECKS) do
			local ok = ck[3]() and true or false
			results[i] = ok
			statusLabels[i].Text = ok and "Ok" or "Missing"
			statusLabels[i].TextColor3 = ok and C.good or (ck[5] and C.bad or C.warn)
		end
		end
	local reportBox = new("TextBox", {
		Size = UDim2.new(1, -6, 0, 96), BackgroundColor3 = C.editor, BorderSizePixel = 0, LayoutOrder = nextOrder(diagPage), Text = "",
		ClearTextOnFocus = false, MultiLine = true, TextWrapped = true, Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
	}, diagPage)
	round(reportBox, 6)
	stroke(reportBox, C.border, 0.2)
	new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 4) }, reportBox)
	local function refreshAll()
		runChecks()
		local out = { "Volt " .. VERSION .. " diagnostics", execName, "" }
		for i, ck in ipairs(CHECKS) do out[#out + 1] = (results[i] and "Ok       " or "Missing  ") .. ck[1] .. " (" .. ck[2] .. ")" end
		for _, n in ipairs({ "ScriptBlox", "Saving", "Images" }) do if testLines[n] then out[#out + 1] = testLines[n] end end
		reportBox.Text = table.concat(out, "\n") .. (uncText ~= "" and ("\n\n" .. uncText) or "")
	end
	local btnRow = new("Frame", { Size = UDim2.new(1, -6, 0, 32), BackgroundTransparency = 1, LayoutOrder = nextOrder(diagPage) }, diagPage)
	local b1, b3 = button(btnRow, "Run all tests", 0, 1, 164, 30, "primary"), button(btnRow, "Copy report", 172, 1, 164, 30)
	connect(button(btnRow, "Save report", 344, 1, 164, 30).MouseButton1Click, function()
		if not has(writefile) then return log("Saving needs writefile", "err") end
		ensureFolder()
		local ok = pcall(writefile, FOLDER .. "/diagnostics.txt", reportBox.Text)
		log(ok and "Saved diagnostics.txt" or "Couldn't save the report", ok and "ok" or "err")
	end)
	connect(b1.MouseButton1Click, function()
		task.spawn(function() testSave() testImages() testNet() runUnc() refreshAll() end)
	end)
	connect(b3.MouseButton1Click, function()
		refreshAll()
		if has(setclipboard) then setclipboard(reportBox.Text) log("Diagnostics report copied", "ok")
		else log("No clipboard here - press and hold the report box to copy it", "err") end
	end)

	-- ---------- UNC test (quick, non-destructive) ----------
	sectionHeader(diagPage, "UNC Test (extra functions not listed above)")
	local function get(path)
		local ok, v = pcall(function() return loadstring("return " .. path)() end)
		if ok then return v end
	end
	local function exists(path) return { path, function(f) return type(f) == "function" end } end
	local UNC = {
		{ "getgenv", function(f) f().__unc = 7 local ok = f().__unc == 7 f().__unc = nil return ok end },
		{ "newcclosure", function(f) return f(function() return 5 end)() == 5 end },
		{ "islclosure", function(f) return f(function() end) == true and f(print) == false end },
		{ "iscclosure", function(f) return f(print) == true and f(function() end) == false end },
		{ "clonefunction", function(f) local a = function() return 3 end local b = f(a) return a ~= b and b() == 3 end },
		{ "cloneref", function(f) local p = Instance.new("Part") local c = f(p) c.Name = "unc" local ok = p.Name == "unc" p:Destroy() return ok end },
		{ "compareinstances", function(f) return f(game, game) == true end },
		{ "getrawmetatable", function(f) local mt = { __metatable = "x" } return f(setmetatable({}, mt)) == mt end },
		{ "setreadonly", function(f) local t = table.freeze({}) f(t, false) t.a = 1 return t.a == 1 end },
		{ "isreadonly", function(f) return f(table.freeze({})) == true end },
		{ "crypt.base64encode", function(f) return f("volt") == "dm9sdA==" end },
		{ "crypt.base64decode", function(f) return f("dm9sdA==") == "volt" end },
	}
	for _, n in ipairs({ "checkcaller", "hookfunction", "hookmetamethod", "getnamecallmethod", "getrenv", "getgc", "getinstances", "getnilinstances",
		"getloadedmodules", "getrunningscripts", "getscripts", "getscriptbytecode", "getsenv", "getconnections", "firesignal", "fireclickdetector",
		"fireproximityprompt", "firetouchinterest", "gethiddenproperty", "sethiddenproperty",
		"appendfile", "isfolder", "delfolder",
		"getthreadidentity", "setthreadidentity", "lz4compress", "lz4decompress", "Drawing.new", "debug.getconstants", "debug.getupvalues" }) do
		UNC[#UNC + 1] = exists(n)
	end
	local uncOut = new("TextLabel", {
		Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrder(diagPage),
		Font = Enum.Font.Code, TextSize = 11, TextColor3 = C.text, TextWrapped = true, RichText = true,
		TextXAlignment = Enum.TextXAlignment.Left, Text = "Tap Run all tests to check " .. #UNC .. " functions.",
	}, diagPage)
	local uncRunning = false
	runUnc = function()
		if uncRunning then return end
		uncRunning = true
		local passed, rich, plain = 0, {}, {}
		for i, t in ipairs(UNC) do
			local name, f = t[1], get(t[1])
			local state, color = "Missing", "#ff5c68"
			if f ~= nil then
				local ok, good = pcall(t[2], f)
				if ok and good then
					passed += 1
					state, color = "Ok", "#50d68c"
				else
					state, color = "Fail", "#ffc24b"
				end
			end
			rich[i] = '<font color="' .. color .. '">' .. state .. "</font>  " .. name
			plain[i] = state .. "  " .. name
			if i % 8 == 0 then uncOut.Text = "Testing " .. i .. " / " .. #UNC .. "..." task.wait() end
		end
		local head = "UNC score: " .. math.floor(passed / #UNC * 100 + 0.5) .. "% (" .. passed .. " of " .. #UNC .. ")"
		uncOut.Text = head .. "\n" .. table.concat(rich, "\n")
		uncText = head .. "\n" .. table.concat(plain, "\n")
		log(head, "ok")
		uncRunning = false
	end
	refreshAll()
	local issues = {}
	for i = 1, 5 do if i ~= 4 and not results[i] then issues[#issues + 1] = CHECKS[i][1] end end
	if #issues > 0 then log("Limited features here (" .. table.concat(issues, ", ") .. "). Open Diagnostics for details.", "err") end
end)
if not okAll then log("Diagnostics tab failed to start: " .. tostring(errAll), "err") end
end


-- ======================================================
-- CREDITS TAB + DISCORD ICON (add-on)
-- ======================================================
do
local okAll, errAll = pcall(function()
	local creditsPage = addPage("Credits", 7, false)
	local CREDITS_B64 = [[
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
]]
	local DISCORD_B64 = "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"
	local DISCORD_URL = "https://discord.gg/D5jKugEyjk"
	local function bytesToAsset(b64, file)
		if not (type(writefile) == "function" and type(getAsset) == "function") then return nil end
		ensureFolder()
		local path = FOLDER .. "/" .. file
		if not pcall(function() writefile(path, b64decode(b64)) end) then return nil end
		local ok, a = pcall(getAsset, path)
		return ok and a or nil
	end
	local creditsAsset, discordAsset = bytesToAsset(CREDITS_B64, "credits.jpg"), bytesToAsset(DISCORD_B64, "discord.png")

	local pic = new("Frame", {
		Position = UDim2.new(0, PAD, 0, math.floor((BODY_H - 193) / 2)), Size = UDim2.new(0, 300, 0, 193),
		BackgroundColor3 = C.surface, BorderSizePixel = 0,
	}, creditsPage)
	round(pic, 10)
	stroke(pic, C.accent, 0.4)
	if creditsAsset then
		round(new("ImageLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = creditsAsset, ScaleType = Enum.ScaleType.Crop }, pic), 10)
	else
		new("TextLabel", {
			Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -20, 1, 0), BackgroundTransparency = 1, TextWrapped = true,
			Text = "The credits picture needs file support (see the Diagnostics tab).", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.sub,
		}, pic)
	end
	local tx = PAD + 318
	label(creditsPage, "CREDITS", tx, 38, 220, 14, 10, C.dim)
	label(creditsPage, "Echo", tx, 54, 230, 36, 30, C.text, Enum.Font.GothamBlack)
	label(creditsPage, "Creator of Volt", tx, 92, 230, 16, 12, C.sub, Enum.Font.GothamBold)
	label(creditsPage, "Thank you for using Volt.", tx, 114, 230, 16, 11, C.dim, Enum.Font.Gotham)

	local function copyDiscord()
		if type(setclipboard) == "function" then
			pcall(setclipboard, DISCORD_URL)
			log("Discord invite copied", "ok")
			return
		end
		-- no clipboard: show the link so it can be copied by hand
		local layer = new("TextButton", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0,
			AutoButtonColor = false, Text = "", ZIndex = 70,
		}, root)
		local box = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 360, 0, 126),
			BackgroundColor3 = C.surface, BorderSizePixel = 0, ZIndex = 71,
		}, layer)
		round(box, 10)
		stroke(box, C.accent, 0.4)
		label(box, "Discord invite", 14, 10, 300, 20, 14, C.text, Enum.Font.GothamBlack)
		local hint = label(box, "Copying isn't available here. Press and hold the link to copy it.", 14, 34, 332, 28, 10, C.sub, Enum.Font.Gotham)
		hint.TextWrapped = true
		round(new("TextBox", {
			Position = UDim2.new(0, 14, 0, 64), Size = UDim2.new(1, -28, 0, 24), BackgroundColor3 = C.editor, BorderSizePixel = 0,
			Text = DISCORD_URL, ClearTextOnFocus = false, Font = Enum.Font.Code, TextSize = 12, TextColor3 = C.text,
		}, box), 5)
		local close = button(box, "Close", 250, 92, 96, 26, "primary")
		close.MouseButton1Click:Connect(function() layer:Destroy() end)
	end
	local joinBtn = button(creditsPage, "Join the Discord", tx, 142, 150, 30, "primary")
	connect(joinBtn.MouseButton1Click, copyDiscord)
	label(creditsPage, "Tap to copy the invite link", tx, 176, 230, 14, 10, C.dim, Enum.Font.Gotham)

	-- small icon in the bottom-right corner, tinted with the theme accent
	local dc = new("TextButton", {
		Position = UDim2.new(1, -PAD - (discordAsset and 22 or 30), 0.5, discordAsset and -11 or -9),
		Size = UDim2.new(0, discordAsset and 22 or 30, 0, discordAsset and 22 or 18), BackgroundTransparency = 1, BorderSizePixel = 0,
		AutoButtonColor = false, Text = discordAsset and "" or "DC", Font = Enum.Font.GothamBlack, TextSize = 12,
	}, statusBar)
	if discordAsset then
		local ico = new("ImageLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = discordAsset }, dc)
		acc(ico, "ImageColor3")
		dc.MouseEnter:Connect(function() tween(ico, 0.12, { ImageTransparency = 0.3 }) end)
		dc.MouseLeave:Connect(function() tween(ico, 0.12, { ImageTransparency = 0 }) end)
	else
		acc(dc, "TextColor3")
	end
	dc.MouseButton1Click:Connect(copyDiscord)
end)
if not okAll then log("Credits tab failed to start: " .. tostring(errAll), "err") end
end


-- ======================================================
-- FLOATING EXECUTE BUTTON + DEVICE MODE (add-on)
-- ======================================================
do
local okAll, errAll = pcall(function()
	local execFloat = new("TextButton", {
		Position = UDim2.new(0, settings.execBtnX or 12, 0.5, settings.execBtnY or 60), Size = UDim2.new(0, 40, 0, 40),
		BorderSizePixel = 0, AutoButtonColor = false, Text = "Run", Font = Enum.Font.GothamBlack, TextSize = 13,
		TextColor3 = Color3.new(1, 1, 1), ZIndex = 5, Visible = settings.floatExec == true,
	}, gui)
	execFloat:SetAttribute("NoTheme", true)
	acc(execFloat, "BackgroundColor3")
	round(execFloat, 20)
	stroke(execFloat, Color3.new(1, 1, 1), 0.6, 2)
	local lastPos = 0
	makeDraggable(execFloat, execFloat, function()
		if X.executeCurrent then X.executeCurrent() end
	end, function()
		lastPos = lastPos + 1
		local my = lastPos
		task.delay(0.5, function()
			if my == lastPos then
				settings.execBtnX, settings.execBtnY = execFloat.Position.X.Offset, execFloat.Position.Y.Offset
				saveSettings()
			end
		end)
	end, nil)
	appliers.floatExec = function() execFloat.Visible = settings.floatExec == true end

	local function isMobile()
		local m = settings.deviceMode or 1
		if m == 2 then return false elseif m == 3 then return true end
		return (UIS.TouchEnabled and not UIS.KeyboardEnabled) and true or false
	end
	appliers.deviceMode = function()
		local mobile = isMobile()
		settings.floatBtn = mobile
		settings.floatExec = mobile
		settings.wordWrap = mobile
		settings.size = 2
		settings.modeApplied = true
		execFloat.Visible = settings.floatExec == true
		applyAll()
		refreshControls()
		saveSettings()
		log((mobile and "Mobile" or "PC") .. " mode applied", "ok")
	end
end)
if not okAll then log("Floating Execute button failed to start: " .. tostring(errAll), "err") end
end


-- ======================================================
-- UTILITY TAB (add-on)
-- ======================================================
do
local okAll, errAll = pcall(function()
	local page = addPage("Utility", 8, true)
	X.utility = page
	local function copy(what, value)
		if type(setclipboard) == "function" then setclipboard(tostring(value)) log(what .. " copied", "ok")
		else log(what .. ": " .. tostring(value), "ok") end
	end
	-- one teleport per 30 seconds, remembered across servers, so nothing can chain them
	local STAMP = FOLDER .. "/last_join.txt"
	local lastJoin = 0
	pcall(function() lastJoin = tonumber(readfile(STAMP)) or 0 end)
	connect(TeleportService.TeleportInitFailed, function(player, _, message)
		if player == lp then log("Teleport failed: " .. tostring(message), "err") end
	end)
	local function join(id)
		local wait = 30 - (os.time() - lastJoin)
		if wait > 0 then return log("Wait " .. wait .. "s before joining again", "err") end
		lastJoin = os.time()
		pcall(function() ensureFolder() writefile(STAMP, tostring(lastJoin)) end)
		local ok, e = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, id, lp) end)
		if not ok then log("Couldn't join: " .. tostring(e), "err") end
	end

	sectionHeader(page, "This Server")
	local info = label(page, "", 0, 0, CW - 6, 18, 12, C.text)
	info.LayoutOrder = nextOrder(page)
	local started, last = os.clock(), 0
	connect(RunService.Heartbeat, function()
		if os.clock() - last < 1 then return end
		last = os.clock()
		local ok, ping = pcall(function() return math.floor(lp:GetNetworkPing() * 1000) end)
		local up = math.floor(last - started)
		info.Text = string.format("Players %d / %d   |   Ping %s ms   |   Session %02d:%02d",
			#Players:GetPlayers(), Players.MaxPlayers, ok and ping or "?", math.floor(up / 60), up % 60)
	end)

	-- public server list, up to 3 pages of 100
	local function servers(order)
		local list, cursor = {}, ""
		for _ = 1, 3 do
			local body = fetch("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?excludeFullGames=true&limit=100&sortOrder=" .. order .. cursor)
			local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
			if not ok or type(data) ~= "table" or not data.data then break end
			for _, v in ipairs(data.data) do
				if v.id ~= game.JobId and v.playing and v.playing < v.maxPlayers then list[#list + 1] = v end
			end
			if type(data.nextPageCursor) ~= "string" then break end
			cursor = "&cursor=" .. data.nextPageCursor
		end
		return list
	end
	local busy = false
	local function hop(order, what, better)
		return function()
			if busy then return end
			busy = true
			task.spawn(function()
				log("Looking for " .. what .. "...")
				local ok, e = pcall(function()
					local list = servers(order)
					if #list == 0 then return log("No server list (none open, or Roblox is rate limiting)", "err") end
					local best = list[math.random(#list)]
					if better then
						best = list[1]
						for _, v in ipairs(list) do if better(v, best) then best = v end end
					end
					log(string.format("Joining: %d/%d players, %s ms", best.playing, best.maxPlayers, tostring(best.ping or "?")), "ok")
					join(best.id)
				end)
				if not ok then log("Server search failed: " .. tostring(e), "err") end
				busy = false
			end)
		end
	end

	sectionHeader(page, "Join Another Server")
	buttonRow(page, {
		{ "Server hop", hop("Desc", "a random server") },
		{ "Small server", hop("Asc", "a small server", function(a, b) return a.playing < b.playing end) },
		{ "Large server", hop("Desc", "a large server", function(a, b) return a.playing > b.playing end) },
	})
	buttonRow(page, {
		{ "Low ping", hop("Desc", "a low ping server", function(a, b) return (a.ping or 9999) < (b.ping or 9999) end) },
		{ "Rejoin", function() join(game.JobId) end },
	})

	sectionHeader(page, "Invite And IDs")
	buttonRow(page, {
		{ "Copy join script", function()
			copy("Join script", string.format('game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s", game:GetService("Players").LocalPlayer)', game.PlaceId, game.JobId))
		end },
		{ "Copy job ID", function() copy("Job ID", game.JobId) end },
		{ "Copy place ID", function() copy("Place ID", game.PlaceId) end },
	})
	local idBox = new("TextBox", { Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = nextOrder(page),
		Text = "", PlaceholderText = "Paste a job ID to join that server", PlaceholderColor3 = C.dim, ClearTextOnFocus = false,
		Font = Enum.Font.Code, TextSize = 11, TextColor3 = C.text }, page)
	round(idBox, 8)
	stroke(idBox, C.border, 0.3)
	local armed = false
	buttonRow(page, {
		{ "Join job ID", function()
			local id = idBox.Text:gsub("%s", "")
			if id == "" then return log("Paste a job ID first", "err") end
			join(id)
		end },
		{ "Leave game (tap 2x)", function()
			if armed then return game:Shutdown() end
			armed = true
			task.delay(3, function() armed = false end)
		end },
	})

	sectionHeader(page, "Mode And Teleport")
	buttonRow(page, { { "Reselect mode", function()
		local again = ((getgenv and getgenv()) or _G).__VoltReselect
		if not again then return log("Reselect needs the Volt loader", "err") end
		saveWorkspaceNow()
		for _, c in ipairs(conns) do c:Disconnect() end
		gui:Destroy()
		again()
	end } })
	local TP_CODE = 'loadstring(game:HttpGet("https://pastebin.com/raw/DDXtAvLF"))()'
	local queue = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
	makeSwitch(page, "Execute on teleport", queue and "Runs Volt after rejoin or server hop" or "Your executor has no queue_on_teleport", settings.queueOnTp, function(on)
		settings.queueOnTp = on
		saveSettings()
	end)
	local queued = false
	connect(lp.OnTeleport, function(state)
		if state == Enum.TeleportState.Failed then queued = false return end
		if settings.queueOnTp and queue and not queued then
			queued = true
			pcall(queue, TP_CODE)
		end
	end)

	sectionHeader(page, "Friends In Games")
	local friendRows = {}
	local order = nextOrder(page)
	local friendList = new("Frame", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order }, page)
	new("UIListLayout", { Padding = UDim.new(0, 4) }, friendList)
	buttonRow(page, { { "Find friends", function()
		for _, b in ipairs(friendRows) do b:Destroy() end
		friendRows = {}
		local ok, friends = pcall(function() return lp:GetFriendsOnline(50) end)
		if not ok then return log("Couldn't get your friends list", "err") end
		for _, f in ipairs(friends) do
			if f.PlaceId and f.GameId and #friendRows < 8 then
				local b = makeButton(friendList, "Join " .. f.UserName .. (f.PlaceId == game.PlaceId and "  (this game)" or ""), UDim2.new(), UDim2.new(1, 0, 0, 26))
				b.Activated:Connect(function()
					local done, e = pcall(function() TeleportService:TeleportToPlaceInstance(f.PlaceId, f.GameId, lp) end)
					if not done then log("Couldn't join: " .. tostring(e), "err") end
				end)
				friendRows[#friendRows + 1] = b
			end
		end
		if #friendRows == 0 then log("No friends are in a joinable game") end
	end } })

	sectionHeader(page, "Handy")
	buttonRow(page, {
		{ "Hide UI 5 seconds", function()
			local core = game:GetService("StarterGui")
			gui.Enabled = false
			pcall(function() core:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
			task.delay(5, function()
				gui.Enabled = true
				pcall(function() core:SetCoreGuiEnabled(Enum.CoreGuiType.All, true) end)
			end)
		end },
		{ "Reset character", function()
			local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum.Health = 0 end
		end },
		{ "Copy user ID", function() copy("User ID", lp.UserId) end },
	})
	local BREAKS = { "Off", "30 minutes", "60 minutes", "90 minutes" }
	local since = os.clock()
	makeCycle(page, "Break reminder", "A nudge to take a break", BREAKS, settings.breakMins, function(i)
		settings.breakMins, since = i, os.clock()
		saveSettings()
	end)
	connect(RunService.Heartbeat, function()
		local i = settings.breakMins
		if i > 1 and os.clock() - since >= (i - 1) * 1800 then
			since = os.clock()
			log("Time for a short break", "ok")
		end
	end)

	sectionHeader(page, "Performance")
	local saved = {}
	local function set(obj, prop, value)
		local ok, old = pcall(function() return obj[prop] end)
		if ok and pcall(function() obj[prop] = value end) then saved[#saved + 1] = { obj, prop, old } end
	end
	local function restore()
		for _, v in ipairs(saved) do pcall(function() v[1][v[2]] = v[3] end) end
		saved = {}
	end
	makeSwitch(page, "FPS boost", "No shadows or effects", false, function(on)
		if not on then return restore() end
		local lighting = game:GetService("Lighting")
		set(lighting, "GlobalShadows", false)
		for _, root_ in ipairs({ lighting, Workspace }) do
			for _, d in ipairs(root_:GetDescendants()) do
				if d:IsA("PostEffect") or d:IsA("ParticleEmitter") or d:IsA("Trail") then set(d, "Enabled", false) end
			end
		end
	end)
	makeSwitch(page, "Battery saver", "Pause 3D while away", false, function(on)
		pcall(function() RunService:Set3dRenderingEnabled(not on) end)
	end)
	gui.Destroying:Connect(function()
		restore()
		pcall(function() RunService:Set3dRenderingEnabled(true) end)
	end)
end)
if not okAll then log("Utility tab failed to start: " .. tostring(errAll), "err") end
end

do
local okAll, errAll = pcall(function()
	local last
	local run = runSource
	runSource = function(name, src)
		last = { name, src }
		return run(name, src)
	end
	local row = new("Frame", { Size = UDim2.new(1, -6, 0, 32), BackgroundTransparency = 1, LayoutOrder = 1 }, X.home)
	connect(button(row, "Run last script", 0, 1, 164, 30).MouseButton1Click, function()
		if last then runSource(last[1], last[2]) else log("Nothing has run yet", "err") end
	end)
	connect(button(row, "Utility tools", 172, 1, 164, 30).MouseButton1Click, function() showPage("Utility") end)
	connect(button(row, "Copy game link", 344, 1, 164, 30).MouseButton1Click, function()
		local link = "https://www.roblox.com/games/" .. game.PlaceId
		if type(setclipboard) == "function" then setclipboard(link) log("Game link copied", "ok") else log(link) end
	end)
end)
if not okAll then log("Home shortcuts failed to start: " .. tostring(errAll), "err") end
end

-- ======================================================
-- MORE UTILITIES
-- ======================================================
do
local okAll, errAll = pcall(function()
	local page = X.utility
	local function copy(what, value)
		if type(setclipboard) == "function" then setclipboard(value) log(what .. " copied", "ok")
		else log(what .. ": " .. value, "ok") end
	end
	local function textBox(hint, height, font)
		local b = new("TextBox", { Size = UDim2.new(1, -6, 0, height), BackgroundColor3 = C.surface, BorderSizePixel = 0,
			LayoutOrder = nextOrder(page), Text = "", PlaceholderText = hint, PlaceholderColor3 = C.dim,
			ClearTextOnFocus = false, Font = font or Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, page)
		round(b, 8)
		stroke(b, C.border, 0.3)
		new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 7), PaddingRight = UDim.new(0, 8) }, b)
		return b
	end

	sectionHeader(page, "Privacy Mode")
	do
		local status = label(page, "", 0, 0, CW - 12, 30, 11, C.sub)
		status.LayoutOrder = nextOrder(page)
		status.TextWrapped = true

		local genv = (getgenv and getgenv()) or _G
		if genv.__VoltPrivacyRestore then pcall(genv.__VoltPrivacyRestore) genv.__VoltPrivacyRestore = nil end
		-- hooks are installed once and read these flags, so switching off needs no unhooking
		local state = genv.__VoltPrivacyState or {}
		genv.__VoltPrivacyState = state
		state.done = state.done or setmetatable({}, { __mode = "k" })
		if execName ~= "Blocked" then state.realName = execName end

		local lastLog = {}
		state.note = function(what)
			local now = os.clock()
			if now - (lastLog[what] or -10) >= 5 then
				lastLog[what] = now
				pcall(log, "Blocked " .. what, "ok")
			end
		end

		local IP_SITES = { "api.ipify.org", "ip-api.com", "ipinfo.io", "icanhazip.com", "ifconfig.me", "ipapi.co", "checkip.amazonaws.com", "api.myip.com", "ipwho.is" }
		local LOGGERS = { "discord.com/api/webhooks", "discordapp.com/api/webhooks", "webhook.site", "webhook.lewisakura" }
		state.check = function(url)
			url = tostring(url or ""):lower()
			if state.webhooks then
				for _, x in ipairs(LOGGERS) do if url:find(x, 1, true) then return "a webhook" end end
			end
			if state.ip then
				for _, x in ipairs(IP_SITES) do if url:find(x, 1, true) then return "an IP lookup" end end
			end
		end

		state.allowed = state.allowed or { ["scriptblox.com"] = true }
		state.denied = state.denied or {}
		state.history = state.history or {}
		local queue, showing = {}, false

		local function record(result, method, host)
			table.insert(state.history, 1, os.date("%H:%M") .. "  " .. result .. "  " .. method .. "  " .. host)
			state.history[31] = nil
		end

		local function nextPrompt()
			if showing or not queue[1] then return end
			showing = true
			local item = table.remove(queue, 1)
			local gui = status:FindFirstAncestorOfClass("ScreenGui")
			local screen = new("ScreenGui", { Name = "VoltAsk", ResetOnSpawn = false, DisplayOrder = 1000000 }, gui and gui.Parent)
			local card = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(0, 320, 0, 164), BackgroundColor3 = C.surface, BorderSizePixel = 0 }, screen)
			round(card, 10)
			stroke(card, C.accent, 0.2)
			local function line(text, y, h, bold, color)
				new("TextLabel", { Position = UDim2.new(0, 14, 0, y), Size = UDim2.new(1, -28, 0, h), BackgroundTransparency = 1,
					Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham, TextSize = bold and 14 or 11, TextColor3 = color,
					TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = text }, card)
			end
			line("A script wants to send data", 10, 20, true, C.text)
			line(item.method .. "  " .. item.host, 36, 18, false, C.accent)
			line(item.preview ~= "" and item.preview or item.url, 56, 50, false, C.sub)
			local done = false
			local function answer(allow, remember)
				if done then return end
				done = true
				item.answer = allow
				if remember then
					if allow then state.allowed[item.host] = true else state.denied[item.host] = true end
				end
				screen:Destroy()
				showing = false
				nextPrompt()
			end
			for n, d in ipairs({ { "Allow once", true, false }, { "Allow site", true, true }, { "Block site", false, true } }) do
				local b = new("TextButton", { Position = UDim2.new(0, 14 + (n - 1) * 100, 1, -44), Size = UDim2.new(0, 92, 0, 32),
					BackgroundColor3 = C.bg or Color3.fromRGB(30, 30, 36), BorderSizePixel = 0, Font = Enum.Font.GothamBold,
					TextSize = 12, TextColor3 = C.text, Text = d[1] }, card)
				round(b, 8)
				b.MouseButton1Click:Connect(function() answer(d[2], d[3]) end)
			end
			-- no answer means no
			task.delay(30, function() answer(false, false) end)
		end

		-- true when the request may go out
		state.permit = function(url, method, body, canWait)
			url, method = tostring(url or ""), tostring(method or "GET"):upper()
			body = type(body) == "string" and body or ""
			local host = (url:match("^%a+://([^/%?#]+)") or url):lower()
			local sends = method ~= "GET" or body ~= "" or url:find("?", 1, true) ~= nil
			if not state.ask or not (sends or state.askAll) or state.allowed[host] then
				record("sent   ", method, host)
				return true
			end
			if state.denied[host] then record("blocked", method, host) return false end
			local item = { url = url:sub(1, 120), host = host, method = method, preview = body:sub(1, 160) }
			queue[#queue + 1] = item
			pcall(nextPrompt)
			if canWait then
				local started = os.clock()
				while item.answer == nil and os.clock() - started < 31 do
					if not pcall(task.wait, 0.1) then break end
				end
			end
			record(item.answer and "allowed" or "blocked", method, host)
			return item.answer == true
		end

		local function blockedReply()
			return { Success = false, StatusCode = 403, StatusMessage = "Blocked", Body = "", Headers = {} }
		end

		-- hook the function itself (catches saved copies). If that fails, replace the global.
		local function guard(tbl, name, build)
			if type(tbl) ~= "table" then return end
			local ok, fn = pcall(function() return tbl[name] end)
			if not ok or type(fn) ~= "function" or state.done[fn] then return end
			local old = fn
			local wrapper = build(function(...) return old(...) end)
			if type(hookfunction) == "function" then
				local hooked, original = pcall(hookfunction, fn, wrapper)
				if not (hooked and original) and newcclosure then
					hooked, original = pcall(hookfunction, fn, newcclosure(wrapper))
				end
				if hooked and original then
					old = original
					state.done[fn] = true
				end
			end
			if pcall(function() tbl[name] = wrapper end) then
				state.done[wrapper] = true
			end
		end

		local function fake(flag, what, ...)
			local values = table.pack(...)
			return function(old)
				return function(...)
					if state[flag] then
						state.note(what)
						return table.unpack(values, 1, values.n)
					end
					return old(...)
				end
			end
		end
		local function web(old)
			return function(options, ...)
				local url = options
				if type(options) == "table" then url = options.Url or options.url end
				local why = state.check(url)
				if why then state.note(why) return blockedReply() end
				local info = type(options) == "table" and options or {}
				if not state.permit(url, info.Method or info.method, info.Body or info.body, true) then
					return blockedReply()
				end
				return old(options, ...)
			end
		end
		local function dotCall(old)
			return function(self, url, second, ...)
				local why = state.check(url)
				if why then state.note(why) error("Blocked by Volt Privacy Mode", 0) end
				local posting = type(second) == "string"
				if not state.permit(url, posting and "POST" or "GET", posting and second or "", false) then
					error("Blocked by Volt: allow the site, then run again", 0)
				end
				return old(self, url, second, ...)
			end
		end

		local function install()
			local envs = { genv }
			if _G ~= genv then envs[#envs + 1] = _G end
			if getfenv then envs[#envs + 1] = getfenv() end
			for _, env in ipairs(envs) do
				for _, n in ipairs({ "gethwid", "getexecutorhwid", "get_hwid", "GetHWID" }) do
					guard(env, n, fake("hwid", "an HWID read", "Blocked"))
				end
				for _, n in ipairs({ "identifyexecutor", "getexecutorname", "getexecutorversion", "getexecutorinfo" }) do
					guard(env, n, fake("identity", "an executor check", "Blocked", ""))
				end
				guard(env, "getclipboard", fake("clipboard", "a clipboard read", ""))
				guard(env, "request", web)
				guard(env, "http_request", web)
				for _, lib in ipairs({ "syn", "http", "fluxus" }) do
					local ok, t = pcall(function() return env[lib] end)
					if ok then guard(t, "request", web) end
				end
			end
			guard(game, "HttpGet", dotCall)
			for _, n in ipairs({ "HttpGet", "HttpPost" }) do
				local ok, fn = pcall(function() return game[n] end)
				if ok and type(fn) == "function" and type(hookfunction) == "function" and not state.done[fn] then
					local old
					local hooked, original = pcall(hookfunction, fn, dotCall(function(...) return old(...) end))
					if hooked and original then old = original state.done[fn] = true end
				end
			end
			-- game:Method() calls from executor scripts only
			if not state.namecall and hookmetamethod and getnamecallmethod and checkcaller then
				local old
				local function handler(self, ...)
					if checkcaller() and typeof(self) == "Instance" then
						local m = getnamecallmethod()
						if state.hwid and m == "GetClientId" and self.ClassName == "RbxAnalyticsService" then
							state.note("a client ID read")
							return "Blocked"
						end
						if m == "HttpGet" or m == "HttpGetAsync" or m == "HttpPost" or m == "HttpPostAsync"
							or m == "GetAsync" or m == "PostAsync" or m == "RequestAsync" then
							local first, second = ...
							local verb, body = "GET", ""
							if m == "HttpPost" or m == "HttpPostAsync" or m == "PostAsync" then verb, body = "POST", second end
							if type(first) == "table" then first, verb, body = first.Url, first.Method or "GET", first.Body end
							if type(first) == "string" then
								local why = state.check(first)
								if why then state.note(why) error("Blocked by Volt Privacy Mode", 0) end
								if not state.permit(first, verb, body, false) then
									error("Blocked by Volt: allow the site, then run again", 0)
								end
							end
						end
					end
					return old(self, ...)
				end
				state.namecall = pcall(function()
					old = hookmetamethod(game, "__namecall", newcclosure and newcclosure(handler) or handler)
				end)
			end
		end

		local function apply()
			local on = settings.privacyMode
			state.hwid = on and settings.privHwid
			state.identity = on and settings.privIdentity
			state.webhooks = on and settings.privWebhooks
			state.ip = on and settings.privIp
			state.clipboard = on and settings.privClipboard
			state.ask = on and settings.privAsk
			state.askAll = settings.privAskAll
			local before = execName
			execName = state.identity and "Blocked" or state.realName or execName
			-- update name labels that were already drawn
			pcall(function()
				local root = status:FindFirstAncestorOfClass("ScreenGui")
				if not root or before == execName then return end
				local pattern = before:gsub("%p", "%%%0")
				for _, d in ipairs(root:GetDescendants()) do
					if d:IsA("TextLabel") then d.Text = d.Text:gsub(pattern, (execName:gsub("%%", "%%%%"))) end
				end
			end)
			if on then
				local ok, err = pcall(install)
				status.Text = ok and "On. Press Test to check it." or ("Couldn't start: " .. tostring(err))
				status.TextColor3 = ok and C.accent or C.text
			else
				status.Text = "Off"
				status.TextColor3 = C.sub
			end
		end

		-- runs the same way a script from the editor would
		local function probe(code)
			local fn = compile(code)
			if not fn then return "error" end
			local ok, result = pcall(fn)
			return ok and result or "error"
		end
		local function test()
			if not settings.privacyMode then status.Text = "Turn on Privacy Mode first." return end
			local out = {}
			local function add(name, on, code)
				if on then out[#out + 1] = name .. ": " .. probe(code) end
			end
			add("HWID", settings.privHwid, [[if type(gethwid) ~= "function" then return "none" end return gethwid() == "Blocked" and "blocked" or "NOT blocked"]])
			add("Identify", settings.privIdentity, [[if type(identifyexecutor) ~= "function" then return "none" end return identifyexecutor() == "Blocked" and "blocked" or "NOT blocked"]])
			add("Webhooks", settings.privWebhooks, [[local r = request or http_request if not r then return "none" end local res = r({ Url = "https://discord.com/api/webhooks/0/test", Method = "GET" }) return res.StatusMessage == "Blocked" and "blocked" or "NOT blocked"]])
			status.Text = table.concat(out, "  |  ")
			log("Privacy test: " .. status.Text)
		end

		local function option(key, title, desc)
			makeSwitch(page, title, desc, settings[key], function(v)
				settings[key] = v
				saveSettings()
				apply()
			end)
		end
		option("privacyMode", "Privacy Mode", "Master switch")
		option("privHwid", "Block HWID", "Key checks may fail")
		option("privIdentity", "Block identify", "Hides executor name")
		option("privWebhooks", "Block webhooks", "Discord and webhook.site")
		option("privIp", "Block IP lookup", "Common IP sites")
		option("privClipboard", "Block clipboard", "Scripts can't read it")
		option("privAsk", "Ask before sending", "Popup when a script sends data")
		option("privAskAll", "Ask for downloads too", "Ask on every web request")
		buttonRow(page, { { "Test", test } })
		apply()
	end

	sectionHeader(page, "Screen And Sound")
	local overlay = new("Frame", { Visible = false, Size = UDim2.fromOffset(170, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.surface, BorderSizePixel = 0, Active = true }, gui)
	round(overlay, 10)
	stroke(overlay, C.border, 0.2)
	new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, overlay)
	new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, overlay)
	local head = label(overlay, "Live stats", 0, 0, 150, 16, 12, C.accent)
	head.LayoutOrder = 0
	acc(head, "TextColor3")
	local STATS = { { "ovFps", "FPS" }, { "ovLow", "Lowest FPS" }, { "ovPing", "Ping" }, { "ovMem", "Memory" },
		{ "ovPlayers", "Players" }, { "ovSession", "Session" }, { "ovServer", "Server age" }, { "ovClock", "Clock" }, { "ovPos", "Position" } }
	local rows = {}
	for i, d in ipairs(STATS) do
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, LayoutOrder = i }, overlay)
		label(row, d[2], 0, 0, 80, 14, 11, C.sub, Enum.Font.Gotham)
		local v = label(row, "-", 0, 0, 0, 14, 11, C.text, Enum.Font.Code, Enum.TextXAlignment.Right)
		v.Size = UDim2.new(1, 0, 1, 0)
		rows[d[1]] = { row = row, value = v }
	end
	local CORNERS = { "Top left", "Top right", "Bottom left", "Bottom right" }
	local function place()
		local i = settings.ovCorner
		local right, bottom = i == 2 or i == 4, i >= 3
		overlay.AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0)
		overlay.Position = UDim2.new(right and 1 or 0, right and -12 or 12, bottom and 1 or 0, bottom and -12 or 46)
	end
	local function refresh()
		overlay.Visible = settings.ovOn
		overlay.BackgroundTransparency = settings.ovAlpha
		for key, r in pairs(rows) do r.row.Visible = settings[key] end
	end
	place()
	refresh()
	makeDraggable(overlay, overlay)
	makeSwitch(page, "Stats overlay", "Drag it anywhere on screen", settings.ovOn, function(on)
		settings.ovOn = on saveSettings() refresh()
	end)
	sectionHeader(page, "Overlay Options")
	makeCycle(page, "Overlay corner", "Snaps the panel back to a corner", CORNERS, settings.ovCorner, function(i)
		settings.ovCorner = i saveSettings() place()
	end)
	makeSlider(page, { title = "Overlay transparency", min = 0, max = 0.8, default = settings.ovAlpha,
		fmt = function(v) return math.floor(v * 100) .. "%" end,
		onChange = function(v) settings.ovAlpha = v saveSettings() refresh() end })
	for _, d in ipairs(STATS) do
		makeSwitch(page, "Show " .. d[2], "Row in the stats overlay", settings[d[1]], function(on)
			settings[d[1]] = on saveSettings() refresh()
		end)
	end
	local frames, since, worst, started = 0, os.clock(), 0, os.clock()
	local function clock(t) return string.format("%d:%02d:%02d", math.floor(t / 3600), math.floor(t / 60) % 60, math.floor(t) % 60) end
	connect(RunService.RenderStepped, function(dt)
		frames += 1
		worst = math.max(worst, dt)
		local span = os.clock() - since
		if span < 0.5 then return end
		if overlay.Visible then
			local function put(key, text, color)
				rows[key].value.Text = text
				rows[key].value.TextColor3 = color or C.text
			end
			local function grade(good, ok) return good and C.good or ok and C.warn or C.bad end
			local fps = math.floor(frames / span + 0.5)
			local low = worst > 0 and math.floor(1 / worst + 0.5) or fps
			put("ovFps", tostring(fps), grade(fps >= 50, fps >= 30))
			put("ovLow", tostring(low), grade(low >= 40, low >= 20))
			local okp, ping = pcall(function() return math.floor(lp:GetNetworkPing() * 1000) end)
			if okp then put("ovPing", ping .. " ms", grade(ping < 90, ping < 180)) end
			local okm, mem = pcall(function() return math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()) end)
			put("ovMem", okm and (mem .. " MB") or "-")
			put("ovPlayers", #Players:GetPlayers() .. " / " .. Players.MaxPlayers)
			put("ovSession", clock(os.clock() - started))
			put("ovServer", clock(Workspace.DistributedGameTime))
			put("ovClock", os.date("%H:%M:%S"))
			local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
			local p = hrp and hrp.Position
			put("ovPos", p and string.format("%d, %d, %d", p.X, p.Y, p.Z) or "-")
		end
		frames, since, worst = 0, os.clock(), 0
	end)

	sectionHeader(page, "Sound And View")
	local volumes, muteConn = {}, nil
	local function hush(d)
		if d:IsA("Sound") and volumes[d] == nil then volumes[d] = d.Volume d.Volume = 0 end
	end
	local function unmute()
		if muteConn then muteConn:Disconnect() muteConn = nil end
		for sound, v in pairs(volumes) do pcall(function() sound.Volume = v end) end
		volumes = {}
	end
	makeSwitch(page, "Mute game sounds", "Only on your screen", false, function(on)
		if not on then return unmute() end
		for _, d in ipairs(game:GetDescendants()) do pcall(hush, d) end
		muteConn = game.DescendantAdded:Connect(function(d) pcall(hush, d) end)
	end)

	local startFov
	local cam = Workspace.CurrentCamera
	local fov = makeSlider(page, { title = "Field of view", min = 40, max = 120, default = cam and cam.FieldOfView or 70,
		onChange = function(v)
			local c = Workspace.CurrentCamera
			if not c then return end
			startFov = startFov or c.FieldOfView
			c.FieldOfView = v
		end })
	buttonRow(page, { { "Reset view", function()
		local c = Workspace.CurrentCamera
		if c and startFov then c.FieldOfView = startFov fov.set(startFov) end
	end }, { "Copy position", function()
		local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return log("No character yet", "err") end
		local p = hrp.Position
		copy("Position", string.format("Vector3.new(%.1f, %.1f, %.1f)", p.X, p.Y, p.Z))
	end } })
	gui.Destroying:Connect(function()
		unmute()
		local c = Workspace.CurrentCamera
		if c and startFov then c.FieldOfView = startFov end
	end)

	sectionHeader(page, "Shred Data")
	do
		local info = label(page, "Deletes Volt's saved files. No undo.", 0, 0, CW - 12, 18, 11, C.sub)
		info.LayoutOrder = nextOrder(page)
		local keepScripts = true
		makeSwitch(page, "Keep my scripts", "Leave saved scripts alone", true, function(v) keepScripts = v end)

		local function collect(dir, out)
			local ok, list = pcall(listfiles, dir)
			if not ok then return out end
			for _, path in ipairs(list) do
				if type(isfolder) == "function" and isfolder(path) then
					if not (keepScripts and path:match("scripts$")) then collect(path, out) end
				else
					out[#out + 1] = path
				end
			end
			return out
		end

		local function move(inst, t, props, style)
			TweenService:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Linear), props):Play()
		end
		local function box(parent, x, y, w, h, color, z)
			return new("Frame", { Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h),
				BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z }, parent)
		end

		local function animate(files)
			local root = info:FindFirstAncestorOfClass("ScreenGui")
			local shade = new("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.25, Text = "", AutoButtonColor = false, ZIndex = 200 }, root)
			local stage = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(0, 220, 0, 250), BackgroundTransparency = 1, ZIndex = 201 }, shade)

			local top = new("Frame", { Size = UDim2.new(0, 220, 0, 110), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 202 }, stage)
			local paper = box(top, 45, 0, 130, 110, Color3.fromRGB(238, 238, 232), 203)
			for n = 1, 8 do box(paper, 12, n * 12, n % 3 == 0 and 70 or 106, 3, Color3.fromRGB(150, 150, 150), 204) end

			local bottom = new("Frame", { Position = UDim2.new(0, 0, 0, 128), Size = UDim2.new(0, 220, 0, 100),
				BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 202 }, stage)
			local strips = {}
			for n = 1, 13 do
				strips[n] = box(bottom, 45 + (n - 1) * 10, 0, 8, 0, Color3.fromRGB(238, 238, 232), 203)
			end

			local slot = box(stage, 25, 108, 170, 22, C.surface, 205)
			round(slot, 6)
			box(slot, 14, 9, 142, 4, C.accent, 206)
			local text = new("TextLabel", { Position = UDim2.new(0, 0, 0, 230), Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), Text = "Shredding...", ZIndex = 205 }, stage)

			local DURATION = 2.4
			move(paper, DURATION, { Position = UDim2.new(0, 45, 0, 112) })
			for _, strip in ipairs(strips) do
				move(strip, DURATION, { Size = UDim2.new(0, 8, 0, 50 + math.random(0, 30)) })
			end
			local removed, failed = 0, 0
			local start = os.clock()
			for n, path in ipairs(files) do
				pcall(writefile, path, "")
				if pcall(delfile, path) then removed += 1 else failed += 1 end
				text.Text = "Shredding " .. n .. " / " .. #files
				task.wait(DURATION / #files)
			end
			task.wait(math.max(0, DURATION - (os.clock() - start)))
			for _, strip in ipairs(strips) do
				move(strip, 0.6, { Position = UDim2.new(0, strip.Position.X.Offset + math.random(-14, 14), 0, 110),
					Rotation = math.random(-35, 35) }, Enum.EasingStyle.Quad)
			end
			text.Text = failed == 0 and (removed .. " file(s) shredded") or (removed .. " shredded, " .. failed .. " failed")
			task.wait(1.4)
			shade:Destroy()
			return text.Text
		end

		local row = new("Frame", { Size = UDim2.new(1, -6, 0, 32), BackgroundTransparency = 1, LayoutOrder = nextOrder(page) }, page)
		local shred = button(row, "Shred data", 0, 1, 164, 30)
		local armed, busy = 0, false
		connect(shred.MouseButton1Click, function()
			if busy then return end
			if not (type(listfiles) == "function" and type(delfile) == "function" and type(writefile) == "function") then
				return log("Your executor can't delete files", "err")
			end
			if os.clock() - armed > 4 then
				armed = os.clock()
				shred.Text = "Tap again to shred"
				task.delay(4, function() if not busy then shred.Text = "Shred data" end end)
				return
			end
			busy = true
			armed = 0
			voltShredded = true -- stops autosave from writing the data back
			local files = collect(FOLDER, {})
			if #files == 0 then
				info.Text = "Nothing to shred."
				voltShredded = false
			else
				local ok, result = pcall(animate, files)
				info.Text = ok and (result .. ". Rejoin to start fresh.") or ("Shred failed: " .. tostring(result))
			end
			shred.Text = "Shred data"
			busy = false
		end)
	end

;(function()
	local function field(hint, height)
		local b = new("TextBox", { Size = UDim2.new(1, -6, 0, height or 30), BackgroundColor3 = C.surface, BorderSizePixel = 0,
			LayoutOrder = nextOrder(page), Text = "", PlaceholderText = hint, PlaceholderColor3 = C.dim, ClearTextOnFocus = false,
			Font = Enum.Font.Code, TextSize = 12, TextColor3 = C.text, TextWrapped = true }, page)
		b:SetAttribute("NoLarp", true)
		round(b, 8)
		stroke(b, C.border, 0.3)
		return b
	end

	sectionHeader(page, "Request Log")
	local history = field("Web requests from scripts show here (Privacy Mode on)", 120)
	history.TextEditable = false
	history.TextYAlignment = Enum.TextYAlignment.Top
	history.TextXAlignment = Enum.TextXAlignment.Left
	local function privacy() return ((getgenv and getgenv()) or _G).__VoltPrivacyState or {} end
	local function refresh()
		local list = privacy().history or {}
		history.Text = #list > 0 and table.concat(list, "\n", 1, math.min(#list, 8)) or "No requests yet"
	end
	buttonRow(page, {
		{ "Refresh", refresh },
		{ "Clear", function() table.clear(privacy().history or {}) refresh() end },
		{ "Forget sites", function()
			local st = privacy()
			st.allowed, st.denied = { ["scriptblox.com"] = true }, {}
			log("Site choices cleared", "ok")
		end },
	})

	sectionHeader(page, "Text Tools")
	local text = field("Type or paste text", 60)
	buttonRow(page, {
		{ "UPPER", function() text.Text = text.Text:upper() end },
		{ "lower", function() text.Text = text.Text:lower() end },
		{ "Count", function()
			local _, words = text.Text:gsub("%S+", "")
			log(#text.Text .. " characters, " .. words .. " words", "ok")
		end },
	})
	buttonRow(page, {
		{ "Base64 encode", function() text.Text = b64encode(text.Text) end },
		{ "Base64 decode", function()
			local ok, out = pcall(b64decode, text.Text)
			if ok then text.Text = out else log("Not valid Base64", "err") end
		end },
		{ "Copy", function() if setclipboard then setclipboard(text.Text) log("Copied", "ok") end end },
	})

	sectionHeader(page, "Password Maker")
	local password = field("Your password appears here")
	local function make(length)
		return function()
			local chars = "abcdefghjkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789!@#$%&*?"
			local random = Random.new()
			local out = {}
			for n = 1, length do
				local k = random:NextInteger(1, #chars)
				out[n] = chars:sub(k, k)
			end
			password.Text = table.concat(out)
		end
	end
	buttonRow(page, { { "12 characters", make(12) }, { "20 characters", make(20) }, { "32 characters", make(32) } })

	sectionHeader(page, "Color Converter")
	local color = field("#8A5CF6  or  138, 92, 246")
	local swatch = new("Frame", { Size = UDim2.new(1, -6, 0, 18), BackgroundColor3 = C.accent, BorderSizePixel = 0, LayoutOrder = nextOrder(page) }, page)
	swatch:SetAttribute("NoTheme", true)
	round(swatch, 6)
	connect(color.FocusLost, function()
		local t = color.Text
		local r, g, b = t:match("^%s*#?(%x%x)(%x%x)(%x%x)%s*$")
		if r then
			r, g, b = tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)
			color.Text = string.format("#%02X%02X%02X  =  %d, %d, %d", r, g, b, r, g, b)
		else
			r, g, b = t:match("(%d+)%D+(%d+)%D+(%d+)")
			if not r then return log("Use #RRGGBB or R, G, B", "err") end
			r, g, b = math.min(tonumber(r), 255), math.min(tonumber(g), 255), math.min(tonumber(b), 255)
			color.Text = string.format("%d, %d, %d  =  #%02X%02X%02X", r, g, b, r, g, b)
		end
		swatch.BackgroundColor3 = Color3.fromRGB(r, g, b)
	end)
end)()

	sectionHeader(page, "Stopwatch")
	local watchText = label(page, "00:00.0", 0, 0, CW - 6, 22, 18, C.text)
	watchText.LayoutOrder = nextOrder(page)
	local running, total, from = false, 0, 0
	local function show()
		local t = total + (running and os.clock() - from or 0)
		watchText.Text = string.format("%02d:%04.1f", math.floor(t / 60), math.floor((t % 60) * 10) / 10)
	end
	connect(RunService.Heartbeat, function() if running then show() end end)
	buttonRow(page, { { "Start / Stop", function()
		if running then total += os.clock() - from else from = os.clock() end
		running = not running
		show()
	end }, { "Reset", function() running, total = false, 0 show() end } })

	sectionHeader(page, "Calculator")
	local calc = textBox("Type a sum, then press Enter: (25 * 4) / 2", 30, Enum.Font.Code)
	local answer = label(page, "", 0, 0, CW - 6, 18, 12, C.text)
	answer.LayoutOrder = nextOrder(page)
	connect(calc.FocusLost, function()
		local sum = calc.Text
		if sum == "" then answer.Text = "" return end
		local result
		if sum:match("^[%d%s%+%-%*/%%%^%.%(%)]+$") then
			local fn = compile("return " .. sum)
			if fn then
				local ok, v = pcall(fn)
				if ok then result = v end
			end
		end
		answer.Text = result and ("= " .. tostring(result)) or "That isn't a sum I can read"
	end)

	sectionHeader(page, "Notes")
	local NOTES = FOLDER .. "/notes.txt"
	local notes = textBox("Saved when you click away", 80)
	notes.MultiLine = true
	pcall(function() notes.Text = readfile(NOTES) end)
	connect(notes.FocusLost, function()
		if not voltShredded and not pcall(function() ensureFolder() writefile(NOTES, notes.Text) end) then log("Couldn't save notes", "err") end
	end)
	buttonRow(page, { { "Copy notes", function() copy("Notes", notes.Text) end } })
end)
if not okAll then log("Extra utilities failed to start: " .. tostring(errAll), "err") end
end

-- ======================================================
-- INVITE LINK + EXECUTOR LARP (looks only)
-- ======================================================
do
local okAll, errAll = pcall(function()
	buttonRow(X.utility, { { "Copy invite link", function()
		local link = string.format("https://www.roblox.com/games/start?placeId=%d&gameInstanceId=%s", game.PlaceId, game.JobId)
		if type(setclipboard) == "function" then setclipboard(link) log("Invite link copied", "ok") else log(link) end
	end } })

	local NAMES = { "Volt", "Delta", "Solara", "Xeno", "Wave", "Codex", "Arceus X", "Hydrogen", "Fluxus", "Krnl", "Synapse X", "Velocity" }
	local tiles = {}
	-- remembers "theme,logo" for each larp name
	local function looks()
		local t = {}
		for i, theme, logo in settings.larpSaved:gmatch("(%d+)\t(%d+)\t([^\n]*)\n") do t[tonumber(i)] = { tonumber(theme), logo } end
		return t
	end
	local function remember()
		local t = looks()
		t[settings.larp] = { settings.theme, (tostring(settings.larpLogo):gsub("%s", "")) }
		local out = ""
		for i, v in pairs(t) do out = out .. i .. "\t" .. v[1] .. "\t" .. v[2] .. "\n" end
		settings.larpSaved = out
	end
	local function name()
		local own = tostring(settings.customName):gsub("^%s+", ""):gsub("%s+$", "")
		if own ~= "" then return (own:gsub("%%", "")) end
		return NAMES[settings.larp] ~= "Volt" and NAMES[settings.larp] or nil
	end
	local function skin(o)
		if not (o:IsA("TextLabel") or o:IsA("TextButton")) then return end
		-- never rewrite scripts, console output, search results or file names
		local a = o
		while a and a ~= gui do
			if a:GetAttribute("NoLarp") then return end
			a = a.Parent
		end
		if o.Text ~= o:GetAttribute("shown") then o:SetAttribute("orig", o.Text) end
		local text = o:GetAttribute("orig") or o.Text
		local n = name()
		if n then text = text:gsub("Volt v[%d%.]+", n):gsub("Volt", n) end
		o:SetAttribute("shown", text)
		if o.Text ~= text then o.Text = text end
	end
	local function watch(o)
		if o:IsA("TextLabel") or o:IsA("TextButton") then
			skin(o)
			connect(o:GetPropertyChangedSignal("Text"), function() skin(o) end)
		end
	end
	local linked = {}
	local function logoFrom(value)
		if value:match("^%d+$") then return "rbxthumb://type=Asset&id=" .. value .. "&w=150&h=150" end
		if not value:match("^https?://") then return nil end
		if linked[value] then return linked[value] end
		local data = fetchBinary(value)
		local ext = data and (data:sub(2, 4) == "PNG" and "png" or data:sub(1, 2) == "\255\216" and "jpg")
		local asset = getcustomasset or getsynasset
		if not (ext and writefile and asset) then log("Couldn't use that link. It must be a direct PNG or JPG", "err") return nil end
		local ok, result = pcall(function()
			ensureFolder()
			local path = FOLDER .. "/larp_" .. settings.larp .. "_" .. #value .. "." .. ext
			writefile(path, data)
			return asset(path)
		end)
		if ok then linked[value] = result return result end
	end
	local function builtIn(n) return X.execLogos[n] end
	local function paintLogos()
		for _, t in ipairs(tiles) do t:Destroy() end
		tiles = {}
		local n = name()
		local custom
		if n then custom = logoFrom((tostring(settings.larpLogo):gsub("%s", ""))) or builtIn(n) end
		for _, o in ipairs(X.logos or {}) do
			if o:IsA("ImageLabel") then
				o.Image = custom or logoAsset
			elseif custom then
				local tile = new("ImageLabel", { Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0,
					BackgroundColor3 = C.surface, Image = custom, ScaleType = Enum.ScaleType.Fit, ZIndex = o.ZIndex + 3 }, o)
				tile:SetAttribute("NoTheme", true)
				round(tile, 6)
				tiles[#tiles + 1] = tile
			end
		end
		local first = custom and X.logos and X.logos[1]
		if first and first:IsA("ImageLabel") then
			task.delay(4, function()
				if first.Parent and first.Image == custom and not first.IsLoaded then
					log(n .. " logo file was saved but Roblox didn't load it", "err")
				end
			end)
		end
	end
	local function apply()
		for _, o in ipairs(gui:GetDescendants()) do skin(o) end
		verChip.Visible = settings.showVersion and not name()
		paintLogos()
		applyButton()
	end

	sectionHeader(X.appear, "Executor Larp (looks only)")
	makeCycle(X.appear, "Executor", "Name and logo to show", NAMES, settings.larp, function(i)
		remember()
		settings.larp = i
		local saved = looks()[i]
		settings.larpLogo = saved and saved[2] or ""
		if settings.larpTheme then
			settings.theme = saved and THEMES[saved[1]] and saved[1] or (i == 1 and 1 or #THEMES - 12 + i - 1)
			settings.accentOverride = 1
			changed("theme")
		end
		if X.logoBox then X.logoBox.Text = settings.larpLogo end
		saveSettings()
		refreshControls()
		apply()
	end)
	bindSwitch(X.appear, "larpTheme", "Larp changes theme", "Match colors to the executor")
	local nameBox = new("TextBox", { Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = nextOrder(X.appear),
		Text = settings.customName, PlaceholderText = "Custom window name (blank = default)", PlaceholderColor3 = C.dim,
		ClearTextOnFocus = false, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text }, X.appear)
	round(nameBox, 8)
	connect(nameBox.FocusLost, function()
		settings.customName = nameBox.Text:sub(1, 20)
		saveSettings()
		apply()
	end)
	local box = new("TextBox", { Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = nextOrder(X.appear),
		Text = settings.larpLogo, PlaceholderText = "Logo: Roblox image ID or direct PNG / JPG link", PlaceholderColor3 = C.dim,
		ClearTextOnFocus = false, Font = Enum.Font.Code, TextSize = 11, TextColor3 = C.text }, X.appear)
	round(box, 8)
	X.logoBox = box
	connect(box.FocusLost, function()
		settings.larpLogo = box.Text
		remember()
		saveSettings()
		paintLogos()
	end)
	for _, n in ipairs({ "Editor", "Search", "Console" }) do
		if X.pageList[n] then X.pageList[n]:SetAttribute("NoLarp", true) end
	end
	for _, o in ipairs(gui:GetDescendants()) do watch(o) end
	connect(gui.DescendantAdded, function(o) task.defer(watch, o) end)
	apply()
	task.defer(apply)
	hook(paintLogos)
	for _, e in ipairs(X.logoErrors) do log(e, "err") end
	local note = label(X.appear, "Fan-made skins. Not affiliated with any executor.", 0, 0, CW - 6, 20, 10, C.sub)
	note.LayoutOrder = nextOrder(X.appear)
end)
if not okAll then log("Larp setup failed: " .. tostring(errAll), "err") end
end

do
local okAll, errAll = pcall(function()
	local shades = {}
	for _, frame in ipairs({ root, navBar, statusBar }) do
		shades[#shades + 1] = new("UIGradient", { Rotation = 90 }, frame)
	end
	hook(function()
		local skin = activeSkin()
		local tint = skin and Color3.fromRGB(skin.tint[1], skin.tint[2], skin.tint[3]) or Color3.new(1, 1, 1)
		for _, g in ipairs(shades) do g.Color = ColorSequence.new(Color3.new(1, 1, 1), tint) end
		appliers.corners()
		appliers.uiFont()
		appliers.borderSize()
		appliers.borderGlow()
		X.opacity()
	end)
end)
if not okAll then log("Skin setup failed: " .. tostring(errAll), "err") end
end

-- second accent color and readable text on light accents
do
local okAll, errAll = pcall(function()
	local DARK = Color3.fromRGB(16, 18, 24)
	local function light(c) return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B > 0.6 end
	local function paint(d)
		if d:IsA("TextButton") then
			if d.BackgroundColor3 == C.accent and light(C.accent) then d.TextColor3 = DARK
			elseif d.TextColor3 == DARK then d.TextColor3 = C.text end
		end
		local skin = activeSkin()
		local second = skin and Color3.fromRGB(skin.second[1], skin.second[2], skin.second[3])
		if d:IsA("ScrollingFrame") then d.ScrollBarImageColor3 = second or C.accent end
		if d:GetAttribute("VoltHeader") then d.TextColor3 = second or C.dim end
	end
	local function watch(d)
		if d:IsA("TextButton") then
			connect(d:GetPropertyChangedSignal("BackgroundColor3"), function() paint(d) end)
		end
		paint(d)
	end
	for _, d in ipairs(gui:GetDescendants()) do watch(d) end
	connect(gui.DescendantAdded, function(d) task.defer(watch, d) end)
	hook(function() for _, d in ipairs(gui:GetDescendants()) do paint(d) end end)
end)
if not okAll then log("Theme extras failed: " .. tostring(errAll), "err") end
end

-- object tools and countdown
do
local okAll, errAll = pcall(function()
	local page = X.utility
	local function pathOf(o)
		local parts = {}
		while o and o ~= game do
			local n = o.Name
			if o.Parent == game then
				table.insert(parts, 1, string.format('game:GetService("%s")', o.ClassName))
			elseif n:match("^[%a_][%w_]*$") then
				table.insert(parts, 1, "." .. n)
			else
				table.insert(parts, 1, string.format("[%q]", n))
			end
			o = o.Parent
		end
		return table.concat(parts)
	end
	local function give(o)
		local path = pathOf(o)
		if type(setclipboard) == "function" then setclipboard(path) log("Copied " .. path, "ok") else log(path, "ok") end
	end

	sectionHeader(page, "Script Helpers")
	local picking = false
	buttonRow(page, { { "Pick an object", function()
		picking = true
		log("Tap something in the world to copy its path")
	end } })
	connect(UIS.InputBegan, function(input, used)
		if not picking or used or not isPress(input) then return end
		picking = false
		local cam = Workspace.CurrentCamera
		local ray = cam:ViewportPointToRay(input.Position.X, input.Position.Y + game:GetService("GuiService"):GetGuiInset().Y)
		local hit = Workspace:Raycast(ray.Origin, ray.Direction * 2000)
		if hit then give(hit.Instance) else log("Nothing there", "err") end
	end)
	local find = new("TextBox", { Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = nextOrder(page),
		Text = "", PlaceholderText = "Find an object by name, then press Enter", PlaceholderColor3 = C.dim, ClearTextOnFocus = false,
		Font = Enum.Font.Code, TextSize = 12, TextColor3 = C.text }, page)
	round(find, 8)
	local results = new("Frame", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrder(page) }, page)
	new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, results)
	connect(find.FocusLost, function()
		for _, c in ipairs(results:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
		local want, count = find.Text:lower(), 0
		if want == "" then return end
		for _, o in ipairs(game:GetDescendants()) do
			local ok, match = pcall(function() return not o:IsDescendantOf(gui) and o.Name:lower():find(want, 1, true) end)
			if ok and match then
				count += 1
				local b = makeButton(results, o.Name .. "  (" .. o.ClassName .. ")", UDim2.new(), UDim2.new(1, 0, 0, 24))
				b.Activated:Connect(function() give(o) end)
				if count >= 10 then break end
			end
		end
		if count == 0 then log("No object with that name") end
	end)

	sectionHeader(page, "Countdown")
	local left = label(page, "Not running", 0, 0, CW - 6, 20, 14, C.text)
	left.LayoutOrder = nextOrder(page)
	local ends
	local function begin(m) return function() ends = os.clock() + m * 60 end end
	buttonRow(page, { { "1 minute", begin(1) }, { "5 minutes", begin(5) }, { "15 minutes", begin(15) } })
	connect(RunService.Heartbeat, function()
		if not ends then return end
		local t = math.ceil(ends - os.clock())
		if t <= 0 then ends = nil left.Text = "Not running" return log("Countdown finished", "ok") end
		local text = string.format("%02d:%02d left", math.floor(t / 60), t % 60)
		if left.Text ~= text then left.Text = text end
	end)
end)
if not okAll then log("Object tools failed: " .. tostring(errAll), "err") end
end

-- editor coding help
do
local okAll, errAll = pcall(function()
	local box, frame = X.box, X.editorFrame
	local WORDS = { "and", "break", "continue", "do", "else", "elseif", "end", "false", "for", "function", "if", "in", "local", "nil", "not", "or", "repeat", "return", "then", "true", "until", "while",
		"print", "warn", "error", "pcall", "ipairs", "pairs", "tostring", "tonumber", "type", "typeof", "game", "workspace", "script", "task", "string", "table", "math", "Instance", "Vector3", "CFrame", "Color3", "UDim2", "Enum", "TweenInfo" }
	local MEMBERS = {
		game = { "GetService", "Players", "Workspace", "PlaceId", "JobId" },
		task = { "wait", "spawn", "delay", "defer", "cancel" },
		string = { "format", "sub", "find", "match", "gsub", "gmatch", "lower", "upper", "split", "rep", "len" },
		table = { "insert", "remove", "concat", "find", "sort", "clear", "clone", "unpack" },
		math = { "floor", "ceil", "abs", "random", "clamp", "max", "min", "sqrt", "huge", "pi" },
		Instance = { "new" }, Vector3 = { "new", "zero", "one" }, Color3 = { "new", "fromRGB", "fromHSV" },
		CFrame = { "new", "lookAt", "Angles" }, UDim2 = { "new", "fromScale", "fromOffset" },
		workspace = { "CurrentCamera", "FindFirstChild", "WaitForChild", "GetDescendants", "Raycast" },
	}
	local COMMON = { "FindFirstChild", "WaitForChild", "GetChildren", "GetDescendants", "IsA", "Destroy", "Connect", "Name", "Parent", "Position", "Character", "LocalPlayer" }
	local SNIPPETS = {
		{ "Service", 'local Players = game:GetService("Players")\n' },
		{ "Player", 'local player = game:GetService("Players").LocalPlayer\nlocal character = player.Character or player.CharacterAdded:Wait()\n' },
		{ "Loop", 'while task.wait(1) do\n\t\nend\n' },
		{ "For", 'for i, v in ipairs(list) do\n\t\nend\n' },
		{ "Function", 'local function name()\n\t\nend\n' },
		{ "Safe call", 'local ok, err = pcall(function()\n\t\nend)\nif not ok then warn(err) end\n' },
	}

	local bar = new("ScrollingFrame", { Position = UDim2.new(frame.Position.X.Scale, frame.Position.X.Offset + 34, frame.Position.Y.Scale + frame.Size.Y.Scale, frame.Position.Y.Offset + frame.Size.Y.Offset - 26),
		Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset - 36, 0, 24), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, ZIndex = 8 }, X.editorPage)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, bar)

	local cursor, last, busy, showSnips, problem = 1, box.Text, false, false, nil
	local matches, start = {}, 1
	local function chip(text, order, fn, color)
		local b = new("TextButton", { Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.surface3,
			BorderSizePixel = 0, Font = Enum.Font.Code, TextSize = 12, TextColor3 = color or C.text, Text = text, LayoutOrder = order, ZIndex = 9 }, bar)
		round(b, 6)
		new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, b)
		b.Activated:Connect(fn)
	end
	local draw
	local function put(from, to, text)
		busy = true
		box.Text = box.Text:sub(1, from - 1) .. text .. box.Text:sub(to)
		last, cursor = box.Text, from + #text
		box:CaptureFocus()
		box.CursorPosition = cursor
		busy = false
		matches = {}
		draw()
	end
	draw = function()
		for _, c in ipairs(bar:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
		chip(showSnips and "Close" or "+ Snippet", 0, function() showSnips = not showSnips draw() end)
		if showSnips then
			for i, sn in ipairs(SNIPPETS) do
				chip(sn[1], i, function() showSnips = false put(cursor, cursor, sn[2]) end)
			end
			return
		end
		for i, w in ipairs(matches) do
			chip(w, i, function() put(start, cursor, w) end)
		end
		if problem and #matches == 0 then chip(problem, 20, function() end, C.bad) end
	end
	local function suggest()
		matches = {}
		if not settings.edSuggest then return end
		local before = box.Text:sub(1, cursor - 1)
		local word = before:match("[%a_][%w_]*$") or ""
		start = cursor - #word
		local owner = before:sub(1, start - 1):match("([%a_][%w_]*)[%.:]$")
		if word == "" and not owner then return end
		local seen = { [word] = true }
		local function try(w)
			if #matches < 6 and not seen[w] and w:sub(1, #word):lower() == word:lower() then
				seen[w] = true
				matches[#matches + 1] = w
			end
		end
		if owner then
			for _, w in ipairs(MEMBERS[owner] or COMMON) do try(w) end
		else
			for _, w in ipairs(WORDS) do try(w) end
			if #box.Text < 40000 then
				for w in box.Text:gmatch("[%a_][%w_][%w_]+") do try(w) end
			end
		end
	end
	local PAIRS = { ["("] = ")", ["["] = "]", ["{"] = "}" }
	local function typed()
		local text, pos = box.Text, box.CursorPosition
		if pos < 1 then return end
		cursor = pos
		if #text == #last + 1 then
			local ch, nxt = text:sub(pos - 1, pos - 1), text:sub(pos, pos)
			if ch == "\t" and matches[1] then
				busy = true box.Text = last busy = false
				return put(start, pos - 1, matches[1])
			elseif ch == "\n" and settings.edIndent then
				local line = text:sub(1, pos - 2):match("[^\n]*$")
				local indent = line:match("^[\t ]*")
				local code = line:gsub("%-%-.*$", "")
				local opens = code:match("%f[%w_]then%s*$") or code:match("%f[%w_]do%s*$") or code:match("%f[%w_]else%s*$")
					or code:match("%f[%w_]repeat%s*$") or code:match("[{%(]%s*$") or code:match("function[^%(]*%b()%s*$")
				if opens then indent = indent .. "\t" end
				if indent ~= "" then
					busy = true
					box.Text = text:sub(1, pos - 1) .. indent .. text:sub(pos)
					box.CursorPosition = pos + #indent
					busy = false
					cursor = pos + #indent
				end
			elseif settings.edPairs and PAIRS[ch] and (nxt == "" or nxt:match("[%s%)%]}]")) then
				busy = true
				box.Text = text:sub(1, pos - 1) .. PAIRS[ch] .. text:sub(pos)
				box.CursorPosition = pos
				busy = false
			elseif settings.edPairs and (ch == ")" or ch == "]" or ch == "}") and nxt == ch then
				busy = true
				box.Text = text:sub(1, pos - 1) .. text:sub(pos + 1)
				box.CursorPosition = pos
				busy = false
			end
		end
	end
	local ticket = 0
	local function check()
		ticket += 1
		local mine = ticket
		task.delay(0.7, function()
			if mine ~= ticket or not box.Parent then return end
			local old = problem
			problem = nil
			if settings.edCheck and box.Text:match("%S") and type(loadstring) == "function" then
				local fn, err = compile(box.Text)
				if not fn then problem = "Line " .. (tostring(err):match(":(%d+):.*") or "?") .. ": " .. (tostring(err):match(":%d+:%s*(.*)") or tostring(err)):sub(1, 70) end
			end
			if problem ~= old then draw() end
		end)
	end
	connect(box:GetPropertyChangedSignal("Text"), function()
		if busy then return end
		task.defer(function()
			if busy or box.Text == last then return end
			typed()
			last = box.Text
			suggest()
			if not showSnips then draw() end
			check()
		end)
	end)
	connect(box:GetPropertyChangedSignal("CursorPosition"), function()
		if box.CursorPosition > 0 and not busy then cursor = box.CursorPosition end
	end)
	draw()
	check()

	sectionHeader(X.appear, "Coding Help")
	for _, d in ipairs({ { "edSuggest", "Suggestions", "Tap a word under the editor, or press Tab" }, { "edIndent", "Auto indent", "Indents new lines inside blocks" },
		{ "edPairs", "Auto close brackets", "Adds the closing bracket" }, { "edCheck", "Error check", "Shows syntax errors while you type" } }) do
		makeSwitch(X.appear, d[2], d[3], settings[d[1]], function(on) settings[d[1]] = on saveSettings() check() end)
	end
end)
if not okAll then log("Editor help failed: " .. tostring(errAll), "err") end
end

-- animations and extra look settings
do
local okAll, errAll = pcall(function()
	local function addFx(b)
		if not b:IsA("TextButton") or b:FindFirstChild("VoltFx") then return end
		local s = new("UIScale", { Name = "VoltFx" }, b)
		local function to(v) if settings.hoverFx then tween(s, 0.12, { Scale = v }) else s.Scale = 1 end end
		connect(b.MouseEnter, function() to(1.04) end)
		connect(b.MouseLeave, function() to(1) end)
		connect(b.MouseButton1Down, function() to(0.93) end)
		connect(b.MouseButton1Up, function() to(1) end)
	end
	for _, d in ipairs(gui:GetDescendants()) do addFx(d) end
	connect(gui.DescendantAdded, function(d) task.defer(addFx, d) end)

	local home = {}
	local show = showPage
	showPage = function(name)
		show(name)
		local page = X.pageList[name]
		if not page or not settings.animations or settings.pageAnim == 3 then return end
		home[page] = home[page] or page.Position
		local p = home[page]
		page.Position = p + (settings.pageAnim == 1 and UDim2.fromOffset(28, 0) or UDim2.fromOffset(0, 18))
		tween(page, 0.25, { Position = p })
	end

	local function pop()
		if not (settings.animations and settings.openAnim) or not root.Visible then return end
		local target = fitScale(SIZE_MULT[settings.size])
		uiScale.Scale = target * 0.86
		TweenService:Create(uiScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = target }):Play()
	end
	connect(root:GetPropertyChangedSignal("Visible"), pop)
	pop()

	local function scrolls()
		for _, d in ipairs(gui:GetDescendants()) do
			if d:IsA("ScrollingFrame") and d.ScrollBarThickness > 0 then d.ScrollBarThickness = settings.scrollSize end
		end
	end
	local function angle()
		for _, d in ipairs({ root, navBar, statusBar }) do
			local g = d:FindFirstChildOfClass("UIGradient")
			if g then g.Rotation = settings.gradAngle end
		end
	end
	scrolls()
	angle()
	local edge = root:FindFirstChildOfClass("UIStroke")
	local painted = false
	connect(RunService.Heartbeat, function()
		if not edge then return end
		if settings.rgbBorder then
			edge.Color = Color3.fromHSV((os.clock() * 0.15) % 1, 0.7, 1)
			painted = true
		elseif painted then
			edge.Color = C.border
			painted = false
		end
	end)

	local a = X.appear
	sectionHeader(a, "Motion")
	makeCycle(a, "Animation speed", "How fast things move", { "Relaxed", "Normal", "Snappy" }, settings.animSpeed, function(i) settings.animSpeed = i saveSettings() end)
	makeCycle(a, "Page transition", "When you switch tabs", { "Slide", "Rise", "None" }, settings.pageAnim, function(i) settings.pageAnim = i saveSettings() end)
	makeSwitch(a, "Button effects", "Hover and tap motion", settings.hoverFx, function(on) settings.hoverFx = on saveSettings() end)
	makeSwitch(a, "Open animation", "Window pops in when shown", settings.openAnim, function(on) settings.openAnim = on saveSettings() end)
	sectionHeader(a, "Extra Looks")
	makeSwitch(a, "Rainbow border", "Window edge cycles through colors", settings.rgbBorder, function(on) settings.rgbBorder = on saveSettings() end)
	makeSlider(a, { title = "Gradient angle", min = 0, max = 360, default = settings.gradAngle, onChange = function(v) settings.gradAngle = v angle() saveSettings() end })
	makeSlider(a, { title = "Scrollbar thickness", min = 1, max = 10, default = settings.scrollSize, onChange = function(v) settings.scrollSize = math.floor(v + 0.5) scrolls() saveSettings() end })
end)
if not okAll then log("Animation setup failed: " .. tostring(errAll), "err") end
end
]=====]

clearBoot()
local function launch(mode)
	-- close whichever mode is already open
	local env = (getgenv and getgenv()) or _G
	if env.__VoltUnload then pcall(env.__VoltUnload) end
	for _, host in ipairs({ (gethui and gethui()) or false, game:GetService("CoreGui"), game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui") }) do
		if host then
			pcall(function()
				for _, g in ipairs(host:GetChildren()) do
					if g.Name == "VoltUI" or g.Name == "VoltExecutor" then g:Destroy() end
				end
			end)
		end
	end
	env.__VoltMode = mode
	start()
end

local function showPicker()
local menu = mk("ScreenGui", { Name = "VoltPicker", ResetOnSpawn = false, DisplayOrder = 1000, IgnoreGuiInset = true })
local box = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(260, 140), BackgroundColor3 = Color3.fromRGB(12, 12, 16) }, menu)
mk("UICorner", { CornerRadius = UDim.new(0, 10) }, box)
mk("TextLabel", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = Color3.new(1, 1, 1), Text = "Choose a Volt mode" }, box)
local function pick(label, y, mode)
	local b = mk("TextButton", { Position = UDim2.fromOffset(16, y), Size = UDim2.new(1, -32, 0, 40), BackgroundColor3 = Color3.fromRGB(150, 75, 255), Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.new(1, 1, 1), Text = label }, box)
	mk("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
	b.Activated:Connect(function()
		menu:Destroy()
			pcall(function()
				if makefolder and not (isfolder and isfolder("VoltUI")) then makefolder("VoltUI") end
				writefile("VoltUI/mode.txt", mode)
			end)
		launch(mode)
	end)
end
pick("Mobile", 44, "normal")
pick("PC", 90, "replica")
attach(menu)
end

((getgenv and getgenv()) or _G).__VoltReselect = showPicker
local saved
pcall(function()
	saved = readfile("VoltUI/mode.txt")
end)
if saved == "normal" or saved == "replica" then launch(saved) else showPicker() end
