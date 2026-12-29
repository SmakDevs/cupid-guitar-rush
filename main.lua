-- Score
local score = 0
local feedback = ""
local feedbackTimer = 0
-- Beat System
local BPM = 80
local beatInterval = 60/BPM
local beatTimer = 0
-- Arrows & Keys
local arrows = {}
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
  -- Score
  love.graphics.setColor(1,1,1)
  love.graphics.print("SCORE:" .. score,20,20)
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
  for i, arrow in ipairs(arrows) do
    drawArrow(
      arrow.x,
      arrow.y,
      lanes[arrow.lane].direction,
      lanes[arrow.lane].color
    )
  end
  -- Feedback
  love.graphics.setColor(1,1,1)
  love.graphics.printf(feedback,200,420,460,"center")
  love.graphics.print("SCORE:" .. score,20,20)
end

function love.update(dt) ---------------------------------------
  -- Arrows
  beatTimer = beatTimer + dt
  if beatTimer >= beatInterval then
    beatTimer = beatTimer - beatInterval
    spawnArrow()
  end
  for i = #arrows,1,-1 do
    local arrow = arrows[i]
    arrow.y = arrow.y + arrow.speed * dt
    if arrow.y > 520 then
      feedback = "MISS!"
      feedbackTimer = 0.5
      table.remove(arrows,i)
    end
  end
  -- FeedBack
  if feedbackTimer > 0 then
    feedbackTimer = feedbackTimer - dt
  else
    feedback = ""
  end
end

function spawnArrow() --------------------------------------------
  local lane = love.math.random(1,4)
  table.insert(arrows,{
      x = lanes[lane].x,
      y = -50,
      speed = 150,
      lane = lane
  })
end

function drawArrow(x, y, direction, color) -----------------------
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

function love.keypressed(key) -------------------------------------
  for i = #arrows,1,-1 do
    local arrow = arrows[i]
    local lane = lanes[arrow.lane]
    if key == lane.key then
      local distance = math.abs(arrow.y-480)
      if distance <= 15 then
        score = score + 100
        feedback = "PERFECT!"
      elseif distance <= 35 then
        score = score + 50
        feedback = "GOOD!"
      else
        feedback = "TOO EARLY!"
        break
      end
      feedbackTimer = 0.5
      table.remove(arrows,i)
      break
    end
  end
end
