local util = require("util")

local Enemy = {}
Enemy.__index = Enemy

local sprite_w, sprite_h = 156, 145
local scale = 0.4
local hitbox_inset = 25
local box_half_w = (sprite_w / 2 - hitbox_inset) * scale
local box_half_h = (sprite_h / 2 - hitbox_inset) * scale
local body_radius = 22 -- used for rock avoidance
local edge_margin = 20
local spawn_grace = 1.0
local separation = 55

Enemy.types = {
	chaser = {speed = 105, sight = 440, ring = {1, 0.3, 0.3}, tint = {1, 1, 1}, name = "CHASER"},
	ambusher = {speed = 118, sight = 480, ring = {0.8, 0.4, 1}, tint = {0.55, 1, 1}, name = "AMBUSHER"},
	guard = {speed = 128, sight = 300, ring = {1, 0.65, 0.2}, tint = {1, 1, 0.45}, name = "GUARD"},
}

local image
local function getImage()
	if not image then image = love.graphics.newImage("enemy.png") end
	return image
end

function Enemy.new(kind, x, y, coin)
	local self = setmetatable({
		kind = kind, def = Enemy.types[kind], x = x, y = y,
		state = "wander", target = nil, wanderTimer = 0,
		lastX = x, lastY = y, searchTimer = 0, alert = 0,
		speedMul = 1, spawn = spawn_grace, age = 0, frozen = false,
		kx = 0, ky = 0, avoidSide = 0, coin = coin,
		phase = love.math.random() * math.pi * 2,
	}, Enemy)
	return self
end

function Enemy:getBox()
	return self.x - box_half_w, self.y - box_half_h, box_half_w * 2, box_half_h * 2
end

function Enemy:canHurt()
	return self.spawn <= 0 and not self.frozen
end

function Enemy:knockback(fromX, fromY, power)
	local nx, ny = util.normalize(self.x - fromX, self.y - fromY)
	if nx == 0 and ny == 0 then nx = 1 end
	self.kx, self.ky = nx * power, ny * power
end

-- the guarded coin is the closest remaining coin
function Enemy:findCoin(coins)
	if self.coin and not self.coin.collected then return self.coin end
	local best, bestD
	for _, c in ipairs(coins) do
		local d = util.distSq(self.x, self.y, c.x, c.y)
		if not bestD or d < bestD then best, bestD = c, d end
	end
	self.coin = best
	return best
end

local function pointFree(x, y, rocks, extra)
	for _, r in ipairs(rocks) do
		local m = r.radius + body_radius + extra
		if util.distSq(x, y, r.x, r.y) < m * m then return false end
	end
	return true
end

function Enemy:pickWanderTarget(ctx)
	local w, h = love.graphics.getDimensions()
	local home = self.kind == "guard" and self:findCoin(ctx.coins)
	for _ = 1, 20 do
		local x, y
		if home then
			local a = love.math.random() * math.pi * 2
			local d = 40 + love.math.random() * 90
			x, y = home.x + math.cos(a) * d, home.y + math.sin(a) * d
		else
			x = love.math.random(edge_margin + 30, w - edge_margin - 30)
			y = love.math.random(edge_margin + 30, h - edge_margin - 30)
		end
		x = util.clamp(x, edge_margin + 30, w - edge_margin - 30)
		y = util.clamp(y, edge_margin + 30, h - edge_margin - 30)
		if pointFree(x, y, ctx.rocks, 10) then
			self.target = {x = x, y = y}
			self.wanderTimer = 3 + love.math.random() * 2
			return
		end
	end
	self.target = {x = self.x, y = self.y}
	self.wanderTimer = 1
end

-- finite state machine: wander -> chase -> search -> wander
function Enemy:think(dt, ctx)
	local d = math.sqrt(util.distSq(self.x, self.y, ctx.px, ctx.py))
	local sees = d < self.def.sight and not util.segmentBlocked(self.x, self.y, ctx.px, ctx.py, ctx.rocks, 8)

	if self.kind == "guard" then
		local c = self:findCoin(ctx.coins)
		if c then
			-- guards react to anyone threatening their coin, even without a clear line
			if util.distSq(ctx.px, ctx.py, c.x, c.y) < 170 * 170 and d < 520 then sees = true end
			-- but never stray too far from it
			if self.state == "chase" and util.distSq(self.x, self.y, c.x, c.y) > 420 * 420 then
				sees = false
				self.state = "wander"
				self.target = nil
			end
		end
	end

	if sees then
		if self.state ~= "chase" then self.alert = 0.4 end
		self.state = "chase"
		self.lastX, self.lastY = ctx.px, ctx.py
	elseif self.state == "chase" then
		self.state = "search"
		self.searchTimer = 0
	end

	if self.state == "search" then
		if util.distSq(self.x, self.y, self.lastX, self.lastY) < 16 * 16 then
			self.searchTimer = self.searchTimer + dt
			if self.searchTimer > 2 then
				self.state = "wander"
				self.target = nil
			end
		end
	end

	if self.state == "wander" then
		self.wanderTimer = self.wanderTimer - dt
		if not self.target or self.wanderTimer <= 0
			or util.distSq(self.x, self.y, self.target.x, self.target.y) < 14 * 14 then
			self:pickWanderTarget(ctx)
		end
	end

	-- returns where to go and how fast
	local speed = math.min(self.def.speed * self.speedMul, 190) -- always slower than the player's 200
	if self.state == "chase" then
		local tx, ty = ctx.px, ctx.py
		if self.kind == "ambusher" then
			local lead = math.min(d / speed, 1.1)
			local w, h = love.graphics.getDimensions()
			tx = util.clamp(ctx.px + ctx.pvx * lead, 0, w)
			ty = util.clamp(ctx.py + ctx.pvy * lead, 0, h)
		end
		return tx, ty, speed
	elseif self.state == "search" then
		return self.lastX, self.lastY, speed * 0.75
	end
	return self.target.x, self.target.y, speed * 0.4
end

-- steer toward (tx, ty), sliding around rocks, never entering them
function Enemy:steer(dt, tx, ty, speed, rocks)
	local dx, dy, dist = util.normalize(tx - self.x, ty - self.y)
	if dist < 3 then return end
	local sx, sy = dx, dy
	local near = false
	for _, r in ipairs(rocks) do
		local rx, ry = r.x - self.x, r.y - self.y
		local rd = math.sqrt(rx * rx + ry * ry)
		local clear = r.radius + body_radius + 50
		if rd < clear and rd > 0.001 then
			near = true
			local w = (clear - rd) / clear
			sx = sx - (rx / rd) * w * 2.2
			sy = sy - (ry / rd) * w * 2.2
			if dx * rx + dy * ry > 0 then -- rock is in front: slide along it
				if self.avoidSide == 0 then
					self.avoidSide = (dx * ry - dy * rx) < 0 and 1 or -1
				end
				sx = sx + self.avoidSide * (-ry / rd) * w * 3
				sy = sy + self.avoidSide * (rx / rd) * w * 3
			end
		end
	end
	if not near then self.avoidSide = 0 end
	sx, sy = util.normalize(sx, sy)
	self.x = self.x + sx * speed * dt
	self.y = self.y + sy * speed * dt
end

function Enemy:update(dt, ctx)
	self.age = self.age + dt
	self.alert = math.max(0, self.alert - dt)
	self.frozen = ctx.frozen

	self.x = self.x + self.kx * dt
	self.y = self.y + self.ky * dt
	local decay = math.max(0, 1 - 5 * dt)
	self.kx, self.ky = self.kx * decay, self.ky * decay

	if self.spawn > 0 then
		self.spawn = self.spawn - dt
	elseif not self.frozen then
		local tx, ty, speed = self:think(dt, ctx)
		self:steer(dt, tx, ty, speed, ctx.rocks)
	end

	self:keepOut(ctx.rocks)
end

-- hard guarantee: never inside a rock or outside the arena
function Enemy:keepOut(rocks)
	for _, r in ipairs(rocks) do
		local m = r.radius + body_radius
		if util.distSq(self.x, self.y, r.x, r.y) < m * m then
			local nx, ny = util.normalize(self.x - r.x, self.y - r.y)
			if nx == 0 and ny == 0 then ny = -1 end
			self.x, self.y = r.x + nx * m, r.y + ny * m
		end
	end
	local w, h = love.graphics.getDimensions()
	self.x = util.clamp(self.x, edge_margin, w - edge_margin)
	self.y = util.clamp(self.y, edge_margin, h - edge_margin)
end

-- keeps enemies from stacking on top of each other
function Enemy.separate(list, dt)
	local sq = separation * separation
	for i = 1, #list do
		for j = i + 1, #list do
			local a, b = list[i], list[j]
			local d2 = util.distSq(a.x, a.y, b.x, b.y)
			if d2 < sq and d2 > 0.0001 then
				local d = math.sqrt(d2)
				local push = (separation - d) * 4 * dt
				local nx, ny = (a.x - b.x) / d, (a.y - b.y) / d
				a.x, a.y = a.x + nx * push, a.y + ny * push
				b.x, b.y = b.x - nx * push, b.y - ny * push
			end
		end
	end
end

function Enemy:draw()
	local t = love.timer.getTime()
	local bob = math.sin(t * 5 + self.phase) * 4
	local ring = self.def.ring
	local grow = self.spawn > 0 and (1 - self.spawn / spawn_grace) or 1
	local alpha = self.spawn > 0 and (0.25 + 0.3 * math.abs(math.sin(self.age * 12))) or 1

	love.graphics.setColor(ring[1], ring[2], ring[3], 0.5 * alpha)
	love.graphics.setLineWidth(3)
	love.graphics.ellipse("line", self.x, self.y + 20, 30 * grow, 11 * grow)
	love.graphics.setLineWidth(1)

	local c = self.def.tint
	if self.frozen then c = {0.6, 0.85, 1} end
	love.graphics.setColor(c[1], c[2], c[3], alpha)
	love.graphics.draw(getImage(), self.x, self.y + bob, 0, scale * grow, scale * grow, sprite_w / 2, sprite_h / 2)

	if self.state == "chase" and not self.frozen and self.spawn <= 0 then
		local s = 1 + self.alert * 2.5
		love.graphics.setFont(util.font(34))
		love.graphics.setColor(0, 0, 0, 0.7)
		love.graphics.printf("!", self.x - 20 + 2, self.y - 62 + 2 - (s - 1) * 6, 40, "center", 0, 1, 1)
		love.graphics.setColor(1, 0.9, 0.2)
		love.graphics.printf("!", self.x - 20, self.y - 62 - (s - 1) * 6, 40, "center")
	elseif self.state == "search" and not self.frozen then
		love.graphics.setFont(util.font(26))
		love.graphics.setColor(0.8, 0.85, 1, 0.8)
		love.graphics.printf("?", self.x - 20, self.y - 56, 40, "center")
	end
	love.graphics.setColor(1, 1, 1, 1)
end

return Enemy
