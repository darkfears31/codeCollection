local util = require("util")
local PowerUp = require("PowerUp")
local Player = require("Player")

local Hud = {}
Hud.__index = Hud

function Hud.new(game, player)
	return setmetatable({
		game = game, player = player,
		shown = 0, scorePop = 0, lastScore = 0,
		flash = 0, lifeShake = 0,
		banner = nil, bannerAge = 0, clock = 0,
	}, Hud)
end

function Hud:onDamage()
	self.flash = 1
	self.lifeShake = 0.5
end

function Hud:announceWave(n, subtitle)
	self.banner = {title = "WAVE " .. n, sub = subtitle}
	self.bannerAge = 0
end

function Hud:update(dt)
	local g = self.game
	self.clock = self.clock + dt
	if g.score ~= self.lastScore then
		self.scorePop = 1
		self.lastScore = g.score
	end
	self.scorePop = math.max(0, self.scorePop - dt * 3)
	self.shown = self.shown + (g.score - self.shown) * math.min(1, dt * 12)
	if math.abs(g.score - self.shown) < 1 then self.shown = g.score end
	self.flash = math.max(0, self.flash - dt * 2.2)
	self.lifeShake = math.max(0, self.lifeShake - dt)
	if self.banner then
		self.bannerAge = self.bannerAge + dt
		if self.bannerAge > 2.8 then self.banner = nil end
	end
end

local function heart(cx, cy, s, filled, alpha)
	if filled then
		love.graphics.setColor(1, 0.25, 0.35, alpha)
	else
		love.graphics.setColor(0.3, 0.3, 0.4, alpha * 0.8)
	end
	love.graphics.circle("fill", cx - s * 0.5, cy - s * 0.2, s * 0.55)
	love.graphics.circle("fill", cx + s * 0.5, cy - s * 0.2, s * 0.55)
	love.graphics.polygon("fill", cx - s * 1.03, cy - s * 0.02, cx + s * 1.03, cy - s * 0.02, cx, cy + s * 1.1)
end

local function bar(x, y, w, h, frac, color, back)
	love.graphics.setColor(back or {0.12, 0.14, 0.2, 0.9})
	love.graphics.rectangle("fill", x, y, w, h, 5, 5)
	if frac > 0 then
		love.graphics.setColor(color)
		love.graphics.rectangle("fill", x, y, w * util.clamp(frac, 0, 1), h, 5, 5)
	end
	love.graphics.setColor(1, 1, 1, 0.25)
	love.graphics.rectangle("line", x, y, w, h, 5, 5)
end

function Hud:draw()
	local g, p = self.game, self.player
	local W, H = love.graphics.getDimensions()
	local c = util.colors

	-- damage flash and low-health pulse
	if self.flash > 0 then
		love.graphics.setColor(1, 0.1, 0.1, self.flash * 0.35)
		love.graphics.rectangle("fill", 0, 0, W, H)
	end
	if g.lives == 1 then
		love.graphics.setColor(1, 0, 0, 0.05 + 0.05 * math.sin(self.clock * 6))
		love.graphics.rectangle("fill", 0, 0, W, H)
	end

	-- score (pops when it changes)
	love.graphics.push()
	local s = 1 + 0.35 * self.scorePop
	love.graphics.translate(24, 16)
	love.graphics.scale(s, s)
	util.text("SCORE", 0, 0, 16, c.dim, "left", 300)
	util.text(tostring(math.floor(self.shown + 0.5)), 0, 18, 44,
		self.scorePop > 0 and c.accent or c.text, "left", 400)
	love.graphics.pop()
	local best = math.max(g.highScore, g.score)
	util.text("BEST " .. best .. (g.newBest and "  NEW!" or ""), 24, 72, 18,
		g.newBest and c.accent or c.dim, "left", 400)

	-- wave
	util.text("WAVE " .. g.wave, 0, 14, 30, c.text, "center", W)

	-- combo multiplier and countdown bar
	if g.streak > 0 and g.comboTimer > 0 then
		local pulse = 1 + 0.08 * math.sin(self.clock * 10)
		love.graphics.push()
		love.graphics.translate(W / 2, 74)
		love.graphics.scale(pulse, pulse)
		util.text("x" .. g.mult .. " COMBO", -150, -18, 30, c.accent, "center", 300)
		love.graphics.pop()
		bar(W / 2 - 100, 100, 200, 10, g.comboTimer / g.comboMax, {1, 0.8, 0.15})
	end

	-- lives
	for i = 1, 3 do
		local shake = self.lifeShake > 0 and math.sin(self.clock * 60 + i) * 4 * self.lifeShake * 2 or 0
		heart(W - 40 - (3 - i) * 52 + shake, 40, 18, i <= g.lives, 1)
	end

	-- dash / stamina
	local dashReady = p.dashCd <= 0 and p.stamina >= 35
	util.text("DASH", 24, H - 62, 16, dashReady and c.accent or c.dim, "left", 200)
	bar(24, H - 38, 220, 16, p.stamina / Player.stamina_max, dashReady and {0.3, 0.8, 1} or {0.35, 0.45, 0.6})
	love.graphics.setColor(1, 1, 1, 0.5)
	love.graphics.rectangle("fill", 24 + 220 * 0.35 - 1, H - 38, 2, 16)

	-- active power-ups
	local x = W - 70
	for _, kind in ipairs(PowerUp.kinds) do
		local left = g.effects[kind]
		if left > 0 then
			local info = PowerUp.info[kind]
			local blink = left < 1.5 and math.floor(self.clock * 8) % 2 == 0
			love.graphics.setColor(0.08, 0.1, 0.16, 0.9)
			love.graphics.circle("fill", x, H - 54, 26)
			love.graphics.setColor(info.color[1], info.color[2], info.color[3], blink and 0.4 or 1)
			love.graphics.setLineWidth(4)
			love.graphics.arc("line", "open", x, H - 54, 26, -math.pi / 2, -math.pi / 2 + math.pi * 2 * (left / info.duration))
			love.graphics.setLineWidth(1)
			PowerUp.drawIcon(kind, x, H - 54, 11)
			util.text(info.name, x - 50, H - 24, 12, info.color, "center", 100)
			x = x - 80
		end
	end

	-- wave banner
	if self.banner then
		local a = self.bannerAge
		local alpha = math.min(1, a / 0.3, (2.8 - a) / 0.5)
		local slide = (1 - math.min(1, a / 0.3)) * 80
		love.graphics.setColor(0, 0, 0, 0.45 * alpha)
		love.graphics.rectangle("fill", 0, H * 0.3 - 20 - slide * 0, W, 130)
		util.text(self.banner.title, slide, H * 0.3, 64, {1, 0.82, 0.15, alpha}, "center", W)
		if self.banner.sub then
			util.text(self.banner.sub, -slide, H * 0.3 + 76, 24, {c.text[1], c.text[2], c.text[3], alpha}, "center", W)
		end
	end
	love.graphics.setColor(1, 1, 1, 1)
end

return Hud
