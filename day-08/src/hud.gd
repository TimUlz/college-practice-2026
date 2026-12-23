extends Node2D
var g
var health=5
var reactions=0
var monitor=false
const paper=Color("f1f8ff")
const mint=Color("65ffe1")
const gold=Color("ffcc63")
const red=Color("ff6a74")
const muted=Color("9fb5cf")
const panel=Color("071327ee")

func health_event(value):
	health=value
	reactions+=1

func _exit_tree():
	if is_instance_valid(g) and is_instance_valid(g.pilot) and g.pilot.health_changed.is_connected(health_event):
		g.pilot.health_changed.disconnect(health_event)

func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func txt(x,y,s,size=16,c=paper,align=0,width=-1):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),str(s),align,width,size,c)

func middle(y,s,size,c=paper):
	txt(0,y,s,size,c,HORIZONTAL_ALIGNMENT_CENTER,1280)

func _draw():
	if not g: return
	var t=ceili(g.left)
	box(24,22,260,76,panel)
	box(24,22,4,76,mint)
	txt(44,49,"ORBIT   /   NIGHT SHIFT",17)
	for i in 5: box(44+45*i,66,39,12,mint if i<health else Color("273754"))
	box(516,22,248,62,panel)
	txt(536,48,"CELLS",13,muted)
	txt(536,72,"%02d   /   08"%g.collected,19,gold)
	box(641,36,1,34,Color("435470"))
	txt(665,62,"%02d:%02d"%[int(t/60),t%60],24,red if t<10 else paper)
	box(1030,22,226,76,panel)
	txt(1051,49,"PHASE DASH",14,muted)
	txt(1178,49,"SPACE",13,mint)
	box(1051,67,182,8,Color("213a54"))
	box(1051,67,182*(1-g.pilot.cooldown/g.T.DASH),8,mint)
	if g.phase=="flight" or g.phase=="ready":
		var goal=g.nearest()
		var offset=goal-g.cam.position
		if abs(offset.x)>570 or abs(offset.y)>250:
			var u=offset.normalized()
			var p=Vector2(640,360)+u*minf(567/maxf(abs(u.x),0.01),237/maxf(abs(u.y),0.01))
			draw_colored_polygon(PackedVector2Array([p+u*12,p-u*8+u.orthogonal()*8,p-u*8-u.orthogonal()*8]),gold if g.collected<8 else mint)
		if g.phase=="flight":
			box(432,646,416,46,panel)
			middle(676,("RETURN TO THE BEACON" if g.collected==8 else "NEXT CELL    /    %03d m"%int(g.pilot.position.distance_to(goal)/10)),17,mint if g.collected==8 else gold)
	if g.phase=="ready":
		box(357,484,566,196,panel)
		box(357,484,566,3,gold)
		middle(530,"N I G H T    S H I F T",32)
		middle(563,"Recover 8 cells and return to the beacon in 50 seconds.",17,gold)
		middle(603,"WASD    fly      /      Mouse    aim + fire      /      Space    dash",16)
		middle(647,"PRESS ENTER TO LAUNCH",18,mint)
	elif g.phase!="flight":
		box(0,0,1280,720,Color("020919ac"))
		box(360,220,560,270,panel)
		var wins=g.phase=="won"
		middle(294,"CARGO SECURED" if wins else ("PAUSED" if g.phase=="pause" else "SIGNAL LOST"),34,mint if wins else gold)
		middle(351,"%d / 8 cells     ·     %d shots     ·     %d dashes"%[g.collected,g.shots,g.dashes],18)
		middle(390,"Flight time   %.2f s"%(g.T.ROUND-g.left),17,muted)
		middle(450,"ESC   Resume        R   Restart" if g.phase=="pause" else "R   /   FLY AGAIN",18,mint)
	if g.bench!="" or monitor:
		box(24,122,334,310,panel)
		txt(44,154,"MONITORS    /    "+("CACHED" if g.bench=="after" else ("REDRAW" if g.bench=="before" else "LIVE")),16,mint)
		var a=g.metrics()
		for i in a.size():
			txt(44,185+i*25,a[i],15,muted if i<3 else paper)
		for i in mini(146,g.samples.size()):
			var h=minf(g.samples[g.samples.size()-1-i]*1.3,36)
			box(336-i*2,418-h,1.5,h,mint if h<22 else red)
