------------------------
-- Window Arrangement --
------------------------

hs.loadSpoon("ArrangeDesktop")

-- Records a new window arrangement
local function recordNewWindowArrangement()
  spoon.ArrangeDesktop:createArrangement()
end

hs.hotkey.bind({"cmd", "alt", "ctrl"}, "R", recordNewWindowArrangement)

local arrangeChooser = nil

-- Shows a menu UI to select a saved window arrangement
local function showArrangeChooser()
  local config = spoon.ArrangeDesktop:_loadConfiguration()
  if config == nil then return end

  local choices = {}
  for name, _ in pairs(config) do
    table.insert(choices, { text = name })
  end
  table.sort(choices, function(a, b) return a.text < b.text end)

  if arrangeChooser == nil then
    arrangeChooser = hs.chooser.new(function(choice)
      if not choice then return end
      spoon.ArrangeDesktop.arrangements = spoon.ArrangeDesktop:_loadConfiguration()
      spoon.ArrangeDesktop:arrange(choice.text)
    end)
  end

  if #choices > 0 then
    arrangeChooser:choices(choices)
    arrangeChooser:show()
  else
    hs.alert.show("No window arrangements found")
  end
end

hs.hotkey.bind({"cmd", "alt", "ctrl"}, "D", showArrangeChooser)

-----------------------------
-- Configuration Reloading --
-----------------------------

hs.loadSpoon("ReloadConfiguration")

spoon.ReloadConfiguration.watch_paths = {
  hs.configdir, -- Default config directory (~/.hammerspoon/)
  "~/.hammerspoon-support.json" -- Support config
}

-- Watches and reloads the Hammerspoon config when the files above change
spoon.ReloadConfiguration:start()

---------------------------
-- Hammerspoon Shortcuts --
---------------------------

-- Shows a menu UI with what shortcuts are available for Hammerspoon
hs.hotkey.bind({"cmd", "alt", "ctrl"}, "H", function()
  local shortcuts = {
    { text = "Cmd+Alt+Ctrl R = Record a new window arrangement", action = recordNewWindowArrangement },
    { text = "Cmd+Alt+Ctrl D = Choose and apply a window arrangement", action = showArrangeChooser },
    { text = "Cmd+Alt+Ctrl H = Show the Hammerspoon shortcuts" },
  }

  local choices = {}
  for _, shortcut in ipairs(shortcuts) do
    table.insert(choices, { text = shortcut.text })
  end

  chooser = hs.chooser.new(function(choice)
    if not choice then return end
    for _, shortcut in ipairs(shortcuts) do
      if shortcut.text == choice.text and shortcut.action then
        shortcut.action()
        return
      end
    end
  end)
  chooser:choices(choices)
  chooser:show()
end)

-------------------------------
-- Camera + Light Automation --
-------------------------------

-- Automatically turn on the light when a camera is on and off when it's off

function stopConfigureAndStartPropertyWatcher(camera)
  if camera:isPropertyWatcherRunning() then
    camera:stopPropertyWatcher()
  end

  camera:setPropertyWatcherCallback(function(camera, property, scope, element)
    checkCameras()
  end)
  camera:startPropertyWatcher()
end

function checkCameras()
  local anyCameraInUse = false
  for k, camera in pairs(hs.camera.allCameras()) do
    if camera:isInUse() then
      anyCameraInUse = true
    end
  end

  if (anyCameraInUse) then
    hs.execute("/opt/homebrew/bin/litra on")
  else
    hs.execute("/opt/homebrew/bin/litra off")
  end
end

function setupCameraLightAutomation()
  -- check already connected cameras
  for k, camera in pairs(hs.camera.allCameras()) do
    stopConfigureAndStartPropertyWatcher(camera)
  end

  -- watch for cameras being added or removed
  hs.camera.setWatcherCallback(function(camera, state)
    if state == 'Added' then
      stopConfigureAndStartPropertyWatcher(camera)
    end
    checkCameras()
  end)
  hs.camera.startWatcher()

  -- check cameras on startup
  checkCameras()
end

local supportConfig = hs.json.read("~/.hammerspoon-support.json")

if supportConfig and supportConfig.cameraLightAutomation then
  setupCameraLightAutomation()
end
