local cupid = require("cupid")

local INNER_WALL = 90
local SCREEN_W = love.graphics.getWidth()
local SCREEN_H = love.graphics.getHeight()

local global = {
  -- 'start', 'running', 'end'
  gameState = 'start',
  SCREEN_W = SCREEN_W, SCREEN_H = SCREEN_H,
  time = 0, timeScale = 1, deltaTime = 0, unscaledDeltaTime = 0,
  defeatDelay = 30, defeatTimer = 0,
  debugging = false,
  score = 0, bestScore = 0,
  MAX_COCKROACHES = 75,
  walls = { },
  enemy_walls = {
    { x = 0, y = 0, w = SCREEN_W, h = 0 },
    { x = 0, y = SCREEN_H, w = SCREEN_W, h = 0 },
    { x = 0, y = 0, w = 0, h = SCREEN_H },
    { x = SCREEN_W, y = 0, w = 0, h = SCREEN_H },
  }
}

function global.setInnerWallsMultiplier(mult)
  global.walls = {
    { x = 0, y = 0, w = SCREEN_W, h = 0 },
    { x = 0, y = SCREEN_H + (INNER_WALL * mult), w = SCREEN_W, h = 0 },
    { x = -(INNER_WALL * mult), y = 0, w = 0, h = SCREEN_H },
    { x = SCREEN_W, y = 0, w = 0, h = SCREEN_H },
  }
end

function global.load()
  -- Load input
  cupid.input.bind("smack", { "z", "space", "mouse:1", "pad:x" })

  global.setInnerWallsMultiplier(1)
  global.bestScore = cupid.load("best", 0)
end

function global.update(dt)
  global.deltaTime = dt * global.timeScale
  global.unscaledDeltaTime = dt
  global.time = global.time + global.deltaTime
end

function global.reset()
  global.score = 0
end

function global.wasSmackPressed()
  return cupid.input.pressed("smack")
end

function global.isStart() return global.gameState == 'start' end
function global.isRunning() return global.gameState == 'running' end
function global.isEnd() return global.gameState == 'end' end

return global
