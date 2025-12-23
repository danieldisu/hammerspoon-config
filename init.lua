local hotkey = require "hs.hotkey"
local window = require "hs.window"
local spaces = require "hs.spaces"

hs.grid.GRIDHEIGHT = 5
hs.grid.GRIDWIDTH = 5

-- CMD + SHIFT + CTRL

-- fullscreen
hs.hotkey.bind({"cmd", "shift"}, "Q", function()
  centered(1, 1)
end)

-- centered
hs.hotkey.bind({"cmd", "shift"}, "W", function()
  centered(0.80, 0.90)
end)

-- centered smaller
hs.hotkey.bind({"cmd", "shift"}, "E", function()
  centered(0.70, 0.80)
end)

-- CMD + SHIFT + CTRL variants: apply to ALL windows on the focused screen
hs.hotkey.bind({"cmd", "shift", "ctrl"}, "Q", function()
  applyCenteredAll(1, 1)
end)

hs.hotkey.bind({"cmd", "shift", "ctrl"}, "W", function()
  applyCenteredAll(0.80, 0.90)
end)

hs.hotkey.bind({"cmd", "shift", "ctrl"}, "E", function()
  applyCenteredAll(0.70, 0.80)
end)

-- left 70% right 30%

hs.hotkey.bind({"cmd", "ctrl", "shift", "alt"}, "Left", function()
  pushLeft(0.7)
end)

hs.hotkey.bind({"cmd", "ctrl", "shift", "alt"}, "Right", function()
  pushRight(0.3)
end)


-- left 50% right 50%

hs.hotkey.bind({"cmd", "alt", "shift"}, "Left", function()
  pushLeft(0.5)
end)

hs.hotkey.bind({"cmd", "alt", "shift"}, "Right", function()
  pushRight(0.5)
end)

-- up / down
hs.hotkey.bind({"cmd", "alt", "shift"}, "up", function()
  pushTop(0.5)
end)

hs.hotkey.bind({"cmd", "alt", "shift"}, "down", function()
  pushDown(0.5)
end)


-- Spotify
local as = require "hs.applescript"

-- Internal function to pass a command to Applescript.
local function tell(cmd)
  local _cmd = 'tell application "Spotify" to ' .. cmd
  local ok, result = as.applescript(_cmd)
  if ok then
    return result
  else
    return nil
  end
end

function centered(widthPercentage, heightPercentage)
  local win = hs.window.focusedWindow()
  local f = win:frame()
  local screen = win:screen()
  local max = screen:frame()

  f.w = max.w * widthPercentage
  f.h = max.h * heightPercentage

  local percentageOfVerticalPadding = ((1 - widthPercentage)/ 2)
  local percentageOfHorizontalPadding = ((1 - heightPercentage)/ 2)
  local xPosition = max.w * percentageOfVerticalPadding
  local yPosition = max.h * percentageOfHorizontalPadding

  f.x = max.x + xPosition
  f.y = max.y + yPosition
  win:setFrame(f)
end

function centeredTop(widthPercentage, heightPercentage)
  local win = hs.window.focusedWindow()
  local f = win:frame()
  local screen = win:screen()
  local max = screen:frame()

  f.w = max.w * widthPercentage
  f.h = max.h * heightPercentage

  local percentageOfVerticalPadding = ((1 - widthPercentage)/ 2)
  local percentageOfHorizontalPadding = ((1 - heightPercentage)/ 2)
  local xPosition = max.w * percentageOfVerticalPadding
  local yPosition = 0

  f.x = max.x + xPosition
  f.y = max.y + yPosition
  win:setFrame(f)
end

-- Helper to center a specific window using percentages of its screen's usable frame
local function centerSpecificWindow(win, widthPercentage, heightPercentage)
  if not win or not win:isStandard() then return end
  local f = win:frame()
  local screen = win:screen()
  if not screen then return end
  local max = screen:frame()

  f.w = max.w * widthPercentage
  f.h = max.h * heightPercentage

  local xPadding = (1 - widthPercentage) / 2
  local yPadding = (1 - heightPercentage) / 2
  local xPosition = max.w * xPadding
  local yPosition = max.h * yPadding

  f.x = max.x + xPosition
  f.y = max.y + yPosition
  win:setFrame(f)
end

-- Apply centering to all visible standard windows on the focused screen
function applyCenteredAll(widthPercentage, heightPercentage)
  local focused = hs.window.focusedWindow()
  local targetScreen = focused and focused:screen() or hs.screen.mainScreen()
  local wins = hs.window.visibleWindows()
  for _, win in ipairs(wins) do
    if win:isStandard() and win:screen() == targetScreen then
      centerSpecificWindow(win, widthPercentage, heightPercentage)
    end
  end
end

function pushLeft(widthPercentage)
  local win = hs.window.focusedWindow()
  local f = win:frame()
  local screen = win:screen()
  local max = screen:frame()

  f.x = max.x
  f.y = max.y
  f.w = (max.w * widthPercentage)
  f.h = max.h
  win:setFrame(f)
end

function pushRight(widthPercentage)
  local win = hs.window.focusedWindow()
  local f = win:frame()
  local screen = win:screen()
  local max = screen:frame()

  local desiredWidth = (max.w * widthPercentage)

  f.x = max.w - desiredWidth
  f.y = max.y
  f.w = desiredWidth
  f.h = max.h
  win:setFrame(f)
end

function pushTop(heightPercentage)
  local win = hs.window.focusedWindow()
  local f = win:frame()
  local screen = win:screen()
  local max = screen:frame()

  local desiredHeight = (max.h * heightPercentage)

  f.x = 0
  f.y = 0
  f.w = max.w
  f.h = desiredHeight
  win:setFrame(f)
end

function pushDown(heightPercentage)
  local win = hs.window.focusedWindow()
  local f = win:frame()
  local screen = win:screen()
  local max = screen:frame()

  local desiredHeight = (max.h * heightPercentage)

  f.x = 0
  f.y = max.h - desiredHeight
  f.w = max.w
  f.h = desiredHeight
  win:setFrame(f)
end

function displayCurrentTrack()
  local artist = tell('artist of the current track') or "Unknown artist"
  local album  = tell('album of the current track') or "Unknown album"
  local track  = tell('name of the current track') or "Unknown track"
  hs.notify.new({title=artist, informativeText=track .. " - " .. album}):send():release()
end

function reload_config(files)
    hs.reload()
    end

hs.pathwatcher.new(os.getenv("HOME") .. "/.hammerspoon/", reload_config):start()

hs.alert.show("Config loaded")
