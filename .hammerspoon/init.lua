-- Hammerspoon: Cursor + window cycling across screens (REVERSED ORDER)
-- Hotkeys:
--   Alt + `         : move cursor to next screen (same relative position) + focus top window there
--   Alt + Shift + ` : move cursor to previous screen + focus top window there
--   Alt + Q         : move focused window to next screen + move cursor there
--   Alt + Shift + Q : move focused window to previous screen + move cursor there

local window = require("hs.window")
local fnutils = require("hs.fnutils")

------------------------------------------------------------
-- Screen ordering (REVERSED: right-to-left, then bottom-to-top)
------------------------------------------------------------
local function buildScreenOrder()
  local all = hs.screen.allScreens()
  table.sort(all, function(a, b)
    local fa, fb = a:fullFrame(), b:fullFrame()

    -- Reverse horizontal order
    if fa.x ~= fb.x then return fa.x > fb.x end

    -- Reverse vertical order if stacked
    return fa.y > fb.y
  end)
  return all
end

local screens = buildScreenOrder()

hs.screen.watcher.new(function()
  screens = buildScreenOrder()
end):start()

------------------------------------------------------------
-- Cursor helpers
------------------------------------------------------------
local function getRelativeCursorPosition(screen)
  local m = hs.mouse.getAbsolutePosition()
  local f = screen:fullFrame()
  return {
    x = (m.x - f.x) / f.w,
    y = (m.y - f.y) / f.h,
  }
end

local function moveCursorToRelativePosition(screen, rel)
  local f = screen:fullFrame()
  hs.mouse.setAbsolutePosition({
    x = f.x + rel.x * f.w,
    y = f.y + rel.y * f.h,
  })
end

------------------------------------------------------------
-- Screen cycling helpers
------------------------------------------------------------
local function getNextScreen(current)
  if #screens == 0 then return current end
  for i, s in ipairs(screens) do
    if s == current then
      return screens[(i % #screens) + 1]
    end
  end
  return screens[1]
end

local function getPrevScreen(current)
  if #screens == 0 then return current end
  for i, s in ipairs(screens) do
    if s == current then
      local prevIdx = ((i - 2) % #screens) + 1
      return screens[prevIdx]
    end
  end
  return screens[#screens]
end

------------------------------------------------------------
-- Focus helper
------------------------------------------------------------
local function focusTopWindowOnScreen(targetScreen)
  local wins = fnutils.filter(window.orderedWindows(), function(w)
    return w:screen() == targetScreen and w:isStandard()
  end)
  if wins[1] then wins[1]:focus() end
end

------------------------------------------------------------
-- Hotkeys
------------------------------------------------------------

-- Alt + ` : move cursor to next screen
hs.hotkey.bind({ "alt" }, "`", function()
  local currentScreen = hs.mouse.getCurrentScreen()
  local otherScreen = getNextScreen(currentScreen)
  local rel = getRelativeCursorPosition(currentScreen)

  moveCursorToRelativePosition(otherScreen, rel)
  focusTopWindowOnScreen(otherScreen)
end)

-- Alt + Shift + ` : move cursor to previous screen
hs.hotkey.bind({ "alt", "shift" }, "`", function()
  local currentScreen = hs.mouse.getCurrentScreen()
  local otherScreen = getPrevScreen(currentScreen)
  local rel = getRelativeCursorPosition(currentScreen)

  moveCursorToRelativePosition(otherScreen, rel)
  focusTopWindowOnScreen(otherScreen)
end)

-- Alt + Q : move focused window to next screen
hs.hotkey.bind({ "alt" }, "q", function()
  local win = window.focusedWindow() or window.frontmostWindow()
  if not win then return end

  local currentScreen = win:screen()
  local otherScreen = getNextScreen(currentScreen)
  local rel = getRelativeCursorPosition(currentScreen)

  win:moveToScreen(otherScreen)
  win:focus()
  moveCursorToRelativePosition(otherScreen, rel)
end)

-- Alt + Shift + Q : move focused window to previous screen
hs.hotkey.bind({ "alt", "shift" }, "q", function()
  local win = window.focusedWindow() or window.frontmostWindow()
  if not win then return end

  local currentScreen = win:screen()
  local otherScreen = getPrevScreen(currentScreen)
  local rel = getRelativeCursorPosition(currentScreen)

  win:moveToScreen(otherScreen)
  win:focus()
  moveCursorToRelativePosition(otherScreen, rel)
end)
