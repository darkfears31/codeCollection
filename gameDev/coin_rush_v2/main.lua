-- State dispatch only. All gameplay lives in states/ and the class modules.
local Audio = require("Audio")
local util = require("util")

local states = {
	menu = require("states.menu"),
	play = require("states.play"),
	pause = require("states.pause"),
	gameover = require("states.gameover"),
}
local current

local function switch(name, ...)
	if current and current.leave then current.leave() end
	current = states[name]
	current.enter(...)
end

function love.load()
	love.math.setRandomSeed(os.time())
	util.loadHighScore()
	Audio.load()
	for _, state in pairs(states) do state.switch = switch end
	switch("menu")
end

function love.update(dt)
	current.update(math.min(dt, 1 / 20))
end

function love.draw()
	current.draw()
end

function love.keypressed(key)
	if key == "m" then
		Audio.toggleMute()
	elseif current.keypressed then
		current.keypressed(key)
	end
end

function love.mousepressed(x, y, button)
	if current.mousepressed then current.mousepressed(x, y, button) end
end

function love.focus(focused)
	if not focused and current == states.play then states.play.requestPause() end
end

function love.quit()
	states.play.saveBest()
end
