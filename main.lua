local global = require("scripts.global")
local cupid = require("cupid")

local res = require("scripts.resources")
local unimath = require("scripts.unimath")

local player = require("scripts.player")
local enemies = require("scripts.enemies")
local powerups = require("scripts.powerups")

local moonshine = require("shaders")
local bendEffect

local endDelay = 1
local endTimer = 0

local function onStart()
  global.gameState = 'start'

  res.music.endM:stop()
  res.music.start:play()
end

local function startGame()
  res.music.start:stop()
  res.music.endM:stop()

  res.music.running:setPitch(1)
  res.music.running:play()

  global.reset()
  enemies.reset()
  player.reset()
  powerups.reset()

  global.defeatTimer = global.defeatDelay
  global.gameState = 'running'
end

function endGame()
  global.gameState = 'end'
  endTimer = endDelay

  global.timeScale = 1

  res.music.running:stop()
  res.music.endM:play()

  if global.score > global.bestScore then
    global.bestScore = global.score
    cupid.save('best', global.bestScore)
  end
end

function love.load()
  global.load()
  res.load()

  player.load()
  enemies.load()
  powerups.load()

  bendEffect = moonshine(moonshine.effects.fisheye)

  res.images.bg = love.graphics.newImage("sprites/wood.png")
  res.images.bg:setWrap('repeat', 'repeat')
  res.images.bgQuad = love.graphics.newQuad(0, 0, global.SCREEN_W, global.SCREEN_H, res.images.bg:getWidth()*1.5, res.images.bg:getHeight()*1.5)

  res.music.start = love.audio.newSource("music/start.wav", "stream")
  res.music.start:setLooping(true)
  res.music.start:setVolume(0.8)

  res.music.running = love.audio.newSource("music/attack.wav", "stream")
  res.music.running:setLooping(true)
  res.music.running:setVolume(0.5)

  res.music.endM = love.audio.newSource("music/end.wav", "stream")
  res.music.endM:setLooping(true)
  res.music.endM:setVolume(0.8)

  onStart()
end

function love.update(dt)
  global.update(dt)

  dt = global.deltaTime
  cupid.update(dt)
  enemies.update(dt)
  player.update(global.unscaledDeltaTime)
  powerups.update(global.deltaTime)

  endTimer = endTimer - dt

  local pitchStart = global.defeatDelay / 3
  local newPitch = unimath.clampedLerp(1, 2, 1 - (global.defeatTimer / pitchStart))
  if player.smackScaleMultiplier ~= 1 then newPitch = newPitch * 1.35 end
  if global.timeScale ~= 1 then newPitch = newPitch * 0.8 end
  res.music.running:setPitch(newPitch)

  if global.isStart() or global.isEnd() then
    if global.wasSmackPressed() and endTimer <= 0 then startGame() end
    return
  else
    global.defeatTimer = global.defeatTimer - dt
    if global.defeatTimer <= 0 then endGame() end
  end
end

local function drawStartScreen()
  if global.isStart() == false then return end

  local middleW = global.SCREEN_W / 2
  local middleH = global.SCREEN_H / 2

  love.graphics.setColor(1, 1, 1, 1)

  local logoPos = { x = middleW - 370, y = middleH - 270, w = res.images.logo:getWidth()*1.25, h = res.images.logo:getHeight()*1.25 }
  res.draw(res.images.logo, logoPos)

  love.graphics.print("Press Space to start", middleW - 300, middleH+140)
  love.graphics.print("Highscore: " .. global.bestScore, middleW - 200, middleH + 200)
end

local function drawGame()
  if global.isRunning() == false then return end

  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(res.images.bg, res.images.bgQuad, 0, 0)

  enemies.draw()
  powerups.draw()
  player.draw()

  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.print("Score: " .. global.score, 10, 9)
  love.graphics.print("Time left: " .. string.format("%.1f", global.defeatTimer), 350, 9)
end

local function drawEndScreen()
  if global.isEnd() == false then return end

  local middleW = global.SCREEN_W / 2
  local middleH = global.SCREEN_H / 2

  love.graphics.setColor(1, 1, 1, 1)

  local logoPos = { x = middleW - 370, y = middleH - 270, w = res.images.logo:getWidth()*1.25, h = res.images.logo:getHeight()*1.25 }
  res.draw(res.images.logo, logoPos)

  love.graphics.print("Press Space to reset", middleW - 300, middleH + 110)
  love.graphics.print("Highscore: " .. global.bestScore, middleW - 200, middleH + 170)

  love.graphics.setColor(0, 1, 0, 1)
  love.graphics.print("Your score: " .. global.score, middleW - 200, middleH + 230)
end

function love.draw()
  if global.timeScale == 1 then bendEffect.disable("fisheye")
  else bendEffect.enable('fisheye') end

  bendEffect(function()
    love.graphics.clear(0.55, 0.5, 0.7)
    love.graphics.setFont(res.fonts.pixel)

    drawStartScreen()
    drawGame()
    drawEndScreen()
  end)
end

function love.resize(w, h)
  bendEffect.resize(w, h)
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end
