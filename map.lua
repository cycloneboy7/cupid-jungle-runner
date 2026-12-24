
local Map = {}
Map.__index = Map

local WORLD_WIDTH = 2600
local WORLD_HEIGHT = 1900

local WALL_SIZE = 64
local OBSTACLE_SIZE = 80

-- Atlas regions from the 768 x 368 jungle tileset.
local ATLAS = {
    largeFrame = {64, 32, 80, 80},
    smallFrame = {64, 128, 48, 48},
    longWall = {16, 224, 160, 32}
}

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

function Map.new(tileset, seed)
    local self = setmetatable({}, Map)

    self.tileset = tileset
    self.random = makeRandom(seed)

    self.width = WORLD_WIDTH
    self.height = WORLD_HEIGHT

    self.solids = {}
    self.obstacles = {}
    self.decorations = {}

    self.spawn = {
        x = WORLD_WIDTH / 2,
        y = WORLD_HEIGHT / 2
    }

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

    -- Random vegetation structures.
    local attempts = 0
    local targetCount = 30

    while #self.obstacles < targetCount and attempts < 300 do
        attempts = attempts + 1

        local x = random(WALL_SIZE + 100, self.width - WALL_SIZE - 180)
        local y = random(WALL_SIZE + 100, self.height - WALL_SIZE - 180)

        local size = random(64, 112)

        local candidate = {
            x = x,
            y = y,
            w = size,
            h = size
        }

        -- Keep the central starting clearing open.
        local centerArea = {
            x = self.width / 2 - 230,
            y = self.height / 2 - 230,
            w = 460,
            h = 460
        }

        if not overlaps(candidate, centerArea, 35) then

            local blocked = false

            -- Keep some space between structures.
            for _, other in ipairs(self.obstacles) do
                if overlaps(candidate, other, 90) then
                    blocked = true
                    break
                end
            end

            if not blocked then
                self.obstacles[#self.obstacles + 1] = candidate

                self:addSolid(
                    candidate.x + 12,
                    candidate.y + 12,
                    candidate.w - 24,
                    candidate.h - 24
                )
            end
        end
    end

    -- Decorative vegetation around the arena.
    for i = 1, 65 do
        self.decorations[#self.decorations + 1] = {
            x = random(80, self.width - 100),
            y = random(80, self.height - 100),
            size = random(20, 45)
        }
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
    love.graphics.setColor(0.08, 0.15, 0.13)
    love.graphics.rectangle(
        "fill",
        0, 0,
        self.width,
        self.height
    )

    -- Subtle ground variation.
    love.graphics.setColor(0.10, 0.19, 0.15)

    for _, d in ipairs(self.decorations) do
        love.graphics.circle(
            "fill",
            d.x,
            d.y,
            d.size
        )
    end

    -- Draw large vegetation structures.
    love.graphics.setColor(1, 1, 1, 1)

    local q = ATLAS.largeFrame

    local frame = love.graphics.newQuad(
        q[1], q[2], q[3], q[4],
        self.tileset:getDimensions()
    )

    for _, obstacle in ipairs(self.obstacles) do
        local scaleX = obstacle.w / q[3]
        local scaleY = obstacle.h / q[4]

        love.graphics.draw(
            self.tileset,
            frame,
            obstacle.x,
            obstacle.y,
            0,
            scaleX,
            scaleY
        )
    end

    -- Arena boundary.
    local wall = ATLAS.longWall

    local wallQuad = love.graphics.newQuad(
        wall[1], wall[2], wall[3], wall[4],
        self.tileset:getDimensions()
    )

    local wallScale = WALL_SIZE / wall[4]

    for x = 0, self.width - 1, wall[3] do
        love.graphics.draw(
            self.tileset,
            wallQuad,
            x,
            0
        )

        love.graphics.draw(
            self.tileset,
            wallQuad,
            x,
            self.height - WALL_SIZE
        )
    end

    love.graphics.setColor(1, 1, 1, 1)
end

return Map