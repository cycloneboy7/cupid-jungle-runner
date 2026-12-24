
local Player = require("player")

local TILE = 32
local tileset
local grassTile, dirtTile
local backgrounds = {}



local MAP = {
    "######   ####   ####      ######################################################",
    "######   ####   ####      ######################################################",
    "######          ####      ######################################################",
    "######          ####      #######################     ##########################",
    "                          ###                 ###     ##########################",
    "                          ###                 ###              ###############  ",
    "                          ###                 ###              ###         ###  ",
    "                          #######################              ###  #####  ###  ",
    "                          ### #####       ####    #####        ###  ###  #####  ",
    "                              #####       ####    #####        ###  ###  #####  ",
    "        ######                                                 ###  ###  #####  ",
    "                   ######                               #####  ###  ###         ",
    "                                                                                ",
    "  P                                                                          G  ",
    "################################################################################",
    "################################################################################",
    "################################################################################",
    "################################################################################",
}



local player
local solids, spikes, goal
local spawnX, spawnY

local camX = 0
local levelW, levelH
local won = false

local function loadTextures()
    tileset = love.graphics.newImage("jungle tileset.png")
    tileset:setFilter("nearest", "nearest")

    grassTile = love.graphics.newQuad(16, 208, 32, 48, tileset:getDimensions())
    dirtTile = love.graphics.newQuad(304, 208, 32, 32, tileset:getDimensions())
end

local function loadBackgrounds()
    for i = 1, 5 do
        backgrounds[i] = love.graphics.newImage("parallax background/plx-" .. i .. ".png")
        backgrounds[i]:setFilter("nearest", "nearest")
    end
end

local function loadLevel()
    solids = {}
    spikes = {}
    goal = nil

    for row, line in ipairs(MAP) do
        for col = 1, #line do
            local c = line:sub(col, col)

            local x = (col - 1) * TILE
            local y = (row - 1) * TILE

            if c == "#" then
                solids[#solids + 1] = {
                    x = x, y = y, w = TILE, h = TILE
                }

            elseif c == "^" then
                spikes[#spikes + 1] = {
                    x = x + 4,
                    y = y + TILE / 2,
                    w = TILE - 8,
                    h = TILE / 2
                }

            elseif c == "P" then
                spawnX = x + 5
                spawnY = y + 2

            elseif c == "G" then
                goal = {
                    x = x + 8,
                    y = y - TILE,
                    w = TILE - 8,
                    h = TILE * 2
                }
            end
        end
    end

    levelW = #MAP[1] * TILE
    levelH = #MAP * TILE
end

local function restart()
    loadLevel()
    player = Player.new(spawnX, spawnY)

    camX = 0
    won = false
end

function love.load()
    love.graphics.setBackgroundColor(0.09, 0.09, 0.14)

    loadTextures()
    loadBackgrounds()
    restart()
end

function love.keypressed(key)
    if key == "up" or key == "w" or key == "space" then
        player:jump()
    end

    if key == "r" then
        restart()
    end

    if key == "escape" then
        love.event.quit()
    end
end

function love.update(dt)
    dt = math.min(dt, 1 / 30)

    if won then return end

    player:update(dt, solids)

    -- Check whether the player has fallen or touched spikes.
    local dead = player.y > levelH

    for _, s in ipairs(spikes) do
        if Player.overlaps(player, s) then
            dead = true
            break
        end
    end

    if dead then
        player = Player.new(spawnX, spawnY)
    end

    -- Check goal.
    if Player.overlaps(player, goal) then
        won = true
    end

    -- Camera follows player.
    local w = love.graphics.getWidth()

    local target = math.max(
        0,
        math.min(levelW - w, player.x - w / 2)
    )

    camX = camX + (target - camX) * math.min(1, dt * 6)
end

local function drawBackground(w, h)
    local speeds = {
        0.00,
        0.08,
        0.16,
        0.30,
        0.48
    }

    for i = 1, 5 do
        local img = backgrounds[i]

        local scale = h / img:getHeight()
        local bgWidth = img:getWidth() * scale

        local offset = -(camX * speeds[i]) % bgWidth

        love.graphics.setColor(1, 1, 1, 1)

        for x = offset - bgWidth, w + bgWidth, bgWidth do
            love.graphics.draw(img, x, 0, 0, scale, scale)
        end
    end
end

local function drawPlatforms()
    for _, s in ipairs(solids) do
        local hasSolidAbove = false

        for _, other in ipairs(solids) do
            if other.x == s.x and other.y == s.y - TILE then
                hasSolidAbove = true
                break
            end
        end

        love.graphics.setColor(1, 1, 1, 1)

        if hasSolidAbove then
            love.graphics.draw(tileset, dirtTile, s.x, s.y)
        else
            love.graphics.draw(
                tileset, grassTile,
                s.x, s.y, 0, 1, 2 / 3
            )
        end
    end
end

local function drawSpikes()
    love.graphics.setColor(0.65, 0.85, 0.55)

    for _, s in ipairs(spikes) do
        for i = 1, 2 do
            local x = s.x + i * s.w / 3

            love.graphics.polygon(
                "fill",
                x, s.y + s.h,
                x + s.w / 6, s.y,
                x + s.w / 3, s.y + s.h
            )
        end
    end
end

function love.draw()
    local w, h = love.graphics.getDimensions()

    drawBackground(w, h)

    love.graphics.push()
    love.graphics.translate(-math.floor(camX), h - levelH)

    drawPlatforms()
    drawSpikes()
    player:draw()

    love.graphics.pop()
end
