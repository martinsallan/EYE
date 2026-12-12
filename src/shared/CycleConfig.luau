local reference = table.freeze({
	SleepSeconds = 8,
	WarningSeconds = 7,
	AwakeSeconds = 10,
	VehicleSpeed = 8,
	TankCapacity = 100,
	StartingFuel = 50,
	FuelPickupAmount = 38,
	FuelPerStud = 0.5,
	FieldFuelPerSecond = 6,
	EfficientFieldFuelPerSecond = 3.5,
	FieldSize = Vector3.new(10, 7, 11),
	FieldOffset = CFrame.new(0, 2.5, 0),
	PetrificationPerSecond = 0.12,
	PetrifiedWalkSpeedRatio = 0.25,
	ShelterExposureMultiplier = 0.25,
	VehiclePetrificationPerSecond = 0.12,
	VehicleRecoveryPerSecond = 0.035,
})

local chapter = table.clone(reference)
chapter.SleepSeconds = 60
chapter.WarningSeconds = 16
chapter.AwakeSeconds = 12
chapter.VehicleSpeed = 32
chapter.ReverseSpeedRatio = 10 / chapter.VehicleSpeed
chapter.DriveAcceleration = 16
chapter.DriveBraking = 32
chapter.DriveTurnPerStud = math.rad(2.75)
chapter.TankCapacity = 110
chapter.StartingFuel = 79
chapter.FuelPerStud = 0.065
chapter.FieldFuelPerSecond = 1.4
chapter.EfficientFieldFuelPerSecond = 0.8

return table.freeze({
	Reference = reference,
	Chapter = table.freeze(chapter),
})
