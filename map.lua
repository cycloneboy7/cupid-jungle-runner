local Map = {}
Map.__index = Map

local WORLD_WIDTH = 2600
local WORLD_HEIGHT = 1900

local WALL_SIZE = 64
local OBSTACLE_SIZE = 80

local function makeRandom(seed)
    local state = seed or 48291

    return function(min, max)
        state = (state * 16807) % 2147483647

        if min and max then
            return min + (state % (max - min + 1))
        end

        return state / 2147483647
    end
end

local function overlaps(a, b, padding)
    padding = padding or 0

    return a.x < b.x + b.w + padding
        and a.x + a.w + padding > b.x
        and a.y < b.y + b.h + padding
        and a.y + a.h + padding > b.y
end

function Map.new(tileset,props, seed)
  local self = setmetatable({}, Map)

  self.tileset = tileset
  self.scatteredTiles = {}
  self.tileRotations = {}
  self.random = makeRandom(seed)

  self.width = WORLD_WIDTH
  self.height = WORLD_HEIGHT

  self.solids = {}

  self.spawn = {
      x = WORLD_WIDTH / 2,
      y = WORLD_HEIGHT / 2
  }

  self.props = props
  self.propSprites = {}

  self:generate()

  return self
end

function Map:addSolid(x, y, w, h)
    self.solids[#self.solids + 1] = {
        x = x,
        y = y,
        w = w,
        h = h
    }
end

function Map:generate()
  local random = self.random

  -- Arena perimeter.
  self:addSolid(0, 0, self.width, WALL_SIZE)
  self:addSolid(0, self.height - WALL_SIZE, self.width, WALL_SIZE)
  self:addSolid(0, 0, WALL_SIZE, self.height)
  self:addSolid(self.width - WALL_SIZE, 0, WALL_SIZE, self.height)

  for i = 1, 180 do
    self.scatteredTiles[#self.scatteredTiles + 1] = {
      x = random(0, self.width - 40),
      y = random(0, self.height - 48)
    }
  end

  for y = 0, self.height - 1, 44 do
    for x = 0, self.width - 1, 44 do
      self.tileRotations[y .. "_" .. x] = random(0, 3) * (math.pi / 2)
    end
  end
end

function Map:getSolids()
    return self.solids
end

function Map:getSpawn()
    return self.spawn
end

function Map:getWidth()
    return self.width
end

function Map:getHeight()
    return self.height
end




function Map:draw()
  love.graphics.setColor(1, 1, 1, 1)

  local grass = love.graphics.newQuad(
      12, 60,
      16, 16,
      self.tileset:getDimensions()
  )

  love.graphics.setColor(0.65, 0.75, 0.22, 1)
  love.graphics.rectangle("fill", 0, 0, self.width, self.height)
  love.graphics.setColor(1,1,1,1)

  -- Stretch the grass texture across the entire arena
  for y = 0, self.height - 1, 44 do
      for x = 0, self.width - 1, 44 do
        local angle = self.tileRotations[y .. "_" .. x] or 0
        love.graphics.draw(
            self.tileset,
            grass,
            x + 22, y + 22,
            angle,
            2.75, 2.75,
            8,8
        )
      end
  end

  love.graphics.setColor(1, 1, 1, 1)
end

return Map
