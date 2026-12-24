extends Node2D
var peer_id:int
var input=Vector2.ZERO
var aim=Vector2.RIGHT
var last_input=-1000
var last_shot=-1000
var last_packet=-1000
var kick=0.0
var origin:Vector2
var moved=false

func setup(id:int):
	peer_id=id
	name=str(id)
	position=Vector2(350 if id==1 else 930,360)
	origin=position
	aim=Vector2.RIGHT if id==1 else Vector2.LEFT
	var sync=MultiplayerSynchronizer.new()
	sync.name="Sync"
	var cfg=SceneReplicationConfig.new()
	for prop in [NodePath(".:position"),NodePath(".:aim")]:
		cfg.add_property(prop)
		cfg.property_set_spawn(prop,true)
		cfg.property_set_replication_mode(prop,SceneReplicationConfig.REPLICATION_MODE_ALWAYS)
	sync.replication_config=cfg
	sync.replication_interval=0.033
	add_child(sync)
	set_multiplayer_authority(1)

func _process(dt):
	kick=maxf(0,kick-dt)
	if not moved and origin.distance_to(position)>20:
		moved=true
		print("MOTION id=",peer_id," at=",position)
	queue_redraw()

func _draw():
	var c=Color("50f9da") if peer_id==1 else Color("ffac51")
	for i in 8: draw_circle(Vector2.ZERO,39-i*3,Color(c,0.038))
	var mine=peer_id==multiplayer.get_unique_id()
	draw_arc(Vector2.ZERO,29,0,TAU,48,Color(c,0.85 if mine else 0.26),1.6,true)
	draw_string(ThemeDB.fallback_font,Vector2(-55,-39),("YOU" if mine else "ALLY"),HORIZONTAL_ALIGNMENT_CENTER,110,14,c)
	draw_set_transform(Vector2.ZERO,aim.angle())
	draw_colored_polygon(PackedVector2Array([Vector2(-9,-7),Vector2(-31-100*kick,0),Vector2(-9,7)]),c)
	draw_colored_polygon(PackedVector2Array([Vector2(24,0),Vector2(-18,-16),Vector2(-10,0),Vector2(-18,16)]),Color.WHITE)
	draw_colored_polygon(PackedVector2Array([Vector2(12,0),Vector2(-11,-7),Vector2(-6,0),Vector2(-11,7)]),Color("0a2545"))
	draw_circle(Vector2(-1,0),3,c)
