-- Game State
local gameState = "menu"
local finalScore = 0
-- Leaderboard
local leaderboard = {
  {name = "DEVELOPER", score = 18500},
  {name = "MOSTLIME", score = 16200},
  {name = "TOM", score = 14830},
  {name = "GHOST", score = 10900},
  {name = "MRBEAST", score = 8500}
}
-- Music
local music
local hitSounds = {}
local miss
-- Score
local score = 0
local feedback = ""
local feedbackTimer = 0
-- Beat Chart
local beatChart = {
  1,4,3,2,
  1,3,4,2,
  2,1,3,4,
  4,2,1,3
}
local currentBeat = 1
-- Beat System
local BPM = 80
local beatInterval = 60/BPM
local beatTimer = 0
local lastMusicBeat = 0
local previousMusicTime = 0
-- Arrows & Keys
local arrows = {}
-- Lanes
local lanes = {
  {key = "a", x = 250, direction = "left", color = {1,0.2,0.2}, flash = 0},
  {key = "s", x = 350, direction = "down", color = {0.2,1,0.2}, flash = 0},
  {key = "w", x = 450, direction = "up", color = {0.2,0.5,1}, flash = 0},
  {key = "d", x = 550, direction = "right", color = {1,0.8,0.2}, flash = 0}
}

function love.load() ----------------------------------------
  love.window.setMode(800, 600)
  -- Songs
  music = love.audio.newSource("music/Phonk.mp3", "stream")
  music:setVolume(0.5)
  music:setLooping(false)
  -- HitSOund
  hitSounds[1] = love.audio.newSource("sfx/hit.wav", "static")
  hitSounds[2] = love.audio.newSource("sfx/hit.wav", "static")
  hitSounds[3] = love.audio.newSource("sfx/hit.wav", "static")
  hitSounds[4] = love.audio.newSource("sfx/hit.wav", "static")
  for i = 1,4 do
    hitSounds[i]:setVolume(0.5)
  end
  font = love.graphics.newFont("PressStart2P-Regular.ttf", 50)
  font1 = love.graphics.newFont("PressStart2P-Regular.ttf", 12)
end

function love.draw() ----------------------------------------------
   -- Menu
  if gameState == "menu" then
    love.graphics.setColor(0,0,0)
    love.graphics.rectangle("fill",0,0,800,600)
    love.graphics.setColor(1,1,1)
    love.graphics.setFont(font)
    love.graphics.printf("PHONK RUSH",0,180,800,"center")
    love.graphics.setFont(font1)
    love.graphics.printf("Press Space to Play",0,300,800,"center")
  elseif gameState == "game" then
    -- Score
  love.graphics.setFont(font1)
  love.graphics.setColor(1,1,1)
  love.graphics.print("SCORE:" .. score,20,20)
  -- Lanes Draw
  for i, lane in ipairs(lanes) do
    love.graphics.setColor(lane.color)
    if lane.flash > 0 then
        love.graphics.setColor(lane.color)
        love.graphics.rectangle("fill",lane.x,460,60,40)
      end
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

  elseif gameState == "win" then
    love.graphics.setColor(0,0,0)
    love.graphics.rectangle("fill",0,0,800,600)
    love.graphics.setColor(1,1,1)
    love.graphics.setFont(font)
    love.graphics.printf("SONG COMPLETE!",0,60,800,"center")
    love.graphics.setFont(font1)
    love.graphics.printf("YOUR SCORE: " .. finalScore,0,150,800,"center")
    love.graphics.printf("LEADERBOARD",0,220,800,"center")
    for i, player in ipairs(leaderboard) do
      love.graphics.printf(
        i .. ". " .. player.name .. "    " ..player.score,
        100,
        260 + (i*40),
        600,
        "center"
      )
    end
    love.graphics.printf("Press Space to Return",0,520,800,"center")
  end
end

function love.update(dt) ---------------------------------------
  if gameState == "game" then
    -- Glow Effect Box
    for i, lane in ipairs(lanes) do
      if lane.flash > 0 then
        lane.flash = lane.flash - dt
      end
    end
    -- Score Settings
    if not music:isPlaying() then
      gameState = "win"
      finalScore = score
      return
    end
    -- Arrows and Music Beats
    local musicTime = music:tell("seconds")
    if musicTime < previousMusicTime then
      lastMusicBeat = 0
    end
    previousMusicTime = musicTime
    local currentMusicBeat = math.floor(musicTime / beatInterval)
    if currentMusicBeat > lastMusicBeat then
      for i = lastMusicBeat + 1,currentMusicBeat do
        spawnArrow()
      end
      lastMusicBeat = currentMusicBeat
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
end

function spawnArrow() ----------------------------------------
  local lane = beatChart[currentBeat]
  currentBeat = currentBeat + 1
  if currentBeat > #beatChart then
    currentBeat = 1
  end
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
  -- Play
  if key == "space" and gameState == "menu" then
    gameState = "game"
    music:stop()
    music:play()
    previousMusicTime = 0
    lastMusicBeat = 0
    currentBeat = 1
    arrows = {}
    score = 0
    return
  elseif key == "space" and gameState == "win" then
    gameState = "menu"
    return
  end
  -- Arrow Keys Feedback
  if gameState == "game" then
    for i = #arrows,1,-1 do
      local arrow = arrows[i]
      local lane = lanes[arrow.lane]
      if key == lane.key then
        local distance = math.abs(arrow.y-480)
        if distance <= 15 then
          lane.flash = 0.15
          hitSounds[arrow.lane]:stop()
          hitSounds[arrow.lane]:play()
          score = score + 100
          feedback = "PERFECT!"
        elseif distance <= 35 then
          lane.flash = 0.15
          hitSounds[arrow.lane]:stop()
          hitSounds[arrow.lane]:play()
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
end
