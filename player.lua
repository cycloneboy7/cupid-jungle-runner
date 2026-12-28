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
  scan = {file = "sprites/player/loki/scan.png", frames = 6, speed = 8},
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
      loop = data.loop ~= false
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

function Player:playOnce()
  
end

-- Rectangle collision test.
local function overlaps(a, b)
    return a.x < b.x + b.w
        and a.x + a.w > b.x
        and a.y < b.y + b.h
        and a.y + a.h > b.y
end

local function moveAxis(self, solids, amount, axis)
    if amount == 0 then return end

    if axis == "x" then
        self.x = self.x + amount
    else
        self.y = self.y + amount
    end

    for _, solid in ipairs(solids) do
        if overlaps(self, solid) then

            if axis == "x" then
                if amount > 0 then
                    self.x = solid.x - self.w
                else
                    self.x = solid.x + solid.w
                end
            else
                if amount > 0 then
                    self.y = solid.y - self.h
                else
                    self.y = solid.y + solid.h
                end
            end
        end
    end
end

function Player:update(dt, solids)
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

    -- Normalize diagonal movement.
    local length = math.sqrt(dx * dx + dy * dy)

    if length > 0 then
        dx = dx / length
        dy = dy / length

        if math.abs(dx) > math.abs(dy) then
            self.facing = dx > 0 and "right" or "left"
        else
            self.facing = dy > 0 and "down" or "up"
        end
    end

    local moveX = dx * self.speed * dt
    local moveY = dy * self.speed * dt

    -- Separate axis collision.
    moveAxis(self, solids, moveX, "x")
    moveAxis(self, solids, moveY, "y")
end

function Player:draw()
    love.graphics.setColor(0.95, 0.78, 0.48)

    love.graphics.rectangle(
        "fill",
        self.x,
        self.y,
        self.w,
        self.h,
        5,
        5
    )

    love.graphics.setColor(0.15, 0.10, 0.08)

    -- Temporary eyes to indicate facing direction.
    if self.facing == "down" then
        love.graphics.circle("fill", self.x + 7, self.y + 20, 2)
        love.graphics.circle("fill", self.x + 17, self.y + 20, 2)

    elseif self.facing == "up" then
        love.graphics.circle("fill", self.x + 7, self.y + 7, 2)
        love.graphics.circle("fill", self.x + 17, self.y + 7, 2)

    elseif self.facing == "left" then
        love.graphics.circle("fill", self.x + 5, self.y + 12, 2)

    elseif self.facing == "right" then
        love.graphics.circle("fill", self.x + 19, self.y + 12, 2)
    end

    love.graphics.setColor(1, 1, 1, 1)
end

function Player:getCenter()
    return self.x + self.w / 2, self.y + self.h / 2
end

return Player
