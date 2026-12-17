local util = require("util")

local Particles = {}
Particles.__index = Particles

local function makeImage()
	local data = love.image.newImageData(8, 8)
	data:mapPixel(function(x, y)
		local dx, dy = x - 3.5, y - 3.5
		local a = math.max(0, 1 - math.sqrt(dx * dx + dy * dy) / 4)
		return 1, 1, 1, a
	end)
	return love.graphics.newImage(data)
end

local function system(img, cap, life1, life2, speed1, speed2, size1, size2, damping, colors)
	local ps = love.graphics.newParticleSystem(img, cap)
	ps:setParticleLifetime(life1, life2)
	ps:setSpeed(speed1, speed2)
	ps:setSpread(math.pi * 2)
	ps:setSizes(size1, size2)
	ps:setLinearDamping(damping)
	ps:setColors(unpack(colors))
	return ps
end

function Particles.new()
	local img = makeImage()
	local self = setmetatable({ texts = {}, shakeTime = 0, shakeMag = 0, shakeDur = 1 }, Particles)
	self.gold = system(img, 200, 0.4, 0.8, 80, 240, 1.4, 0.2, 2, { 1, 0.9, 0.2, 1, 1, 0.6, 0.1, 0 })
	self.dust = system(img, 200, 0.3, 0.6, 10, 40, 1.2, 0.2, 3, { 0.7, 0.7, 0.75, 0.5, 0.5, 0.5, 0.55, 0 })
	self.hit = system(img, 200, 0.4, 0.9, 120, 320, 1.8, 0.2, 2.5, { 1, 0.4, 0.2, 1, 0.7, 0.1, 0.1, 0 })
	self.power = system(img, 200, 0.5, 1.0, 60, 200, 1.6, 0.2, 2, { 0.7, 0.95, 1, 1, 0.4, 0.6, 1, 0 })
	return self
end

function Particles:goldBurst(x, y)
	self.gold:setPosition(x, y)
	self.gold:emit(16)
end

function Particles:dustPuff(x, y, n)
	self.dust:setPosition(x + love.math.random(-8, 8), y)
	self.dust:emit(n or 1)
end

function Particles:hitBurst(x, y)
	self.hit:setPosition(x, y)
	self.hit:emit(30)
end

function Particles:powerBurst(x, y)
	self.power:setPosition(x, y)
	self.power:emit(24)
end

function Particles:floatText(x, y, text, color, size)
	table.insert(self.texts, {
		x = x,
		y = y,
		text = text,
		color = color or { 1, 0.9, 0.3 },
		size = size or 26,
		age = 0,
		life = 1.0,
	})
end

function Particles:shake(magnitude, duration)
	self.shakeMag = math.max(self.shakeMag, magnitude)
	self.shakeTime = math.max(self.shakeTime, duration)
	self.shakeDur = math.max(self.shakeTime, 0.001)
end

function Particles:update(dt)
	self.gold:update(dt)
	self.dust:update(dt)
	self.hit:update(dt)
	self.power:update(dt)
	for i = #self.texts, 1, -1 do
		local t = self.texts[i]
		t.age = t.age + dt
		t.y = t.y - 55 * dt
		if t.age >= t.life then
			table.remove(self.texts, i)
		end
	end
	if self.shakeTime > 0 then
		self.shakeTime = self.shakeTime - dt
		if self.shakeTime <= 0 then
			self.shakeMag = 0
		end
	end
end

function Particles:applyShake()
	if self.shakeTime > 0 then
		local k = self.shakeMag * (self.shakeTime / self.shakeDur)
		love.graphics.translate((love.math.random() * 2 - 1) * k, (love.math.random() * 2 - 1) * k)
	end
end

function Particles:drawBelow()
	love.graphics.setColor(1, 1, 1)
	love.graphics.draw(self.dust)
end

function Particles:draw()
	love.graphics.setColor(1, 1, 1)
	love.graphics.draw(self.gold)
	love.graphics.draw(self.hit)
	love.graphics.draw(self.power)
	for _, t in ipairs(self.texts) do
		local k = t.age / t.life
		local pop = 1 + 0.5 * math.max(0, 1 - t.age * 6)
		local alpha = 1 - k * k
		love.graphics.push()
		love.graphics.translate(t.x, t.y)
		love.graphics.scale(pop, pop)
		util.text(t.text, -100, -t.size / 2, t.size, { t.color[1], t.color[2], t.color[3], alpha }, "center", 200)
		love.graphics.pop()
	end
	love.graphics.setColor(1, 1, 1, 1)
end

return Particles
