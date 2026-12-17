local Audio = {}

local RATE = 22050
local TAU = math.pi * 2
local sounds = {}
local music
local muted = false
local master = 0.7
local ready = false

local function synth(duration, fn)
	local n = math.floor(duration * RATE)
	local data = love.sound.newSoundData(n, RATE, 16, 1)
	for i = 0, n - 1 do
		local v = fn(i / RATE, duration)
		if v > 1 then
			v = 1
		elseif v < -1 then
			v = -1
		end
		data:setSample(i, v)
	end
	return love.audio.newSource(data)
end

local function chirp(f0, f1, t, dur)
	return math.sin(TAU * (f0 * t + (f1 - f0) * t * t / (2 * dur)))
end

local function env(t, dur)
	return math.min(1, t / 0.004) * (1 - t / dur)
end

local function noise()
	return love.math.random() * 2 - 1
end

local function build()
	sounds.coin = synth(0.18, function(t, d)
		local f = t < 0.07 and 988 or 1319
		return 0.4 * env(t, d) * math.sin(TAU * f * t)
	end)
	sounds.hit = synth(0.35, function(t, d)
		return env(t, d) * (0.35 * noise() + 0.6 * chirp(170, 45, t, d))
	end)
	sounds.click = synth(0.06, function(t, d)
		return 0.22 * env(t, d) * (math.sin(TAU * 700 * t) > 0 and 1 or -1)
	end)
	sounds.powerup = synth(0.4, function(t, d)
		local notes = { 523, 659, 784, 1046 }
		local f = notes[math.min(4, math.floor(t / 0.1) + 1)]
		return 0.4 * env(t, d) * math.sin(TAU * f * t)
	end)
	sounds.gameover = synth(1.0, function(t, d)
		return 0.5 * env(t, d) * (chirp(440, 90, t, d) + 0.4 * chirp(330, 70, t, d))
	end)
	sounds.dash = synth(0.18, function(t, d)
		local e = (1 - t / d)
		return e * e * (0.3 * noise() + 0.25 * chirp(250, 900, t, d))
	end)
	sounds.wave = synth(0.5, function(t, d)
		local f = t < 0.25 and 440 or 660
		return 0.35 * env(t, d) * math.sin(TAU * f * t)
	end)
end

function Audio.load()
	ready = pcall(build)
end

function Audio.play(name, volume, pitch)
	if not ready or muted then
		return
	end
	local src = sounds[name]
	if not src then
		return
	end
	pcall(function()
		local s = src:clone()
		s:setVolume((volume or 1) * master)
		s:setPitch(pitch or 1)
		s:play()
	end)
end

-- plays looping background music only if a music file exists
function Audio.playMusic()
	if music then
		if not music:isPlaying() then
			music:play()
		end
		return
	end
	for _, name in ipairs({ "music.ogg", "music.mp3", "music.wav" }) do
		if love.filesystem.getInfo(name) then
			local ok, src = pcall(love.audio.newSource, name, "stream")
			if ok then
				music = src
				music:setLooping(true)
				music:setVolume(0.35)
				music:play()
			end
			return
		end
	end
end

function Audio.toggleMute()
	muted = not muted
	pcall(love.audio.setVolume, muted and 0 or 1)
end

function Audio.isMuted()
	return muted
end

return Audio
