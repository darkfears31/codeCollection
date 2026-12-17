local util = require("util")

local Coin = {}
Coin.__index = Coin

local radius_x, radius_y = 10, 14
local spin_speed = 4
local min_spin_scale = 0.15

function Coin.new(x, y)
	return setmetatable({
		x = x, y = y, age = 0, collected = false,
		phase = love.math.random() * math.pi * 2,
	}, Coin)
end

function Coin:update(dt)
	self.age = self.age + dt
end

function Coin:getBox()
	return self.x - radius_x, self.y - radius_y, radius_x * 2, radius_y * 2
end

-- magnet power-up: drift toward (tx, ty) when closer than range
function Coin:attract(dt, tx, ty, range, speed)
	if util.distSq(self.x, self.y, tx, ty) < range * range then
		local nx, ny = util.normalize(tx - self.x, ty - self.y)
		self.x = self.x + nx * speed * dt
		self.y = self.y + ny * speed * dt
	end
end

function Coin:draw()
	local pop = math.min(1, self.age / 0.25)
	local spin = math.abs(math.cos(love.timer.getTime() * spin_speed + self.phase))
	local w = math.max(min_spin_scale, spin) * radius_x * pop
	local h = radius_y * pop
	love.graphics.setColor(1, 0.85, 0.1, 0.18 + 0.08 * math.sin(self.age * 5))
	love.graphics.circle("fill", self.x, self.y, radius_y * 1.9 * pop)
	love.graphics.setColor(1, 0.85, 0.1)
	love.graphics.ellipse("fill", self.x, self.y, w, h)
	love.graphics.setColor(1, 0.97, 0.6)
	love.graphics.ellipse("fill", self.x - w * 0.25, self.y - h * 0.25, w * 0.35, h * 0.4)
	love.graphics.setColor(0.7, 0.5, 0)
	love.graphics.setLineWidth(2)
	love.graphics.ellipse("line", self.x, self.y, w, h)
	love.graphics.setLineWidth(1)
	love.graphics.setColor(1, 1, 1, 1)
end

return Coin
