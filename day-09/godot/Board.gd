extends Node2D
var g
var addr="127.0.0.1"
func _ready():
	for ip in IP.get_local_addresses():
		if ip.begins_with("192.168.") or ip.begins_with("10."):
			addr=ip
			break
const mint=Color("50f9da")
const gold=Color("ffac51")
const white=Color("edf7ff")
const muted=Color("9fb9d7")
const navy=Color("050f22ed")
func box(x,y,w,h,c):draw_rect(Rect2(x,y,w,h),c)
func label(x,y,w,s,size,col,align=HORIZONTAL_ALIGNMENT_CENTER):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,align,w,size,col)
func ring(p,r,a,b,c,w):draw_arc(p,r,a,b,80,c,w,true)

func _draw():
	if not g:return
	var time=Time.get_ticks_msec()*0.001
	box(0,0,1280,720,Color("03152955"))
	if not g.active:
		box(0,0,1280,720,Color("040b19aa"))
		for i in 4:
			var a=time*0.13+i*1.52
			ring(Vector2(640,353),313+17*i,a,a+3.4,Color(mint,0.12),1.4)
		box(287,148,706,437,navy)
		box(287,148,353,4,mint)
		box(640,148,353,4,gold)
		label(0,218,1280,"S T A T I O N    0 9     /     C O - O P",16,mint)
		label(0,312,1280,"ORBIT  RELAY",72,white)
		label(0,357,1280,"Two pilots. Eight beacons. One minute.",23,muted)
		label(0,405,1280,"Fly within 440 units. Hit your colour three times to pass the turn.",16,white)
		label(0,555,1280,g.status+"    /    UDP "+str(g.port),14,gold)
		return
	var team=mint if g.hosting else gold
	var turn=mint if g.stage%2==0 else gold
	var pair=g.players.get_child_count()==2
	for x in range(40,1280,60):
		for y in range(120,600,60):draw_circle(Vector2(x,y),1,Color("91dfff38"))
	draw_rect(Rect2(27,113,1226,493),Color("8dd9fa41"),false,1)
	for i in 4:
		var v=Vector2(27 if i%2==0 else 1253,113 if i<2 else 606)
		draw_line(v,v+Vector2(25 if i%2==0 else -25,0),team,3)
		draw_line(v,v+Vector2(0,25 if i<2 else -25),team,3)
	box(27,24,1226,68,navy)
	box(27,24,5,68,team)
	label(53,53,285,"ORBIT   /   RELAY",21,white,HORIZONTAL_ALIGNMENT_LEFT)
	label(53,76,290,"01   HOST" if g.hosting else "02   WING",14,team,HORIZONTAL_ALIGNMENT_LEFT)
	for i in 8:
		var c=mint if i%2==0 else gold
		box(410+i*58,48,48,18,c if i<g.stage else Color(c,0.19))
		if i==g.stage:box(410+i*58,71,48,3,c)
	label(1024,69,199,"%02d:%02d"%[int(ceil(g.remaining)/60),int(ceil(g.remaining))%60],32,gold if g.remaining<10 else white,HORIZONTAL_ALIGNMENT_RIGHT)
	if not pair:
		box(409,283,462,155,navy)
		label(404,341,472,"WAITING FOR PILOT 02",23,mint)
		label(404,385,472,addr+"    /    UDP "+str(g.port),18,white)
	elif g.result=="":
		var pos=g.targets[g.stage]
		var local_pilot=g.players.get_node_or_null(str(multiplayer.get_unique_id()))
		if local_pilot and team==turn:
			var d=local_pilot.position.distance_to(pos)
			if d>g.RANGE:
				label(pos.x-110,pos.y+79,220,"CLOSE IN   /   "+str(ceili(d-g.RANGE)),15,gold)
				draw_dashed_line(local_pilot.position,pos,Color(gold,0.5),1.2,8)
		for i in 10:draw_circle(pos,78-i*6,Color(turn,0.039))
		for i in 3:
			var a=time*0.7+i*TAU/3
			ring(pos,48,a,a+1.89,turn if i<g.charge else Color(turn,0.4),6)
		ring(pos,36,0,TAU,turn,1.8)
		draw_circle(pos,28,navy)
		label(pos.x-42,pos.y+8,84,"%02d"%(g.stage+1),22,white)
		for p in g.players.get_children():
			if p.peer_id==multiplayer.get_unique_id():
				draw_dashed_line(p.position+p.aim*34,p.position+p.aim*g.RANGE,Color(team,0.48),1.5,8)
		for b in g.beams:
			var c=mint if b[3]==1 else gold
			draw_line(b[0],b[1],Color(c,b[4]*1.8),9,true)
			draw_line(b[0],b[1],Color(white,b[4]*4.9),2,true)
			if b[2]:ring(b[1],68-b[4]*200,0,TAU,Color(c,b[4]*4),3)
	else:
		box(390,249,500,212,navy)
		label(385,340,510,g.result,39,mint if g.stage==8 else gold)
		label(385,396,510,"HOST   /   R TO REPLAY",18,white)
	box(27,627,1226,68,navy)
	label(50,668,340,"WASD    /    MOVE",16,muted,HORIZONTAL_ALIGNMENT_LEFT)
	label(328,670,624,("YOUR BEAM" if team==turn else "ALLY BEAM")+"     %d / 3"%g.charge if pair and g.result=="" else g.status,21,turn)
	label(863,668,362,"LMB    /    FIRE       ESC    /    EXIT",16,muted,HORIZONTAL_ALIGNMENT_RIGHT)
