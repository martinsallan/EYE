-- Pedra grave, atrito e estalos curtos. Cada impacto nasce no apoio.
local function layer(parent, name, file, rate, volume, looped)
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = "rbxasset://sounds/" .. file
	sound.PlaybackSpeed = rate
	sound.Volume = volume
	sound.Looped = looped or false
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 26
	sound.RollOffMaxDistance = 205
	local eq = Instance.new("EqualizerSoundEffect")
	eq.LowGain = 6
	eq.MidGain = -2
	eq.HighGain = -10
	eq.Parent = sound
	sound.Parent = parent
	return sound
end
return function(root)
	local chest = Instance.new("Attachment")
	chest.Position = Vector3.new(0, 12, 0)
	chest.Parent = root
	local grind = layer(chest, "Atrito", "action_get_up.mp3", 0.29, 0.4, true)
	local rush = layer(chest, "Massa", "action_falling.ogg", 0.35, 0.2, true)
	local split = layer(chest, "Fissura", "impact_explosion_03.mp3", 0.28, 0.82)
	local tension = layer(chest, "Tensão", "action_get_up.mp3", 0.68, 1)
	local sounds = { grind, rush, split, tension }
	local rear = Instance.new("Attachment")
	rear.Parent = root
	local clang = layer(rear, "Chapa", "bass.wav", 0.68, 0.82)
	local scrape = layer(rear, "Arrasto", "action_get_up.mp3", 0.61, 0.3, true)
	local loose = layer(rear, "Soltura", "switch.wav", 0.47, 0.66)
	for _, s in { clang, scrape, loose } do
		table.insert(sounds, s)
	end
	local feet = {}
	for i = 1, 4 do
		local attach = Instance.new("Attachment")
		attach.Parent = root
		local thud = layer(attach, "Peso", "action_jump_land.mp3", 0.29 + i * 0.018, 1.1)
		local chip = layer(attach, "Cascalho", "impact_explosion_03.mp3", 0.5 + i * 0.045, 0.28)
		local dust = Instance.new("ParticleEmitter")
		dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
		dust.Color = ColorSequence.new(Color3.fromRGB(132, 117, 100))
		dust.Size = NumberSequence.new(0.55, 2.3)
		dust.Transparency = NumberSequence.new(0.76, 1)
		dust.Lifetime = NumberRange.new(0.29, 0.58)
		dust.Speed = NumberRange.new(1, 3)
		dust.SpreadAngle = Vector2.new(72, 72)
		dust.Rate = 0
		dust.Parent = attach
		feet[i] = { at = attach, thud = thud, chip = chip, dust = dust }
		table.insert(sounds, thud)
		table.insert(sounds, chip)
	end
	return function(p, last, awake, distance)
		if not awake or distance > 210 then
			for _, s in sounds do
				if s.IsPlaying then
					s:Stop()
				end
			end
			return
		end
		local mode = p.mode
		local speed = p.speed / 38
		local grip = p.grip or 0
		if p.car then
			local lateral = if mode == "Hook" or mode == "Swipe" then p.side * 3.2 else 0
			rear.WorldPosition = p.car * Vector3.new(lateral, 2.4, 3)
		end
		if grip > 0 then
			scrape.Volume = 0.14 + 0.1 * grip
			scrape.PlaybackSpeed = 0.36 + speed * 0.36
			if not scrape.IsPlaying then
				scrape:Play()
			end
		elseif scrape.IsPlaying then
			scrape:Stop()
		end
		if p ~= last and grip > (last.grip or 0) then
			clang:Play()
			if distance < 65 then
				for i = 1, 2 do
					if grip == 1 and (i == 1) ~= p.right then
						continue
					end
					feet[i].at.WorldPosition = p.feet[i] * Vector3.new(0, -0.66, -2.65)
					feet[i].dust:Emit(3)
				end
			end
		elseif grip < (last.grip or 0) then
			loose:Play()
		end
		grind.PlaybackSpeed = 0.23 + speed * 0.42
		grind.Volume = 0.28 + speed * 0.6
		rush.Volume = speed * speed * (if p.car then 0.52 else 0.92)
		rush.PlaybackSpeed = 0.32 + speed * 0.54
		if not grind.IsPlaying then
			grind:Play()
		end
		if not rush.IsPlaying then
			rush:Play()
		end
		if mode ~= last.mode or p == last then
			if mode == "Reach" or mode == "Hook" then
				tension.PlaybackSpeed = if mode == "Reach" then 0.48 else 0.92
				tension:Play()
			elseif mode == "Gallop" or mode == "Swipe" then
				split.PlaybackSpeed = if mode == "Gallop" then 0.42 else 0.69
				split:Play()
			elseif mode == "Windup" or mode == "Brace" or mode == "Climb" then
				tension.PlaybackSpeed = if mode == "Brace" then 0.46 else 0.71
				tension:Play()
			elseif mode == "Rush" or mode == "Catch" or mode == "Wake" or mode == "Strike" then
				split.PlaybackSpeed = if mode == "Rush" then 0.54 else 0.31
				split:Play()
			end
		end
		local foot = feet[p.impact]
		if foot then
			foot.at.WorldPosition = p.feet[p.impact].Position - Vector3.yAxis
			foot.thud:Play()
			foot.chip:Play()
			if distance < 78 then
				foot.dust:Emit(3)
			end
		end
	end
end
