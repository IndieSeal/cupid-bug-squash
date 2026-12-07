local cupid = require("cupid")
local unimath = require("unimath")

local debugging = false
local deltaT = 0
local time = 0

local images = {}
local sounds = {}
local startMusic
local runningMusic
local endMusic
local font

local SCREEN_W, SCREEN_H = 800, 600
local EXTERNAL_WALL = 0
local INNER_WALL = 70

local walls = {
  { x = 0, y = 0, w = SCREEN_W, h = EXTERNAL_WALL },
  { x = 0, y = SCREEN_H - EXTERNAL_WALL + INNER_WALL, w = SCREEN_W, h = EXTERNAL_WALL },
  { x = -INNER_WALL, y = 0, w = EXTERNAL_WALL, h = SCREEN_H },
  { x = SCREEN_W - EXTERNAL_WALL, y = 0, w = EXTERNAL_WALL, h = SCREEN_H },
}

local enemy_walls = {
  { x = 0, y = 0, w = SCREEN_W, h = EXTERNAL_WALL },
  { x = 0, y = SCREEN_H - EXTERNAL_WALL, w = SCREEN_W, h = EXTERNAL_WALL },
  { x = 0, y = 0, w = EXTERNAL_WALL, h = SCREEN_H },
  { x = SCREEN_W - EXTERNAL_WALL, y = 0, w = EXTERNAL_WALL, h = SCREEN_H },
}

-- 'start', 'running', 'end'
local gameState = 'start'

local endDelay = 1
local endTimer = 0

local player
local smackArea
local smackTimer = 0

local squashParticles
local squashParticlesPos = { x = 0, y = 0 }

local deathParticles = {}

local cockroaches = {}
local score = 0
local bestScore

local defeatDelay = 30
local defeatTimer = 0

local function play(sound)
  sound:stop()

  sound:setPitch(love.math.random(0.8, 1.2))
  sound:play()
end

local function isSmacking()
  return smackTimer > (player.smackDelay - player.smackDuration)
end

local function createBloodParticles(x, y)
  local deathParticle = {}
  deathParticle.ps = love.graphics.newParticleSystem(images.squashPs, 100)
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

local function addCockroach()
  local cockroach

  --Maybe later make it so it cant spawn where the player is
  local rX = love.math.random(0, SCREEN_W - 32)
  local rY = love.math.random(0, SCREEN_H - 32)
  cockroach = { x = rX, y = rY, w = 48, h = 48, v = love.math.random(100, 250), angle = 0, targetAngle = 0, randomAnimOffset = love.math.random() }

  cockroach.vx = love.math.random(-1.0, 1.0)
  cockroach.vy = love.math.random(-1.0, 1.0)
  cockroach.angle = math.atan2(cockroach.vy, cockroach.vx)

  table.insert(cockroaches, cockroach)
end

local function updateCockroaches(dt)
  for i = #cockroaches, 1, -1 do
    local cockroach = cockroaches[i]

    local veloc = cockroach.v * dt
    local hit = cupid.move(cockroach, cockroach.vx * veloc, cockroach.vy * veloc, enemy_walls)

    cockroach.targetAngle = math.atan2(cockroach.vy, cockroach.vx)

    if love.math.random() > 0.99 then
      cockroach.vx = love.math.random(-1.0, 1.0)
      cockroach.vy = love.math.random(-1.0, 1.0)
    end

    if hit.left or hit.right then cockroach.vx = -cockroach.vx end
    if hit.up or hit.down then cockroach.vy = -cockroach.vy end
  end
end

local function wasSmackPressed()
  return cupid.input.pressed("smack")
end

local function trySmack()
  if smackTimer > 0 or not wasSmackPressed() then return end

  smackTimer = player.smackDelay

  squashParticlesPos.x = player.x
  squashParticlesPos.y = player.y
  squashParticles:emit(100)

  play(sounds.hit)

  local playedSound = false
  for i = #cockroaches, 1, -1 do
    local cockroach = cockroaches[i]

    if cupid.overlaps(smackArea, cockroach) and isSmacking() then
      --Cockroach was eliminated
      if playedSound == false then
        play(sounds.squash)
        playedSound = true
      end

      createBloodParticles(cockroach.x, cockroach.y)
      table.remove(cockroaches, i)

      score = score+1

      addCockroach()
      addCockroach()
    end
  end
end

local function handlePlayer(dt)
  if (gameState == 'running') == false then return end

  local dx = cupid.input.axis("left", "right") * player.speed * dt
  local dy = cupid.input.axis("up", "down") * player.speed * dt
  cupid.move(player, dx, dy, walls)

  smackArea.x = player.x + smackArea.xOff
  smackArea.y = player.y + smackArea.yOff

  trySmack()
end

local function onStart()
  gameState = 'start'

  endMusic:stop()
  startMusic:play()
end

local function startGame()
  startMusic:stop()
  endMusic:stop()
  runningMusic:play()
  runningMusic:setPitch(1)

  defeatTimer = defeatDelay
  gameState = 'running'

  score = 0

  deathParticles = {}
  cockroaches = {}
  addCockroach()
  addCockroach()
end

function endGame()
  gameState = 'end'
  endTimer = endDelay

  runningMusic:stop()
  endMusic:play()

  if score > bestScore then
    bestScore = score
    cupid.save('best', bestScore)
  end
end

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  font = love.graphics.newFont("RETRO_SPACE_INV.ttf", 50)

  bestScore = cupid.load("best", 0)

  images.player = love.graphics.newImage("sprites/squasher.png")
  images.player_attack = love.graphics.newImage("sprites/squasherPressed.png")
  images.squashPs = love.graphics.newImage("sprites/squashPs.png")
  images.cockroach = cupid.sprite("sprites/cockroach.png")
  images.logo = love.graphics.newImage("sprites/logo.png")

  images.bg = love.graphics.newImage("sprites/wood.png")
  images.bg:setWrap('repeat', 'repeat')
  images.bgQuad = love.graphics.newQuad(0, 0, SCREEN_W, SCREEN_H, images.bg:getWidth()*1.5, images.bg:getHeight()*1.5)

  sounds.squash = love.audio.newSource("sfx/squash.wav", "static")
  sounds.squash:setVolume(0.4)
  sounds.hit = love.audio.newSource("sfx/hit.wav", "static")
  sounds.hit:setVolume(0.7)

  startMusic = love.audio.newSource("music/start.wav", "stream")
  startMusic:setLooping(true)
  startMusic:setVolume(0.8)

  runningMusic = love.audio.newSource("music/attack.wav", "stream")
  runningMusic:setLooping(true)
  runningMusic:setVolume(0.5)

  endMusic = love.audio.newSource("music/end.wav", "stream")
  endMusic:setLooping(true)
  endMusic:setVolume(0.8)

  squashParticles = love.graphics.newParticleSystem(images.squashPs, 100)
  squashParticles:setParticleLifetime(0.25, 0.3)
  squashParticles:setSpread(math.pi * 2)
  squashParticles:setLinearAcceleration(200, 150, 250, 300)
  squashParticles:setSpeed(300, 320)

  squashParticles:setSizes(2.25, 2.75, 0)
  squashParticles:setSizeVariation(0.5)

  cupid.input.bind("smack", { "z", "space", "mouse:1", "pad:x" })

  player = { x = 300, y = 400, speed = 200, w = 192, h = 192, smackDelay = 0.5, smackDuration = 0.2 }
  smackArea = { x = 0, xOff = 100, y = 0, yOff = 10, w = player.w/2, h = player.h/2 }

  onStart()
end

local function handleSpriteAngle(box)
  local angle = 0
  if box.targetAngle ~= nil then angle = unimath.lerp(box.angle, box.targetAngle, 5*deltaT) end
  box.angle = angle

  return angle
end

local function drawAnimated(sprite, box)
  local randomOffset = 0
  if box.randomAnimOffset ~= nil then randomOffset = box.randomAnimOffset end
  local frame = math.floor((time + randomOffset) * sprite.fps) % sprite.frames + 1
  local scaleX = box.w / sprite.width
  local scaleY = box.h / sprite.height

  local ox = sprite.width / 2
  local oy = sprite.height / 2

  love.graphics.draw(sprite.image, sprite.quads[frame], box.x + box.w/2, box.y + box.h/2, handleSpriteAngle(box), scaleX, scaleY, ox, oy)
end

local function drawSolo(image, box)
  local scaleX = box.w / image:getWidth()
  local scaleY = box.h / image:getHeight()

  local ox = image:getWidth() / 2
  local oy = image:getHeight() / 2

  love.graphics.draw(image, box.x + box.w/2, box.y + box.h/2, handleSpriteAngle(box), scaleX, scaleY, ox, oy)
end

local function drawSprite(image, box, setOgColors)
  local r,g,b,a = love.graphics.getColor()
  if setOgColors == true then love.graphics.setColor(1, 1, 1) end

  if image.fps ~= nil then drawAnimated(image, box)
  else drawSolo(image, box) end

  love.graphics.setColor(r, g, b, a)
end

function love.update(dt)
  cupid.update(dt)
  time = time + dt
  endTimer = endTimer - dt
  deltaT = dt

  local pitchStart = defeatDelay / 3
  local newPitch = unimath.clampedLerp(1, 2, 1 - (defeatTimer / pitchStart))

  if defeatTimer <= pitchStart then runningMusic:setPitch(newPitch) end

  if gameState == 'start' or gameState == 'end' then
    if wasSmackPressed() and endTimer <= 0 then
      startGame()
    end
    return
  end

  smackTimer = smackTimer - dt
  defeatTimer = defeatTimer - dt
  if defeatTimer <= 0 then endGame() end

  squashParticles:update(dt)
  for _, deathPs in ipairs(deathParticles) do
    deathPs.ps:update(dt)
  end

  updateCockroaches(dt)

  if isSmacking() then return end

  handlePlayer(dt)
end

local function drawStartScreen()
  if (gameState == 'start') == false then return end

  local middleW = SCREEN_W / 2
  local middleH = SCREEN_H / 2

  love.graphics.setColor(1, 1, 1, 1)

  local logoPos = { x = middleW - 370, y = middleH - 270, w = images.logo:getWidth()*1.25, h = images.logo:getHeight()*1.25 }
  drawSprite(images.logo, logoPos)

  love.graphics.print("Press Space to start", middleW - 300, middleH+140)
  love.graphics.print("Highscore: " .. bestScore, middleW - 200, middleH + 200)
end

local function drawGame()
  if (gameState == 'running') == false then return end

  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(images.bg, images.bgQuad, 0, 0)

  for _, deathPs in ipairs(deathParticles) do
    love.graphics.draw(deathPs.ps, deathPs.x, deathPs.y)
  end

  for _, cockroach in ipairs(cockroaches) do
    drawSprite(images.cockroach, cockroach, true)
  end

  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(squashParticles, squashParticlesPos.x + 135, squashParticlesPos.y + 45)

  local offset = -70;

  if isSmacking() then
    offset = 0

    local playerAttackVis = { x = player.x + offset + 5, y = player.y - 90, w = player.w, h = player.h }
    drawSprite(images.player_attack, playerAttackVis, true)

    love.graphics.setColor(1, 0, 0, 1)
    if debugging then love.graphics.rectangle("fill", smackArea.x, smackArea.y, smackArea.w, smackArea.h) end
  else
    love.graphics.setColor(0, 0, 0, 0.3)
    drawSprite(images.player, player, false)

    love.graphics.setColor(1, 1, 1, 1)
    local playerVisual = { x = player.x + offset, y = player.y + offset, w = player.w, h = player.h }
    drawSprite(images.player, playerVisual, false)
  end

  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.print("Score: " .. score, 10, 9)
  love.graphics.print("Time left: " .. string.format("%.1f", defeatTimer), 350, 9)
end

local function drawEndScreen()
  if (gameState == 'end') == false then return end

  local middleW = SCREEN_W / 2
  local middleH = SCREEN_H / 2

  love.graphics.setColor(1, 1, 1, 1)

  local logoPos = { x = middleW - 370, y = middleH - 270, w = images.logo:getWidth()*1.25, h = images.logo:getHeight()*1.25 }
  drawSprite(images.logo, logoPos)

  love.graphics.print("Press Space to reset", middleW - 300, middleH + 110)
  love.graphics.print("Highscore: " .. bestScore, middleW - 200, middleH + 170)

  love.graphics.setColor(0, 1, 0, 1)
  love.graphics.print("Your score: " .. score, middleW - 200, middleH + 230)
end

function love.draw()
  love.graphics.clear(0.55, 0.5, 0.7)
  love.graphics.setFont(font)

  drawStartScreen()
  drawGame()
  drawEndScreen()
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end
