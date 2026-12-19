package night
import kotlin.math.*
import com.badlogic.gdx.physics.box2d.Box2D
import java.nio.file.Files

fun main(args:Array<String>){
    com.badlogic.gdx.utils.GdxNativesLoader.load();Box2D.init()
    val p=Pad()
    val home=Run(18731,0)
    repeat(8){home.tick(p)}
    check(home.support!=null)
    p.held=true
    var high=0f
    repeat(63){
        p.jump=it==0 || it==16
        home.tick(p);high=max(high,home.y)
    }
    check(high>2.9f && home.support!=null)
    p.clear()
    home.start(Action.SWING);home.age=6
    check(home.reaches(home.x+1.3f,home.y,false))
    check(!home.reaches(home.x-1f,home.y,false))
    check(!home.reaches(home.x+3.1f,home.y,false))
    home.floor(10.55,10.8,home.y+1,Surface.DOOR)
    check(!home.reaches(home.x+1.3f,home.y,false))
    home.start(Action.GUARD)
    check(home.hurt(22,11f,"parry") && home.hp==100)
    home.start(Action.ROLL);home.age=4
    home.hurt(40,11f,"roll");check(home.hp==100)
    home.dispose()
    val test=Run(1,0)
    repeat(6){test.tick(p)}
    test.off=Gear.MAUL;test.freeze=2;p.off=true;test.tick(p);p.clear()
    repeat(3){test.tick(p)}
    check(test.move.id=="maul")
    test.dispose()
    println("PASS jump, blade, wall, parry, roll, hit-stop buffer")
    val folder=Files.createTempDirectory("didi-tide-check")
    val store=Harbour(folder)
    var errors=0
    for(mode in args.ifEmpty{arrayOf("path","campaign")})for(seed in listOf(18731,18730)){
        var carry:Landing?=null
        for(level in 0..3){
            val r=Run(seed,level)
            try{
                carry?.equip(r)
                if(mode=="path")for(m in r.mobs)if(!m.boss)m.hp=0
                val route=Route(mode)
                while(r.state==End.PLAY && r.steps<5400){
                    route.play(r,p)
                    r.tick(p)
                }
                println("$mode $seed L$level ${r.state} step=${r.steps} pos=${r.actor.position} hp=${r.hp} boss=${r.boss.hp} seals=${r.seals} parry=${r.parries} waypoint=${route.next} cause=${r.cause}")
                check(r.unlocked && r.state==if(level<3)End.EXIT else End.WON)
                if(level<3){
                    carry=if(level==0)Landing(r).copy(floor=1) else Landing(r).gift(0)
                    check(store.write(carry) && store.read()==carry)
                }
            }catch(e:Exception){println("FAIL $mode $seed L$level ${e.message}");errors++;carry=null}
            finally{r.dispose()}
        }
    }
    check(store.write(null) && store.read()==null)
    Files.deleteIfExists(store.file);Files.deleteIfExists(store.backup);Files.delete(folder)
    check(errors==0){"$errors failed routes"}
}
