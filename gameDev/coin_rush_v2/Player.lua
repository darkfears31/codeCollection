local newAnimation = require("animation")
local util = require("util")

local Player = {}
Player.__index = Player

local frame_size = 66
local scale = 2
local walk_time = 0.5
local hitbox_x, hitbox_y, hitbox_w, hitbox_h = 8, 3, 42, 60 -- in sprite pixels

local base_speed = 200
local dash_speed = 650
local dash_time = 0.16
local dash_cooldown = 0.7
local dash_cost = 35
local stamina_regen = 22

Player.stamina_max = 100
Player.dash_cooldown = dash_cooldown

local sheets
local function loadSheets()
	if sheets then return sheets end
	sheets = {}
	for _, dir in ipairs({"left", "up", "down", "right"}) do
		local img = love.graphics.newImage("walk_" .. dir .. ".png")
		img:setFilter("nearest", "nearest")
		sheets[dir] = img
	end
	return sheets
end

function Player.new()
	local animations = {}
	for dir, img in pairs(loadSheets()) do
		animations[dir] = newAnimation(img, frame_size, frame_size, walk_time)
	end
	local w, h = love.graphics.getDimensions()
	local size = frame_size * scale
	return setmetatable({
		x = w / 2 - size / 2, y = h / 2 - size / 2, width = size, height = size,
		direction = "down", animations = animations,
		vx = 0, vy = 0, moving = false,
		faceX = 0, faceY = 1,
		dashing = false, dashTimer = 0, dashCd = 0, dashDX = 0, dashDY = 1,
		stamina = Player.stamina_max, invincible = 0, shielded = false, clock = 0,
	}, Player)
end

function Player:getHitbox()
	return self.x + hitbox_x * scale, self.y + hitbox_y * scale, hitbox_w * scale, hitbox_h * scale
end

function Player:center()
	local x, y, w, h = self:getHitbox()
	return x + w / 2, y + h / 2
end

function Player:feet()
	local x, y, w, h = self:getHitbox()
	return x + w / 2, y + h
end

function Player:dash()
	if self.dashTimer > 0 or self.dashCd > 0 or self.stamina < dash_cost then
		return false
	end
	self.dashDX, self.dashDY = self.faceX, self.faceY
	self.dashTimer = dash_time
	self.dashCd = dash_cooldown
	self.stamina = self.stamina - dash_cost
	return true
end

function Player:update(dt, rocks)
	self.clock = self.clock + dt
	local mx, my = 0, 0
	if love.keyboard.isDown("w") then my = my - 1 end
	if love.keyboard.isDown("s") then my = my + 1 end
	if love.keyboard.isDown("a") then mx = mx - 1 end
	if love.keyboard.isDown("d") then mx = mx + 1 end
	local ix, iy = util.normalize(mx, my)
	if ix ~= 0 or iy ~= 0 then self.faceX, self.faceY = ix, iy end

	self.dashCd = math.max(0, self.dashCd - dt)
	self.invincible = math.max(0, self.invincible - dt)

	local dx, dy, speed = ix, iy, base_speed
	if self.dashTimer > 0 then
		self.dashTimer = self.dashTimer - dt
		dx, dy, speed = self.dashDX, self.dashDY, dash_speed
		self.dashing = true
	else
		self.dashing = false
		self.stamina = math.min(Player.stamina_max, self.stamina + stamina_regen * dt)
	end

	self.vx, self.vy = dx * speed, dy * speed
	self.x = self.x + self.vx * dt
	self.y = self.y + self.vy * dt

	for _ = 1, 2 do
		for _, rock in ipairs(rocks) do
			local px, py = rock:push(self:getHitbox())
			self.x, self.y = self.x + px, self.y + py
		end
	end

	local w, h = love.graphics.getDimensions()
	self.x = util.clamp(self.x, 0, w - self.width)
	self.y = util.clamp(self.y, 0, h - self.height)

	self.moving = dx ~= 0 or dy ~= 0
	if self.moving then
		if dx ~= 0 then
			self.direction = dx < 0 and "left" or "right"
		else
			self.direction = dy < 0 and "up" or "down"
		end
		local anim = self.animations[self.direction]
		anim.currentTime = (anim.currentTime + dt) % anim.duration
	end
end

function Player:drawSprite(x, y, alpha)
	local anim = self.animations[self.direction]
	local frame = 1
	if self.moving then
		frame = math.min(#anim.quads, math.floor(anim.currentTime / anim.duration * #anim.quads) + 1)
	end
	love.graphics.setColor(1, 1, 1, alpha)
	love.graphics.draw(anim.spriteSheet, anim.quads[frame], x, y, 0, scale)
end

function Player:draw()
	local fx, fy = self:feet()
	love.graphics.setColor(0, 0, 0, 0.35)
	love.graphics.ellipse("fill", fx, fy - 4, 30, 9)

	if self.dashing then
		for i = 3, 1, -1 do
			self:drawSprite(self.x - self.dashDX * i * 18, self.y - self.dashDY * i * 18, 0.22 / i * 2)
		end
	end
	local alpha = 1
	if self.invincible > 0 then
		alpha = (math.floor(self.clock * 14) % 2 == 0) and 0.35 or 0.9
	end
	self:drawSprite(self.x, self.y, alpha)

	if self.shielded then
		local cx, cy = self:center()
		local pulse = 0.5 + 0.2 * math.sin(self.clock * 6)
		love.graphics.setColor(0.3, 0.65, 1, 0.12)
		love.graphics.circle("fill", cx, cy, 84)
		love.graphics.setColor(0.4, 0.75, 1, pulse)
		love.graphics.setLineWidth(3)
		love.graphics.circle("line", cx, cy, 84)
		love.graphics.setLineWidth(1)
	end
	love.graphics.setColor(1, 1, 1, 1)
end

return Player
