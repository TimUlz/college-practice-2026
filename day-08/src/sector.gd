extends Node2D
const T=preload("res://src/tuning.gd")
var rebuild=false
var builds=0

func _process(_dt):
	if rebuild: queue_redraw()

func _draw():
	builds+=1
	var rng=RandomNumberGenerator.new()
	rng.seed=1804
	draw_rect(Rect2(-700,-500,3600,2440),Color("061021"))
	for i in 45:
		draw_circle(Vector2(640,450),1450-i*30,Color(0.06,0.27,0.43,0.021))
		draw_circle(Vector2(2030,1200),1050-i*22,Color(0.24,0.12,0.48,0.018))
	for i in 3800:
		var p=Vector2(rng.randf_range(-500,2700),rng.randf_range(-300,1780))
		var c=Color("82ddff").lerp(Color.WHITE,rng.randf())
		c.a=rng.randf_range(0.12,0.86)
		var r=1.5 if i%11==0 else 0.75
		draw_circle(p,r,c)
		if i%63==0:
			draw_line(p-Vector2(4,0),p+Vector2(4,0),c,0.7)
			draw_line(p-Vector2(0,4),p+Vector2(0,4),c,0.7)
	var center=Vector2(752,513)
	for i in 24:
		draw_circle(center,240-i*3,Color(0.25,0.76,1,0.024))
	draw_circle(center,171,Color("82e0ff"),true,-1,true)
	draw_circle(center+Vector2(2,3),168,Color("2d6d99"),true,-1,true)
	for j in 160:
		var y=j*2-160
		var extent=sqrt(160*160-y*y)
		var k=rng.randf_range(0.13,0.41)+0.12*sin(j*0.27)
		var a=center+Vector2(-extent,y).rotated(-0.4)
		var b=center+Vector2(extent,y).rotated(-0.4)
		draw_line(a,b,Color(0.35,0.77,0.95,k),2.2)
	for j in 50:
		draw_circle(center+Vector2(18,25),164-j*0.9,Color(0.016,0.043,0.106,0.128))
	for i in 8:
		draw_set_transform(center,-0.4,Vector2(1,0.21))
		draw_arc(Vector2.ZERO,246+i*6,0,PI,96,Color(0.64,0.9,1,0.32-i*0.027),3.0,true)
		draw_arc(Vector2.ZERO,246+i*6,PI,TAU,96,Color(0.64,0.9,1,0.14),1,true)
	draw_set_transform(Vector2.ZERO)
	for i in 7:
		draw_arc(T.HOME,140+122*i,0,TAU,180,Color("274561"),1,true)
	for i in 72:
		var v=Vector2.from_angle(i*TAU/72)
		draw_line(T.HOME+v*378,T.HOME+v*(395 if i%6==0 else 384),Color("41708d"),1.4)
	for i in 160:
		var a=rng.randf()*TAU
		var p=T.HOME+Vector2(cos(a)*820,sin(a)*565)+Vector2(rng.randf_range(-110,110),rng.randf_range(-85,85))
		var pts=PackedVector2Array()
		for j in 7: pts.append(p+Vector2.from_angle(j*TAU/7)*rng.randf_range(5,19))
		draw_colored_polygon(pts,Color("182a43"))
		draw_polyline(pts.slice(3,7),Color("33506b"),1.5,true)
	draw_rect(Rect2(Vector2(15,15),T.SIZE-Vector2(30,30)),Color("568499"),false,3)
