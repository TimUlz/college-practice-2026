package night
import com.badlogic.gdx.math.Vector2
import com.badlogic.gdx.physics.box2d.*
import com.badlogic.gdx.utils.Pool
import kotlin.math.*

const val DT=1f/60
enum class Surface {STONE,WOOD,CRACK,DOOR,LIFT}
class Floor(val start:Float, val end:Float, var top:Float,val type:Surface,val body:Body){
    var intact=true
    fun covers(x:Float)=x>=start && x<=end && intact
}
enum class Gear(val title:String){ KNIFE("Cleaver"), GUARD("Buckler"), BOW("Bow"), MAUL("Maul") }
data class Move(val id:String,val start:Int,val end:Int,val total:Int,val chain:Int,val power:Float,val reach:Float)
val moves=listOf(Move("cut",4,7,17,11,.85f,1.9f),Move("rise",5,9,20,13,1f,2f),
    Move("finish",8,12,29,25,1.55f,2.25f),Move("air",4,8,18,16,.95f,1.92f),Move("maul",14,19,39,35,2.35f,2.55f))
enum class Action { FREE, SWING, ROLL, GUARD, AIM, RELEASE, HEAL, DIVE, CLIMB, STUN }
enum class End { PLAY, EXIT, DEAD, WON }
class Pad {
    var axis=0;var vertical=0
    var jump=false;var held=false;var roll=false;var main=false;var off=false
    var heal=false;var use=false;var mine=false;var brine=false
    fun clear(){axis=0;vertical=0;jump=false;held=false;roll=false;main=false;off=false;heal=false;use=false;mine=false;brine=false}
}
enum class Kind(val title:String,val life:Int,val wind:Int,val radius:Float,val rest:Int){
    PIKE("Pikeman",75,27,2.4f,25), LAMP("Lamplighter",45,34,8f,58),
    PLATE("Ironclad",150,44,3.8f,42), NEEDLE("Spinewing",42,23,4.2f,35),
    RIVET("The Riveter",620,38,5.6f,37), MASTER("Master of the Ebb",970,41,7f,44)
}
class Mob(val kind:Kind,var x:Float,var y:Float){
    val home=x;val height=y;val boss=kind>=Kind.RIVET
    var hp=kind.life;var dir=-1;var aimX=0f;var aimY=0f
    var wind=0;var rest=0;var active=0;var stun=0;var poise=0;var calm=0;var flash=0
    var last=-1;var used=false;var phase=1;var pattern=0;var wet=0;var death=0
    val reach get()=if(boss && pattern%3==0) 3.3f else kind.radius
}
class Drop:Pool.Poolable {
    var x=0f;var y=0f;var vx=0f;var vy=0f;var life=0;var type=0;var power=0
    override fun reset(){x=0f;y=0f;vx=0f;vy=0f;life=0;type=0;power=0}
}
class Run(val seed:Int,val level:Int,val sound:(Float,Float,Int)->Unit={_,_,_->}):ContactListener {
    val world=World(Vector2(0f,-36f),true)
    val ground=ArrayList<Floor>()
    val mobs=ArrayList<Mob>()
    val pool=object:Pool<Drop>(64,180){override fun newObject()=Drop()}
    val drops=ArrayList<Drop>()
    val actor:Body
    val x get()=actor.position.x
    val y get()=actor.position.y
    val vx get()=actor.linearVelocity.x
    val vy get()=actor.linearVelocity.y
    var previousX=1.5f;var previousY=.55f
    var tick=0;var steps=0;var freeze=0;var hp=100;var reserve=0f;var lostAt=-200;var immunity=0
    var potions=2;var money=0;var cause="";var state=End.PLAY
    var main=Gear.KNIFE;var off=Gear.GUARD;var prize=Gear.MAUL
    var rank=0;var facing=1;var act=Action.FREE;var age=0;var move=moves[0];var combo=0
    var serial=0;var lastSwing=-80;var guardLock=0;var rollAt=-90;var jumpAt=-100
    var aerial=true;var grace=0;var jumped=false;var fallStart=0f;var pose=0f;var hurt=0
    var support:Floor?=null;var ignored:Floor?=null;var jb=0;var rb=0;var ab=0
    var checkpoint=1.5f;var checkY=.55f;var visited=1;var rescue=false
    var mineAt=-900;var mx=0f;var my=0f;var waterAt=-900;var wx=0f;var wy=0f
    var kills=0;var lastKill=-300;var haste=0;var parries=0;var broken=false
    var chest=false;var traded=false;var liftUp=false;var lastButton=false;var lastOff=false
    val boss get()=mobs.last()
    lateinit var lift:Floor
    val goal=if(level==0)87f else 97f
    val zone get()=when{ x<10->0;x<26->1;x<39->2;x<56->3;x<goal-15->4;else->5 }
    fun body(px:Float,py:Float,w:Float,h:Float,kind:BodyDef.BodyType):Body {
        val b=world.createBody(BodyDef().apply{type=kind;position.set(px,py);fixedRotation=true;bullet=kind==BodyDef.BodyType.DynamicBody})
        val shape=PolygonShape();shape.setAsBox(w/2,h/2)
        b.createFixture(shape,1f).friction=0f;shape.dispose();return b
    }
    fun floor(a:Number,b:Number,h:Number,type:Surface=Surface.STONE):Floor{
        val left=a.toFloat();val right=b.toFloat();val top=h.toFloat()
        val thick=if(type==Surface.DOOR)2.25f else if(type==Surface.STONE) .85f else .24f
        val base=body((left+right)/2,top-thick/2,right-left,thick,if(type==Surface.LIFT)BodyDef.BodyType.KinematicBody else BodyDef.BodyType.StaticBody)
        return Floor(left,right,top,type,base).also{base.userData=it;ground.add(it)}
    }
    fun spawn(kind:Kind,x:Number,y:Number){mobs.add(Mob(kind,x.toFloat(),y.toFloat()+if(kind==Kind.NEEDLE)2.5f else .55f))}
    fun drop(px:Float,py:Float,type:Int,dx:Float=0f,dy:Float=0f,power:Int=0){
        val q=pool.obtain();q.x=px;q.y=py;q.vx=dx;q.vy=dy;q.type=type;q.power=power;q.life=if(type==0)36000 else if(type==3)45 else 140;drops.add(q)
    }
    init{
        world.setContactListener(this)
        actor=body(1.5f,.55f,.48f,1.03f,BodyDef.BodyType.DynamicBody)
        val foot=PolygonShape();foot.setAsBox(.19f,.048f,Vector2(0f,-.5f),0f)
        actor.createFixture(foot,0f).isSensor=true;foot.dispose()
        if(level==0){
            floor(-2,6,0);floor(8,12,0,Surface.WOOD);floor(12,27,0)
            floor(11,11.28,2.22,Surface.DOOR);floor(18,23,1.85,Surface.WOOD)
            floor(28,32,1.7,Surface.WOOD);floor(34,37,2.4,Surface.WOOD)
            drop(30f,2.24f,0);drop(35f,2.94f,0)
        }else{
            floor(-2,7,0);floor(7,11,-1,Surface.WOOD);floor(11,15,0,Surface.WOOD)
            floor(15,27,0);floor(18,23,1.85,Surface.WOOD)
            floor(4,8,3.8,Surface.WOOD);floor(9,13,3.1,Surface.WOOD)
            drop(6f,4.35f,0);drop(11f,3.65f,0)
        }
        floor(24,28,2,Surface.WOOD);floor(27,34,0,Surface.WOOD)
        floor(27,34,-2,Surface.CRACK);floor(26,41,-5)
        floor(34,40,0,Surface.WOOD);floor(37,44,-2.5,Surface.WOOD);floor(40,47,0,Surface.WOOD)
        floor(41,52,-5);floor(48,53,-3,Surface.WOOD);floor(47,55,0)
        floor(52,56,-1.7,Surface.WOOD);floor(55,61,0);floor(56,60,2,Surface.WOOD)
        lift=floor(61,65,0,Surface.LIFT)
        if(level==0){
            floor(65,72,2);floor(70,74,.4,Surface.WOOD);floor(72,90,0);floor(76,80,2.05,Surface.WOOD)
            spawn(Kind.PIKE,15.5,0);spawn(Kind.LAMP,21,1.85);spawn(Kind.NEEDLE,32,0)
            spawn(Kind.PIKE,43,0);spawn(Kind.NEEDLE,46,-5);spawn(Kind.PLATE,55,0)
            spawn(Kind.LAMP,59,2);spawn(Kind.PIKE,68,2);spawn(Kind.RIVET,82,0)
        }else{
            floor(2,5,2,Surface.WOOD);floor(6,9,1,Surface.WOOD);floor(14,18,2,Surface.WOOD)
            floor(30,34,2,Surface.WOOD);floor(44,49,2,Surface.WOOD)
            floor(65,70,2);floor(71,75.8,3.2,Surface.WOOD);floor(70,80,0,Surface.WOOD);floor(76,80,2,Surface.WOOD)
            floor(80,100,0);floor(84,87,1.8,Surface.WOOD);floor(92,95,1.8,Surface.WOOD)
            spawn(Kind.LAMP,16,2);spawn(Kind.PLATE,21,0);spawn(Kind.NEEDLE,26,0)
            spawn(Kind.PLATE,36,-5);spawn(Kind.LAMP,47,2);spawn(Kind.PIKE,51,0)
            spawn(Kind.NEEDLE,58,0);spawn(Kind.LAMP,68,2);spawn(Kind.PIKE,74,3.2)
            spawn(Kind.MASTER,90,0)
        }
        val rng=java.util.Random(seed.toLong()+level*101)
        for(g in ground)if(g.end-g.start>3 && g.type!=Surface.LIFT){
            drop(g.start+1+rng.nextFloat()*(g.end-g.start-2),g.top+.53f,0)
        }
    }
    override fun preSolve(c:Contact,m:Manifold){
        val f=(c.fixtureA.body.userData?:c.fixtureB.body.userData) as? Floor?:return
        if(f.type==Surface.WOOD || f.type==Surface.LIFT)
            c.isEnabled=f!==ignored && previousY-.515f>=f.top-.1f && vy<=f.body.linearVelocity.y+.1f
    }
    override fun beginContact(c:Contact){}
    override fun endContact(c:Contact){}
    override fun postSolve(c:Contact,i:ContactImpulse){}
    fun dispose(){pool.freeAllCompat(drops);world.dispose()}
    private fun Pool<Drop>.freeAllCompat(list:MutableList<Drop>){for(q in list)free(q);list.clear()}
    fun start(a:Action){act=a;age=0}
    fun fx(k:Int)=sound(x,y,k)
    fun smash(g:Floor){g.intact=false;g.body.isActive=false;fx(2)}
    fun hurt(n:Int,source:Float,reason:String,blockable:Boolean=true):Boolean {
        if(immunity>0 || state!=End.PLAY || act==Action.ROLL && age in 1..14)return false
        val shield=blockable && act==Action.GUARD && (source-x)*facing>=0
        if(shield && age<8){
            parries++;freeze=max(freeze,5);guardLock=3;fx(5);return true
        }
        val loss=if(shield)(n*.3f).roundToInt() else n
        hp=max(0,hp-loss);reserve=loss*.6f;lostAt=tick;immunity=39;hurt=9;fx(3)
        if(!shield)start(Action.STUN)
        if(hp==0){state=End.DEAD;cause=reason}
        return false
    }
    fun hit(m:Mob,damage:Int,impact:Int,source:Float=x,direct:Boolean=true){
        if(m.hp<=0)return
        val armor=m.kind==Kind.PLATE && (source-m.x)*m.dir>0 && m.rest==0 && m.stun<=0
        val amount=min(m.hp,if(armor)max(1,damage/5) else damage)
        m.hp-=amount;m.flash=6;m.poise+=impact;m.calm=90
        if(direct){val gain=min(reserve,amount*.2f).toInt();hp=min(100,hp+gain);reserve-=gain}
        freeze=max(freeze,if(impact>25)4 else 2);sound(m.x,m.y,if(armor)6 else 2)
        if(m.poise>=(if(m.boss)150 else if(m.kind==Kind.PLATE)55 else 20)){
            m.stun=if(m.boss)12 else 24;m.poise=0;m.wind=0;m.active=0;m.rest=9
        }
        if(m.boss && m.phase==1 && m.hp*2<=m.kind.life){
            m.phase=2;m.wind=0;m.active=0;m.rest=27;sound(m.x,m.y,7)
        }
        if(m.hp<=0){
            m.death=15;drop(m.x,m.y,0);kills=if(tick-lastKill<=240)kills+1 else 1;lastKill=tick
            if(kills>=3)haste=180
            if(m.boss){for(q in drops)if(q.type!=0)q.life=0;fx(7)}
        }
    }
    fun barrier(a:Float,b:Float,h:Float):Boolean{
        for(g in ground)if(g.intact && g.type!=Surface.WOOD && g.type!=Surface.LIFT &&
            g.start<max(a,b) && g.end>min(a,b) && h<g.top && h>g.top-(if(g.type==Surface.DOOR)2.25f else .85f))return true
        return false
    }
    val striking get()=act==Action.SWING && age in move.start until move.end
    fun reaches(tx:Float,ty:Float,boss:Boolean):Boolean{
        val dx=tx-x;val dy=ty-y
        val radius=move.reach+if(boss).45f else 0f
        return striking && dx*facing>=-.2f && dx*dx+dy*dy*1.5f<radius*radius && !barrier(x,tx,y)
    }
    fun tick(p:Pad){
        if(state!=End.PLAY)return
        steps++
        if(p.jump)jb=7
        if(p.roll)rb=6
        if(p.main || p.off)ab=6
        if(freeze>0){freeze--;return}
        tick++;age++;immunity--;hurt--;haste--
        if(tick-lostAt>30)reserve=max(0f,reserve-reserve/max(1,121-(tick-lostAt)))
        previousX=x;previousY=y
        if(support!=null){grace=6;aerial=true;if(support!!.type!=Surface.LIFT && x>support!!.start+.42f && x<support!!.end-.42f){checkpoint=x;checkY=y}}
        if(ignored!=null && y-.52f<ignored!!.top-.14f)ignored=null
        val onChain=abs(x-38.4f)<.7f && y<2f
        if(p.use){
            if(x<4 && level==0) {main=if(main==Gear.KNIFE)Gear.BOW else Gear.KNIFE;off=if(main==Gear.BOW)Gear.MAUL else Gear.GUARD}
            if(abs(x-11)<1.6f)ground.firstOrNull{it.type==Surface.DOOR && it.intact}?.let(::smash)
            if(abs(x-32)<1.8f && y< -3 || abs(x-44)<1.55f && abs(y)<1.5f){
                val old=main;main=prize;prize=old;combo=0;fx(0)
            }
            if(abs(x-46)<1.6f && y< -3 && !chest){chest=true;money+=18;potions=max(2,potions);fx(7)}
            if(abs(x-53)<1.6f && abs(y)<1.6f && !traded && money>=12){money-=12;rank++;traded=true;fx(0)}
            if(abs(x-63)<4)liftUp=!liftUp
            if(boss.hp==0 && abs(x-goal)<2){state=if(level==0)End.EXIT else End.WON;return}
        }
        lift.body.setLinearVelocity(0f,((if(liftUp)2f else 0f)-lift.top).coerceIn(-.035f,.035f)*60)
        val guard=p.main && main==Gear.GUARD || p.off && off==Gear.GUARD
        val gear=if(p.off)off else main
        val allowed=when(act){
            Action.SWING->age>=move.total
            Action.ROLL->age>=22
            Action.GUARD->if(guardLock>0)--guardLock==0 else age>=24 && !guard
            Action.HEAL->age>=36
            Action.STUN->age>=9
            Action.RELEASE->age>=12
            Action.CLIMB->!onChain || p.jump || p.axis!=0
            else->false
        }
        if(allowed){
            if(act==Action.HEAL){hp=min(100,hp+38);potions--;fx(0)}
            start(Action.FREE)
        }
        if(act!=Action.ROLL && (act!=Action.SWING || age<3) && p.axis!=0)facing=p.axis
        val rollable=act==Action.FREE || act==Action.HEAL || act==Action.AIM || act==Action.GUARD ||
            act==Action.SWING && (age<(if(move.id=="maul")9 else 3) || age>=move.end)
        if(rb>0 && tick-rollAt>=43 && rollable){
            rb=0;rollAt=tick;start(Action.ROLL);fx(4)
        }else if(guard && !lastOff && (act==Action.FREE || act==Action.SWING && age>=8)){
            guardLock=0;start(Action.GUARD);fx(6)
        }else if(act==Action.FREE || act==Action.ROLL && age>=16 || act==Action.SWING && age>=move.chain){
            if(p.axis!=0)facing=p.axis
            if(p.heal && hp<100 && potions>0)start(Action.HEAL)
            else if(p.mine && support!=null && tick-mineAt>=420){mineAt=tick;mx=x;my=y;fx(6)}
            else if(p.brine && tick-waterAt>=540){wx=x+facing*1.6f;wy=y;waterAt=tick;fx(8)}
            else if((p.main || p.off || ab>0) && !guard){
                ab=0
                if(gear==Gear.BOW){start(Action.AIM);fx(6)}
                else if(gear!=Gear.GUARD){
                    if(tick-lastSwing>32)combo=0
                    move=when{gear==Gear.MAUL->moves[4];support==null->moves[3];else->moves[combo]}
                    combo=if(move==moves[combo])(combo+1)%3 else 0
                    serial++;start(Action.SWING)
                }
            }else if(onChain && p.vertical!=0)start(Action.CLIMB)
        }
        lastOff=guard
        if(act==Action.AIM && age>=6 && (!(p.main || p.off) || age>=40)){
            val power=(24*(.8+1.05*min(1.0,age/28.0))*(if(age in 28..34)1.6 else 1.0)*(1+.12*rank)).roundToInt()
            drop(x,y+.12f,2,14f*facing,p.vertical*6f,power);start(Action.RELEASE);fx(4)
        }
        var vertical=vy
        if(jb>0 && act!=Action.ROLL && act!=Action.STUN && act!=Action.DIVE){
            val g=support
            if(p.vertical<0 && g!=null){
                if(g.type==Surface.WOOD || g.type==Surface.LIFT){ignored=g;vertical=-3f;grace=0}
                jb=0
            }else if(p.vertical<0 && g==null){
                start(Action.DIVE);fallStart=y;serial++;jb=0;vertical=0f
            }else if(grace>0 || aerial){
                jumped=grace<=0;vertical=if(jumped)9.3f else 10.5f
                if(jumped)aerial=false
                jumpAt=tick;grace=0;jb=0;fx(if(jumped)8 else 1)
            }
        }
        if(!p.held && vertical>4f && tick>jumpAt)vertical=4f
        if(act==Action.CLIMB)vertical=p.vertical*4f+.6f
        if(act==Action.DIVE)vertical=if(age<3)0f else -21f
        var speed=7.2f*(if(haste>0)1.15f else 1f)
        if(act==Action.AIM || act==Action.HEAL)speed*=.32f
        if(act==Action.SWING && support!=null)speed*=.4f
        val accel=(if(p.axis==0)2.4f else if(vx*p.axis<0)4f else 1.8f)*(if(support==null).8f else 1f)
        var velocity=vx+(p.axis*speed-vx).coerceIn(-accel,accel)
        if(act==Action.ROLL)velocity=facing*(13.5f-age*.48f)
        if(act==Action.DIVE)velocity=0f
        if(act==Action.SWING && age in move.start-2..move.start+2 && support!=null)velocity=facing*(if(move==moves[2])6.6f else 3f)
        if(x<.4f && velocity<0 || x>goal+1 && velocity>0)velocity=0f
        if(act==Action.ROLL || act==Action.SWING && age in move.start until move.end){
            for(g in ground)if(g.intact && g.type==Surface.DOOR && abs(x-g.start)<(if(act==Action.ROLL).8f else move.reach) && y<2.4f){
                smash(g);for(m in mobs)if(abs(m.x-g.end)<3)m.stun=24
            }
        }
        if(act==Action.DIVE && age>=3)for(g in ground)if(g.type==Surface.CRACK && g.covers(x) && y-.52f>=g.top-.05f && y-.52f+vertical*DT<=g.top+.03f){
            smash(g);broken=true
        }
        actor.setLinearVelocity(velocity,max(if(act==Action.DIVE)-21f else -15f,vertical))
        world.step(DT,6,2)
        lift.top=lift.body.position.y+.12f
        pose+=abs(x-previousX)
        support=null
        for(c in world.contactList){
            if(!c.isTouching || !c.isEnabled || c.fixtureA.isSensor || c.fixtureB.isSensor)continue
            val g=(c.fixtureA.body.userData?:c.fixtureB.body.userData) as? Floor?:continue
            if(g===ignored || !g.intact)continue
            val n=c.worldManifold.normal.y*(if(c.fixtureA.body===actor)-1 else 1)
            if(n>.6f && vy<=g.body.linearVelocity.y+.1f)support=g
        }
        if(support==null)grace=max(0,grace-1)
        if(y< -8){
            immunity=0;start(Action.FREE);hurt(26,x,"Fall",false)
            actor.setTransform(checkpoint,checkY+.08f,0f);actor.setLinearVelocity(0f,0f);rescue=true
        }
        visited=visited or (1 shl zone)
        jb--;ab--;rb--
        if(state!=End.PLAY)return
        if(act==Action.SWING && age==move.start-1)fx(4)
        val landing=act==Action.DIVE && age>=3 && support!=null
        if(landing)fx(2)
        for(m in mobs){
            if(m.hp<=0){m.death--;continue}
            m.flash--;m.stun--;m.rest--;m.wet--;if(--m.calm<=0)m.poise=0
            val dx=m.x-x;val dy=m.y-y
            if(tick-waterAt<300 && abs(m.x-wx)<2 && abs(m.y-wy)<1.5f)m.wet=300
            if(tick-mineAt in 10..419 && abs(m.x-mx)<1.5f && abs(m.y-my)<1.6f){
                hit(m,65,56,mx,false);mx=-100f;if(!m.boss)m.stun=50
            }
            if(m.hp<=0)continue
            if(act==Action.SWING && age in move.start until move.end){
                lastSwing=tick
                if(m.last!=serial && reaches(m.x,m.y,m.boss)){
                    m.last=serial
                    val heavy=move==moves[4]
                    val crit=heavy && m.stun>0 || move==moves[2] && dx*m.dir>0
                    hit(m,damage(move.power,rank,crit,m.wet>0),if(heavy)57 else 12)
                }
            }
            if(act==Action.DIVE && m.last!=serial && abs(dx)<(if(landing)1.35f else .52f) && abs(dy)<1.2f){
                m.last=serial;hit(m,damage(1.1f+((fallStart-y-1)*.2f).coerceIn(0f,1f),rank,false,false),34)
            }
            if(m.hp>0 && m.stun<=0 && abs(dx)<10)think(m)
            if(state!=End.PLAY)return
        }
        if(landing)start(Action.FREE)
        projectiles()
    }
    fun think(m:Mob){
        val dx=x-m.x;val dy=y-m.y;val kind=m.kind
        if(m.active>0){
            if(kind==Kind.NEEDLE){m.x+=(m.aimX-m.x)/m.active;m.y+=(m.aimY-m.y)/m.active}
            if(m.boss && m.pattern%3==1)m.x=(m.x+m.dir*.22f).coerceIn(m.home-5,m.home+5)
            val area=if(kind==Kind.NEEDLE || m.boss && m.pattern%3==1)abs(dx)<1.1f else dx*m.dir in -.2f..m.reach
            if(!m.used && area && abs(dy)<1.15f && !barrier(x,m.x,y)){
                m.used=true
                if(hurt(if(m.boss || kind==Kind.PLATE)24 else 14,m.x,kind.title)){
                    m.stun=36;hit(m,34,32)
                }
            }
            if(--m.active==0){m.rest=if(m.boss && m.phase==2)24 else kind.rest;m.pattern++}
            return
        }
        if(m.wind>0){
            if(m.wind>12){m.aimX=x;m.aimY=y;m.dir=if(dx>=0)1 else -1}
            if(--m.wind==0){
                m.used=false
                if(kind==Kind.LAMP){
                    val angle=atan2(m.aimY-m.y,m.aimX-m.x)
                    drop(m.x,m.y,1,cos(angle)*8,sin(angle)*8,14);m.rest=kind.rest;fx(4)
                }else{
                    m.active=if(kind==Kind.NEEDLE || m.boss && m.pattern%3==1)16 else 5
                    if(kind==Kind.PLATE || m.boss && m.pattern%3==2){
                        drop(m.x,m.y-.28f,3,7f*m.dir,0f,20)
                        if(m.boss && m.phase==2)drop(m.x,m.y-.28f,3,-7f*m.dir,0f,20)
                    }
                    if(kind==Kind.MASTER && m.phase==2)drop(m.x,m.y+.35f,1,m.dir*8f,0f,16)
                }
            }
            return
        }
        if(m.rest>0)return
        if(kind==Kind.NEEDLE){m.y+=(m.height-m.y)*.055f;m.x+=(m.home-m.x)*.02f}
        m.dir=if(dx>=0)1 else -1
        val limit=when(kind){Kind.LAMP,Kind.NEEDLE->4f;else->1.45f}
        if(abs(dx)<=kind.radius && abs(dy)<limit && !barrier(m.x,x,m.y)){
            m.wind=kind.wind-(if(m.boss && m.phase==2)9 else 0);m.aimX=x;m.aimY=y;sound(m.x,m.y,9)
        }else if(kind!=Kind.LAMP && kind!=Kind.NEEDLE && abs(dx)>1.4f && abs(dy)<2.1f){
            val nx=m.x+m.dir*.033f
            if(abs(nx-m.home)<(if(m.boss)5f else 2f) && ground.any{it.covers(nx) && abs(it.top+.55f-m.y)<.2f} && !barrier(m.x,nx,m.y))m.x=nx
        }
    }
    fun projectiles(){
        for(i in drops.lastIndex downTo 0){
            val q=drops[i];val old=q.x
            q.x+=q.vx*DT;q.y+=q.vy*DT;q.life--
            if(q.type==0){
                if(abs(q.x-x)<1 && abs(q.y-y)<1){money+=3;q.life=0;fx(0)}
            }else if(barrier(old,q.x,q.y) || q.type==3 && !ground.any{it.covers(q.x) && abs(it.top+.27f-q.y)<.18f})q.life=0
            if(q.life>0 && q.type==2){
                for(m in mobs)if(m.hp>0 && abs(m.x-q.x)<.55f && abs(m.y-q.y)<(if(m.boss)1.3f else .8f)){
                    hit(m,q.power,14,old);q.life=0;break
                }
            }else if(q.life>0 && q.type!=0 && abs(q.x-x)<.42f && abs(q.y-y)<.58f){
                if(hurt(q.power,old,if(q.type==1)"Bolt" else "Wave",q.type==1)){
                    q.type=2;q.power=(q.power*1.4f).roundToInt();q.vx*=-1;q.vy*=-1
                }else q.life=0
            }
            if(q.life<=0){drops.removeAt(i);pool.free(q)}
        }
    }
}
fun damage(scale:Float,rank:Int,crit:Boolean,wet:Boolean)=max(1,(24*scale*(1+.12*rank)*(if(crit)1.6 else 1.0)*(if(wet)1.15 else 1.0)).roundToInt())
