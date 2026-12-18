package night

import com.badlogic.gdx.physics.box2d.Box2D
import com.badlogic.gdx.utils.GdxNativesLoader
import java.nio.file.Path
import java.nio.file.Files

private fun fight(r:Run, bow:Boolean, upper:Boolean=false){
    val a=Route(if(bow)"bow" else "foundry")
    val p=Pad()
    while(r.state==End.PLAY && r.steps<4300){
        a.play(r,p)
        if(upper && r.x in 26f..37.6f){
            p.clear();p.axis=1;p.held=true;p.jump=r.x<28 && r.support!=null
        }
        r.tick(p)
    }
    println("level=${r.level} steps=${r.steps} tick=${r.tick} hp=${r.hp} state=${r.state} x=${r.x} ${Landing(r)}")
}
fun main(args:Array<String>){
    GdxNativesLoader.load();Box2D.init()
    val folder=Path.of(args.first())
    val reload=args.getOrNull(1)=="reload"
    for(bow in listOf(false,true))for(choice in 0..1){
        val root=folder.resolve("run-$bow-$choice")
        val save=Harbour(root)
        val expected=root.resolve("expected.txt")
        val next=if(reload)checkNotNull(save.read()) else {
            val r=Run(18731,0)
            if(bow){r.main=Gear.BOW;r.off=Gear.MAUL}
            fight(r,bow);check(r.state==End.EXIT)
            val snapshot=Landing(r)
            check(snapshot.main==if(bow)Gear.BOW else Gear.MAUL)
            r.dispose()
            val n=snapshot.gift(choice)
            check(n.coins==snapshot.coins && n.seed==snapshot.seed && n.main==snapshot.main && n.off==snapshot.off && n.spare==snapshot.spare)
            check(n.rank==snapshot.rank+1-choice && n.flasks==2+choice)
            check(save.write(n));Files.writeString(expected,n.toString());n
        }
        val r=Run(next.seed,1)
        next.equip(r)
        check(r.hp==100 && r.steps==0 && Landing(r).toString()==Files.readString(expected))
        println("reload=$reload gift=$choice ${Landing(r)}")
        fight(r,bow);check(r.state==End.WON);r.dispose()
    }
    if(!reload){
        val upper=Run(18731,0);fight(upper,true,true);check(!upper.broken && upper.state==End.EXIT);upper.dispose()
        repeat(2){
            for(age in listOf(0,7,8,9)){
                val r=Run(18731,0);r.start(Action.GUARD);r.age=age
                check(r.hurt(14,r.x+1,"Pikeman")== (age<8))
                check((r.hp==100)==(age<8));r.dispose()
            }
            val r=Run(18731,0);check(r.barrier(10f,12f,.55f))
            val p=Pad();val route=Route("foundry")
            val history=mutableListOf<Int>()
            repeat(155){route.play(r,p);r.tick(p);val hp=r.mobs.first().hp;if(hp!=history.lastOrNull())history.add(hp)}
            check(history.take(3)==listOf(75,55,31));println("Pikeman $history");r.dispose()
        }
    }
}
