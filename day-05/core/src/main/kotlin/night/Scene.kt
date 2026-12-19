package night
import com.badlogic.gdx.Gdx
import com.badlogic.gdx.graphics.*
import com.badlogic.gdx.graphics.g2d.*
import com.badlogic.gdx.graphics.glutils.FrameBuffer
import com.badlogic.gdx.utils.Pool
import kotlin.math.*

val linen=Color.valueOf("F9E6BC")
val copper=Color.valueOf("E39749")
val foam=Color.valueOf("6CE4D4")
val danger=Color.valueOf("FF5260")
val deep=Color.valueOf("101426")
val slate=Color.valueOf("42556A")
val dark=Color.valueOf("090E1B")
class Spark{var x=0f;var y=0f;var u=0f;var v=0f;var color=linen;var life=0f}
class Pose(val img:TextureRegion,val x:Float,val y:Float,val angle:Float)
class Scene(val batch:SpriteBatch, val atlas:TextureAtlas){
    val worldArt=Texture(Gdx.files.internal("horizons.jpg"),true).apply{setFilter(Texture.TextureFilter.MipMapLinearLinear,Texture.TextureFilter.Linear)}
    val monsters=Texture(Gdx.files.internal("foes.png"))
    val stones=Texture(Gdx.files.internal("tiles.png"))
    private val skies=Array(4){TextureRegion(worldArt,2,it*256+3,1020,250)}
    private val ledges=arrayOf(TextureRegion(stones,0,58,640,77),TextureRegion(stones,0,203,640,91),TextureRegion(stones,0,350,640,92))
    private val trinkets=arrayOf(TextureRegion(stones,17,520,141,98),TextureRegion(stones,177,435,160,183),TextureRegion(stones,370,459,91,157),TextureRegion(stones,505,457,105,159))
    private val actors=Array(4){i->Array(4){j->
        val left=intArrayOf(0,108,222,if(i==2 || i==3)309 else 315)[j]
        val right=intArrayOf(108,222,if(i==2 || i==3)309 else 315,440)[j]
        val top=intArrayOf(0,113,221,324)[i]
        val bottom=intArrayOf(99,213,316,432)[i]
        TextureRegion(monsters,left,top,right-left,bottom-top)
    }}
    fun dispose(){worldArt.dispose();monsters.dispose();stones.dispose();target.dispose()}
    fun prop(i:Int,x:Float,y:Float,h:Float,tint:Color=Color.WHITE){
        val t=trinkets[i];val w=h*t.regionWidth/t.regionHeight
        batch.color=tint;batch.draw(t,round(x-w/2),round(y),round(w),h)
    }
    private val undergrowth=listOf("399287","399287","C94B32","A27DCF").map{Color.valueOf(it)}
    private var fresh=true
    val regions=atlas.regions.associateBy{it.name}
    fun pic(name:String):TextureRegion=regions.getValue(name)
    val poses=Gdx.files.internal("poses.txt").readString().lines().groupBy({it.split(" ")[0].dropLast(1)},{
        val s=it.split(" ");Pose(pic(s[0]),s[1].toFloat(),s[2].toFloat(),s[3].toFloat())
    })
    val target=FrameBuffer(Pixmap.Format.RGBA8888,480,270,false)
    val surface=TextureRegion(target.colorBufferTexture).apply{flip(false,true)}
    val ortho=com.badlogic.gdx.math.Matrix4().setToOrtho2D(0f,0f,480f,270f)
    val pool=object:Pool<Spark>(80,260){override fun newObject()=Spark()}
    val bits=ArrayList<Spark>()
    var camera=0f;var height=0f;var look=1f;var shake=0f;var shakeEnabled=true;var extras=true
    var cx=0f;var cy=0f
    var geometry=false
    var heroX=0f;var heroY=0f
    var clip="idle";var index=0
    fun rect(x:Float,y:Float,w:Float,h:Float,c:Color,a:Float=1f){
        batch.setColor(c.r,c.g,c.b,a);batch.draw(pic("dot"),x,y,w,h)
    }
    fun art(name:String,x:Float,y:Float,w:Float,h:Float,c:Color=Color.WHITE){
        batch.color=c;batch.draw(pic(name),round(x),round(y),w,h)
    }
    fun glow(x:Float,y:Float,w:Float,c:Color,a:Float){
        if(!extras)return
        batch.setColor(c.r,c.g,c.b,a);batch.draw(pic("glow"),x-w,y-w,w*2,w*2)
    }
    fun effect(x:Float,y:Float,k:Int){
        if(k==2 || k==3 || k==5)shake=if(k==3)3f else 2f
        if(!extras || k==9 || k==4)return
        repeat(if(k==2 || k==5)20 else 6){
            if(bits.size>=210)return
            val s=pool.obtain();s.x=x*32;s.y=y*32
            s.life=.15f+sparks.nextFloat()*.21f;s.u=(sparks.nextFloat()-.5f)*220;s.v=sparks.nextFloat()*170
            s.color=when(k){3->danger;5->Color.WHITE;8->foam;else->copper};bits.add(s)
        }
    }
    fun sx(x:Float)=x*32-cx
    fun sy(y:Float)=y*32+cy
    private val sparks=java.util.Random(18731L)
    fun reset(){fresh=true;sparks.setSeed(18731L);camera=0f;height=0f;shake=0f;look=1f;for(s in bits)pool.free(s);bits.clear()}
    fun paint(r:Run,dt:Float,alpha:Float){
        val x=r.previousX+(r.x-r.previousX)*alpha
        val y=r.previousY+(r.y-r.previousY)*alpha
        val time=r.tick*DT
        if(abs(r.vx)>1)look+=(sign(r.vx)-look)*(1-exp(-5f*dt))
        val tx=(x*32-240+look*42).coerceIn(0f,r.land.width*32-480)
        val ty=(y*32-18+(r.vy*2.7f).coerceIn(-55f,19f)).coerceIn(r.land.lower*32-16,r.land.upper*32+4)
        if(fresh){camera=tx;height=ty;fresh=false}
        camera+=(tx-camera)*(1-exp(-dt*12))
        height+=(ty-height)*(1-exp(-dt*if(r.vy< -9)18 else 9))
        if(r.rescue){camera=tx;height=ty;r.rescue=false}
        shake=max(0f,shake-dt*20)
        cx=round(camera+if(shakeEnabled)shake*sin(time*91) else 0f)
        cy=round(96-height)
        target.begin()
        Gdx.gl.glClearColor(.04f,.05f,.12f,1f);Gdx.gl.glClear(GL20.GL_COLOR_BUFFER_BIT)
        batch.projectionMatrix=ortho;batch.begin()
        val scroll=(camera+240)/(r.land.width*32)
        val wide=if(r.level==0)1200f else 1430f
        val bgX=if(r.level==0) -410f-(scroll-.4f)*390 else -(wide-480)*scroll
        batch.color=Color.WHITE
        batch.draw(skies[r.level],round(bgX),round(-3f-(wide/4-278)*((height/32-r.land.lower)/(r.land.upper-r.land.lower)).coerceIn(0f,1f)),wide,wide/4)
        rect(0f,0f,480f,270f,deep,if(r.level==0).14f else if(r.level==2).34f else .24f)
        // Parallax cables, motes and lower haze.
        for(i in 0..4){
            val u=i*158f-(cx*.7f+158)%158
            val h=200+34*sin((i+floor(cx*.7f/158))*47)-height*.05f
            if(r.level!=2){
                for(k in 0..25){if(h+k*5>274)break;rect(u,h+k*5,2f,4f,dark,.72f)}
                glow(u,h,26f,copper,.56f);rect(u-1,h-3,4f,5f,copper,.95f)
            }
        }
        for(i in 0..39)rect(0f,i*2f,480f,2f,dark,(40-i)*.012f)
        if(extras)for(i in 0..42){
            val u=(i*173+4800+sin(time*.61f+i)*16-cx*.52f)%493
            val v=(i*79+time*(if(r.level==2)-17 else 9)+90000-height*.32f)%279
            rect(u,v,if(r.level==2)3f else 1f,2f,if(r.level==1)foam else copper,.74f)
        }
        for(chain in r.land.ropes){
            var v=sy(chain.base);val u=sx(chain.x)
            while(v<sy(chain.top)+8){rect(u-2,v,5f,6f,copper);rect(u-1,v+1,3f,4f,deep);v+=6}
        }
        val tile=ledges[max(0,r.level-1)]
        // A separate middle distance with masonry piers, braces and trailing roots.
        // Leave the bright edges exclusively to the surfaces the player can stand on.
        val leaf=undergrowth[r.level]
        for(g in r.ground){
            if(!g.intact || g.type==Surface.DOOR || g.type==Surface.LIFT || g.type==Surface.CRACK)continue
            val l=sx(g.start);val right=sx(g.end);val h=sy(g.top)
            if(right< -20 || l>500 || h<0 || h>510)continue
            if(g.type==Surface.STONE && g.top>r.land.lower){
                for(j in 0..1){
                    val u=if(j==0)l+20 else right-20
                    rect(u-12,h-285,24f,269f,deep,.66f)
                    for(k in 0..14){
                        val z=h-20-k*18
                        if(z< -20 || z>277)continue
                        val w=if(k%5==0)34f else 25f
                        batch.setColor(.52f,.49f,.65f,.82f)
                        batch.draw(stones,u-w/2,z-16,w,18f,90+53*(k%6),tile.regionY+20,77,52,false,false)
                        rect(u-10,z-16,2f,17f,slate,.75f)
                    }
                }
            }
            if(g.type==Surface.WOOD){
                for(j in 0..1){
                    val u=if(j==0)l+14 else right-14
                    val side=if(j==0)1f else -1f
                    rect(u-2,h-23,5f,15f,dark,.84f)
                    for(k in 0..6)rect(u+k*side*2,h-23+k*2,4f,4f,slate,.9f)
                    rect(u-1,h-21,2f,2f,copper,.75f)
                }
            }
            val depth=if(g.type==Surface.WOOD)9 else 22
            for(j in 1..5){
                val pattern=(g.start*11+g.top*7+310+j*79).toInt()
                val a=l+pattern%(right-l).toInt()
                val n=3+pattern%9
                var u=a
                for(k in 0..n){
                    val v=h-depth-k*2
                    u=a+round(sin(k*.63f+pattern+time*.64f)*k*.26f)
                    rect(u,v,1f,3f,dark,.94f)
                    if(k%2==1){
                        val dx=if(k%4==1)-2 else 1
                        rect(u+dx,v,2f,3f,if(r.level==3)copper else leaf,.78f)
                        rect(u+dx,v+2,1f,1f,linen,.57f)
                    }
                }
                if(r.level==1 && extras && j==2){
                    val drop=(time*55+pattern)%117
                    rect(u,h-depth-n*2-drop,1f,3f,foam,.7f*(1-drop/117))
                }
            }
        }
        for(g in r.ground){
            if(!g.intact || r.level==0 && g===r.lift)continue
            val a=round(sx(g.start));val h=round(sy(g.top));val end=round(sx(g.end))
            if(end<0 || a>480 || h< -15 || h>357)continue
            if(g.type==Surface.DOOR){art("gate",a-5,h-72,20f,72f);continue}
            val wood=g.type==Surface.WOOD || g.type==Surface.LIFT
            val thickness=when{wood->10f;g.type==Surface.CRACK->9f;else->28f}
            if(g.top<=r.land.lower && !wood){
                rect(a,h-420,end-a,404f,dark,1f)
                for(i in 0..6){
                    batch.setColor(.39f,.42f,.5f,.69f-i*.09f)
                    batch.draw(stones,a,h-49-23*i,end-a,25f,0,tile.regionY+24,640,48,false,false)
                }
            }
            var start=a
            while(start<end){
                val w=min(192f,end-start)
                batch.color=Color.WHITE
                val sy0=tile.regionY
                val srcH=if(wood)26 else if(g.type==Surface.CRACK)19 else tile.regionHeight
                val srcW=min(640,(w*3).toInt())
                batch.draw(stones,start,h-thickness,w,thickness,0,sy0,srcW,srcH,false,false)
                if(wood){
                    rect(start,h-10,w,2f,dark,.85f)
                    for(j in 0 until w.toInt() step 18)rect(start+j,h-7,1f,5f,deep,.82f)
                }
                if(g.type==Surface.CRACK)for(j in 0..9)rect(start+w*.5f+sin(j*1.6f)*3,h-j,3f,2f,copper)
                start+=w
            }
            if(g.type==Surface.LIFT){
                for(u in listOf(a+6,end-6)){
                    rect(u,h,2f,sy(r.land.liftMax)-h+22f,slate);rect(u-3,h,8f,6f,copper)
                }
                rect(a,h-12,end-a,2f,copper)
            }
            if(!wood && end-a>88 && g.type!=Surface.CRACK){
                val u=end-15;glow(u,h+30,52+3*sin(time*7),copper,.82f);prop(2,u,h,34f)
            }
        }
        val loc=r.land
        if(r.level==0){
            val v0=sy(.8f)
            val u0=sx(r.resonator.x)
            val decay=(1f-(r.tick-r.resonatedAt)/36f).coerceIn(0f,1f)
            val swing=decay*9*sin((r.tick-r.resonatedAt)*.42f)
            for(k in 0..16){
                val u=u0+swing*(1-k/16f);val v=v0+k*6
                rect(u-1,v,3f,4f,dark);rect(u,v+1,1f,2f,copper)
            }
            glow(u0+swing,v0,35+decay*53,copper,.68f)
            prop(3,u0+swing,v0-16,35f,if(decay>.6f)Color.WHITE else copper)
            if(decay>0f)for(k in 0..68){
                val a=k*.09106f;val radius=(1-decay)*54+12
                rect(u0+cos(a)*radius,v0+sin(a)*radius,2f,2f,linen,decay)
            }
            for(x0 in listOf(5f,18.3f)){
                val u=sx(x0);val v=sy(0f)
                glow(u,v+40,64+4*sin(6*time+x0),copper,.87f)
                prop(2,u,v,46f)
            }
        }
        if(!r.chest)prop(0,sx(loc.treasure.x),sy(loc.treasure.y),21f)
        val wx=sx(loc.weapon.x);val wy=sy(loc.weapon.y)
        glow(wx,wy+22,30f,foam,.56f)
        art("item"+(if(r.level==0 && r.main==Gear.KNIFE)2 else if(r.level==0)0 else r.prize.ordinal),wx-22,wy+7+sin(time*2)*3,44f,24f)
        if(r.level>0 && !r.traded){
            val shop=sx(loc.shop.x);val bottom=sy(loc.shop.y)
            glow(shop,bottom+24,40f,copper,.66f)
            batch.color=linen;batch.draw(actors[1][0],shop-19,bottom,37f,41f)
            art("coin",shop-4,bottom+43,9f,12f)
        }
        for((i,pos) in loc.seals.withIndex()){
            val active=r.seals and (1 shl i)!=0
            val u=sx(pos.x);val h=sy(pos.y)+7+3*sin(time*2)
            glow(u,h+12,49f,foam,if(active).25f else .85f)
            prop(3,u,h,31f,if(active)slate else Color.WHITE)
            for(k in 0..29){
                val t=k*.20944f+time*.52f
                rect(u+cos(t)*18,h+15+sin(t)*19,2f,2f,if(active)slate else foam,.87f)
            }
        }
        val door=sx(loc.gate.x);val base=sy(loc.gate.y)
        prop(1,door,base,77f,if(r.boss.hp>0)slate else Color.WHITE)
        if(r.boss.hp<=0)glow(door,base+29,45f,foam,.58f)
        if(r.tick-r.waterAt<300)rect(sx(r.wx)-64,sy(r.wy)-17,128f,9f,foam,.54f)
        if(r.tick-r.mineAt in 0..419)art("item1",sx(r.mx)-18,sy(r.my)-16,36f,15f)
        for(m in r.mobs){
            if(m.hp<=0 && m.death<=0 || m.boss && !r.unlocked)continue
            val a=sx(m.x);val h=sy(m.y)
            if(a !in -110f..590f || h !in -115f..320f)continue
            val size=if(m.kind==Kind.MASTER)111f else if(m.boss)89f else if(m.kind==Kind.PLATE)61f else 49f

            if(m.wind>0){
                val range=m.reach*32*m.dir
                if(m.kind==Kind.LAMP || m.kind==Kind.ABBOT && m.pattern%3==0 || m.kind==Kind.NEEDLE){
                    for(n in 1..36)rect(a+(sx(m.aimX)-a)*n/36,h+(sy(m.aimY)-h)*n/36,2f,1f,danger)
                }else{
                    rect(a,h-15,range,4f,danger,.43f)
                    rect(a,h-15,range*(1-m.wind.toFloat()/m.kind.wind),3f,danger)
                }
                rect(a-1,h+size*.7f,3f,7f,linen);rect(a-1,h+size*.7f-4,3f,2f,danger)
            }
            if(m.kind==Kind.MASTER){
                for(j in 0..55){val t=j*.1122f+time*.4f;rect(a+47*cos(t),h+26+47*sin(t),if(j%7==0)5f else 2f,if(j%7==0)5f else 2f,if(m.phase==2)danger else copper)}
            }
            if(m.boss && m.phase==2)glow(a,h+18,75f,danger,.72f)
            val state=when{m.active>0->3;m.wind>0->2;m.stun>0->1;else->(r.tick/12)%2}
            val row=when(m.kind){Kind.PIKE->0;Kind.LAMP,Kind.ABBOT->1;Kind.PLATE,Kind.RIVET->2;else->3}
            val t=actors[row][state]
            val sh=when(m.kind){Kind.PIKE->46f;Kind.LAMP->44f;Kind.RIVET->77f;Kind.MASTER->89f;Kind.ABBOT->74f;else->55f}
            val sw=sh*t.regionWidth/t.regionHeight
            val fade=if(m.hp<=0)m.death/15f else 1f
            val bob=if(row==1 || row==3)sin(time*3+m.home)*2+3 else 0f
            if(m.kind==Kind.NEEDLE){
                val tilt=abs(sin(time*10))
                glow(a,h,25f,danger,.67f)
                for(j in listOf(-1,1)){
                    for(k in 0..7)rect(a+j*(k+3)*1.6f,h+k*(tilt*2-.5f),2f,(8-k)*1.1f,if(k%2==1)copper else danger)
                }
                prop(3,a,h-10,23f,if(m.flash>0)danger else linen)
            }else{
                rect(a-sw*.24f,h-18,sw*.48f,2f,dark,.6f)
                val tint=when{m.flash>0->danger;m.wet>0->foam;m.kind==Kind.ABBOT->Color.ORANGE;m.stun>0->Color.LIGHT_GRAY;else->Color.WHITE}
                batch.setColor(tint.r,tint.g,tint.b,fade)
                val offset=if(state==3).56f else .5f
                batch.draw(t,round(a+m.dir*sw*offset),round(h-17+bob),round(-m.dir*sw),round(sh*fade))
                if(state==3 && (row==2 || row==3)){
                    for(j in 0..24){
                        val z=j*.058f-.38f
                        rect(a+m.dir*26*cos(z),h+9+sin(z)*26,2f,2f,copper,.92f-j*.026f)
                    }
                }
            }
            if(!m.boss && m.hp>0 && m.hp<m.kind.life){rect(a-13,h+sh-9,26f,2f,dark);rect(a-13,h+sh-9,26f*m.hp/m.kind.life,2f,danger)}
        }
        for(q in r.drops){
            val a=sx(q.x);val h=sy(q.y)
            if(q.type==0){glow(a,h,21f,copper,.75f);art("coin",a-5,h-6+2*sin(time*4+a/32),10f,13f)}
            else{
                val c=if(q.type==2)foam else danger
                glow(a,h,20f,c,.8f);rect(a-6,h-2,12f,if(q.type==3)11f else 4f,c);rect(a-2,h,5f,1f,linen)
            }
        }
        val px=sx(x);val py=sy(y)-16.5f;val f=r.facing
        heroX=px;heroY=py+16.5f
        clip=when{
            r.state==End.DEAD->"dead";r.act==Action.SWING->r.move.id
            r.act==Action.ROLL->"roll";r.act==Action.CLIMB->"climb";r.act==Action.GUARD->"guard"
            r.act==Action.HEAL->"heal";r.act==Action.STUN->"hit";r.act==Action.DIVE->"dive"
            r.act==Action.AIM || r.act==Action.RELEASE->"bow"
            r.support==null && r.jumped && r.tick-r.jumpAt<19->"flip"
            r.support==null->if(r.vy>0)"jump" else "fall"
            abs(r.vx)>.15f->"run";else->"idle"
        }
        val frames=poses.getValue(clip)
        index=when(clip){
            "dead"->13;"idle"->r.tick/7%10;"run"->(r.pose*5).toInt()%12
            "jump","flip","fall"->((r.tick-r.jumpAt)/3).coerceIn(0,frames.lastIndex)
            "climb"->r.tick/4%8;"roll"->min(10,r.age/2);"heal"->r.age/4
            "bow"->min(8,r.age/4);"guard"->min(6,r.age)
            else->if(r.act==Action.SWING)min(frames.lastIndex,if(r.age<=r.move.start)r.age*frames.size/2/r.move.start else frames.size/2+(r.age-r.move.start)*frames.size/2/(r.move.total-r.move.start)) else min(frames.lastIndex,r.age/2)
        }
        val pose=frames[index]
        if(r.support!=null)rect(px-11,py-2,22f,3f,dark,.75f)
        batch.color=if(r.hurt>0)danger else Color.WHITE
        batch.draw(pose.img,round(px)-32*f,round(py)-9,64f*f,64f)
        if(clip!="roll" && clip!="flip" && clip!="dead"){
            val item=when(clip){"guard"->1;"bow"->2;"maul"->3;else->r.main.ordinal}
            val a=px+(if(r.striking)10.24f else pose.x)*f;val h=py+if(r.striking)18.42f else pose.y
            val len=when{item==1->36f;item==2->55f;r.act==Action.SWING->(r.move.reach-.32f)*32;else->34f}
            val angle=when{
                r.striking->r.bladeAngle(r.age)
                r.act==Action.SWING && r.age<r.move.start->{
                    val wind=if(clip=="rise")-47f else 110f
                    if(r.age<=r.move.start/2) -25f+(wind+25f)*(r.age+1)/(r.move.start/2+1)
                    else wind+(r.bladeAngle(r.move.start)-wind)*(r.age-r.move.start/2)/(r.move.start-r.move.start/2)
                }
                r.act==Action.SWING->{
                    val t=((r.age-r.move.end+1f)/(r.move.total-r.move.end)).coerceIn(0f,1f)
                    r.bladeAngle(r.move.end)*(1-t)-25*t
                }
                else->pose.angle
            }
            if(r.act==Action.SWING && r.age in r.move.start until r.move.end){
                for(j in 0..24){
                    val rad=(angle+j*(if(clip=="rise")-2 else 2))*.01745f
                    for(k in 0..3){
                        val d=len*(.97f-k*.056f)
                        rect(a+f*cos(rad)*d,h+sin(rad)*d,3f,2f,if(k==0)linen else foam,(1-j/25f)*(1-k*.19f))
                    }
                }
            }
            batch.color=Color.WHITE
            batch.draw(pic("item$item"),a-(if(item==1 || item==2)len/2 else 0f),h-12,if(item==1 || item==2)len/2 else 0f,12f,len,24f,f.toFloat(),1f,angle*f)
        }
        if(geometry){
            if(r.striking)for(dx in -85..85 step 3)for(dy in -66..66 step 3){
                if(r.reaches(r.x+dx/32f,r.y+dy/32f,false))rect(sx(r.x)+dx,sy(r.y)+dy,2f,2f,foam,.55f)
            }
            rect(px-7,py,14f,1f,linen)
            rect(px+pose.x*f-1,py+pose.y-1,3f,3f,copper)
            for(m in r.mobs)if(m.hp>0)rect(sx(m.x)-2,sy(m.y)-2,4f,4f,danger)
        }
        for(i in bits.lastIndex downTo 0){
            val q=bits[i];q.life-=dt
            if(q.life<=0){pool.free(q);bits.removeAt(i);continue}
            q.x+=q.u*dt;q.y+=q.v*dt;q.v-=470*dt
            rect(q.x-cx,q.y+cy,3f,2f,q.color)
        }
        if(extras)for(i in 0..35)rect((i*103+time*7+4800-cx*1.12f)%480,(i*71+time*10)%270,1f,2f,linen,.6f)
        batch.end();target.end()
    }
}
