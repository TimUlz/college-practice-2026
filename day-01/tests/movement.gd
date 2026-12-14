extends SceneTree
var failed = false
func _initialize():
    run.call_deferred()

func check(ok, label):
    if not ok:
        push_error(label)
        failed = true
        return
    print("PASS ", label)

func run():
    var scene = load("res://scenes/main.tscn").instantiate()
    root.add_child(scene)
    var p = scene.get_node("Player")
    var sprite = p.get_node("AnimatedSprite2D")
    var keys = [KEY_LEFT,KEY_UP,KEY_RIGHT,KEY_DOWN]
    var names = ["move_left","move_up","move_right","move_down"]
    for i in 4:
        check(InputMap.action_get_events(names[i])[1].keycode == keys[i], names[i])
    for dir in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN,Vector2(1,1),Vector2(-1,1),Vector2(1,-1),Vector2(-1,-1)]:
        for i in 4:
            if dir.dot([Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN][i]) > 0:
                Input.action_press(names[i])
        await physics_frame
        await physics_frame
        check(p.velocity.is_equal_approx(dir.normalized()*300) and sprite.animation == &"run" and (dir.x == 0 or sprite.flip_h == (dir.x<0)),str(dir))
        for n in names: Input.action_release(n)
        await physics_frame
    check(sprite.animation == &"idle","idle")
    for pos in [Vector2(-20,-20),Vector2(530,750)]:
        p.position = pos
        await physics_frame
        check(p.position == pos.clamp(Vector2(24,28),Vector2(456,692)),str(p.position))
    quit(1 if failed else 0)
