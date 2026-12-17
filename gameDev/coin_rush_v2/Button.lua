local util = require("util")
local Audio = require("Audio")

local Button = {}
Button.__index = Button

function Button.new(text, x, y, w, h, onClick)
	return setmetatable({
		text = text, x = x, y = y, w = w, h = h, onClick = onClick,
		hover = 0, hovered = false, press = 0,
	}, Button)
end

function Button:inside(mx, my)
	return mx >= self.x and mx <= self.x + self.w and my >= self.y and my <= self.y + self.h
end

function Button:update(dt)
	local mx, my = love.mouse.getPosition()
	self.hovered = self:inside(mx, my)
	local target = self.hovered and 1 or 0
	self.hover = self.hover + (target - self.hover) * math.min(1, dt * 14)
	self.press = math.max(0, self.press - dt * 6)
end

function Button:mousepressed(x, y, b)
	if b == 1 and self:inside(x, y) then
		self.press = 1
		Audio.play("click")
		self.onClick()
		return true
	end
	return false
end

function Button:draw()
	local s = 1 + 0.05 * self.hover - 0.04 * self.press
	local cx, cy = self.x + self.w / 2, self.y + self.h / 2
	love.graphics.push()
	love.graphics.translate(cx, cy)
	love.graphics.scale(s, s)
	local h = self.hover
	love.graphics.setColor(0, 0, 0, 0.4)
	love.graphics.rectangle("fill", -self.w / 2 + 4, -self.h / 2 + 6, self.w, self.h, 14, 14)
	love.graphics.setColor(util.lerp(0.14, 1, h), util.lerp(0.17, 0.8, h), util.lerp(0.26, 0.15, h))
	love.graphics.rectangle("fill", -self.w / 2, -self.h / 2, self.w, self.h, 14, 14)
	love.graphics.setLineWidth(3)
	love.graphics.setColor(1, 0.82, 0.15, 0.35 + 0.65 * h)
	love.graphics.rectangle("line", -self.w / 2, -self.h / 2, self.w, self.h, 14, 14)
	love.graphics.pop()
	local font = util.font(30)
	local ty = cy - font:getHeight() / 2
	local c = h > 0.5 and {0.1, 0.1, 0.15} or util.colors.text
	love.graphics.setFont(font)
	love.graphics.setColor(c)
	love.graphics.printf(self.text, self.x, ty, self.w, "center")
end

return Button
