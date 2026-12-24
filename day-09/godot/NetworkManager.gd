extends Node2D
const Pilot=preload("res://Pilot.gd")
const Settings=preload("res://Settings.gd")
const Board=preload("res://Board.gd")
const Starfield=preload("res://sector.gd")
const RANGE=440.0
const targets=[Vector2(640,360),Vector2(275,203),Vector2(971,498),Vector2(674,199),Vector2(359,504),Vector2(986,240),Vector2(570,450),Vector2(670,331)]
@onready var players=$Players
@onready var spawner=$MultiplayerSpawner
var status="CHOOSE A LINK"
var active=false
var hosting=false
var testing=false
var port=Settings.PORT
var args=OS.get_cmdline_user_args()
var stage=0
var charge=0
var remaining=60.0
var result=""
var cooldown=0.0
var input_time=0.0
var sync_time=0.0
var beams=[]
var hits=0
var timer=0.0
var taken=false
var tried=false
var seen=false
var ui=Board.new()
var menu=HBoxContainer.new()
var address=LineEdit.new()
var request_time=0.0
var connecting=false

func _ready():
	Engine.max_fps=90
	testing="--test" in args
	if testing: print("TEST args=",args," save=",not OS.get_environment("RELAY_IMAGE").is_empty())
	if testing: port=Settings.TEST_PORT
	spawner.spawn_function=make_pilot
	multiplayer.peer_connected.connect(connected)
	multiplayer.peer_disconnected.connect(departed)
	multiplayer.connected_to_server.connect(linked)
	multiplayer.connection_failed.connect(func():reset("LINK FAILED   /   CHECK ADDRESS"))
	multiplayer.server_disconnected.connect(func():reset("HOST DISCONNECTED"))
	if DisplayServer.get_name()!="headless":
		var viewport=SubViewport.new()
		viewport.size=Vector2i(1280,720)
		viewport.disable_3d=true
		viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
		add_child(viewport)
		var sky=Starfield.new()
		sky.position=Vector2(-395,-217)
		viewport.add_child(sky)
		var bg=Sprite2D.new()
		bg.texture=viewport.get_texture()
		bg.centered=false
		bg.z_index=-4
		add_child(bg)
	ui.g=self
	ui.z_index=-1
	add_child(ui)
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(menu)
	menu.position=Vector2(359,466)
	menu.add_theme_constant_override("separation",10)
	var host=Button.new()
	host.text="HOST GAME"
	host.custom_minimum_size=Vector2(154,50)
	menu.add_child(host)
	host.pressed.connect(host_game)
	menu.add_child(address)
	address.text="127.0.0.1"
	address.custom_minimum_size=Vector2(230,50)
	address.max_length=45
	var join=Button.new()
	join.text="JOIN GAME"
	join.custom_minimum_size=Vector2(154,50)
	join.pressed.connect(func():join_game(address.text.strip_edges()))
	menu.add_child(join)
	if "--server" in args: host_game()
	for a in args:
		if a.begins_with("--join="): join_game(a.substr(7))

func host_game():
	if active or connecting:return
	var peer=ENetMultiplayerPeer.new()
	if testing: peer.set_bind_ip("127.0.0.1")
	var err=peer.create_server(port,1)
	if err!=OK:
		status="PORT BUSY   /   "+str(port)
		return
	multiplayer.multiplayer_peer=peer
	hosting=true
	active=true
	menu.hide()
	spawner.spawn(1)
	status="WAITING FOR PILOT 02"
	print("HOST port=",port)

func join_game(ip):
	if active or connecting:return
	if not ip.is_valid_ip_address():
		status="ENTER AN IP ADDRESS"
		return
	var peer=ENetMultiplayerPeer.new()
	if peer.create_client(ip,port)!=OK:
		status="UNREACHABLE"
		return
	connecting=true
	request_time=0
	status="CONNECTING"
	menu.hide()
	multiplayer.multiplayer_peer=peer

func linked():
	connecting=false
	active=true
	status="ONLINE"
	print("JOIN id=",multiplayer.get_unique_id())

func reset(message):
	connecting=false
	active=false
	hosting=false
	status=message
	multiplayer.multiplayer_peer=null
	for p in players.get_children(): p.queue_free()
	menu.show()
	clear_round()

func clear_round():
	stage=0
	charge=0
	result=""
	remaining=60.0
	beams.clear()
	timer=0.0
	hits=0
	seen=false

func make_pilot(id):
	var p=Pilot.new()
	p.setup(id)
	print("SPAWN ",id)
	return p

func connected(id):
	if hosting and not players.has_node(str(id)):
		clear_round()
		spawner.spawn(id)
		status="ONLINE"

func departed(id):
	if not hosting:return
	var p=players.get_node_or_null(str(id))
	if p: p.queue_free()
	status="WAITING FOR PILOT 02"
	print("DISCONNECT ",id)
	clear_round()
	await get_tree().process_frame
	await get_tree().process_frame
	print("REMAINING ",players.get_child_count())
	if testing: get_tree().quit()

func sender():
	var id=multiplayer.get_remote_sender_id()
	return players.get_node_or_null(str(id))

@rpc("any_peer","call_local","unreliable_ordered",1)
func steer(axis:Vector2,aim:Vector2):
	if not hosting:return
	var p=sender()
	if not p or not axis.is_finite() or not aim.is_finite() or axis.length_squared()>1.01:return
	var now=Time.get_ticks_msec()
	if now-p.last_packet<10:return
	p.last_packet=now
	p.input=axis.limit_length()
	if aim.length_squared()>0.001 and aim.length_squared()<1.01:p.aim=aim.normalized()
	p.last_input=now

@rpc("any_peer","call_local","reliable")
func shoot(direction:Vector2):
	if not hosting or players.get_child_count()!=2 or result!="":return
	var p=sender()
	if not p:return
	if not direction.is_finite() or absf(direction.length_squared()-1)>0.01:
		print("REJECT malformed direction")
		return
	var now=Time.get_ticks_msec()
	if now-p.last_shot<185:
		if testing: print("REJECT cooldown")
		return
	p.last_shot=now
	var ray=direction.normalized()
	var target=targets[stage]
	var t=clampf((target-p.position).dot(ray),0,RANGE)
	var hit=target.distance_to(p.position)<=RANGE and target.distance_to(p.position+ray*t)<43
	var correct=(p.peer_id==1)==(stage%2==0)
	var end=target if hit else p.position+ray*RANGE
	var ok=hit and correct
	flash.rpc(p.peer_id,p.position,end,ok)
	if ok:
		charge+=1
		if charge==3:
			stage+=1
			charge=0
			if stage==targets.size():
				result="LINK STABLE"
				print("WIN 8/8")
		snapshot.rpc(stage,charge,remaining,result)

@rpc("authority","call_local","reliable")
func flash(id:int,a:Vector2,b:Vector2,ok:bool):
	var p=players.get_node_or_null(str(id))
	if p:p.kick=0.12
	beams.append([a,b,ok,id,0.19])
	if ok:hits+=1
	if testing: print("SHOT ",id," hit=",ok)

@rpc("authority","call_remote","reliable")
func snapshot(n:int,q:int,time:float,state:String):
	stage=n
	charge=q
	remaining=time
	result=state

func _unhandled_key_input(e):
	if e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE and (active or connecting):reset("LINK CLOSED")
		if e.keycode==KEY_R and hosting and result!="":
			clear_round()
			snapshot.rpc(0,0,remaining,"")

func _physics_process(dt):
	if connecting:
		request_time+=dt
		if request_time>8:reset("NO REPLY")
	if not active or players.get_child_count()!=2 or result!="":return
	var me=players.get_node_or_null(str(multiplayer.get_unique_id()))
	if not me:return
	var axis=Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W))).limit_length()
	var aim=(get_global_mouse_position()-me.position).normalized()
	var fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_key_pressed(KEY_SPACE)
	if testing:
		axis=Vector2.from_angle(timer*2.7)*(0.67 if hosting else -0.67)
		aim=(targets[stage]-me.position).normalized()
		var distance=targets[stage].distance_to(me.position)
		if hosting==(stage%2==0) and distance>385:axis=aim
		fire=hosting==(stage%2==0) and distance<425
		if not tried:
			tried=true
			shoot.rpc_id(1,Vector2(99,0))
	input_time-=dt
	if input_time<=0:
		input_time=0.03
		steer.rpc_id(1,axis,aim)
	cooldown-=dt
	if fire and cooldown<=0 and not aim.is_zero_approx():
		shoot.rpc_id(1,aim)
		if testing and timer<0.2:shoot.rpc_id(1,aim)
		cooldown=0.27
	if hosting:
		for p in players.get_children():
			if Time.get_ticks_msec()-p.last_input<250:
				p.position=(p.position+p.input*300*dt).clamp(Vector2(50,148),Vector2(1230,571))
		remaining=maxf(0,remaining-dt)
		sync_time-=dt
		if remaining==0 and result=="":result="TIME EXPIRED"
		if sync_time<=0 or result!="":
			snapshot.rpc(stage,charge,remaining,result)
			sync_time=0.25

func _process(dt):
	for b in beams:b[4]-=dt
	beams=beams.filter(func(b):return b[4]>0)
	ui.queue_redraw()
	if testing and active and players.get_child_count()==2:
		timer+=dt
		if timer>1.6 and not taken and "--capture" in args:
			taken=true
			print("CAPTURING")
			RenderingServer.force_draw()
			var path=OS.get_environment("RELAY_IMAGE")
			if path!="":
				var image=get_viewport().get_texture().get_image()
				print("CAPTURE ",image.save_jpg(path,0.92))
		if result!="" and not seen:
			seen=true
			print("FINAL ",result," stage=",stage," hits=",hits)
			if not hosting:
				await get_tree().create_timer(0.5).timeout
				multiplayer.multiplayer_peer.close()
				get_tree().quit()
