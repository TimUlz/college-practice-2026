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
    fun reset(){sparks.setSeed(18731L);camera=0f;height=0f;shake=0f;look=1f;for(s in bits)pool.free(s);bits.clear()}
    fun paint(r:Run,dt:Float,alpha:Float){
        val x=r.previousX+(r.x-r.previousX)*alpha
        val y=r.previousY+(r.y-r.previousY)*alpha
        val time=r.tick*DT
        if(abs(r.vx)>1)look+=(sign(r.vx)-look)*(1-exp(-5f*dt))
        val tx=(x*32-240+look*53).coerceIn(0f,r.goal*32-310)
        val ty=(y*32-19+min(0f,r.vy*3)).coerceIn(-175f,128f)
        camera+=(tx-camera)*(1-exp(-dt*10));height+=(ty-height)*(1-exp(-dt*if(r.vy< -9)16 else 8))
        if(r.rescue){camera=tx;height=ty;r.rescue=false}
        shake=max(0f,shake-dt*20)
        cx=round(camera+if(shakeEnabled)shake*sin(time*91) else 0f)
        cy=round(96-height)
        target.begin()
        Gdx.gl.glClearColor(.04f,.05f,.12f,1f);Gdx.gl.glClear(GL20.GL_COLOR_BUFFER_BIT)
        batch.projectionMatrix=ortho;batch.begin()
        for(i in 0..1)art("haze"+r.level,480*i-(cx*.05f+480)%480,-12-height*.05f,480f,300f)
        if(r.level==0){
            val a=298-cx*.16f;val h=21-height*.22f
            glow(a+9,h+125,143f,copper,.77f)
            art("bell",a-112,h,224f,264f)
            for(j in 0..19)rect(a+sin(j*3f)*6,h+43+(j*27+time*28)%94,1f,4f,foam,.75f)
        }else for(i in 0..3){
            val a=i*165f-(cx*.18f)%165
            art("bell",a,117-height*.2f,107f,132f)
            glow(a+55,135f,100f,foam,.42f)
        }
        batch.setColor(1f,1f,1f,.57f)
        for(i in 0..1)batch.draw(pic("vault"+r.level),round(480*i-(cx*.38f+480)%480),round(-25-height*.28f),480f,320f)
        for(i in 0..4){
            val a=i*141f-(cx*.7f+141)%141
            val stop=186f+sin((i+floor(cx*.7f/141))*47)*45-height*.3f
            for(j in 0..26){
                if(stop+j*6>278)break
                rect(a,stop+j*6,4f,5f,dark);rect(a+1,stop+j*6+1,2f,3f,slate)
            }
            rect(a-3,stop-8,10f,11f,dark);rect(a-1,stop-6,6f,7f,copper)
            glow(a,stop-3,39f,copper,.68f)
        }
        val water=sy(-5.65f)
        rect(0f,water-270,480f,270f,deep,.9f)
        for(i in 0..58)rect((i*97+time*8)%495-8,water-i%49,4f+i%18,1f,if(i%4==0)copper else foam,.47f)
        for(g in r.ground){
            if(!g.intact)continue
            val a=sx(g.start);val h=sy(g.top);val end=sx(g.end)
            if(end<0 || a>480)continue
            if(g.type==Surface.DOOR){art("gate",a-5,h-72,20f,72f);continue}
            val wood=g.type==Surface.WOOD || g.type==Surface.LIFT
            var start=a;var n=0
            while(start<end){
                val w=min(64f,end-start)
                if(wood)art("plank",start,h-12,w,12f)
                else art("rock"+(n%4),start,h-32,w,32f)
                if(g.type==Surface.CRACK)for(j in 0..9)rect(start+w*.5f+sin(j*1.6f)*3,h-j*3,3f,4f,copper)
                start+=64;n++
            }
            if(g.type==Surface.LIFT)for(u in listOf(a+6,end-6))rect(u,h,2f,300f,slate)
            if(!wood && end-a>65){
                val u=end-16
                rect(u-2,h,4f,25f,dark);rect(u-5,h+21,10f,4f,copper)
                glow(u,h+30,52+3*sin(time*7),copper,.85f)
                for(j in -2..2)rect(u+j*2,h+25,2f,11-abs(j)*3+sin(time*13+j)*3,if(j==0)linen else copper)
            }
        }
        for(j in 0..33){
            val h=sy(-5f)+j*6
            rect(sx(38.4f)-2,h,5f,6f,copper);rect(sx(38.4f)-1,h+1,3f,4f,deep)
        }
        for(u in listOf(32f,44f))art("item"+r.prize.ordinal,sx(u)-20,sy(if(u==32f)-4.5f else .5f),40f,22f)
        if(!r.chest)art("chest",sx(46f)-12,sy(-5f),24f,18f)
        art("foe1A",sx(53f)-27,sy(0f)-5,54f,54f,foam)
        val door=sx(r.goal)
        rect(door-22,sy(0f),44f,72f,dark);glow(door,sy(1f),54f,foam,.72f)
        if(r.boss.hp>0)art("gate",door-18,sy(0f),36f,72f)
        if(r.tick-r.waterAt<300)rect(sx(r.wx)-64,sy(r.wy)-17,128f,9f,foam,.54f)
        if(r.tick-r.mineAt in 0..419)art("item1",sx(r.mx)-18,sy(r.my)-16,36f,15f)
        for(m in r.mobs){
            if(m.hp<=0 && m.death<=0)continue
            val a=sx(m.x);val h=sy(m.y)
            if(a !in -70f..550f)continue
            val size=if(m.kind==Kind.MASTER)111f else if(m.boss)89f else if(m.kind==Kind.PLATE)61f else 49f
            val frame=when{m.death>0->7;m.flash>0->6;m.wind>0->4;m.active>0->5;else->r.tick/9%4}
            if(m.wind>0){
                val range=m.reach*32*m.dir
                if(m.kind==Kind.LAMP || m.kind==Kind.NEEDLE){
                    for(n in 1..36)rect(a+(sx(m.aimX)-a)*n/36,h+(sy(m.aimY)-h)*n/36,2f,1f,danger)
                }else{
                    rect(a,h-15,range,4f,danger,.43f)
                    rect(a,h-15,range*(1-m.wind.toFloat()/m.kind.wind),3f,danger)
                }
                rect(a-1,h+size*.7f,3f,7f,linen);rect(a-1,h+size*.7f-4,3f,2f,danger)
            }
            if(m.kind==Kind.PIKE){
                val reach=if(m.active>0)77 else if(m.wind>0)19 else 36
                rect(a,h+2,m.dir*reach.toFloat(),2f,copper);rect(a+m.dir*reach,h,5f,5f,linen)
            }
            if(m.kind==Kind.MASTER){
                for(j in 0..55){val t=j*.1122f+time*.4f;rect(a+47*cos(t),h+26+47*sin(t),if(j%7==0)5f else 2f,if(j%7==0)5f else 2f,if(m.phase==2)danger else copper)}
            }
            if(m.boss && m.phase==2)glow(a,h+18,75f,danger,.72f)
            art("foe"+m.kind.ordinal+('A'+frame),a-m.dir*size*.5f,h-17-size*.09f,size*m.dir,size,
                if(m.flash>0)danger else if(m.wet>0)foam else Color.WHITE)
            if(m.hp>0 && m.hp<m.kind.life){rect(a-13,h+size*.58f,26f,2f,dark);rect(a-13,h+size*.58f,26f*m.hp/m.kind.life,2f,danger)}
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
            val a=px+pose.x*f;val h=py+pose.y
            val len=when{item==1->36f;item==2->55f;r.act==Action.SWING->r.move.reach*29;else->34f}
            val angle=if(r.striking) (if(clip=="rise")1 else -1)*((index-frames.size/2)*18f-12f) else pose.angle
            if(r.act==Action.SWING && r.age in r.move.start until r.move.end){
                for(j in 0..24){
                    val rad=(angle+j*(if(clip=="rise")-2 else 2))*.01745f
                    rect(a+f*cos(rad)*len*.87f,h+sin(rad)*len*.87f,3f,3f,linen,1-j/25f)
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
