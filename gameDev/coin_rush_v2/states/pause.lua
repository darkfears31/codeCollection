local util = require("util")
local Button = require("Button")
local play = require("states.play")

local M = {}
local buttons

function M.enter()
	local W = love.graphics.getWidth()
	local bw, bh = 340, 64
	local x = W / 2 - bw / 2
	buttons = {
		Button.new("RESUME", x, 400, bw, bh, function() M.switch("play", "resume") end),
		Button.new("MAIN MENU", x, 484, bw, bh, function()
			play.saveBest()
			M.switch("menu")
		end),
	}
end

function M.update(dt)
	for _, b in ipairs(buttons) do b:update(dt) end
end

function M.draw()
	local W, H = love.graphics.getDimensions()
	play.draw(true)
	love.graphics.setColor(0, 0, 0, 0.6)
	love.graphics.rectangle("fill", 0, 0, W, H)
	util.text("PAUSED", 0, 260, 90, util.colors.accent, "center", W)
	for _, b in ipairs(buttons) do b:draw() end
	util.text("ESC to resume", 0, 580, 20, util.colors.dim, "center", W)
	love.graphics.setColor(1, 1, 1, 1)
end

function M.keypressed(key)
	if key == "escape" then M.switch("play", "resume") end
end

function M.mousepressed(x, y, b)
	for _, btn in ipairs(buttons) do
		if btn:mousepressed(x, y, b) then return end
	end
end

return M
