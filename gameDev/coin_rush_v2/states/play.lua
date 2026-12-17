local util = require("util")
local Audio = require("Audio")
local Player = require("Player")
local Enemy = require("Enemy")
local Coin = require("Coin")
local Rock = require("Rock")
local PowerUp = require("PowerUp")
local Particles = require("Particles")
local Hud = require("Hud")

local M = {}
M.result = {score = 0, wave = 1, coins = 0, newBest = false, time = 0}

local WAVE_TIME = 20
local COIN_TARGET = 6
local COMBO_TIME = 3
local INVINCIBLE = 1.8
local MAGNET_RANGE, MAGNET_SPEED = 280, 420

local player, rocks, coins, enemies, powerups, fx, hud, G

local function clearOfRocks(x, y, extra)
	for _, r in ipairs(rocks) do
		local m = r.radius + extra
		if util.distSq(x, y, r.x, r.y) < m * m then return false end
	end
	return true
end

-- random point away from the player, rocks, coins and power-ups
local function freeSpot(minPlayer)
	local w, h = love.graphics.getDimensions()
	local px, py = player:center()
	for _ = 1, 60 do
		local x, y = love.math.random(40, w - 40), love.math.random(40, h - 40)
		local ok = util.distSq(x, y, px, py) >= minPlayer * minPlayer and clearOfRocks(x, y, 34)
		if ok then
			for _, c in ipairs(coins) do
				if util.distSq(x, y, c.x, c.y) < 45 * 45 then ok = false break end
			end
		end
		if ok then
			for _, p in ipairs(powerups) do
				if util.distSq(x, y, p.x, p.y) < 60 * 60 then ok = false break end
			end
		end
		if ok then return x, y end
	end
end

local function spawnCoin()
	local x, y = freeSpot(170)
	if x then table.insert(coins, Coin.new(x, y)) end
end

local function speedMul()
	return math.min(1 + 0.05 * (G.wave - 1), 1.6)
end

local function enemyTarget()
	return math.min(math.floor(1 + G.wave * 0.75), 9)
end

local function spawnEnemy()
	local kinds = {"chaser"}
	if G.wave >= 2 then kinds[#kinds + 1] = "ambusher" end
	local guards = 0
	for _, e in ipairs(enemies) do
		if e.kind == "guard" then guards = guards + 1 end
	end
	if G.wave >= 3 and #coins > 0 and guards < 3 then kinds[#kinds + 1] = "guard" end
	local kind = kinds[love.math.random(#kinds)]
	local px, py = player:center()
	local w, h = love.graphics.getDimensions()
	local e
	if kind == "guard" then
		for _ = 1, 15 do
			local c = coins[love.math.random(#coins)]
			local a = love.math.random() * math.pi * 2
			local x, y = c.x + math.cos(a) * 90, c.y + math.sin(a) * 90
			if x > 40 and x < w - 40 and y > 40 and y < h - 40 and clearOfRocks(x, y, 40)
				and util.distSq(x, y, px, py) > 300 * 300 then
				e = Enemy.new("guard", x, y, c)
				break
			end
		end
	else
		for _ = 1, 60 do
			local x, y = love.math.random(40, w - 40), love.math.random(40, h - 40)
			if util.distSq(x, y, px, py) > 420 * 420 and clearOfRocks(x, y, 40) then
				e = Enemy.new(kind, x, y)
				break
			end
		end
	end
	if e then
		e.speedMul = speedMul()
		table.insert(enemies, e)
	end
end

local function waveSubtitle(n)
	if n == 2 then return "New enemy: AMBUSHER predicts your moves" end
	if n == 3 then return "New enemy: GUARD protects the coins" end
	return "Enemies are faster and more numerous"
end

local function reset()
	player = Player.new()
	local px, py = player:center()
	rocks = Rock.spawnMany(px, py)
	coins, enemies, powerups = {}, {}, {}
	fx = Particles.new()
	G = {
		score = 0, highScore = util.highScore, newBest = false,
		lives = 3, streak = 0, mult = 1, comboTimer = 0, comboMax = COMBO_TIME,
		time = 0, wave = 1, coinsCollected = 0,
		effects = {shield = 0, freeze = 0, magnet = 0},
		enemyTimer = 1.5, powerTimer = love.math.random(8, 12), dustTimer = 0, dying = nil,
	}
	hud = Hud.new(G, player)
	for _ = 1, COIN_TARGET do spawnCoin() end
	hud:announceWave(1, "Collect coins. Avoid the swarm!")
end

local function collectCoin(c)
	c.collected = true
	G.streak = G.streak + 1
	G.comboTimer = COMBO_TIME
	G.mult = math.min(1 + math.floor(G.streak / 3), 5)
	local gain = 10 * G.mult
	G.score = G.score + gain
	G.coinsCollected = G.coinsCollected + 1
	if G.score > G.highScore then
		if G.highScore > 0 then G.newBest = true end
		G.highScore = G.score
	end
	fx:goldBurst(c.x, c.y)
	fx:floatText(c.x, c.y - 24, "+" .. gain, G.mult > 1 and {1, 0.6, 0.15} or {1, 0.92, 0.35})
	Audio.play("coin", 1, 1 + 0.06 * math.min(G.streak, 8))
end

local function collectPowerUp(p)
	local info = PowerUp.info[p.kind]
	p.collected = true
	G.effects[p.kind] = info.duration
	fx:powerBurst(p.x, p.y)
	fx:floatText(p.x, p.y - 30, info.name, info.color, 26)
	Audio.play("powerup")
end

local function damage(e)
	if player.invincible > 0 or player.dashing then return end
	local px, py = player:center()
	if G.effects.shield > 0 then
		e:knockback(px, py, 520)
		fx:powerBurst(e.x, e.y)
		fx:shake(4, 0.15)
		player.invincible = 0.4
		Audio.play("powerup", 0.6, 0.6)
		return
	end
	G.lives = G.lives - 1
	G.streak, G.mult, G.comboTimer = 0, 1, 0
	player.invincible = INVINCIBLE
	fx:hitBurst(px, py)
	fx:shake(14, 0.4)
	hud:onDamage()
	Audio.play("hit")
	for _, o in ipairs(enemies) do
		if util.distSq(o.x, o.y, px, py) < 260 * 260 then o:knockback(px, py, 520) end
	end
	if G.lives <= 0 then G.dying = 0.9 end
end

local function finish()
	local beat = util.saveHighScore(G.score)
	M.result = {score = G.score, wave = G.wave, coins = G.coinsCollected, newBest = beat and G.score > 0, time = G.time}
	M.switch("gameover")
end

function M.saveBest()
	if G then util.saveHighScore(G.score) end
end

function M.requestPause()
	if G and not G.dying then M.switch("pause") end
end

function M.enter(arg)
	if arg ~= "resume" or not G then reset() end
	Audio.playMusic()
end

function M.update(dt)
	fx:update(dt)
	hud:update(dt)
	if G.dying then
		G.dying = G.dying - dt
		if G.dying <= 0 then finish() end
		return
	end

	G.time = G.time + dt
	local wave = 1 + math.floor(G.time / WAVE_TIME)
	if wave > G.wave then
		G.wave = wave
		hud:announceWave(wave, waveSubtitle(wave))
		Audio.play("wave")
	end
	for k, v in pairs(G.effects) do G.effects[k] = math.max(0, v - dt) end
	if G.comboTimer > 0 then
		G.comboTimer = G.comboTimer - dt
		if G.comboTimer <= 0 then G.streak, G.mult = 0, 1 end
	end

	player.shielded = G.effects.shield > 0
	player:update(dt, rocks)
	local px, py = player:center()
	local hx, hy, hw, hh = player:getHitbox()

	if player.moving then
		G.dustTimer = G.dustTimer - dt
		if G.dustTimer <= 0 then
			G.dustTimer = player.dashing and 0.015 or 0.07
			local footX, footY = player:feet()
			fx:dustPuff(footX, footY - 4, player.dashing and 2 or 1)
		end
	end

	for i = #coins, 1, -1 do
		local c = coins[i]
		c:update(dt)
		if G.effects.magnet > 0 then c:attract(dt, px, py, MAGNET_RANGE, MAGNET_SPEED) end
		local bx, by, bw, bh = c:getBox()
		if util.overlaps(hx, hy, hw, hh, bx, by, bw, bh) then
			collectCoin(c)
			table.remove(coins, i)
		end
	end
	while #coins < COIN_TARGET do
		local before = #coins
		spawnCoin()
		if #coins == before then break end
	end

	G.powerTimer = G.powerTimer - dt
	if G.powerTimer <= 0 then
		G.powerTimer = love.math.random(10, 16)
		if #powerups < 2 then
			local x, y = freeSpot(160)
			if x then
				local kind = PowerUp.kinds[love.math.random(#PowerUp.kinds)]
				table.insert(powerups, PowerUp.new(kind, x, y))
			end
		end
	end
	for i = #powerups, 1, -1 do
		local p = powerups[i]
		p:update(dt)
		local bx, by, bw, bh = p:getBox()
		if p:expired() then
			table.remove(powerups, i)
		elseif util.overlaps(hx, hy, hw, hh, bx, by, bw, bh) then
			collectPowerUp(p)
			table.remove(powerups, i)
		end
	end

	G.enemyTimer = G.enemyTimer - dt
	if G.enemyTimer <= 0 then
		G.enemyTimer = math.max(0.8, 2.5 - 0.12 * G.wave)
		if #enemies < enemyTarget() then spawnEnemy() end
	end
	local ctx = {
		px = px, py = py, pvx = player.vx, pvy = player.vy,
		rocks = rocks, coins = coins, frozen = G.effects.freeze > 0,
	}
	local mul = speedMul()
	for _, e in ipairs(enemies) do
		e.speedMul = mul
		e:update(dt, ctx)
	end
	Enemy.separate(enemies, dt)
	for _, e in ipairs(enemies) do e:keepOut(rocks) end
	for _, e in ipairs(enemies) do
		if e:canHurt() then
			local bx, by, bw, bh = e:getBox()
			if util.overlaps(hx, hy, hw, hh, bx, by, bw, bh) then
				damage(e)
				break
			end
		end
	end
end

function M.draw(noShake)
	local W, H = love.graphics.getDimensions()
	love.graphics.setColor(util.colors.bg)
	love.graphics.rectangle("fill", 0, 0, W, H)
	love.graphics.push()
	if not noShake then fx:applyShake() end

	love.graphics.setColor(1, 1, 1, 0.04)
	for x = 0, W, 60 do love.graphics.line(x, 0, x, H) end
	for y = 0, H, 60 do love.graphics.line(0, y, W, y) end
	love.graphics.setColor(1, 0.82, 0.15, 0.25)
	love.graphics.setLineWidth(4)
	love.graphics.rectangle("line", 2, 2, W - 4, H - 4)
	love.graphics.setLineWidth(1)

	for _, r in ipairs(rocks) do r:draw() end
	for _, p in ipairs(powerups) do p:draw() end
	for _, c in ipairs(coins) do c:draw() end
	fx:drawBelow()
	for _, e in ipairs(enemies) do e:draw() end
	player:draw()
	fx:draw()
	love.graphics.pop()
	hud:draw()
end

function M.keypressed(key)
	if G.dying then return end
	if key == "escape" then
		M.switch("pause")
	elseif key == "space" or key == "lshift" or key == "rshift" then
		if player:dash() then
			Audio.play("dash")
			local footX, footY = player:feet()
			fx:dustPuff(footX, footY - 4, 10)
		end
	end
end

return M
