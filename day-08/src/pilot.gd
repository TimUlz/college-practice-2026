extends CharacterBody2D
const T=preload("res://src/tuning.gd")
signal health_changed(value:int)
var hp:=T.HEALTH
var shield:=0.0
var cooldown:=0.0
var boost:=0.0
var thrust:=Vector2.RIGHT

func damage():
	if shield>0 or hp<=0: return
	hp-=1
	shield=0.95
	health_changed.emit(hp)

func fly(dt:float,speed:float,dash:bool,aim:Vector2)->bool:
	var axis=Input.get_vector("left","right","up","down")
	if not aim.is_zero_approx(): rotation=aim.angle()
	shield=maxf(0,shield-dt)
	cooldown=maxf(0,cooldown-dt)
	boost=maxf(0,boost-dt)
	var used=dash and cooldown<=0
	if used:
		thrust=axis if axis.length_squared()>0 else Vector2.from_angle(rotation)
		cooldown=T.DASH
		boost=0.14
		shield=maxf(shield,0.24)
	velocity=thrust*890 if boost>0 else axis*speed
	move_and_slide()
	position=position.clamp(Vector2(30,30),T.SIZE-Vector2(30,30))
	return used
