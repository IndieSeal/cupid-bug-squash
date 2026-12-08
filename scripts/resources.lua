local global = require("scripts.global")
local cupid = require("cupid")

local unimath = require("scripts.unimath")

local res = {
  images = {},
  sounds = {}, music = {},
  fonts = {}
}

function res.load()
  love.graphics.setDefaultFilter("nearest", "nearest")

  res.fonts.pixel = love.graphics.newFont("fonts/RETRO_SPACE_INV.ttf", 50)

  res.images.squashPs = love.graphics.newImage("sprites/squashPs.png")
  res.images.logo = love.graphics.newImage("sprites/logo.png")
end

function res.play(sound)
  sound:stop()

  sound:setPitch(love.math.random(0.8, 1.2))
  sound:play()
end

local function handleSpriteAngle(box)
  local angle = 0
  if box.targetAngle ~= nil then angle = unimath.lerp(box.angle, box.targetAngle, box.rotationV * global.deltaTime) end
  box.angle = angle

  return angle
end

local function drawAnimated(sprite, box)
  local randomOffset = 0
  if box.randomAnimOffset ~= nil then randomOffset = box.randomAnimOffset end

  if box.time == nil or box.isFrozen == false then box.time = global.time end
  local frame = math.floor((box.time + randomOffset) * sprite.fps) % sprite.frames + 1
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

function res.draw(image, box, setOgColors)
  local r,g,b,a = love.graphics.getColor()
  if setOgColors == true then love.graphics.setColor(1, 1, 1) end

  if image.fps ~= nil then drawAnimated(image, box)
  else drawSolo(image, box) end

  love.graphics.setColor(r, g, b, a)
end

return res
