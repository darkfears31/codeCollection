local util = {}

util.colors = {
	bg = {0.06, 0.07, 0.11},
	panel = {0.11, 0.13, 0.2},
	accent = {1, 0.82, 0.15},
	danger = {1, 0.3, 0.3},
	text = {0.95, 0.96, 1},
	dim = {0.6, 0.65, 0.78},
}

util.highScore = 0

function util.distSq(x1, y1, x2, y2)
	local dx, dy = x1 - x2, y1 - y2
	return dx * dx + dy * dy
end

function util.overlaps(ax, ay, aw, ah, bx, by, bw, bh)
	return ax < bx + bw and bx < ax + aw and ay < by + bh and by < ay + ah
end

function util.clamp(v, lo, hi)
	if v < lo then return lo elseif v > hi then return hi end
	return v
end

function util.lerp(a, b, t)
	return a + (b - a) * t
end

-- returns unit vector and original length (0, 0, 0 for a zero vector)
function util.normalize(x, y)
	local l = math.sqrt(x * x + y * y)
	if l < 1e-6 then return 0, 0, 0 end
	return x / l, y / l, l
end

-- true if the segment (x1,y1)-(x2,y2) passes through any rock
function util.segmentBlocked(x1, y1, x2, y2, rocks, pad)
	pad = pad or 0
	local dx, dy = x2 - x1, y2 - y1
	local len2 = dx * dx + dy * dy
	for _, r in ipairs(rocks) do
		local t = 0
		if len2 > 0 then
			t = util.clamp(((r.x - x1) * dx + (r.y - y1) * dy) / len2, 0, 1)
		end
		local rr = r.radius + pad
		if util.distSq(x1 + dx * t, y1 + dy * t, r.x, r.y) < rr * rr then
			return true
		end
	end
	return false
end

local fonts = {}
function util.font(size)
	if not fonts[size] then
		fonts[size] = love.graphics.newFont(size)
	end
	return fonts[size]
end

-- text with a drop shadow; align defaults to left, limit to the window width
function util.text(str, x, y, size, color, align, limit)
	local w = love.graphics.getWidth()
	limit = limit or w
	align = align or "left"
	love.graphics.setFont(util.font(size))
	love.graphics.setColor(0, 0, 0, (color[4] or 1) * 0.6)
	love.graphics.printf(str, x + 2, y + 2, limit, align)
	love.graphics.setColor(color[1], color[2], color[3], color[4] or 1)
	love.graphics.printf(str, x, y, limit, align)
end

function util.loadHighScore()
	if love.filesystem.getInfo("highscore.txt") then
		local s = love.filesystem.read("highscore.txt")
		util.highScore = tonumber(s) or 0
	end
	return util.highScore
end

function util.saveHighScore(score)
	if score > util.highScore then
		util.highScore = score
		love.filesystem.write("highscore.txt", tostring(score))
		return true
	end
	return false
end

return util
