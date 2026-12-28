local Player = {}
Player.__index = Player

local SPEED = 220
local FRAME_W = 24
local FRAME_H = 24
local SCALE = 2

local ANIMATIONS = {
  idle = {file = "sprites/player/loki/idle.png", frames = 3, speed = 5, loop = true},
  move = {file = "sprites/player/loki/move.png", frames = 6, speed = 10, loop = true},
  dash = {file = "sprites/player/loki/dash.png", frames = 6, speed = 14},
  jump = {file = "sprites/player/loki/jump.png", frames = 4, speed = 9},
  bite = {file = "sprites/player/loki/bite.png", frames = 3, speed = 10},
  kick = {file = "sprites/player/loki/kick.png", frames = 3, speed = 10},
  avoid = {file = "sprites/player/loki/avoid.png", frames = 3, speed = 10},
  hurt = {file = "sprites/player/loki/hurt.png", frames = 4, speed = 9},
  dead = {file = "sprites/player/loki/dead.png", frames = 5, speed = 7},
}

local function makeAnimation(image,frameCount)
  local frames = {}

  for i = 0, frameCount - 1 do
    frames[#frames + 1] = love.graphics.newQuad(
      i * FRAME_W,
      0,
      FRAME_W,
      FRAME_H,
      image:getDimensions()
    )
  end

  return frames
end

function Player.new(x, y)
  local self = setmetatable({}, Player)

  self.x = x
  self.y = y

  self.w = 24
  self.h = 30

  self.speed = SPEED
  self.facing = 1

  self.health = 100
  self.maxHealth = 100

  self.animations = {}
  self.currentAnimation = "idle"
  self.frame = 1
  self.animationTimer = 0

  self.animationLocked = false
  self.dashTimer = 0
  self.dead = false

  for name, data in pairs(ANIMATIONS) do
    local image = love.graphics.newImage(data.file)
    image:setFilter("nearest", "nearest")

    self.animations[name] = {
      image = image,
      frames = makeAnimation(image, data.frames),
      speed = data.speed,
      loop = data.loop == false
    }
  end
    return self
end

function Player:setAnimation(name, locked)
  if self.currentAnimation == name then
    return
  end

  self.currentAnimation = name
  self.frame = 1
  self.animationTimer = 0
  self.animationLocked = locked or false
end

function Player:playOnce(name)
  if self.dead then return end
  self:setAnimation(name, true)
end

function Player:takeDamage(amount)
  if self.dead then return end

  self.health = math.max(0, self.health - amount)

  if self.health <= 0 then
    self.dead = true
    self:setAnimation("dead", true)
  else
    self:playOnce("hurt")
  end
end

function Player:moveAxis(amount, axis, solids)
  if amount == 0 then return end

  if axis == "x" then
    self.x = self.x + amount
  else
    self.y = self.y + amount
  end

  local left = self.x - self.w / 2
  local right = self.x + self.w / 2
  local top = self.y - self.h / 2
  local bottom = self.y + self.h / 2

  for  _, solid in ipairs(solids or {}) do
    local overlaps = left < solid.x + solid.w and
            right > solid.x and
            top < solid.y + solid.h and
            bottom > solid.y

    if overlaps then
      if axis == "x" then
        if amount > 0 then
          self.x = solid.x - self.w / 2
        else
          self.x = solid.x + solid.w + self.w / 2
        end
      else
        if amount > 0 then
          self.y = solid.y - self.h / 2
        else
          self.y = solid.y + solid.h + self.h / 2
        end
      end

      left = self.x - self.w / 2
      right = self.x + self.w / 2
      top = self.y - self.h / 2
      bottom = self.y + self.h / 2
    end
  end
end

function Player:keypressed(key)

  if self.dead then return end

  if key == "lshift" or key == "rshift" then
    self.dashTimer = 0.2
    self:playOnce("dash")
  elseif key == "z" then
    self:playOnce("bite")
  elseif key == "x" then
    self:playOnce("kick")
  elseif key == "v" then
    self:playOnce("avoid")
  elseif key == "space" then
    self:playOnce("jump")
  end
end

function Player:update(dt, solids)

  if self.dead then
    self:updateAnimation(dt)
    return
  end
  local dx = 0
  local dy = 0

  if love.keyboard.isDown("a", "left") then
      dx = dx - 1
  end

  if love.keyboard.isDown("d", "right") then
      dx = dx + 1
  end

  if love.keyboard.isDown("w", "up") then
      dy = dy - 1
  end

  if love.keyboard.isDown("s", "down") then
      dy = dy + 1
  end

  local moving = dx ~= 0 or dy ~= 0

  if moving then
    local length = math.sqrt(dx * dx + dy * dy)
    dx = dx / length
    dy = dy / length

    if dx < 0 then
      self.facing = -1
    elseif dx > 0 then
      self.facing = 1
    end

    local speed = self.speed

    if self.dashTimer > 0 then
      speed = speed * 2.5
    end

    self:moveAxis(dx * speed * dt, "x", solids)
    self:moveAxis(dy * speed * dt, "y", solids)
  end

  if self.dashTimer > 0 then
    self.dashTimer = math.max(0, self.dashTimer - dt)
  end

  self:updateAnimation(dt)

  if not self.animationLocked then
    if moving then
      self:setAnimation("move")
    else
      self:setAnimation("idle")
    end
  end
end

function Player:updateAnimation(dt)
  local anim = self.animations[self.currentAnimation]

  if not anim then return end

  self.animationTimer = self.animationTimer + dt

  local frameDuration = 1 / anim.speed

  while self.animationTimer >= frameDuration do
    self.animationTimer = self.animationTimer - frameDuration
    self.frame = self.frame + 1

    if self.frame > #anim.frames then
      if anim.loop then
        self.frame = 1
      else
        self.frame = #anim.frames
        self.animationLocked = false

        --stop attacking animation
        local moving = love.keyboard.isDown("w", "a", "s", "d", "up", "down", "left", "right")

        if moving then
          self:setAnimation("move")
        else
          self:setAnimation("idle")
        end

        return
      end
    end
  end
end

function Player:draw()
  local anim = self.animations[self.currentAnimation]
  if not anim then return end

  local quad = anim.frames[self.frame]

  love.graphics.setColor(1,1,1,1)

  love.graphics.draw(
    anim.image,
    quad,
    self.x,
    self.y,
    0,
    SCALE * self.facing,
    SCALE,
    FRAME_W / 2,
    FRAME_H / 2
  )
end

function Player:getCenter()
  return {
    x = self.x, 
    y = self.y
  }
end

return Player
