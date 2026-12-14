local reference = table.freeze({
	SleepSeconds = 8,
	WarningSeconds = 7,
	AwakeSeconds = 10,
	VehicleSpeed = 8,
	TankCapacity = 100,
	StartingFuel = 50,
	FuelPickupAmount = 38,
	FuelPerStud = 0.5,
	PetrificationPerSecond = 0.045,
	RecoveryPerSecond = 0.06,
	PetrifiedWalkSpeedRatio = 0.65,
})

local chapter = table.clone(reference)
-- Oficina → posto (~2.014 studs): 64 s em linha reta + parada e desembarque.
chapter.SleepSeconds = 68
chapter.WarningSeconds = 16
chapter.AwakeSeconds = 20
chapter.VehicleSpeed = 32
chapter.ReverseSpeedRatio = 10 / chapter.VehicleSpeed
chapter.DriveAcceleration = 16
chapter.DriveBraking = 32
chapter.DriveTurnPerStud = math.rad(2.75)
chapter.TankCapacity = 110
chapter.StartingFuel = 90
chapter.FuelPerStud = 0.032

return table.freeze({
	Reference = reference,
	Chapter = table.freeze(chapter),
})
