-- Arrows & Keys
local arrow = {
  x = 250,
  y = -50,
  speed = 250,
  size = 40,
  lane = 1
}
-- Lanes
local lanes = {
  {key = "a", x = 250, direction = "left", color = {1,0.2,0.2}},
  {key = "s", x = 350, direction = "down", color = {0.2,1,0.2}},
  {key = "w", x = 450, direction = "up", color = {0.2,0.5,1}},
  {key = "d", x = 550, direction = "right", color = {1,0.8,0.2}}
}

function love.load() ----------------------------------------
  love.window.setMode(800, 600)
  -- Spawn Arrow
  spawnArrow()
end

function love.draw() ----------------------------------------------
  -- Lanes Draw
  for i, lane in ipairs(lanes) do
    love.graphics.setColor(lane.color)
    love.graphics.rectangle("line",lane.x,0,60,600)
    love.graphics.printf(
      lane.key:upper(),
      lane.x,
      520,
      60,
      "center"
    )
  end
  love.graphics.setColor(1,1,1)
  love.graphics.line(200,480,660,480)
  -- Arrows
  drawArrow(
    arrow.x,
    arrow.y,
    lanes[arrow.lane].direction,
    lanes[arrow.lane].color
  )
end

function love.update(dt) ---------------------------------------
  arrow.y = arrow.y + arrow.speed * dt
  if arrow.y > 600 then
    spawnArrow()
  end
end

function spawnArrow() --------------------------------------------
  arrow.lane = love.math.random(1,4)
  arrow.x = lanes[arrow.lane].x
  arrow.y = -50
end
function drawArrow(x, y, direction, color)
  -- Arrow Rotation
  love.graphics.setColor(color)
  love.graphics.push()
  love.graphics.translate(x + 30,y + 20)
  if direction == "left" then
    love.graphics.rotate(-math.pi/2)
  elseif direction == "down" then
    love.graphics.rotate(math.pi)
  elseif direction == "right" then
    love.graphics.rotate(math.pi/2)
  end
  -- Arrow HEAD
  love.graphics.polygon("fill",
    0, -22,
    -18, 0,
    -8, 0,
    -8, 20,
    8, 20,
    8, 0,
    18, 0
  )
  love.graphics.pop()
end
