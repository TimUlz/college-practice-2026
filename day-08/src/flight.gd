extends Node2D
const T=preload("res://src/tuning.gd")
const Sentry=preload("res://src/sentry.gd")
const Pool=preload("res://src/pool.gd")
const Pilot=preload("res://src/pilot.gd")
const Sector=preload("res://src/sector.gd")
const Hud=preload("res://src/hud.gd")
const Audio=preload("res://src/sound.gd")
const mint=Color("69ffe1")
const gold=Color("ffcc63")
const red=Color("ff5367")
const navy=Color("0a172b")
var tune=T.new()
var pilot=Pilot.new()
var hud=Hud.new()
var sound=Audio.new()
var pool=Pool.new()
var cam=Camera2D.new()
var sky=Sector.new()
var cells=[]
var bots=[]
var particles=[]
var phase="ready"
var collected=0
var left=T.ROUND
var clock=0.0
var fire_cd=0.0
var shots=0
var dashes=0
var pulse=0.0
var flash=0.0
var bench=""
var auto=false
var capture=false
var samples=PackedFloat64Array()
var frame_us=0
var measured=false
var saved=false
var bot_log=false
var path=[]
var test_dir=""
var rng=RandomNumberGenerator.new()

func _ready():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("bench="): bench=arg.get_slice("=",1)
		if arg.begins_with("dir="): test_dir=arg.substr(4)+"/"
		if arg.begins_with("speed="): tune.speed=float(arg.substr(6))
		if arg=="auto": auto=true
		if arg=="capture": capture=true
		if arg=="debug": bot_log=true
	Engine.max_fps=144 if bench=="" else 0
	rng.seed=820
	for pair in [["left",KEY_A,KEY_LEFT],["right",KEY_D,KEY_RIGHT],["up",KEY_W,KEY_UP],["down",KEY_S,KEY_DOWN]]:
		if not InputMap.has_action(pair[0]):
			InputMap.add_action(pair[0])
			for code in pair.slice(1):
				var key=InputEventKey.new()
				key.physical_keycode=code
				InputMap.action_add_event(pair[0],key)
	sky.z_index=-5
	sky.rebuild=bench=="before"
	if sky.rebuild or DisplayServer.get_name()=="headless":
		add_child(sky)
	else:
		# Rasterize the static sector once, including the margin outside the map.
		var target=SubViewport.new()
		target.disable_3d=true
		target.size=Vector2i(3600,2440)
		target.render_target_update_mode=SubViewport.UPDATE_ONCE
		add_child(target)
		sky.position=Vector2(700,500)
		target.add_child(sky)
		var backdrop=Sprite2D.new()
		backdrop.centered=false
		backdrop.position=-sky.position
		backdrop.z_index=-5
		backdrop.texture=target.get_texture()
		add_child(backdrop)
	add_child(pilot)
	pilot.position=T.HOME
	add_child(cam)
	cam.position=T.HOME
	add_child(sound)
	var layer=CanvasLayer.new()
	add_child(layer)
	hud.g=self
	layer.add_child(hud)
	pilot.health_changed.connect(hud.health_event)
	pilot.health_changed.connect(sound.health_event)
	cells=[Vector2(1310,584),Vector2(1610,365),Vector2(1870,865),Vector2(1470,1140),Vector2(940,1220),Vector2(395,958),Vector2(510,410),Vector2(965,270)]
	path=cells.duplicate()
	path.append(T.HOME)
	var groups=[[1460,500,2.4],[840,815,-0.65],[1570,960,-2.1],[640,525,0.2],[1790,620,2.7],[900,1070,1.3],[1260,1180,2.9],[475,780,-1.0],[1120,350,2.75]]
	for a in groups: bots.append(Sentry.new(Vector2(a[0],a[1]),a[2],1 if bots.size()%2==0 else -1))
	if bench!="":
		bots.clear()
		cells.clear()
		for i in 20: bots.append(Sentry.new(T.HOME+Vector2.from_angle(i*TAU/20)*280,i*TAU/20+PI))
		for i in 50: cells.append(T.HOME+Vector2(rng.randf_range(-550,550),rng.randf_range(-260,260)))
	if auto or bench!="": phase="flight"
	if not Performance.has_custom_monitor("Orbit/Active bolts"):
		Performance.add_custom_monitor("Orbit/Active bolts",pool.active)
	frame_us=Time.get_ticks_usec()

func _exit_tree():
	if Performance.has_custom_monitor("Orbit/Active bolts"):
		Performance.remove_custom_monitor("Orbit/Active bolts")
	if pilot.health_changed.is_connected(sound.health_event):
		pilot.health_changed.disconnect(sound.health_event)

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ENTER:
				if phase=="ready": phase="flight"
			KEY_R: get_tree().reload_current_scene()
			KEY_ESCAPE:
				if phase=="flight": phase="pause"
				elif phase=="pause": phase="flight"
			KEY_F3: hud.monitor=not hud.monitor
			KEY_SPACE:
				if phase=="ready": phase="flight"
	if phase=="ready" and e is InputEventMouseButton and e.pressed: phase="flight"

func nearest():
	var dest=T.HOME
	var dist=INF
	for p in cells:
		var d=pilot.position.distance_squared_to(p)
		if d<dist:
			dist=d
			dest=p
	return dest

func burst(pos,c,n):
	for i in n:
		particles.append([pos,Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(45,235),rng.randf_range(0.13,0.43),c])

func finish(result):
	phase=result
	sound.play(4 if phase=="won" else 0)
	print("RESULT speed=",tune.speed," ",result," seconds=",snappedf(T.ROUND-left,0.001)," cells=",collected," shots=",shots," dashes=",dashes," hp=",pilot.hp," peak=",pool.peak)
	if auto: get_tree().quit()

func _physics_process(dt):
	if phase!="flight" or measured or (bench!="" and clock>=14): return
	clock+=dt
	left=maxf(0,T.ROUND-clock)
	if bench=="" and left<=0:
		finish("lost")
		return
	fire_cd-=dt
	pulse=maxf(0,pulse-dt)
	flash=maxf(0,flash-dt)
	var aim=get_global_mouse_position()-pilot.position
	var shoot=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var dash=Input.is_action_just_pressed("ui_accept") and Input.is_physical_key_pressed(KEY_SPACE)
	if auto:
		var delta:Vector2=path[collected]-pilot.position
		var axis=delta.normalized()
		for action in ["left","right","up","down"]: Input.action_release(action)
		Input.action_press("left" if axis.x<0 else "right",absf(axis.x))
		Input.action_press("up" if axis.y<0 else "down",absf(axis.y))
		dash=delta.length()>255 and pilot.cooldown<=0
		aim=delta
		var reach=420.0
		for e in bots:
			var to=e.pos-pilot.position
			if to.length()<reach:
				reach=to.length()
				aim=to
		shoot=reach<420
	elif bench!="":
		aim=Vector2.from_angle(clock*3)
		shoot=true
		dash=false
	if pilot.fly(dt,tune.speed,dash,aim):
		dashes+=1
		burst(pilot.position,mint,16)
		sound.play(3)
	if shoot and fire_cd<=0:
		var v=Vector2.from_angle(pilot.rotation)
		if pool.shoot(pilot.position+v*22,v*850):
			shots+=1
			sound.play(2)
		fire_cd=T.FIRE
	pool.update(dt)
	for e in bots:
		if e.update(pilot.position,dt) and bench=="" and pilot.shield<=0:
			pilot.damage()
			flash=0.17
			burst(pilot.position,red,20)
		if bench!="": continue
		for bolt in pool.slots:
			if bolt.ttl>0 and bolt.pos.distance_squared_to(e.pos)<676:
				bolt.release()
				e.hp-=1
				e.hit=0.09
				burst(e.pos,red,5)
				if e.hp<=0:
					burst(e.pos,gold,16)
					break
	bots=bots.filter(func(e):return e.hp>0)
	for i in range(particles.size()-1,-1,-1):
		var p=particles[i]
		p[0]+=p[1]*dt
		p[2]-=dt
		if p[2]<=0: particles.remove_at(i)
	if bench=="":
		if pilot.hp<=0:
			finish("lost")
			return
		for i in range(cells.size()-1,-1,-1):
			if cells[i].distance_to(pilot.position)<38:
				burst(cells[i],gold,22)
				cells.remove_at(i)
				collected+=1
				sound.play(1)
				pulse=0.18
		if cells.is_empty() and pilot.position.distance_to(T.HOME)<65: finish("won")
	if bot_log and Engine.get_physics_frames()%60==0 and not bots.is_empty():
		bots[0].sees(pilot.position,true)
		print("Active bolts ",pool.active(),"/",T.CAPACITY)

func metrics():
	var n=samples.size()
	var avg=0.0
	var peak=0.0
	if measured or (bench=="" and hud.monitor):
		for v in samples:
			avg+=v
			peak=maxf(peak,v)
		avg/=maxi(n,1)
	return ["Frame avg     %.2f ms"%avg,"Peak             %.2f ms"%peak,"Samples       %d"%n,
		"Nodes           %d"%Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"Objects        %d"%Performance.get_monitor(Performance.OBJECT_COUNT),
		"Static           %.2f MiB"%(Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0),
		"Bolts            %d / %d"%[pool.active(),T.CAPACITY],
		"Sky builds    %d"%sky.builds]

func shot(name):
	await RenderingServer.frame_post_draw
	var err=get_viewport().get_texture().get_image().save_png(test_dir+name+".png")
	print("PNG ",name," error=",err)

func _process(dt):
	if phase!="pause":
		cam.position=T.follow(cam.position,pilot.position,dt)
		cam.offset=Vector2(sin(clock*190),cos(clock*131))*flash*38
		queue_redraw()
	if is_instance_valid(hud):
		if bench=="" and hud.monitor:
			samples.append(dt*1000)
			if samples.size()>146: samples.remove_at(0)
		hud.queue_redraw()
	if capture and Engine.get_process_frames()>5 and not saved and (phase=="ready" or clock>=1.9):
		saved=true
		shot("title" if phase=="ready" else "flight")
		if phase=="ready":
			await get_tree().create_timer(0.4).timeout
			get_tree().quit()
	if bench!="":
		var now=Time.get_ticks_usec()
		var ms=(now-frame_us)*0.001
		frame_us=now
		if clock>=2 and not measured: samples.append(ms)
		if clock>=14 and not measured:
			measured=true
			print("PROFILE ",bench," ",metrics()," peak_bolts=",pool.peak," shots=",shots)
			if test_dir!="":
				var f=FileAccess.open(test_dir+bench+".csv",FileAccess.WRITE)
				f.store_line("frame_ms")
				for ms0 in samples: f.store_line("%.3f"%ms0)
				f.close()
				await get_tree().process_frame
				await shot(bench)
			get_tree().quit()

func poly(points:Array,c):
	draw_colored_polygon(PackedVector2Array(points),c)

func glow(p,r,c):
	for i in 6:
		draw_circle(p,r*(1.0-i*0.14),Color(c,0.043+i*0.013))

func _draw():
	var col=mint if collected==8 else Color("4a98b8")
	var home=T.HOME
	for i in 12:
		var a=i*PI/6+clock*0.1
		draw_arc(home,64,a,a+0.38,12,col,3,true)
		draw_arc(home,71,a,a+0.17,8,Color(col,0.5),1,true)
	draw_circle(home,46,Color(col,0.12))
	draw_arc(home,45,0,TAU,90,col,1,true)
	for v in cells:
		glow(v,45,gold)
		draw_set_transform(v,sin(clock*2+v.x)*0.14)
		poly([Vector2(0,-19),Vector2(13,0),Vector2(0,19),Vector2(-13,0)],gold)
		poly([Vector2(0,-12),Vector2(7,0),Vector2(0,12),Vector2(-7,0)],Color("a75b22"))
		draw_line(Vector2(0,-7),Vector2(0,7),Color.WHITE,4)
		for s in [-1,1]:
			draw_line(Vector2(s*19,-5),Vector2(s*19,5),gold,2)
	draw_set_transform(Vector2.ZERO)
	for e in bots:
		var a=deg_to_rad(e.fov_deg*0.5)
		var c=red if e.mode!=0 else Color("ee736e")
		var points=PackedVector2Array([e.pos])
		for j in 35: points.append(e.pos+Vector2.from_angle(e.facing-a+2*a*j/34)*e.sight_range)
		draw_colored_polygon(points,Color(c,0.14 if e.mode!=0 else 0.065))
		draw_arc(e.pos,e.sight_range,e.facing-a,e.facing+a,34,Color(c,0.4),1.5,true)
		for idx in [1,35]: draw_line(e.pos,points[idx],Color(c,0.24),1.2,true)
		if e.mode==2 and not e.fired:
			draw_arc(e.pos,147,0,TAU,90,Color(red,0.5),2,true)
			draw_arc(e.pos,147*(1-e.age/0.49),0,TAU,90,red,2,true)
		draw_set_transform(e.pos,e.facing)
		glow(Vector2.ZERO,39,red)
		draw_circle(Vector2.ZERO,16,navy)
		for s in [-1,1]:
			poly([Vector2(-20,s*8),Vector2(-12,s*22),Vector2(13,s*18),Vector2(20,s*10),Vector2(0,s*13)],Color.WHITE if e.hit>0 else c)
			draw_line(Vector2(-11,5*s),Vector2(-21,9*s),red,3)
		draw_circle(Vector2(5,0),9,red)
		draw_circle(Vector2(8,0),4,Color.WHITE)
		draw_set_transform(Vector2.ZERO)
		if e.mode!=0: draw_string(ThemeDB.fallback_font,e.pos+Vector2(-4,-30),"!",0,-1,22,red)
	for b in pool.slots:
		if b.ttl>0:
			draw_line(b.pos,b.pos-b.vel*0.029,mint,4,true)
			draw_circle(b.pos,3,Color.WHITE)
	for p in particles: draw_line(p[0],p[0]-p[1]*0.045,Color(p[3],minf(p[2]*5,1)),2.5)
	var origin=pilot.position
	if pulse>0: draw_arc(origin,90-pulse*420,0,TAU,48,Color(gold,pulse*5),3)
	if pilot.shield>0: draw_arc(origin,34,0,TAU,48,mint,2)
	draw_set_transform(origin,pilot.rotation)
	glow(Vector2(-19,0),40,mint)
	var exhaust=28+sin(clock*40)*4+pilot.velocity.length()*0.06
	poly([Vector2(-14,-7),Vector2(-exhaust,0),Vector2(-14,7)],mint)
	for s in [-1,1]:
		poly([Vector2(28,0),Vector2(-20,s*19),Vector2(-12,s*4),Vector2(-16,0)],Color("f3fdff") if s<0 else Color("89b2cd"))
		poly([Vector2(4,7*s),Vector2(-21,s*22),Vector2(-19,s*15)],mint)
	poly([Vector2(13,0),Vector2(-5,-6),Vector2(-10,0),Vector2(-5,6)],navy)
	draw_line(Vector2(-6,0),Vector2(6,0),mint,3)
	draw_set_transform(Vector2.ZERO)
