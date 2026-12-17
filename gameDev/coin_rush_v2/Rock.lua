local util = require("util")

local Rock = {}
Rock.__index = Rock

local min_count, max_count = 4, 7
local min_radius, max_radius = 22, 42
local rock_gap = 120 -- free space between two rocks, wide enough for the player to pass
local edge_margin = 110 -- keeps a corridor along the walls that the player and enemies can pass
local player_safe_gap = 140
local max_attempts = 60

function Rock.new(x, y, radius)
	local self = setmetatable({x = x, y = y, radius = radius}, Rock)
	self.shade = 0.5 + love.math.random() * 0.1
	self.crackAngle = love.math.random() * math.pi * 2
	return self
end

function Rock:draw()
	local r, s = self.radius, self.shade
	love.graphics.setColor(0, 0, 0, 0.35)
	love.graphics.ellipse("fill", self.x + 4, self.y + r * 0.85, r * 0.95, r * 0.4)
	love.graphics.setColor(s, s, s + 0.04)
	love.graphics.circle("fill", self.x, self.y, r)
	love.graphics.setColor(s + 0.15, s + 0.15, s + 0.2)
	love.graphics.circle("fill", self.x - r * 0.3, self.y - r * 0.3, r * 0.45)
	love.graphics.setColor(0.28, 0.28, 0.32)
	love.graphics.setLineWidth(1.5)
	local a = self.crackAngle
	love.graphics.line(self.x + math.cos(a) * r * 0.2, self.y + math.sin(a) * r * 0.2,
		self.x + math.cos(a + 0.4) * r * 0.8, self.y + math.sin(a + 0.4) * r * 0.8)
	love.graphics.setLineWidth(3)
	love.graphics.circle("line", self.x, self.y, r)
	love.graphics.setLineWidth(1)
	love.graphics.setColor(1, 1, 1, 1)
end

-- returns the offset that moves a rectangle out of this rock
function Rock:push(rx, ry, rw, rh)
	local cx = math.max(rx, math.min(self.x, rx + rw))
	local cy = math.max(ry, math.min(self.y, ry + rh))
	local dx, dy = cx - self.x, cy - self.y
	local dist_sq = dx * dx + dy * dy
	if dist_sq >= self.radius * self.radius then
		return 0, 0
	end
	if dist_sq == 0 then
		-- rock center is inside the rectangle: leave through the nearest side
		local r = self.radius
		local left, right = (self.x - r) - (rx + rw), (self.x + r) - rx
		local up, down = (self.y - r) - (ry + rh), (self.y + r) - ry
		local best, bx, by = math.abs(left), left, 0
		if math.abs(right) < best then best, bx, by = math.abs(right), right, 0 end
		if math.abs(up) < best then best, bx, by = math.abs(up), 0, up end
		if math.abs(down) < best then bx, by = 0, down end
		return bx, by
	end
	local dist = math.sqrt(dist_sq)
	local overlap = self.radius - dist
	return (dx / dist) * overlap, (dy / dist) * overlap
end

local function isFree(x, y, radius, rocks, ax, ay)
	local safe = radius + player_safe_gap
	if util.distSq(x, y, ax, ay) < safe * safe then return false end
	for _, o in ipairs(rocks) do
		local m = radius + o.radius + rock_gap
		if util.distSq(x, y, o.x, o.y) < m * m then return false end
	end
	return true
end

function Rock.spawnMany(avoid_x, avoid_y)
	local w, h = love.graphics.getDimensions()
	local rocks = {}
	for _ = 1, love.math.random(min_count, max_count) do
		for _ = 1, max_attempts do
			local radius = love.math.random(min_radius, max_radius)
			local x = love.math.random(radius + edge_margin, w - radius - edge_margin)
			local y = love.math.random(radius + edge_margin, h - radius - edge_margin)
			if isFree(x, y, radius, rocks, avoid_x, avoid_y) then
				table.insert(rocks, Rock.new(x, y, radius))
				break
			end
		end
	end
	return rocks
end

return Rock
