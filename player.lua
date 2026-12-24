
local Player = {}
Player.__index = Player

local SPEED = 220

function Player.new(x, y)
    local self = setmetatable({}, Player)

    self.x = x
    self.y = y

    self.w = 24
    self.h = 30

    self.speed = SPEED
    self.facing = "down"

    self.health = 100
    self.maxHealth = 100

    return self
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
