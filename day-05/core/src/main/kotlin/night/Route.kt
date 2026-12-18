package night
import kotlin.math.*
class Route(val mode:String){
    var rolled=false
    var jam=0
    var last=0f
    var repeat=0
    var released=false
    fun play(r:Run,p:Pad){
        p.clear()
        val x=r.x
        val t=r.steps
        if(mode=="death"){p.axis=if(x<12)1 else 0;p.jump=t==41;p.held=true;p.use=t==78;return}
        if(mode=="bow" && t==1 && r.main!=Gear.BOW)p.use=true
        if(t<=155 && r.level==0 && mode!="bow"){
            p.axis=if(t<112)1 else if(t==112)-1 else 0
            p.jump=t==41;p.held=true;p.use=t==78;p.roll=t==96;p.main=t>=112
            return
        }
        p.held=true
        p.axis=1
        if(x<10){
            p.jump=x>5.6f && x<6.9f && r.support!=null
        }
        if(abs(x-11)<1)p.use=true
        if(x>15 && x<23 && mode!="bow"){
            val bolt=r.drops.firstOrNull{it.type==1 && it.x>x && it.x-x<1.08f}
            if(bolt!=null)p.off=true
        }
        if(x in 27f..34f && r.y> -3){
            p.axis=if(x<30.6f)1 else 0
            if(x>30.5f && (r.support?.type==Surface.WOOD || r.y<.2f && r.y> -1.05f && r.act!=Action.DIVE)){
                p.vertical=-1;p.jump=true
            }
        }
        if(x in 31.7f..33f && r.y< -3 && r.main!=Gear.MAUL && mode!="bow")p.use=true
        if(x in 37.6f..39f && r.y<.43f){
            p.axis=if(x<38.16f)1 else 0
            if(p.axis==0)p.vertical=1
        }
        if(x in 52.3f..53.5f && r.money>=12)p.use=true
        if(x in 62.3f..63.2f && !r.liftUp)p.use=true
        if(x in 62.4f..64.4f && r.y<2.45f)p.axis=0
        if(r.level==1 && (x in 69f..70f || x in 74f..75f || x in 79f..80f) && r.support!=null)p.jump=true
        if(r.level==1 && x in 70.7f..71.5f && r.aerial && r.vy<2f)p.jump=true
        if(x>r.goal-16 && r.boss.hp>0){
            val b=r.boss;val dx=b.x-x;val bow=r.main==Gear.BOW
            val reach=if(bow)4f else 1.55f
            p.axis=when{abs(dx)>reach -> sign(dx).toInt();r.facing*dx<0->sign(dx).toInt();else->0}
            if(abs(dx)<reach+1 && abs(r.y-b.y)<1.4f){
                p.main=true;p.mine=true;p.brine=true
                if(b.wind in 1..8 && r.support!=null && r.act!=Action.DIVE && !bow && r.main!=Gear.MAUL)p.off=true
                if(b.wind in 5..10 && r.support!=null)p.jump=true
                if(bow && b.wind in 4..7)p.roll=true
            }
        }else if(x>=r.goal-.6f){p.axis=0;p.use=true}
        else if(x !in 26f..40f && x<r.goal-16){
            for(m in r.mobs)if(m.hp>0 && m.x-x in -.15f..2.6f && abs(m.y-r.y)<1.3f){
                p.main=true;p.brine=true;p.mine=true
                if(m.wind in 2..12)p.roll=true
            }
        }
        if(r.hp<72 && r.potions>0 && r.support!=null && (x in 33f..36f || x in 48f..53f || x in 66f..68f || x in 73f..79f)){
            p.main=false;p.axis=0;p.heal=true
        }
        if(abs(last-x)<.005f && p.axis!=0)jam++ else jam=0
        if(jam>16 && r.support!=null){p.jump=true;jam=0}
        last=x
    }
}
