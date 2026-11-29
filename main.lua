---@diagnostic disable: lowercase-global, undefined-global
local time_setting
local clicks
local clicked
local state
local font_sizes
local timer_started
local times = {1, 3, 5, 10, 30, 60}
local selected_time_index = 1
local selected_time = times[selected_time_index]


local function resetGame(new_state)
    time_setting = selected_time
    clicks = 0
    state = new_state or "menu"
    clicked = love.mouse.isDown(1)
    timer_started = false
end 

local function isMousePressed()
    if love.mouse.isDown(1) then
        if not clicked then
            if time_setting > 0 then
                clicks = clicks + 1
                timer_started = true
            end
            clicked = true
        end
    else
        clicked = false
    end
end

function love.load()
    resetGame()
    font_sizes = { medium = 26, large = 40 }
end

function love.update(dt)
    if state == "clicking" then
        local timer_was_started = timer_started
        isMousePressed()
        if timer_was_started and time_setting > 0 then
            time_setting = math.max(0, time_setting - dt)
            local width, height = love.graphics.getDimensions()
            love.mouse.setPosition(width / 2, height / 2) -- Center the mouse cursor so that the player can click without worrying about moving the mouse out of the window
        elseif timer_started and time_setting <= 0 then
            state = "score"
        end
    end
end

local function changeFontSize(font_size)
    local font = love.graphics.newFont(font_size)
    love.graphics.setFont(font)
end

local function drawMenu(width, height)
    love.graphics.rectangle("fill", 100, 250, 200, 50) -- Draw the play button
    love.graphics.rectangle("fill", width - 350, 250, 200, 50) -- Draw the exit button
    changeFontSize(font_sizes.large)
    love.graphics.print("Menu", width / 2.4, 25)
    changeFontSize(font_sizes.medium)
    love.graphics.setColor(0, 0, 0)
    love.graphics.printf("Start Clicking", 100, 260, 200, "center")
    love.graphics.printf("Exit", width - 350, 260, 200, "center")
    love.graphics.setColor(1, 1, 1)
end

local function drawScore(width, height)
    changeFontSize(font_sizes.large)
    love.graphics.printf("Time's Up!", 0, 100, width, "center")
    love.graphics.printf("Total Clicks: " .. clicks, 0, 200, width, "center")
    love.graphics.printf("Click Rate: " .. string.format("%.2f", clicks / selected_time) .. " clicks/sec", 0, 250, width, "center")
    love.graphics.printf("Time Setting: " .. selected_time .. " sec", 0, 300, width, "center")
    love.graphics.rectangle("fill", width / 2 - 100, 400, 200, 50) -- Draw the time_setting change button
    love.graphics.setColor(0, 0, 0)
    love.graphics.printf("Change Time Setting", width / 2 - 100, 402, 200, "center")
    love.graphics.setColor(1, 1, 1)
    changeFontSize(font_sizes.medium)
    love.graphics.printf("Press 'R' to Restart", 0, 500, width, "center")
end

local function drawClicking(width, height)
    changeFontSize(font_sizes.medium)
    love.graphics.printf("Time Remaining: " .. string.format("%.2f", time_setting), 0, 10, width, "center")
    love.graphics.printf("Clicks: " .. clicks, 0, height / 2, width, "center")
    if not timer_started then
        love.graphics.printf("Click to start!", 0, height / 2 + 50, width, "center")
    end
end

function love.draw()
    local width, height = love.graphics.getDimensions()
    if state == "clicking" then
        drawClicking(width, height)
    elseif state == "score" then
        drawScore(width, height)
    else
        drawMenu(width, height)
    end
end

function love.mousepressed(x, y, button)
    if state == "score" and button == 1 then
        local width = love.graphics.getWidth()
        if x >= width / 2 - 100 and x <= width / 2 + 100 and y >= 400 and y <= 450 then
            selected_time_index = (selected_time_index % #times) + 1
            selected_time = times[selected_time_index]
        end
    elseif state == "menu" and button == 1 then
        if x >= 100 and x <= 300 and y >= 250 and y <= 300 then
            resetGame("clicking")
        elseif x >= love.graphics.getWidth() - 350 and x <= love.graphics.getWidth() - 150 and y >= 250 and y <= 300 then
            love.event.quit()
        end
    end
end

function love.keypressed(key)
    if key == "r" and state == "score" then
        resetGame()
    end
end