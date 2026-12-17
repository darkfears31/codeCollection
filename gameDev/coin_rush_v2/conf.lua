function love.conf(t)
	t.identity = "coinrush"
	t.window.title = "Coin Rush: Survive the Swarm"
	t.window.width = 1200
	t.window.height = 900
	t.window.vsync = 1
	t.modules.joystick = false
	t.modules.physics = false
end
