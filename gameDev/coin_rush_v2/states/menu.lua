local util = require("util")
local Audio = require("Audio")
local Button = require("Button")
local Coin = require("Coin")
local PowerUp = require("PowerUp")
local Enemy = require("Enemy")

local M = {}
local buttons, backButton, showHelp, clock, coins

local function build()
	local W, H = love.graphics.getDimensions()
	local bw, bh = 340, 64
	local x = W / 2 - bw / 2
	buttons = {
		Button.new("PLAY", x, 430, bw, bh, function() M.switch("play") end),
		Button.new("HOW TO PLAY", x, 514, bw, bh, function() showHelp = true end),
		Button.new("QUIT", x, 598, bw, bh, function() love.event.quit() end),
	}
	backButton = Button.new("BACK", x, H - 110, bw, bh, function() showHelp = false end)
end

function M.enter()
	util.loadHighScore()
	Audio.playMusic()
	showHelp = false
	clock = 0
	build()
	local W, H = love.graphics.getDimensions()
	coins = {}
	for i = 1, 12 do
		local c = Coin.new(love.math.random(W), love.math.random(H))
		c.drift = 20 + love.math.random() * 40
		coins[i] = c
	end
end

local function active()
	return showHelp and {backButton} or buttons
end

function M.update(dt)
	clock = clock + dt
	local W, H = love.graphics.getDimensions()
	for _, c in ipairs(coins) do
		c:update(dt)
		c.y = c.y - c.drift * dt
		if c.y < -20 then c.y, c.x = H + 20, love.math.random(W) end
	end
	for _, b in ipairs(active()) do b:update(dt) end
end

local function drawHelp(W, H)
	love.graphics.setColor(0.08, 0.1, 0.16, 0.93)
	love.graphics.rectangle("fill", W / 2 - 440, 50, 880, H - 190, 16, 16)
	love.graphics.setColor(1, 0.82, 0.15, 0.6)
	love.graphics.setLineWidth(3)
	love.graphics.rectangle("line", W / 2 - 440, 50, 880, H - 190, 16, 16)
	love.graphics.setLineWidth(1)
	local c = util.colors
	local x, w = W / 2 - 400, 800
	util.text("HOW TO PLAY", 0, 66, 44, c.accent, "center", W)
	util.text("Move: W A S D      Dash: SPACE or SHIFT      Pause: ESC      Mute: M", x, 130, 22, c.text, "center", w)
	util.text("Dashing uses stamina and you cannot be hurt while dashing.", x, 164, 20, c.dim, "center", w)
	util.text("Collect coins (10 points). Grab them fast to build a combo up to x5.", x, 206, 22, c.text, "center", w)
	util.text("You have 3 hearts. A new wave starts every 20 seconds and makes the swarm faster.", x, 240, 20, c.dim, "center", w)

	util.text("ENEMIES", x, 296, 26, c.accent, "left", w)
	local rows = {
		{"chaser", "hunts you down in a straight line"},
		{"ambusher", "predicts where you are running to"},
		{"guard", "protects nearby coins and attacks when you get close"},
	}
	for i, r in ipairs(rows) do
		local def = Enemy.types[r[1]]
		local y = 338 + (i - 1) * 40
		love.graphics.setColor(def.ring)
		love.graphics.circle("fill", x + 14, y + 14, 10)
		util.text(def.name, x + 40, y, 22, def.ring, "left", 200)
		util.text(r[2], x + 190, y, 20, c.text, "left", 600)
	end
	util.text("! means an enemy spotted you,  ? means it is searching. Hide behind rocks to break line of sight.",
		x, 462, 19, c.dim, "left", w)

	util.text("POWER-UPS", x, 512, 26, c.accent, "left", w)
	local ups = {
		{"shield", "blocks all damage for a few seconds"},
		{"freeze", "freezes every enemy in place"},
		{"magnet", "pulls nearby coins toward you"},
	}
	for i, u in ipairs(ups) do
		local info = PowerUp.info[u[1]]
		local y = 554 + (i - 1) * 40
		love.graphics.setColor(info.color)
		PowerUp.drawIcon(u[1], x + 14, y + 14, 10)
		util.text(info.name, x + 40, y, 22, info.color, "left", 200)
		util.text(u[2], x + 190, y, 20, c.text, "left", 600)
	end
end

function M.draw()
	local W, H = love.graphics.getDimensions()
	love.graphics.setColor(util.colors.bg)
	love.graphics.rectangle("fill", 0, 0, W, H)
	love.graphics.setColor(1, 1, 1, 0.04)
	local off = (clock * 20) % 60
	for x = 0, W, 60 do love.graphics.line(x, 0, x, H) end
	for y = -60, H, 60 do love.graphics.line(0, y + off, W, y + off) end
	for _, c in ipairs(coins) do c:draw() end

	if showHelp then
		drawHelp(W, H)
	else
		local pulse = 1 + 0.03 * math.sin(clock * 3)
		love.graphics.push()
		love.graphics.translate(W / 2, 200)
		love.graphics.scale(pulse, pulse)
		util.text("COIN RUSH", -W / 2, -62, 110, util.colors.accent, "center", W)
		love.graphics.pop()
		local a = 0.75 + 0.25 * math.sin(clock * 4)
		util.text("SURVIVE THE SWARM", 0, 280, 42, {1, 0.35, 0.35, a}, "center", W)
		util.text("BEST SCORE: " .. util.highScore, 0, 350, 28, util.colors.text, "center", W)
	end
	for _, b in ipairs(active()) do b:draw() end
	love.graphics.setColor(1, 1, 1, 1)
end

function M.keypressed(key)
	if key == "escape" and showHelp then
		showHelp = false
	elseif (key == "return" or key == "space") and not showHelp then
		M.switch("play")
	end
end

function M.mousepressed(x, y, b)
	for _, btn in ipairs(active()) do
		if btn:mousepressed(x, y, b) then return end
	end
end

return M
