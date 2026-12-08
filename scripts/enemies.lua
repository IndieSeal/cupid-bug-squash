local cupid = require("cupid")
local global = require("scripts.global")

local res = require("scripts.resources")

local enemies = { cockroaches = {} }

local deathParticles = {}

local function createBloodParticles(x, y)
  local deathParticle = {}
  deathParticle.ps = love.graphics.newParticleSystem(res.images.squashPs, 100)
  deathParticle.ps:setParticleLifetime(4.6, 7)
  deathParticle.ps:setSpread(math.pi * 2)
  deathParticle.ps:setColors(
    0.65, 0.94, 0.43, 1,
    0.65, 0.94, 0.43, 0
  )
  deathParticle.ps:setLinearDamping(2, 4)
  deathParticle.ps:setSpeed(40, 70)
  deathParticle.ps:setSizes(1, 2, 0)
  deathParticle.ps:setSizeVariation(0.5)

  deathParticle.ps:emit(10)

  deathParticle.x = x
  deathParticle.y = y

  table.insert(deathParticles, deathParticle)

  return deathPs
end

function enemies.killCockroach(cockroach, i)
  createBloodParticles(cockroach.x, cockroach.y)
  table.remove(enemies.cockroaches, i)
end

function enemies.addCockroach()
  local cockroach
  local width = 48
  local height = 48

  --Maybe later make it so it cant spawn where the player is
  local rX = love.math.random(0, global.SCREEN_W - width)
  local rY = love.math.random(0, global.SCREEN_H - height)
  cockroach = { x = rX, y = rY, w = width, h = height, v = love.math.random(100, 250), angle = 0, targetAngle = 0, randomAnimOffset = love.math.random() }

  cockroach.vx = love.math.random(-1.0, 1.0)
  cockroach.vy = love.math.random(-1.0, 1.0)
  cockroach.angle = math.atan2(cockroach.vy, cockroach.vx)

  table.insert(enemies.cockroaches, cockroach)
end

function enemies.findCollisions(area, func)
  for i = #enemies.cockroaches, 1, -1 do
    local cockroach = enemies.cockroaches[i]

    if cupid.overlaps(area, cockroach) then func(cockroach, i) end
  end
end

function enemies.load()
  res.images.cockroach = cupid.sprite("sprites/cockroach.png")
end

function enemies.update(dt)
  for i = #enemies.cockroaches, 1, -1 do
    local cockroach = enemies.cockroaches[i]

    local veloc = cockroach.v * dt
    local hit = cupid.move(cockroach, cockroach.vx * veloc, cockroach.vy * veloc, global.enemy_walls)

    cockroach.targetAngle = math.atan2(cockroach.vy, cockroach.vx)

    if love.math.random() > 0.99 then
      cockroach.vx = love.math.random(-1.0, 1.0)
      cockroach.vy = love.math.random(-1.0, 1.0)
    end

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

  enemies.addCockroach()
  enemies.addCockroach()
end

function enemies.draw()
  love.graphics.setColor(1, 1, 1, 1)
  for _, deathPs in ipairs(deathParticles) do
    love.graphics.draw(deathPs.ps, deathPs.x, deathPs.y)
  end

  for _, cockroach in ipairs(enemies.cockroaches) do
    res.draw(res.images.cockroach, cockroach, true)
  end
end

return enemies
