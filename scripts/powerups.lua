local global = require("scripts.global")
local cupid = require("cupid")

local res = require("scripts.resources")
local util = require("scripts.utilities")

local moonshine = require("shaders")
local glowEffect

local powerups = {
  types = {
    extraTime = { timer=0, spawnDelay = { min=5, max=10 }, addedTime = 5, pows = {} },
    slowTime = { timer=0, spawnDelay = { min=10, max=20 }, timeScaleDelay = 4.5, timeScaleTimer = 0, timeScale = 0.3, pows = {} },
    slapper = { timer=0, spawnDelay = { min=9, max=16 }, smackTimeDelay = 2.5, smackTimeMultiplier = 2, pows = {} },
    speedy = { timer=0, spawnDelay = { min=8, max=13 }, speedDelay = 4.5, speedTimer = 0, speedMultiplier = 1.6, pows = {} },
    biggering = { timer=0, spawnDelay = { min=8, max=13 }, smackSizeDelay = 2, smackSizeMultiplier = 1.5, timeInstances = {}, pows = {} },
  }
}

function add(powerup, width, height)
  local item

  --Maybe later make it so it cant spawn where the player is
  local rX = love.math.random(0, global.SCREEN_W - width)
  local rY = love.math.random(0, global.SCREEN_H - height)
  item = { x = rX, y = rY, w = width, h = height }

  table.insert(powerup.pows, item)
  return item
end

-- Extra Time
function powerups.types.extraTime.add()
  local extraTimePow = add(powerups.types.extraTime, 48, 48)
end

function powerups.types.extraTime.onSmash(powerup, i)
  res.play(res.sounds.extraTime)

  global.defeatTimer = global.defeatTimer + powerups.types.extraTime.addedTime
  table.remove(powerups.types.extraTime.pows, i)
end

-- Slapper
function powerups.types.slapper.add()
  local slapperPow = add(powerups.types.slapper, 48, 48)
end

function powerups.types.slapper.onSmash(powerup, i)
  res.play(res.sounds.extraTime)

  local player = require("scripts.player")
  player.setSmackMultiplier(powerups.types.slapper.smackTimeDelay, powerups.types.slapper.smackTimeMultiplier)
  table.remove(powerups.types.slapper.pows, i)
end

-- Slow Time
function powerups.types.slowTime.add()
  local slowTimePow = add(powerups.types.slowTime, 48, 48)
end

function powerups.types.slowTime.update()
  powerups.types.slowTime.timeScaleTimer = powerups.types.slowTime.timeScaleTimer - global.unscaledDeltaTime
  if powerups.types.slowTime.timeScaleTimer > 0 then global.timeScale = powerups.types.slowTime.timeScale
  else global.timeScale = 1 end
end

function powerups.types.slowTime.onSmash(powerup, i)
  res.play(res.sounds.extraTime)

  local timer = powerups.types.slowTime.timeScaleTimer
  if timer <= 0 then powerups.types.slowTime.timeScaleTimer = 0 end

  powerups.types.slowTime.timeScaleTimer = powerups.types.slowTime.timeScaleTimer + powerups.types.slowTime.timeScaleDelay
  table.remove(powerups.types.slowTime.pows, i)
end

-- Speedy
function powerups.types.speedy.add()
  local speedyPow = add(powerups.types.speedy, 48, 48)
end

function powerups.types.speedy.update()
  local player = require("scripts.player")

  powerups.types.speedy.speedTimer = powerups.types.speedy.speedTimer - global.unscaledDeltaTime
  if powerups.types.speedy.speedTimer > 0 then player.setSpeedMultiplier(powerups.types.speedy.speedMultiplier)
  else player.setSpeedMultiplier(1) end
end

function powerups.types.speedy.onSmash(powerup, i)
  res.play(res.sounds.extraTime)

  local timer = powerups.types.speedy.speedTimer
  if timer <= 0 then powerups.types.speedy.speedTimer = 0 end

  powerups.types.speedy.speedTimer = powerups.types.speedy.speedTimer + powerups.types.speedy.speedDelay
  table.remove(powerups.types.speedy.pows, i)
end

-- Biggering (no idea why I remembered the lorax of all things)
function powerups.types.biggering.add()
  local biggeringPow = add(powerups.types.biggering, 48, 48)
end

function powerups.types.biggering.update()
  for i = #powerups.types.biggering.timeInstances, 1, -1 do
    local times = powerups.types.biggering.timeInstances[i]
    times = times - global.deltaTime
    powerups.types.biggering.timeInstances[i] = times

    if times <= 0 then
      local player = require("scripts.player")
      player.decreaseSize(powerups.types.biggering.smackSizeMultiplier)
      table.remove(powerups.types.biggering.timeInstances, i)
    end
  end
end

function powerups.types.biggering.onSmash(powerup, i)
  res.play(res.sounds.extraTime)

  local player = require("scripts.player")
  table.insert(powerups.types.biggering.timeInstances, powerups.types.biggering.smackSizeDelay)
  player.increaseSize(powerups.types.biggering.smackSizeMultiplier)

  table.remove(powerups.types.biggering.pows, i)
end

function powerups.findCollisions(area, func)
  for _, powerup in pairs(powerups.types) do
    util.overlaps(powerup.pows, area, powerup.onSmash)
  end
end

function powerups.load()
  res.sounds.extraTime = love.audio.newSource("sfx/extraTime.wav", "static")

  res.images.extraTime = love.graphics.newImage("sprites/extraTime.png")
  powerups.types.extraTime.sprite = res.images.extraTime

  res.images.slowTime = love.graphics.newImage("sprites/slowTime.png")
  powerups.types.slowTime.sprite = res.images.slowTime

  res.images.slapper = love.graphics.newImage("sprites/slapper.png")
  powerups.types.slapper.sprite = res.images.slapper

  res.images.speedy = love.graphics.newImage("sprites/speedy.png")
  powerups.types.speedy.sprite = res.images.speedy

  res.images.biggering = love.graphics.newImage("sprites/biggering.png")
  powerups.types.biggering.sprite = res.images.biggering

  res.images.star = cupid.sprite("sprites/star.png")

  glowEffect = moonshine(moonshine.effects.glow)
  glowEffect.glow.strength = 0.5
  glowEffect.glow.min_luma = 0.2
end

function powerups.update(dt)
  for _, powerup in pairs(powerups.types) do
    powerup.timer = powerup.timer - dt
    if powerup.update ~= nil then powerup.update() end

    if powerup.timer <= 0 then
      powerup.timer = love.math.random(powerup.spawnDelay.min, powerup.spawnDelay.max)
      powerup.add()
    end
  end
end

function powerups.draw()
  for _, powerup in pairs(powerups.types) do
    for _, pow in ipairs(powerup.pows) do
      -- Can be donne so if powerup.draw is nil do this as ddefault, if not, do custom
      local width = pow.w * 1.25
      local height = pow.h * 1.25
      local starPos = { x = pow.x, y = pow.y, w = width, h = height }
      res.draw(res.images.star, starPos)

      res.draw(powerup.sprite, pow)
    end
  end
end

function powerups.reset()
  for _, powerup in pairs(powerups.types) do
    powerup.pows = {}
    powerup.timer = love.math.random(powerup.spawnDelay.min, powerup.spawnDelay.max)
  end
end

return powerups
