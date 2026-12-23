extends RefCounted
const T = preload("res://src/tuning.gd")
enum Mode {IDLE, CHASE, ATTACK}
var mode := Mode.IDLE
var pos:Vector2
var facing:float
var hp := 3
var sight_range := T.RANGE
var fov_deg := T.FOV
var age := 0.0
var hit := 0.0
var fired := false
var direction := 1
var flash := 0.0

func _init(p:Vector2,a:float,signum:int=1):
	pos=p
	facing=a
	direction=signum
	enter(Mode.IDLE)

func sees(target:Vector2,debug=false)->bool:
	var offset=target-pos
	var dot=Vector2.from_angle(facing).dot(offset.normalized())
	if debug: print("to=",offset," dot=",dot)
	return offset.length_squared()<=sight_range*sight_range and (offset.is_zero_approx() or dot>=cos(deg_to_rad(fov_deg/2)))

func enter(next:Mode):
	mode=next
	age=0
	match mode:
		Mode.IDLE: flash=0
		Mode.CHASE: flash=0.28
		Mode.ATTACK: fired=false

func exit():
	match mode:
		Mode.IDLE: flash=0
		Mode.CHASE: flash=0
		Mode.ATTACK: fired=false

func change(next:Mode):
	if next!=mode:
		exit()
		enter(next)

func update(target:Vector2,dt:float)->bool:
	hit=maxf(0,hit-dt)
	flash=maxf(0,flash-dt)
	age+=dt
	var offset=target-pos
	if not sees(target):
		change(Mode.IDLE)
		facing+=direction*0.52*dt
		return false
	if not offset.is_zero_approx():
		facing=offset.angle()
	match mode:
		Mode.IDLE: change(Mode.CHASE)
		Mode.CHASE:
			if offset.length()<124: change(Mode.ATTACK)
			else: pos+=offset.normalized()*138*dt
		Mode.ATTACK:
			if offset.length()>147: change(Mode.CHASE)
			elif age>=1.15: change(Mode.CHASE)
			elif not fired and age>=0.48:
				fired=true
				return true
	return false
