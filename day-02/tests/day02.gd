extends SceneTree

var failed = false
var screenshots = "--shots" in OS.get_cmdline_user_args()

func _initialize():
    run.call_deferred()

func check(ok, label):
    print("PASS " if ok else "FAIL ", label)
    if not ok:
        failed = true

func frames(n):
    for i in n:
        await physics_frame

func shot(label):
    if "--svg" in OS.get_cmdline_user_args():
        snapshot(label)
    if screenshots:
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png("res://screenshots/"+label+".png")

func run():
    change_scene_to_file("res://scenes/MainMenu.tscn")
    await frames(5)
    await shot("menu")
    current_scene.get_node("Start").pressed.emit()
    await frames(6)
    var game = current_scene
    var p = game.get_node("Player")
    var hud = game.get_node("UI/Screen")
    var patrol = game.get_node("Route/Follow/Patrol")
    check(p.Health == 100 and p.is_in_group("player"), "start")
    var pool = game.get_node("BulletPool")
    var bullet = pool.Rent()
    check(bullet.visible and pool.get_child_count() == 20, "pool rent")
    pool.Return(bullet)
    check(not bullet.visible, "pool return")
    await shot("arena")
    p.position = game.get_node("Coin0").position
    await frames(18)
    check(p.Coins == 1 and p.Score == 10 and not game.has_node("Coin0"), "coin and fade")
    p.position = game.get_node("Spikes").position
    await frames(4)
    check(p.Health == 80, "spikes")
    p.TakeDamage(20)
    check(p.Health == 80, "immunity")
    p.position = game.get_node("Health5").position
    await frames(55)
    check(p.Health == 100, "health")
    p.position = game.get_node("Acid").position
    await frames(6)
    check(p.Health == 95 and not game.has_node("Acid"), "acid")
    p.position = game.get_node("Shield6").position
    await frames(55)
    check(p.Shield == 10, "shield")
    p.position = Vector2(835,385)
    await frames(5)
    check(p.Shield == 0 and p.Health == 95, "guard hits shield")
    p.position = game.get_node("Power7").position
    await frames(55)
    check(p.Power == 4, "power")
    p.position = Vector2(560,260)
    var before = patrol.global_position
    for i in 260:
        await physics_frame
        if p.Health < 95: break
    check(before != patrol.global_position and p.Health == 85, "moving patrol")
    p.position = game.get_node("Speed8").position
    await frames(20)
    check(p.SecondsLeft > 4 and p.SecondsLeft <= 5, "speed")
    await shot("boost")
    hud.get_node("Top/Pause").pressed.emit()
    var seconds = p.SecondsLeft
    await frames(12)
    check(paused and seconds == p.SecondsLeft, "pause")
    await shot("pause")
    hud.get_node("Overlay/Resume").pressed.emit()
    check(not paused, "resume")
    p.position = Vector2(560,400)
    Input.action_press("move_down")
    await frames(20)
    Input.action_release("move_down")
    check(p.position.y < 470 and p.position.y > 440, "chest")
    await frames(310)
    check(p.SecondsLeft == 0, "boost expired")
    p.position = Vector2(100,375)
    Input.action_press("move_left")
    await frames(25)
    Input.action_release("move_left")
    check(p.position.x >= 49, "tile collision")
    p.TakeDamage(100)
    await frames(8)
    check(current_scene.name == "GameOver" and current_scene.get_node("Result").text.contains("10"), "game over")
    await shot("over")
    current_scene.get_node("Start").pressed.emit()
    await frames(6)
    check(current_scene.get_node("Player").Health == 100 and current_scene.get_node("Player").Coins == 0, "retry")
    quit(1 if failed else 0)

var svg = ""

func picture(texture, at, centered = true):
    var origin = at - (texture.get_size() / 2 if centered else Vector2.ZERO)
    var offset = Vector2.ZERO
    var size = texture.get_size()
    if texture is AtlasTexture:
        offset = texture.region.position
        texture = texture.atlas
    var data = FileAccess.get_file_as_string(texture.resource_path)
    svg += '<svg x="%s" y="%s" width="%s" height="%s" viewBox="%s %s %s %s" overflow="hidden">' % [origin.x,origin.y,size.x,size.y,offset.x,offset.y,size.x,size.y]
    svg += data.substr(data.find(">")+1)

func draw_item(item):
    if item is CanvasItem and not item.is_visible_in_tree(): return
    if item is CanvasItem:
        var at = item.get_global_transform_with_canvas().origin
        if item is Sprite2D:
            picture(item.texture, at, item.centered)
        elif item is AnimatedSprite2D:
            picture(item.sprite_frames.get_frame_texture(item.animation,item.frame), at)
        elif item is TileMapLayer:
            var texture = item.tile_set.get_source(0).texture
            for cell in item.get_used_cells():
                picture(texture,at+item.map_to_local(cell))
        elif item is TextureProgressBar:
            picture(item.texture_under,at,false)
            svg += '<rect x="%s" y="%s" width="%s" height="10" rx="4" fill="#49e1bc"/>' % [at.x,at.y,item.ratio*180]
            picture(item.texture_over,at,false)
        elif item is ColorRect or item is Button:
            var c = item.color if item is ColorRect else item.get_theme_stylebox("normal").bg_color
            svg += '<rect x="%s" y="%s" width="%s" height="%s" rx="%d" fill="#%s" opacity="%s"/>' % [at.x,at.y,item.size.x,item.size.y,12 if item is Button else 0,c.to_html(false),c.a]
        if item is Label or item is Button:
            var center = at + item.size/2
            svg += '<text x="%s" y="%s" fill="#%s" text-anchor="middle" font-family="sans-serif" font-size="%d">%s</text>' % [center.x,center.y+item.get_theme_font_size("font_size")*0.34,item.get_theme_color("font_color").to_html(false),item.get_theme_font_size("font_size"),item.text.xml_escape()]
    for child in item.get_children():
        draw_item(child)

func snapshot(label):
    svg = '<svg xmlns="http://www.w3.org/2000/svg" width="960" height="640">'
    draw_item(current_scene)
    var file = FileAccess.open("res://screenshots/"+label+".svg",FileAccess.WRITE)
    file.store_string(svg+"</svg>")
