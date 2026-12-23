local Player = require("player")
local tileset
local TILE = 32
local MAP = {
  "                                                  ",
  "                                                  ",
  "                                                  ",
  "                                                  ",
  "                                                  ",
  "                                                  ",
  "                                     o o          ",
  "                     o o             ####         ",
  "                     ####                         ",
  "                                o o               ",
  "     o o        o o             ####              ",
  "     ####       ####                              ",
  "            ooo            o o             ##     ",
  "   P                                           G  ",
  "############   #####^^####    ####################",
  "##########################    ####################",
  "############^^^###########^^^^####################",
  "##################################################",
}

local player, solids, spikes, coins, goal
local spawnX, spawnY
local collected, deaths, timer, won
local font, bigFont
local camX = 0
local levelW, levelH

local function loadTextures()

  tileset = love.graphics.newImage("jungle tileset.png")
  tileset:setFilter("nearest", "nearest")

  grassTile = love.graphics.newQuad(16,208,32,48,tileset:getDimensions())
  dirtTile = love.graphics.newQuad(304,208,32,32, tileset: getDimensions())
end

local function loadLevel()
  solids, spikes, coins = {}, {}, {}
  for row, line in ipairs(MAP) do
    for col = 1, #line do
      local c = line:sub(col, col)
      local x, y = (col - 1) * TILE, (row - 1) * TILE
      if c == "#" then
        solids[#solids + 1] = { x = x, y = y, w = TILE, h = TILE }
      elseif c == "^" then
        spikes[#spikes + 1] = { x = x + 4, y = y + TILE / 2, w = TILE - 8, h = TILE / 2 }
      elseif c == "o" then
        coins[#coins + 1] = { x = x + TILE / 2, y = y + TILE / 2, phase = love.math.random() * 6, taken = false }
      elseif c == "P" then
        spawnX, spawnY = x + 5, y + 2
      elseif c == "G" then
        goal = { x = x + 8, y = y - TILE, w = TILE - 8, h = TILE * 2 }
      end
    end
  end
  levelW, levelH = #MAP[1] * TILE, #MAP * TILE
end

local function restart()
  loadLevel()
  player = Player.new(spawnX, spawnY)
  collected, deaths, timer, won = 0, 0, 0, false
end

function love.load()
  love.graphics.setBackgroundColor(0.09, 0.09, 0.14)

  loadTextures()
  tileset = love.graphics.newImage("jungle tileset.png")
  tileset:setFilter("nearest", "nearest")
  font = love.graphics.newFont(16)
  bigFont = love.graphics.newFont(42)
  restart()
end

function love.keypressed(key)
  if key == "up" or key == "w" or key == "space" then player:jump() end
  if key == "r" then restart() end
  if key == "escape" then love.event.quit() end
end

function love.update(dt)
  dt = math.min(dt, 1 / 30) -- avoid tunnelling after a hitch
  if won then return end
  timer = timer + dt
  player:update(dt, solids)

  for _, c in ipairs(coins) do
    if not c.taken and Player.overlaps(player, { x = c.x - 10, y = c.y - 10, w = 20, h = 20 }) then
      c.taken = true
      collected = collected + 1
    end
  end

  local dead = player.y > levelH
  for _, s in ipairs(spikes) do
    if Player.overlaps(player, s) then dead = true end
  end
  if dead then
    deaths = deaths + 1
    player = Player.new(spawnX, spawnY)
  end

  if Player.overlaps(player, goal) then won = true end

  -- Smooth camera that follows the player.
  local w = love.graphics.getWidth()
  local target = math.max(0, math.min(levelW - w, player.x - w / 2))
  camX = camX + (target - camX) * math.min(1, dt * 6)
end

local function drawBackground(w, h)
  -- deep jungle sky
  love.graphics.setColor(0.035, 0.13, 0.12)
  love.graphics.rectangle("fill", 0, 0, w,h)
  
  -- hills
  for layer = 1, 3 do
    local speed = layer * 0.18
    local base = h - 100 + layer * 35

    if layer == 1 then
      love.graphics.setColor(0.08, 0.22, 0.17)
    elseif layer == 2 then
      love.graphics.setColor(0.06, 0.17, 0.13)
    else 
      love.graphics.setColor(0.04, 0.12, 0.10)
    end
    local function height(x)
      local wx = x + camX * speed
      return base - math.sin(wx * 0.004 * layer) * 50 - math.sin(wx * 0.011) * 20
    end

    for x = 0, w, 16 do
      love.graphics.polygon("fill", x , height(x), x + 16, height(x+16), x+16, h, x, h)
    end
  end
end

--drawing Jungle Platforms

local function drawPlatforms()
  for _, s in ipairs(solids) do
    local hasSoildAbove = false

    for _, other in ipairs(solids) do
      if other.x == s.x and other.y == s.y - TILE then
        hasSoildAbove = true
        break
      end
    end
    love.graphics.setColor(1,1,1)
    if hasSoildAbove then
      love.graphics.draw(tileset,dirtTile, s.x, s.y)
    else
      love.graphics.draw(tileset, grassTile, s.x, s.y, 0,1,2/3)
    end
  end
end

local function drawSpikes()
  love.graphics.setColor(0.65,0.85,0.55)
  for  _, s in ipairs(spikes) do
    for i = 1, 2 do
      local x = s.x + i * s.w / 3
      love.graphics.polygon("fill", x, s.y + s.h, x + s.w / 6, s.y, x + s.w / 3, s.y + s.h)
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
