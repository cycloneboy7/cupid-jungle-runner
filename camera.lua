local Camera = {}
Camera.__index = Camera

function Camera.new(worldWidth, worldHeight)
    local self = setmetatable({}, Camera)

    self.x = 0
    self.y = 0

    self.worldWidth = worldWidth
    self.worldHeight = worldHeight

    self.smoothing = 7

    return self
end

local function clamp(value, minimum, maximum)
    if maximum < minimum then
        return (minimum + maximum) / 2
    end

    return math.max(minimum, math.min(maximum, value))
end

function Camera:update(dt, player)
  local screenW = love.graphics.getWidth()
  local screenH = love.graphics.getHeight()

  local center = player:getCenter()
  local playerX = center.x 
  local playerY = center.y

  local targetX = playerX - screenW / 2
  local targetY = playerY - screenH / 2

  targetX = clamp(
      targetX,
      0,
      self.worldWidth - screenW
  )

  targetY = clamp(
      targetY,
      0,
      self.worldHeight - screenH
  )

  local smooth = math.min(1, dt * self.smoothing)

  self.x = self.x + (targetX - self.x) * smooth
  self.y = self.y + (targetY - self.y) * smooth
end

function Camera:attach()
    love.graphics.push()
    love.graphics.translate(
        -math.floor(self.x),
        -math.floor(self.y)
    )
end

function Camera:detach()
    love.graphics.pop()
end

return Camera
