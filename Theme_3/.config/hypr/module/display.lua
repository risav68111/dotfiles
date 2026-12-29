local externaldisplay = "HDMI-A-2"
local laptopdisplay = "eDP-1"

local rotationVal = 0

local rotateExt = {
  [0] = "1920x0",
  [1] = "1920x0"
}

local rotateLaptop = {
  [0] = "0x0",
  [1] = "0x800"
}

hl.config({ cursor = { default_monitor = externaldisplay } })

hl.monitor({
  output = externaldisplay,
  mode = "modeline 542.25 2560 2776 3056 3552 1440 1443 1448 1527 -hsync +vsync",
  position = rotateExt[rotationVal],
  scale = 1,
  transform = rotationVal
})

hl.monitor({
  output = laptopdisplay,
  mode = "1920x1080",
  position = rotateLaptop[rotationVal],
  scale = 1,
  transform = 0
})

for i = 1, 5 do
  hl.workspace_rule({ workspace = tostring(i), monitor = externaldisplay })
end

for i = 6, 10 do
  hl.workspace_rule({ workspace = tostring(i), monitor = laptopdisplay })
end
