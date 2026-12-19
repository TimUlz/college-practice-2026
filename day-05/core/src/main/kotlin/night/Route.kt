package night
import kotlin.math.*

// Controller replay. No direct writes to the physics world or the character.
// The routing test isolates traversal. Combat is exercised separately and in campaign mode.
class Route(val mode:String){
    private val trips=listOf(
        listOf(22 to 0),
        listOf(24 to 0,17 to 0,16 to -6,3 to -6,29 to -6,32 to -4,33 to -2,34 to 0,
            45 to 0,47 to 2,50 to 4,55 to 6,51 to 6,48 to 4,47 to 4,44 to 6,40 to 8,37 to 10,33 to 11),
        listOf(24 to 6,18 to 6,15 to 8,12 to 10,9 to 12,5 to 14,
            10 to 12,12 to 10,16 to 8,19 to 6,24 to 6,48 to 6,55 to 4,66 to 2,
            61 to 2,57 to 4,52 to 4,48 to 6,37 to 6,37 to -6,33 to -6),
        listOf(24 to 2,29 to 4,34 to 6,38 to 8,33 to 8,29 to 8,25 to 10,22 to 12,
            16 to 12,12 to 14,8 to 16,10 to 18,6 to 20,3 to 20,7 to 20,10 to 18,14 to 20,18 to 22,14 to 24,12 to 26,16 to 28)
    )
    var next=0
    var stuck=0
    var engaged=false
    var double=false
    fun play(r:Run,p:Pad){
        p.clear()
        if(r.freeze>0)return
        val path=trips[r.level]
        val pos=path.getOrNull(next)
        if(pos!=null){
            val (px,py)=pos
            val dx=px-r.x
            val dy=py+.53f-r.y
            if(r.support!=null && abs(dx)<.43f && abs(dy)<.12f){
                next++;stuck=0;double=false
                return
            }
            check(++stuck<310){"L${r.level} waypoint $next -> $pos at ${r.actor.position} floor=${r.support?.top}, hp=${r.hp} seals=${r.seals}"}
            if(abs(dx)>.18f)p.axis=sign(dx).toInt()
            if(r.level==1 && next==1 && r.x<23.2f)p.use=true
            if(r.support!=null){
                double=false
                if(dy>.3f || abs(dy)<.12 && r.level==3 && (next==5 || next==6) && abs(dx)>1.3f){
                    p.jump=true;p.held=true;double=true
                }else if(dy<-.3f && abs(dx)<.45f){
                    p.vertical=-1;p.jump=true;p.axis=0
                }
            }else if(double){
                p.held=true
                if(r.vy<.85f && r.aerial){p.jump=true;double=false}
            }else if(r.vy>0)p.held=true
            if(mode!="path" && r.level>0){
                val foe=r.mobs.firstOrNull{!it.boss && it.hp>0 && abs(it.y-r.y)<.9f && abs(it.x-r.x)<1.9f && (it.x-r.x)*p.axis>0}
                if(foe!=null && abs(dy)<.15f && !p.jump){p.main=true;p.mine=true;p.brine=true}
            }
            return
        }
        check(r.unlocked){"Missing seals ${r.seals} at level ${r.level}"}
        val m=r.boss
        if(m.hp>0){
            engaged=true
            val dx=m.x-r.x
            if(abs(dx)>1.45f || dx*r.facing<0)p.axis=sign(dx).toInt()
            p.mine=abs(dx)<1.7;p.brine=abs(dx)<2.8
            if(m.wind in 1..5 && r.off==Gear.GUARD)p.off=true
            else if(r.main==Gear.BOW)p.off=abs(dx)<2.2f
            else p.main=abs(dx)<2.1
            if(r.hp<50 && r.potions>0 && m.rest>=19){p.main=false;p.off=false;p.heal=true}
        }else{
            val dx=r.land.gate.x-r.x
            p.axis=sign(dx).toInt()
            p.use=abs(dx)<.95f
        }
    }
}
