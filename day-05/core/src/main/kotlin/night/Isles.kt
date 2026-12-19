package night

import kotlin.math.*

data class Pin(val x:Float,val y:Float) {
    fun near(r:Run,range:Float=1.1f)=abs(x-r.x)<range && abs(y+.52f-r.y)<1.12f
}
data class Line(val x:Float,val base:Float,val top:Float)
class Isle(val id:Int) {
    val name=listOf("The Anchorage","Drowned Vaults","Cinder Cloister","Astral Spire")[id]
    val width=listOf(25f,58f,70f,42f)[id]
    val lower=listOf(0f,-6f,-6f,0f)[id]
    val upper=listOf(4f,11f,14f,28f)[id]
    val start=listOf(Pin(10f,0f),Pin(27f,0f),Pin(37f,6f),Pin(20f,0f))[id]
    val gate=listOf(Pin(22f,0f),Pin(33f,11f),Pin(26f,-6f),Pin(15f,28f))[id]
    val seals=when(id){
        1->listOf(Pin(3f,-6f),Pin(55f,6f))
        2->listOf(Pin(5f,14f),Pin(66f,2f))
        3->listOf(Pin(38f,8f),Pin(3f,20f))
        else->emptyList()
    }
    val shop=listOf(Pin(4f,0f),Pin(27f,-6f),Pin(48f,10f),Pin(20f,12f))[id]
    val treasure=listOf(Pin(15f,4f),Pin(4f,8f),Pin(65f,14f),Pin(37f,20f))[id]
    val weapon=listOf(Pin(7f,0f),Pin(42f,-6f),Pin(6f,2f),Pin(4f,8f))[id]
    val ropes=ArrayList<Line>()
    var liftMin=0f
    var liftMax=0f
}

// Maps use metres. Stone is solid, oak can be dropped through. Every chain
// reaches a one-way landing. Both side shrines can be visited in either order.
fun Run.buildIsle() {
    fun ledge(a:Int,b:Int,h:Int){floor(a,b,h,Surface.WOOD)}
    fun rock(a:Int,b:Int,h:Int){floor(a,b,h)}
    fun rope(u:Int,low:Int,high:Int){land.ropes.add(Line(u.toFloat(),low.toFloat(),high.toFloat()))}
    fun hoist(a:Int,b:Int,low:Int,high:Int){
        lift=floor(a,b,low,Surface.LIFT);land.liftMin=low.toFloat();land.liftMax=high.toFloat()
    }
    val alt=(seed xor (seed ushr 7) xor level) and 1
    val p=Kind.PIKE;val w=Kind.LAMP;val t=Kind.PLATE;val n=Kind.NEEDLE
    when(level){
        0->{
            rock(0,25,0);ledge(0,7,3);ledge(9,12,2);ledge(13,18,4);rope(3,0,3)
            hoist(1,3,0,0)
            // Excluded from the playfield. A safe haven has no active enemies.
            spawn(Kind.RIVET,-80,0);boss.hp=0
        }
        1->{
            rock(0,32,-6);rock(35,47,-6)
            ledge(6,12,-4);ledge(30,36,-2);ledge(14,20,-2);ledge(28,36,-4);ledge(37,43,-2)
            rock(0,10,0);floor(10,15,0,Surface.CRACK);ledge(15,23,0)
            rock(23,31,0);ledge(31,39,0);rock(39,48,0);rock(51,58,0)
            floor(22,22.26,2.25,Surface.DOOR)
            rope(17,-6,0);rope(34,-4,0)
            ledge(3,9,2);ledge(9,15,4);ledge(5,11,6);ledge(0,7,8)
            ledge(14,21,6);ledge(17,23,8);ledge(20,25,10)
            ledge(42,48,2);ledge(47,54,4);ledge(50,58,6)
            ledge(39,46,6);ledge(35,42,8);ledge(32,38,10)
            ledge(22,36,11);ledge(24,27,13);ledge(31,34,13)
            hoist(45,48,2,6)
            if(alt==0){ledge(22,26,-2);ledge(10,14,2);ledge(36,41,3)}
            else{ledge(21,25,-4);ledge(14,18,2);ledge(39,43,4)}
            spawn(p,17,0);spawn(p,7,-6);spawn(w,13,-6);spawn(n,25,-6)
            spawn(t,39,-6);spawn(w,12,4);spawn(p,19,6)
            spawn(p,36,0);spawn(w,46,2);spawn(t,53,6);spawn(n,39,6)
            spawn(Kind.RIVET,28,11)
        }
        2->{
            rock(0,13,2);ledge(13,22,4);ledge(22,40,6)
            ledge(40,49,6);ledge(49,60,4);rock(60,70,2)
            ledge(4,10,4);ledge(8,15,6);ledge(13,20,8)
            ledge(9,14,10);ledge(5,11,12);ledge(0,8,14)
            ledge(17,23,10);ledge(20,28,12);ledge(26,33,10)
            ledge(34,39,8);ledge(43,50,10);rope(45,6,10)
            ledge(49,56,12);ledge(56,61,10);ledge(60,67,12);ledge(62,70,14)
            rope(62,2,12)
            ledge(0,9,-2);ledge(10,18,0);ledge(18,25,-2)
            rock(9,21,-4);rock(23,40,-6);ledge(32,40,-2)
            ledge(42,50,-4);ledge(51,58,-2);ledge(56,64,0)
            ledge(39,45,2);ledge(29,35,2);ledge(22,28,0);ledge(21,27,2);ledge(24,30,4);ledge(0,6,0)
            rope(37,-6,6);hoist(46,49,-4,5)
            if(alt==0){ledge(17,22,6);ledge(53,59,8);ledge(44,48,0)}
            else{ledge(17,22,6);ledge(56,60,6);ledge(41,45,-1)}
            spawn(w,25,6);spawn(p,14,6);spawn(t,6,14);spawn(n,21,10)
            spawn(w,11,2);spawn(p,17,-4);spawn(p,44,6);spawn(w,53,4)
            spawn(t,63,2);spawn(n,57,10);spawn(p,51,12);spawn(w,48,-4)
            spawn(Kind.ABBOT,33,-6)
        }
        3->{
            rock(0,13,0);rock(15,27,0);rock(29,42,0)
            ledge(10,17,2);ledge(22,28,2);ledge(5,12,4);ledge(27,34,4)
            ledge(2,8,6);ledge(33,38,6);ledge(0,10,8);ledge(32,42,8)
            ledge(11,17,8);ledge(25,31,8);ledge(14,19,10);ledge(22,27,10)
            ledge(14,28,12);hoist(18,22,0,12)
            ledge(28,36,14);ledge(7,15,14);ledge(33,40,16);ledge(3,10,16)
            ledge(28,35,18);ledge(7,14,18);ledge(0,8,20);ledge(34,42,20)
            ledge(12,18,20);ledge(23,30,20)
            ledge(16,25,22);ledge(10,17,24);ledge(24,31,24)
            ledge(7,14,26);ledge(28,35,26)
            ledge(12,30,28);ledge(15,19,30);ledge(23,27,30)
            rope(5,8,16);rope(35,8,16);rope(14,20,28);rope(29,20,28)
            if(alt==0){ledge(13,17,5);ledge(19,24,16)}else{ledge(23,27,5);ledge(16,21,17)}
            spawn(p,10,0);spawn(p,30,0);spawn(w,7,4);spawn(t,36,8)
            spawn(n,16,8);spawn(w,26,10);spawn(p,30,14);spawn(w,9,16)
            spawn(t,5,20);spawn(n,35,16);spawn(p,18,22);spawn(w,25,24)
            spawn(Kind.MASTER,23,28)
        }
    }
    if(level>0){
        val rng=java.util.Random(seed.toLong()+level*101)
        for(g in ground)if(g.end-g.start>3 && g.type !in listOf(Surface.LIFT,Surface.CRACK)){
            drop(g.start+1+rng.nextFloat()*(g.end-g.start-2),g.top+.53f,0)
        }
    }
}
