extends SceneTree
const S=preload("res://src/sentry.gd")
const P=preload("res://src/pool.gd")
const T=preload("res://src/tuning.gd")
const Scene=preload("res://main.tscn")
var failed=0
func _initialize():
	run.call_deferred()

func check(ok,label):
	if not ok: failed+=1
	print("PASS " if ok else "FAIL ",label)

func run():
	var e=S.new(Vector2.ZERO,0)
	check(e.sees(Vector2(200,0),true) and not e.sees(Vector2(-100,0),true) and not e.sees(Vector2(310,0),true) and not e.sees(Vector2(0,100),true),"FOV and range")
	e.update(Vector2(200,0),0.01)
	check(e.mode==S.Mode.CHASE,"Chase")
	e.update(Vector2(80,0),0.01)
	check(e.mode==S.Mode.ATTACK and e.update(Vector2(80,0),0.5) and not e.update(Vector2(80,0),0.1),"Attack once")
	e.update(Vector2(-80,0),0.01)
	check(e.mode==S.Mode.IDLE,"Idle")
	var pool=P.new()
	for i in 600:
		pool.update(1.0/60)
		pool.shoot(Vector2.ONE,Vector2.RIGHT)
	print("10s active=",pool.active()," peak=",pool.peak," skipped=",pool.skipped)
	check(pool.peak==24 and pool.slots.size()==24 and pool.skipped>0,"capacity")
	pool.update(1)
	check(pool.active()==0 and pool.slots[0].pos==Vector2.ZERO and pool.shoot(Vector2.ONE,Vector2.RIGHT),"TTL and reuse")
	for fps in [30,144]:
		var pos=Vector2.ZERO
		for i in fps: pos=T.follow(pos,Vector2(1000,0),1.0/fps)
		check(absf(pos.x-999.66454)<0.001,"camera %d FPS x=%.5f"%[fps,pos.x])
	for n in 3:
		var g=Scene.instantiate()
		root.add_child(g)
		await process_frame
		var p=g.pilot
		if n==0:
			for diag in [false,true]:
				p.position=T.HOME
				p.rotation=1.2
				Input.action_press("right")
				if diag: Input.action_press("up")
				for tick in 60:
					await physics_frame
					p.fly(1.0/60,310,false,Vector2.ZERO)
				Input.action_release("right")
				Input.action_release("up")
				var d=p.position.distance_to(T.HOME)
				check(absf(d-310)<0.01 and is_equal_approx(p.rotation,1.2),"diagonal=%s distance=%.4f zero aim"%[diag,d])
		p.damage()
		check(g.hud.reactions==1 and g.sound.reactions==1 and g.hud.health==4 and p.health_changed.get_connections().size()==2,"observer run %d"%(n+1))
		g.hud.queue_free()
		await process_frame
		await process_frame
		p.shield=0
		p.damage()
		check(g.sound.reactions==2 and p.health_changed.get_connections().size()==1,"remove HUD")
		g.queue_free()
		await process_frame
		await process_frame
		check(not is_instance_valid(p) and not Performance.has_custom_monitor("Orbit/Active bolts"),"cleanup")
	print("FAILED=",failed)
	quit(1 if failed else 0)
