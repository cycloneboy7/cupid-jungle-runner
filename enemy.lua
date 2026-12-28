local Enemy = {}
Enemy.__index = Enemy

local SPEED = 75
local FRAME_W = 16
local FRAME_H = 16
local SCALE = 2
local ANIMATION_SPEED = 8

local DIRECTIONS = {
    right = 1,
    down  = 4,
    left  = 3,
    up    = 2
}

function Enemy.new(x, y)
  local self = setmetatable({}, Enemy)

  self.x = x
  self.y = y

  self.w = 12
  self.h = 14
  self.speed = SPEED

  self.image = love.graphics.newImage("sprites/Lizard.png")
  self.image:setFilter("nearest", "nearest")

  self.frames = {}
  for col = 0, 3 do
    self.frames[col + 1] = {}
    for row = 0, 3 do
      self.frames[col + 1][row + 1] = love.graphics.newQuad(
        col * FRAME_W,
        row * FRAME_H,
        FRAME_W,
        FRAME_H,
        self.image:getDimensions()
      )
    end
  end

  self.direction = DIRECTIONS.down
  self.frame = 1
  self.animationTimer = 0

  return self
end

function Enemy:update(dt, player)
  local dx = player.x - self.x
  local dy = player.y - self.y

  local distance = math.sqrt(dx * dx + dy * dy)
  local moving = distance > 20

  if moving then
    dx = dx / distance
    dy = dy / distance

    self.x = self.x + dx * self.speed * dt
    self.y = self.y + dy * self.speed * dt

    -- Select direction based on dominant movement axis
    if math.abs(dx) > math.abs(dy) then
        if dx > 0 then
          self.direction = DIRECTIONS.right
        else
          self.direction = DIRECTIONS.left
        end
    else
      if dy > 0 then
        self.direction = DIRECTIONS.down
      else
        self.direction = DIRECTIONS.up
      end
    end

    -- Animate across the columns
    self.animationTimer = self.animationTimer + dt

    if self.animationTimer >= 1 / ANIMATION_SPEED then
      self.animationTimer = self.animationTimer - 1 / ANIMATION_SPEED
      self.frame = self.frame % 4 + 1
    end
  else
    self.frame = 1
    self.animationTimer = 0
  end
end

function Enemy:draw()
  love.graphics.setColor(1, 1, 1, 1)

  love.graphics.draw(
      self.image,
      self.frames[self.direction][self.frame],
      self.x,
      self.y,
      0,
      SCALE,
      SCALE,
      FRAME_W / 2,
      FRAME_H / 2
  )
end

return Enemy
