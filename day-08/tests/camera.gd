extends SceneTree
const T=preload("res://src/tuning.gd")
var elapsed=0.0
var frames=0
var pos=Vector2.ZERO
var warmup=10
func _initialize():
	Engine.max_fps=int(OS.get_cmdline_user_args()[0])
func _process(dt):
	if warmup>0:
		warmup-=1
		return false
	var step=minf(dt,1.0-elapsed)
	pos=T.follow(pos,Vector2(1000,0),step)
	elapsed+=step
	frames+=1
	if elapsed>=1.0:
		print("cap=",Engine.max_fps," frames=",frames," x=",pos.x)
		return true
	return false
