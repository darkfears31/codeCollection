local util = require("util")

local PowerUp = {}
PowerUp.__index = PowerUp

PowerUp.kinds = { "shield", "freeze", "magnet" }
PowerUp.info = {
	shield = { color = { 0.3, 0.65, 1 }, duration = 6, name = "SHIELD" },
	freeze = { color = { 0.55, 0.95, 1 }, duration = 4, name = "FREEZE" },
	magnet = { color = { 1, 0.35, 0.55 }, duration = 8, name = "MAGNET" },
}

local radius = 18
local lifetime = 12

function PowerUp.new(kind, x, y)
	return setmetatable({ kind = kind, x = x, y = y, age = 0, life = lifetime, collected = false }, PowerUp)
end

function PowerUp:update(dt)
	self.age = self.age + dt
	self.life = self.life - dt
end

function PowerUp:expired()
	return self.life <= 0
end

function PowerUp:getBox()
	return self.x - radius, self.y - radius, radius * 2, radius * 2
end

-- distinct icon per kind, also used by the HUD and the help screen
function PowerUp.drawIcon(kind, x, y, s)
	love.graphics.setLineWidth(math.max(2, s * 0.18))
	if kind == "shield" then
		love.graphics.polygon(
			"fill",
			x - s,
			y - s * 0.8,
			x + s,
			y - s * 0.8,
			x + s,
			y + s * 0.1,
			x,
			y + s,
			x - s,
			y + s * 0.1
		)
	elseif kind == "freeze" then
		for i = 0, 2 do
			local a = i * math.pi / 3
			love.graphics.line(x - math.cos(a) * s, y - math.sin(a) * s, x + math.cos(a) * s, y + math.sin(a) * s)
		end
	else
		love.graphics.arc("line", "open", x, y, s * 0.65, 0, math.pi)
		love.graphics.line(x - s * 0.65, y, x - s * 0.65, y - s * 0.8)
		love.graphics.line(x + s * 0.65, y, x + s * 0.65, y - s * 0.8)
	end
	love.graphics.setLineWidth(1)
end

function PowerUp:draw()
	if self.life < 3 and math.floor(self.age * 8) % 2 == 0 then
		return
	end
	local c = PowerUp.info[self.kind].color
	local bob = math.sin(self.age * 4) * 4
	local pulse = 1 + 0.12 * math.sin(self.age * 6)
	local y = self.y + bob
	love.graphics.setColor(c[1], c[2], c[3], 0.2)
	love.graphics.circle("fill", self.x, y, radius * 1.9 * pulse)
	love.graphics.setColor(0.08, 0.1, 0.16)
	love.graphics.circle("fill", self.x, y, radius)
	love.graphics.setColor(c)
	love.graphics.setLineWidth(3)
	love.graphics.circle("line", self.x, y, radius)
	love.graphics.setLineWidth(1)
	PowerUp.drawIcon(self.kind, self.x, y, radius * 0.55)
	love.graphics.setColor(1, 1, 1, 1)
end

return PowerUp
