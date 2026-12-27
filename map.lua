local Map = {}
Map.__index = Map

local WORLD_WIDTH = 2600
local WORLD_HEIGHT = 1900

local WORLD_SEED = 200938

local PROP_DEFS = {
    -- Single Trees (32x32)
  {x = 0,   y = 0,   w = 32, h = 32, scale = 5}, -- Round green tree
  {x = 32,  y = 0,   w = 32, h = 32, scale = 5}, -- Pine tree
  {x = 96,  y = 0,   w = 32, h = 32, scale = 3}, -- Rooted/swamp green tree
  {x = 96,  y = 128, w = 32, h = 32, scale = 4}, -- Medium round tree
  
  -- Tree Clusters (64x48)
  {x = 64,  y = 32,  w = 64, h = 48, scale = 2}, -- Round green tree cluster
  
  -- Tall & Large Trees
  {x = 48,  y = 288, w = 48, h = 48, scale = 7}, -- Large green tree (bottom row)
  
  -- Bushes & Grass Tufts (16x16)
  {x = 48,  y = 160, w = 16, h = 16, scale = 1.5}, -- Grass tuft 1
  {x = 64,  y = 160, w = 16, h = 16, scale = 2},-- Tall grass 1
}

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

function Map.new(tileset, props, seed)
  assert(tileset, "Grass tileset was not loaded!")
  assert(props, "Nature props spritesheet was not loaded!")

  local self = setmetatable({}, Map)

  self.tileset = tileset
  self.propSheet = props

  self.random = makeRandom(seed or WORLD_SEED)

  self.width = WORLD_WIDTH
  self.height = WORLD_HEIGHT

  self.solids = {}
  self.tileRotations = {}
  self.placedProps = {}
  self.propQuads = {}

  self.spawn = {
      x = WORLD_WIDTH / 2,
      y = WORLD_HEIGHT / 2
  }

  -- Create all sprite quads
  for i, def in ipairs(PROP_DEFS) do
      self.propQuads[i] = love.graphics.newQuad(
          def.x,
          def.y,
          def.w,
          def.h,
          self.propSheet:getDimensions()
      )
  end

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

  -- Arena perimeter
  self:addSolid(0, 0, self.width, WALL_SIZE)
  self:addSolid(0, self.height - WALL_SIZE, self.width, WALL_SIZE)
  self:addSolid(0, 0, WALL_SIZE, self.height)
  self:addSolid(self.width - WALL_SIZE, 0, WALL_SIZE, self.height)

  -- Fixed grass rotations
  for y = 0, self.height - 1, 44 do
      for x = 0, self.width - 1, 44 do
          self.tileRotations[y .. "_" .. x] =
              random(0, 3) * math.pi / 2
      end
  end

  -- Clear starting area
  local spawnClear = {
      x = self.spawn.x - 220,
      y = self.spawn.y - 220,
      w = 440,
      h = 440
  }

  -- Scatter green vegetation
  local targetCount = 150
  local attempts = 0

  while #self.placedProps < targetCount and attempts < 4000 do
      attempts = attempts + 1

      local index = random(1, #PROP_DEFS)
      local def = PROP_DEFS[index]

      local scale = def.scale
      local w = def.w * scale
      local h = def.h * scale

      local candidate = {
          x = random(WALL_SIZE, self.width - WALL_SIZE - w),
          y = random(WALL_SIZE, self.height - WALL_SIZE - h),
          w = w,
          h = h
      }

      local blocked = overlaps(candidate, spawnClear, 20)

      -- Prevent excessive overlapping
      if not blocked then
          for _, other in ipairs(self.placedProps) do
              if overlaps(candidate, other, 65) then
                  blocked = true
                  break
              end
          end
      end

      if not blocked then
          self.placedProps[#self.placedProps + 1] = {
              x = candidate.x,
              y = candidate.y,
              w = w,
              h = h,
              index = index,
              scale = scale
          }
      end
  end

  -- Depth order
  table.sort(self.placedProps, function(a, b)
      return a.y < b.y
  end)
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
  -- Base grass
  love.graphics.setColor(0.65, 0.75, 0.22, 1)

  love.graphics.rectangle(
      "fill",
      0, 0,
      self.width,
      self.height
  )

  -- Grass texture
  local grass = love.graphics.newQuad(
      12, 60,
      16, 16,
      self.tileset:getDimensions()
  )

  love.graphics.setColor(1, 1, 1, 1)

  for y = 0, self.height - 1, 44 do
      for x = 0, self.width - 1, 44 do
          local angle = self.tileRotations[y .. "_" .. x] or 0

          love.graphics.draw(
              self.tileset,
              grass,
              x + 22,
              y + 22,
              angle,
              2.75,
              2.75,
              8,
              8
          )
      end
  end

  -- Green vegetation
  love.graphics.setColor(1, 1, 1, 1)

  for _, prop in ipairs(self.placedProps) do
      love.graphics.draw(
          self.propSheet,
          self.propQuads[prop.index],
          prop.x,
          prop.y,
          0,
          prop.scale,
          prop.scale
      )
  end

  love.graphics.setColor(1, 1, 1, 1)
end

return Map
