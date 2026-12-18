package night
import com.badlogic.gdx.physics.box2d.Box2D
import com.badlogic.gdx.utils.GdxNativesLoader
import java.nio.file.Files
import java.nio.file.Path

fun main(){
    GdxNativesLoader.load();Box2D.init()
    val folder=Files.createTempDirectory(Path.of("."),"smoke")
    try{
        val h=Harbour(folder)
        val a=Landing(18731,35,2,2,Gear.MAUL,Gear.GUARD,Gear.KNIFE)
        check(h.write(a));val r=Run(18731,1)
        Harbour(folder).read()!!.equip(r);check(Landing(r)==a);r.dispose()
        check(h.write(a.copy(rank=1,flasks=3)))
        Files.writeString(h.file,"SB1|broken");check(h.read()==a)
        check(h.write(null) && h.read()==null)
        Files.writeString(h.file,"SB2|later");check(!h.write(a) && Files.readString(h.file)=="SB2|later")
        println("PASS checkpoint / backup / retirement / unknown version")
    }finally{folder.toFile().deleteRecursively()}
    for(mode in listOf("foundry","bow","death"))for(level in 0..1){
        if(level==1 && mode=="death")continue
        val results=mutableSetOf<String>()
        for(fps in listOf(30,60,120,144)){
            val p=Pad();val route=Route(mode);val r=Run(18731,level)
            var acc=0
            while(r.state==End.PLAY && r.steps<3300){
                acc+=60
                while(acc>=fps && r.state==End.PLAY){route.play(r,p);r.tick(p);acc-=fps}
            }
            check(r.state==when{mode=="death"->End.DEAD;level==0->End.EXIT;else->End.WON})
            results.add("$mode $level ${r.state} hp=${r.hp} steps=${r.steps} parry=${r.parries}")
            r.dispose()
        }
        println("PASS 30/60/120/144 simulated input "+results.single())
    }
    repeat(30){val r=Run(18731,it%2);r.tick(Pad());r.dispose()}
    println("PASS 30 world restarts")
}
