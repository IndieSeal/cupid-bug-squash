local cupid = require("cupid")
local global = require("scripts.global")
local unimath = require("scripts.unimath")

local res = require("scripts.resources")
local enemies = require("scripts.enemies")
local powerups = require("scripts.powerups")

local player = { BASE_W = 192, BASE_H = 192, w = 192, h = 192, sizeScale = 1, smackScaleMultiplier = 1, strength = 1 }
local speed = 200
local speedMult = 1

local squashParticles
local squashParticlesPos = { x = 0, y = 0 }

local smackArea
local smackTimer = 0
local smackDelay = 0.5

local smackScaleTimer = 0

-- Needs to be less than smackDelay, how much time the smack sprite shows
local smackDuration = 0.2

local playedSmackThisFrame = false

function player.isSmacking()
  return smackTimer > (smackDelay - smackDuration)
end

function player.setSpeedMultiplier(mult)
  speedMult = mult
end

local function handleSize(newSize)
  player.sizeScale = newSize

  global.setInnerWallsMultiplier(player.sizeScale)

  player.w = player.BASE_W * player.sizeScale
  player.h = player.BASE_H * player.sizeScale

  smackArea.w = player.w * 0.5
  smackArea.h = player.h * 0.5

  smackArea.xOff = player.sizeScale * 100
  smackArea.yOff = player.sizeScale * 10

  -- So it stays inside
  local maxX = math.max(0, global.SCREEN_W - player.w)
  local maxY = math.max(0, global.SCREEN_H - player.h)
  player.x = math.max(0, math.min(player.x, maxX))
  player.y = math.max(0, math.min(player.y, maxY))
end

function player.increaseSize(mult)
  handleSize(player.sizeScale * mult)
end

function player.decreaseSize(mult)
  handleSize(player.sizeScale / mult)
end

local function onCockroachHit(cockroach, i)
  if playedSmackThisFrame == false then
    res.play(res.sounds.squash)
    playedSmackThisFrame = true
  end

  cockroach.health = cockroach.health - player.strength
  if cockroach.health > 0 then return end

  --Cockroach was eliminated
  global.score = global.score + cockroach.maxHealth
  enemies.killCockroach(cockroach, i)
  enemies.addCockroach()
  enemies.addCockroach()
end

function player.trySmack()
  if smackTimer > 0 or not global.wasSmackPressed() then return end

  smackTimer = smackDelay

  squashParticlesPos.x = player.x + (10 * player.sizeScale)
  squashParticlesPos.y = player.y + (10 * player.sizeScale)
  squashParticles:setEmissionArea('borderellipse', 40 * player.sizeScale, 40 * player.sizeScale, 0, false)
  squashParticles:setSpeed(300 * player.sizeScale, 370 * player.sizeScale)
  squashParticles:setLinearDamping(5 * player.sizeScale)
  squashParticles:setSizes(2.25 * player.sizeScale, 2.75 * player.sizeScale, 1.25 * player.sizeScale, 0)

  squashParticles:emit(100)

  res.play(res.sounds.hit)

  playedSmackThisFrame = false
  enemies.findCollisions(smackArea, onCockroachHit)
  powerups.findCollisions(smackArea, nil)
end

function player.setSmackMultiplier(time, scale)
  if smackScaleTimer <= 0 then smackScaleTimer=0 end
  smackScaleTimer = smackScaleTimer + time
  player.smackScaleMultiplier = scale

  player.strength = 9
end

function player.load()
  res.images.player = love.graphics.newImage("sprites/squasher.png")
  res.images.player_attack = love.graphics.newImage("sprites/squasherPressed.png")

  res.sounds.squash = love.audio.newSource("sfx/squash.wav", "static")
  res.sounds.squash:setVolume(0.4)
  res.sounds.hit = love.audio.newSource("sfx/hit.wav", "static")
  res.sounds.hit:setVolume(0.7)

  squashParticles = love.graphics.newParticleSystem(res.images.squashPs, 100)
  squashParticles:setParticleLifetime(0.35, 0.45)
  squashParticles:setSpread(math.pi * 2)

  smackArea = { x = 0, xOff = 100, y = 0, yOff = 10, w = player.w/2, h = player.h/2 }
end

function player.update(dt)
  smackTimer = smackTimer - (dt * player.smackScaleMultiplier)
  squashParticles:update(dt)

  smackScaleTimer = smackScaleTimer - dt
  if smackScaleTimer <= 0 then
    player.smackScaleMultiplier = 1
    player.strength = 1
  end

  if global.isRunning() == false or player.isSmacking() then return end

  local velocity = speed * speedMult * dt
  local dx = cupid.input.axis("left", "right")
  local dy = cupid.input.axis("up", "down")
  dx, dy = unimath.normalize(dx, dy)

  cupid.move(player, dx * velocity, dy * velocity, global.walls)

  smackArea.x = player.x + smackArea.xOff
  smackArea.y = player.y + smackArea.yOff

  player.trySmack()
end

function player.reset()
  player.x = 300
  player.y = 400
end

function player.draw()
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(squashParticles, squashParticlesPos.x + (135*player.sizeScale), squashParticlesPos.y + (45*player.sizeScale))

  if player.isSmacking() then
    local playerAttackVis = { x = player.x + (5 * player.sizeScale), y = player.y - (90 * player.sizeScale), w = player.w, h = player.h }
    res.draw(res.images.player_attack, playerAttackVis, true)

    love.graphics.setColor(1, 0, 0, 1)
    if global.debugging then love.graphics.rectangle("fill", smackArea.x, smackArea.y, smackArea.w, smackArea.h) end
  else
    love.graphics.setColor(0, 0, 0, 0.3)
    res.draw(res.images.player, player, false)

    love.graphics.setColor(1, 1, 1, 1)

  local offset = -70 * player.sizeScale;
    local playerVisual = { x = player.x + offset, y = player.y + offset, w = player.w, h = player.h }
    res.draw(res.images.player, playerVisual, false)
  end
end

return player
