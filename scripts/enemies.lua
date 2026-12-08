local cupid = require("cupid")
local global = require("scripts.global")
local unimath = require("scripts.unimath")

local util = require("scripts.utilities")

local res = require("scripts.resources")
local enemies = { cockroaches = {} }

local deathParticles = {}

local function createBloodParticles(cockroach, x, y, sizeMult)
  local deathParticle = {}
  deathParticle.ps = love.graphics.newParticleSystem(res.images.squashPs, 100)
  deathParticle.ps:setParticleLifetime(5, 10)
  deathParticle.ps:setSpread(math.pi * 2)

  --local randomDarkness = love.math.random(0.95, 1)
  --tried implementingg so ther was more color variation, but it ended up
  --with yellow/white colors, so nah
  local randomR = 0.65
  local randomG = 0.94
  local randomB = 0.43
  if cockroach.type == 'light' then
    randomR = 0.8
    randomG = 0.76
    randomB = 0.43
  elseif cockroach.type == 'heavy' then
    randomR = 0.74
    randomG = 1
    randomB = 0.63
  end

  deathParticle.ps:setColors(
    randomR, randomG, randomB, 1,
    randomR, randomG, randomB, 1,
    randomR, randomG, randomB, 0
  )
  deathParticle.ps:setLinearDamping(3.25 / sizeMult, 4 / sizeMult)
  deathParticle.ps:setSpeed(40 * sizeMult, 70 * sizeMult)
  deathParticle.ps:setSizes(1.3 * sizeMult, 2.2 * sizeMult, 0)
  deathParticle.ps:setSizeVariation(0.5)

  deathParticle.ps:setOffset(res.images.squashPs:getWidth(), res.images.squashPs:getHeight())
  deathParticle.ps:setRotation(0, math.pi*2)

  deathParticle.ps:emit(12)

  deathParticle.x = x
  deathParticle.y = y

  table.insert(deathParticles, deathParticle)

  return deathPs
end

function enemies.killCockroach(cockroach, i)
  local sizeMult = 0.4
  if cockroach.type == 'medium' then sizeMult = 0.8
  elseif cockroach.type == 'heavy' then sizeMult = 1.65 end

  createBloodParticles(cockroach, cockroach.x + cockroach.w/2, cockroach.y + cockroach.h/2, sizeMult)
  table.remove(enemies.cockroaches, i)
end

function enemies.addCockroach(roachType)
  if #enemies.cockroaches >= global.MAX_COCKROACHES then return end
  if roachType == nil then roachType = 'random' end

  local cockroach
  local width = 48
  local height = 48

  --Maybe later make it so it cant spawn where the player is
  local rX = love.math.random(0, global.SCREEN_W - width)
  local rY = love.math.random(0, global.SCREEN_H - height)
  cockroach = { x = rX, y = rY, w = width, h = height, maxHealth = 1, rotationV = 5, angle = 0, targetAngle = 0, randomAnimOffset = love.math.random(), randomTiming = 0 }
  if roachType == 'random' then roachType = love.math.random(0, 2) end

  if roachType == 'heavy' or roachType == 0 then
    cockroach.v = love.math.random(50, 80)

    cockroach.type = 'heavy'
    cockroach.maxHealth = 3
    cockroach.w = 80
    cockroach.h = 80
    cockroach.rotationV = 3
  elseif roachType == 'medium' or roachType == 1 then
    cockroach.v = love.math.random(80, 235)

    cockroach.type = 'medium'
    cockroach.maxHealth = 2
  else
    cockroach.v = love.math.random(235, 375)

    cockroach.type = 'light'
    cockroach.w = 24
    cockroach.h = 24
    cockroach.rotationV = 10
  end

  cockroach.health = cockroach.maxHealth

  cockroach.vx = love.math.random(-1.0, 1.0)
  cockroach.vy = love.math.random(-1.0, 1.0)
  cockroach.angle = math.atan2(cockroach.vy, cockroach.vx)

  table.insert(enemies.cockroaches, cockroach)
end

function enemies.findCollisions(area, func)
  util.overlaps(enemies.cockroaches, area, func)
end

function enemies.load()
  res.images.cockroach = cupid.sprite("sprites/cockroach.png")
  res.images.cockroach_light = cupid.sprite("sprites/cockroach_small.png")
  res.images.cockroach_heavy = cupid.sprite("sprites/cockroach_big.png")
end

function enemies.update(dt)
  for i = #enemies.cockroaches, 1, -1 do
    local cockroach = enemies.cockroaches[i]

    local veloc = cockroach.v * dt
    local normX, normY = unimath.normalize(cockroach.vx, cockroach.vy)
    local hit = cupid.move(cockroach, normX * veloc, normY * veloc, global.enemy_walls)

    cockroach.targetAngle = math.atan2(cockroach.vy, cockroach.vx)
    cockroach.isFrozen = (normX == 0 and normY == 0)

    if cockroach.randomTiming <= 0 then
      cockroach.randomTiming = love.math.random(0.5, 8)
      cockroach.vx = love.math.random(-1.0, 1.0)
      cockroach.vy = love.math.random(-1.0, 1.0)
    else cockroach.randomTiming = cockroach.randomTiming - dt end

    if hit.left or hit.right then cockroach.vx = -cockroach.vx end
    if hit.up or hit.down then cockroach.vy = -cockroach.vy end
  end

  for _, deathPs in ipairs(deathParticles) do
    deathPs.ps:update(dt)
  end
end

function enemies.reset()
  deathParticles = {}
  enemies.cockroaches = {}

  enemies.addCockroach('heavy')
  enemies.addCockroach('medium')
  enemies.addCockroach('light')
end

function enemies.draw()
  love.graphics.setColor(1, 1, 1, 1)
  for _, deathPs in ipairs(deathParticles) do
    love.graphics.draw(deathPs.ps, deathPs.x, deathPs.y)
  end

  for _, cockroach in ipairs(enemies.cockroaches) do
    love.graphics.setColor(1, 1, 1, 1)
    if cockroach.type == 'medium' then
      if cockroach.health == 1 then love.graphics.setColor(1, 0.6, 0.6) end
      res.draw(res.images.cockroach, cockroach, false)
    elseif cockroach.type == 'light' then res.draw(res.images.cockroach_light, cockroach, true)
    else
      if cockroach.health == 2 then love.graphics.setColor(1, 0.6, 0.6) end
      if cockroach.health == 1 then love.graphics.setColor(1, 0.3, 0.3) end
      res.draw(res.images.cockroach_heavy, cockroach, false)
    end
  end

  love.graphics.setColor(1, 1, 1, 1)
end

return enemies
