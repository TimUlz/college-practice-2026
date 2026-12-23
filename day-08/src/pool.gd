extends RefCounted
const T=preload("res://src/tuning.gd")
class Bolt:
	var pos:=Vector2.ZERO
	var vel:=Vector2.ZERO
	var ttl:=0.0
	func release():
		pos=Vector2.ZERO
		vel=Vector2.ZERO
		ttl=0.0

var slots:Array[Bolt]=[]
var peak:=0
var skipped:=0
func _init():
	for i in T.CAPACITY: slots.append(Bolt.new())

func active()->int:
	var count=0
	for b in slots:
		if b.ttl>0: count+=1
	return count

func shoot(p:Vector2,v:Vector2)->bool:
	for b in slots:
		if b.ttl<=0:
			b.pos=p
			b.vel=v
			b.ttl=0.82
			peak=maxi(peak,active())
			return true
	skipped+=1
	return false

func update(dt:float):
	for b in slots:
		if b.ttl<=0: continue
		b.ttl-=dt
		b.pos+=b.vel*dt
		if b.ttl<=0: b.release()
