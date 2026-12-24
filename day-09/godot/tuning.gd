extends RefCounted

var speed := 310.0
const HEALTH = 5
const RANGE = 305.0
const FOV = 94.0
const FIRE = 0.13
const DASH = 1.6
const ROUND = 50.0
const CAPACITY = 24
const SIZE = Vector2(2200,1440)
const HOME = SIZE / 2.0

static func follow(current:Vector2, target:Vector2, delta:float) -> Vector2:
	return current.lerp(target,1.0-exp(-8.0*delta))
