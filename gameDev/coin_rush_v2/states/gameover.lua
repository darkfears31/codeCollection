local util = require("util")
local Audio = require("Audio")
local Button = require("Button")
local play = require("states.play")

local M = {}
local buttons, result, shown, clock

function M.enter()
	result = play.result
	shown, clock = 0, 0
	local W = love.graphics.getWidth()
	local bw, bh = 340, 64
	local x = W / 2 - bw / 2
	buttons = {
		Button.new("PLAY AGAIN", x, 560, bw, bh, function() M.switch("play") end),
		Button.new("MAIN MENU", x, 644, bw, bh, function() M.switch("menu") end),
	}
	Audio.play("gameover")
end

function M.update(dt)
	clock = clock + dt
	shown = shown + (result.score - shown) * math.min(1, dt * 3)
	if result.score - shown < 1 then shown = result.score end
	for _, b in ipairs(buttons) do b:update(dt) end
end

function M.draw()
	local W, H = love.graphics.getDimensions()
	local c = util.colors
	play.draw(true)
	love.graphics.setColor(0, 0, 0, 0.72)
	love.graphics.rectangle("fill", 0, 0, W, H)
	util.text("GAME OVER", 0, 130, 96, c.danger, "center", W)
	util.text("SCORE  " .. math.floor(shown + 0.5), 0, 260, 56, c.text, "center", W)
	if result.newBest then
		local a = 0.7 + 0.3 * math.sin(clock * 8)
		util.text("NEW HIGH SCORE!", 0, 340, 40, {1, 0.82, 0.15, a}, "center", W)
	else
		util.text("BEST  " .. util.highScore, 0, 345, 32, c.dim, "center", W)
	end
	local t = math.floor(result.time)
	util.text(string.format("Wave %d   |   Coins %d   |   Time %d:%02d", result.wave, result.coins, math.floor(t / 60), t % 60),
		0, 420, 26, c.text, "center", W)
	for _, b in ipairs(buttons) do b:draw() end
	love.graphics.setColor(1, 1, 1, 1)
end

function M.keypressed(key)
	if key == "return" or key == "space" then
		M.switch("play")
	elseif key == "escape" then
		M.switch("menu")
	end
end

function M.mousepressed(x, y, b)
	for _, btn in ipairs(buttons) do
		if btn:mousepressed(x, y, b) then return end
	end
end

return M
