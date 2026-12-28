local Player = require("player")
local Map = require("map")
local Camera = require("camera")
local Enemy = require("enemy")

local tileset
local props
local world
local player
local solids
local backgrounds = {}
local camera
local enemies = {}


local function loadTextures()
  tileset = love.graphics.newImage("assets/TilesetField.png")
  props = love.graphics.newImage("assets/TilesetNature.png")
  
  tileset:setFilter("nearest", "nearest")
  props:setFilter("nearest", "nearest")
end

local function restart()
  solids = world:getSolids()
  local spawn = world:getSpawn()
  player = Player.new(spawn.x, spawn.y)

  camera:update(1, player)

  enemies = {}

  table.insert(
    enemies,
    Enemy.new(spawn.x + 100, spawn.y + 100)
  )
end

function love.load()
  love.graphics.setBackgroundColor(0.09, 0.09, 0.14)
  loadTextures()
  world = Map.new(tileset, props)

  camera = Camera.new(world:getWidth(), world:getHeight())
  restart()
end

function love.update(dt)
  dt = math.min(dt, 1 / 30)

  player:update(dt, solids)

  for _,enemy in ipairs(enemies) do
    enemy:update(dt, player)
  end
  
  camera:update(dt, player)
end

function love.draw()
  camera:attach()
  world:draw()

  for _, enemy in ipairs(enemies) do
    enemy:draw()
  end
  player:draw()
  camera:detach()
end

function love.keypressed(key)
    if key == "r" then
        restart()
    end
    if key == "escape" then
        love.event.quit()
    end

  if player then
    player:keypressed(key)
  end
end