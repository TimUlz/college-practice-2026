package night
import com.badlogic.gdx.*
import com.badlogic.gdx.Input.Keys.*
import com.badlogic.gdx.assets.AssetManager
import com.badlogic.gdx.audio.*
import com.badlogic.gdx.graphics.*
import com.badlogic.gdx.graphics.g2d.*
import com.badlogic.gdx.physics.box2d.Box2D
import com.badlogic.gdx.scenes.scene2d.*
import com.badlogic.gdx.scenes.scene2d.ui.*
import com.badlogic.gdx.scenes.scene2d.utils.*
import com.badlogic.gdx.utils.ScreenUtils
import com.badlogic.gdx.utils.viewport.FitViewport
import kotlin.math.*

class Game(val args:Array<String>):ApplicationAdapter(){
    val qa="--qa" in args
    val movie="--record" in args
    fun param(s:String)=args.firstOrNull{it.startsWith("--$s=")}?.substringAfter('=')
    var seed=param("seed")?.toIntOrNull()?:if(qa)18731 else (10000..99999).random()
    val scenario=param("scenario")?:"foundry"
    val campaign=scenario=="campaign"
    val bowKit=param("kit")=="bow"
    var initialBow=false
    val detailed="--detail" in args
    val dir=param("captureDir")?:".local/qa"
    val resources=AssetManager()
    val view=FitViewport(1280f,720f)
    val skin=Skin()
    lateinit var stage:Stage
    lateinit var b:SpriteBatch
    lateinit var scene:Scene
    lateinit var font:BitmapFont
    lateinit var run:Run
    lateinit var route:Route
    val pad=Pad()
    val defaults=listOf(J,K,Q,Input.Keys.E,R,F)
    val actions=listOf("Primary","Secondary","Mine","Brine","Heal","Interact")
    val bindings=defaults.toMutableList()
    var waiting=-1
    fun keyName(i:Int)=Input.Keys.toString(bindings[i])
    fun bind(key:Int){
        val slot=waiting
        if(key!=ESCAPE && (key !in A..Z || key in listOf(A,D,W,S,I,L)))return
        if(key!=ESCAPE){
            val old=bindings.indexOf(key)
            if(old>=0)bindings[old]=bindings[slot]
            bindings[slot]=key
            if(!qa){for(i in bindings.indices)prefs.putInteger("key$i",bindings[i]);prefs.flush()}
        }
        waiting=-1;open("controls");select(slot)
    }
    val keys=mutableSetOf<Int>()
    val taps=mutableSetOf<Int>()
    val sounds=listOf("chime","leap","blast","hurt","slash","parry","iron","bell","water","tell")
    lateinit var music:Music
    lateinit var drums:Music
    var volume=.6f
    var mix=0f
    var frame=0;var elapsed=0.0;var menu="";var selection=0
    var finished=0;var debug=false;var hide=false
    val layout=GlyphLayout()
    val buttons=ArrayList<TextButton>()
    var carry=0
    val harbour by lazy{Harbour(if(qa) java.nio.file.Path.of(dir,"test-profile") else java.nio.file.Path.of(System.getProperty("user.home"),".saltbell"))}
    var landing:Landing?=null
    var notice=""
    fun checkpoint(value:Landing?){
        if(qa && !campaign)return
        if(harbour.write(value)){landing=value;notice=if(value==null)"" else "Saved at the Belfry entrance"}
        else notice="Save failed"
    }
    val prefs by lazy{Gdx.app.getPreferences("SaltBell-1")}
    override fun create(){
        Box2D.init()
        resources.load("salt.atlas",TextureAtlas::class.java)
        resources.load("hud.fnt",BitmapFont::class.java)
        if(!qa){
            for(s in sounds)resources.load("$s.wav",Sound::class.java)
            for(s in listOf("pulse","drums"))resources.load("$s.wav",Music::class.java)
        }
        resources.finishLoading()
        b=SpriteBatch();scene=Scene(b,resources.get("salt.atlas"))
        stage=Stage(view,b);font=resources.get("hud.fnt")
        font.region.texture.setFilter(Texture.TextureFilter.Linear,Texture.TextureFilter.Linear)
        val fill=TextureRegionDrawable(scene.pic("dot"))
        skin.add("default",TextButton.TextButtonStyle(fill.tint(slate),fill.tint(copper),fill.tint(foam),font).apply{
            fontColor=linen;checkedFontColor=deep;overFontColor=deep;over=fill.tint(copper)
        })
        if(!qa){
            music=resources.get("pulse.wav");drums=resources.get("drums.wav")
            for(track in listOf(music,drums)){track.isLooping=true;track.volume=0f;track.play()}
            landing=harbour.read()
            for(i in bindings.indices)bindings[i]=prefs.getInteger("key$i",defaults[i])
            scene.shakeEnabled=prefs.getBoolean("shake",true)
            scene.extras=prefs.getBoolean("extras",true)
            volume=prefs.getFloat("volume",.6f)
        }
        start(0)
        if(qa && campaign){open("title");choose(if(bowKit)1 else 0)}
        if(!qa && "--play" !in args)open("title")
        Gdx.input.inputProcessor=InputMultiplexer(stage,object:InputAdapter(){
            override fun keyDown(key:Int):Boolean{
                if(qa)return false
                if(waiting>=0){bind(key);return true}
                if(menu!=""){
                    when(key){
                        ESCAPE,I,TAB->if(menu=="controls")open("options") else if(menu=="options")open(back) else if(menu!="title" && run.state==End.PLAY)open("")
                        UP,W->select(selection-1)
                        DOWN,S->select(selection+1)
                        ENTER->choose(selection)
                        else->return false
                    }
                    return true
                }
                when(key){
                    ESCAPE->open("pause")
                    TAB->open("map")
                    I->open("inventory")
                    F3->debug=!debug
                    F4->hide=!hide
                    else->{if(keys.add(key))taps.add(key)}
                }
                return true
            }
            override fun keyUp(key:Int):Boolean{keys.remove(key);return true}
        })
    }
    fun effect(x:Float,y:Float,k:Int){
        scene.effect(x,y,k)
        if(qa)println("EVENT $frame $k") else resources.get(sounds[k]+".wav",Sound::class.java).play(volume)
    }
    fun start(level:Int){
        if(::run.isInitialized)run.dispose()
        run=Run(seed,level,::effect);route=Route(if(campaign && bowKit)"bow" else scenario)
        if(level==0)carry=0
        run.money=carry
        scene.reset();finished=0;open("")
    }
    fun select(i:Int){
        if(buttons.isEmpty())return
        selection=(i+buttons.size)%buttons.size
        for((j,btn) in buttons.withIndex())btn.isChecked=j==selection
    }
    fun open(name:String){
        menu=name;stage.clear();buttons.clear();keys.clear();taps.clear();pad.clear();elapsed=0.0
        if(name=="")return
        val names=when(name){
            "title"->(if(landing!=null)listOf("Continue   /   Belfry") else emptyList())+listOf("Cleaver & Buckler","Bow & Maul","Settings","Quit")
            "pause"->listOf("Resume","Retry","Settings","Quit")
            "options"->listOf("Volume   ${(volume*100).roundToInt()}%","Screen shake   "+if(scene.shakeEnabled)"On" else "Off","Effects   "+if(scene.extras)"On" else "Off","Controls","Back")
            "controls"->actions.mapIndexed{i,a->if(waiting==i)"Press a letter" else "$a     /     ${keyName(i)}"}+"Back"
            "exit"->listOf("Power   ${100+12*run.rank}% to ${112+12*run.rank}%","Reserve   /   3 flasks")
            "dead","won"->listOf("Retry","Choose kit","Quit")
            else->listOf("Back")
        }
        val table=Table()
        table.setBounds(if(name=="title")75f else 430f,if(name=="controls")50f else if(names.size==5)94f else if(names.size>2)116f else 80f,420f,names.size*62f)
        stage.addActor(table)
        for((i,title) in names.withIndex()){
            val btn=TextButton(title,skin);btn.label.setFontScale(.75f)
            if(!qa)btn.addListener(object:ClickListener(){override fun clicked(e:InputEvent,x:Float,y:Float){choose(i)}})
            table.add(btn).size(400f,51f).pad(5f);table.row();buttons.add(btn)
        }
        select(0)
    }
    var back=""
    fun arrive(snapshot:Landing){
        seed=snapshot.seed;carry=snapshot.coins;start(1);snapshot.equip(run)
        check(run.hp==100 && Landing(run)==snapshot)
    }
    fun retry(){
        start(0)
        if(initialBow){run.main=Gear.BOW;run.off=Gear.MAUL}
    }
    fun choose(i:Int){
        if(waiting>=0)waiting=-1
        if(menu=="")return
        val resume=if(menu=="title")landing else null
        if(resume!=null && i==0){
            initialBow=resume.main==Gear.BOW || resume.off==Gear.MAUL;arrive(resume)
            notice="Saved at the Belfry entrance";return
        }
        val index=if(resume!=null)i-1 else i
        if((menu=="title" && index in 0..1 || menu=="pause" && index==1) && landing!=null)checkpoint(null)
        when(menu){
            "title","pause"->when(index){
                0->if(menu=="title"){initialBow=false;retry()}else open("")
                1->{if(menu=="title")initialBow=true;retry()}
                2->{back=menu;open("options")}
                3->Gdx.app.exit()
            }
            "controls"->{if(i==actions.size){waiting=-1;open("options")}else{waiting=i;open("controls");select(i)}}
            "options"->{
                when(i){
                    0->{volume=if(volume>.91f)0f else volume+.2f;prefs.putFloat("volume",volume).flush()}
                    1->scene.shakeEnabled=!scene.shakeEnabled
                    2->scene.extras=!scene.extras
                    3->{open("controls");return}
                    4->{open(back);return}
                }
                prefs.putBoolean("shake",scene.shakeEnabled).putBoolean("extras",scene.extras).flush();open("options");select(i)
            }
            "exit"->{
                val before=Landing(run)
                val next=before.gift(i)
                println("PORTAL steps=${run.steps} hp=${run.hp} $before gift=$i")
                arrive(next);checkpoint(next)
                if(qa && campaign)check(harbour.read()==next)
                println("ARRIVE steps=${run.steps} hp=${run.hp} ${Landing(run)}")
            }
            "dead","won"->when(i){0->retry();1->{start(0);open("title")};else->Gdx.app.exit()}
            else->open("")
        }
    }
    fun input(){
        fun pressed(k:Int)=k in keys || k in taps
        pad.axis=(pressed(D)||pressed(RIGHT)).compareTo(pressed(A)||pressed(LEFT))
        pad.vertical=(pressed(W)||pressed(UP)).compareTo(pressed(S)||pressed(DOWN))
        pad.jump=SPACE in taps;pad.held=pressed(SPACE);pad.roll=L in taps || SHIFT_LEFT in taps || SHIFT_RIGHT in taps
        pad.main=pressed(bindings[0]);pad.off=pressed(bindings[1]);pad.heal=bindings[4] in taps;pad.use=bindings[5] in taps;pad.mine=bindings[2] in taps;pad.brine=bindings[3] in taps
        taps.clear()
    }
    fun text(s:String,x:Int,y:Int,size:Float=.67f,c:Color=linen,center:Boolean=false){
        font.data.setScale(size);font.color=c
        if(center)layout.setText(font,s)
        font.draw(b,s,if(center)x-layout.width/2 else x.toFloat(),y.toFloat())
        font.data.setScale(1f)
    }
    val rooms get()=if(run.level==1)listOf("Gate","Arcade","Cistern","Forge","Hoist","Belfry") else listOf("Docks","Gallery","Shaft","Market","Lift","Heart")
    fun hud(){
        val r=run
        fun bar(x:Int,y:Int,w:Float,h:Int,c:Color,a:Float=1f)=scene.rect(x.toFloat(),y.toFloat(),w,h.toFloat(),c,a)
        if(menu=="" && !hide){
            bar(20,623,323f,77,deep,.92f);bar(36,673,212f,12,slate)
            bar(36,673,2.12f*(r.hp+r.reserve),12,copper);bar(36,673,2.12f*r.hp,12,danger)
            text("${r.hp} / 100",255,689,.55f)
            text("${keyName(4)}   Flask  ×${r.potions}",36,658,.62f);text("${r.money}  gold",203,658,.62f,copper)
            bar(974,623,286f,77,deep,.91f)
            text("${r.level+1}    /    ${rooms[r.zone]}",993,685,.69f)
            for(i in 0..5)bar(996+42*i,638,34f,7,if(i==r.zone)copper else if(r.visited and (1 shl i)>0)foam else slate)
            bar(20,20,598f,53,deep,.94f)
            for(i in 0..1){
                val gear=if(i==0)r.main else r.off
                scene.art("item"+gear.ordinal,30f+150*i,29f,54f,30f)
                text((keyName(i)+" ")+gear.title,87+150*i,56,.55f)
            }
            fun skill(label:String,left:Int,x:Int)=text(if(left>0)"$label ${(left+59)/60}s" else label,x,56,.53f,if(left>0)copper else foam)
            skill("${keyName(2)} Mine",420-r.tick+r.mineAt,338);skill("${keyName(3)} Brine",540-r.tick+r.waterAt,474)
            bar(347,25,103f*((r.tick-r.mineAt)/420f).coerceIn(0f,1f),4,foam)
            bar(484,25,108f*((r.tick-r.waterAt)/540f).coerceIn(0f,1f),4,foam)
            val m=r.boss
            val note=when{
                r.x<4 && r.level==0->"${keyName(5)}   Swap kit     /     Space   Jump"
                r.level==1 && r.x<10->"Space twice   /   Reach the upper bells"
                r.x<10 -> "Shift   Roll through the gate"
                r.x<17 -> "${keyName(0)} / ${keyName(1)}   Attack     ·     Shift   Roll"
                r.x in 27f..34f && r.y> -3 -> "S + Space   Drop     ·     Repeat midair"
                r.x in 30f..34f && r.y< -3 || r.x in 42.5f..45.5f && abs(r.y)<1.5f -> "${keyName(5)}   Take   "+r.prize.title
                r.x in 36f..40f ->"W / S    Climb"
                r.x in 44.5f..47.5f && r.y< -3 && !r.chest->"${keyName(5)}   Open chest"
                r.x in 51.5f..54.5f && !r.traded->"${keyName(5)}   Temper +12%    /    12 gold"
                r.x in 59f..67f->"${keyName(5)}   Lift"
                abs(r.x-r.goal)<2 && m.hp==0->"${keyName(5)}   Enter portal"
                m.hp==0->"Portal open on the right"
                else->""
            }
            if(note!=""){bar(661,20,599f,53,deep,.93f);text(note,960,56,.62f,linen,true)}
            if(m.hp>0 && abs(r.x-m.x)<9){
                bar(374,630,550f,64,deep,.92f);text(m.kind.title+"   /   "+m.phase,650,684,.7f,linen,true)
                bar(390,640,518f,9,slate);bar(390,640,518f*m.hp/m.kind.life,9,danger)
            }
            if(debug)text("${r.tick}   ${r.act}  ${r.age}   vx ${r.vx}  vy ${r.vy}    ${scene.clip}",25,600)
        }
        if(menu=="")return
        if(menu=="title"){
            for(i in 0..79)bar(i*12,0,12f,720,deep,.97f-i*.011f)
            text("F O U N D R Y     /     01",88,606,.77f,foam)
            text("Didi Celis",80,553,2.45f)
            text("Descend below the city. Stop the tide.",87,436,.78f,copper)
            text("W S     Select         Enter     Start",90,83,.61f)
            return
        }
        bar(0,0,1280f,720,deep,.86f)
        if(menu=="pause")text(notice,640,411,.65f,foam,true)
        text(when(menu){"pause"->"Paused";"dead"->"You fell";"won"->"Tide halted";"exit"->"Foundry cleared";"inventory"->"Equipment";"map"->"Map";"controls"->"Controls";else->"Settings"},640,600,1.58f,linen,true)
        when(menu){
            "controls"->text("Choose a letter    /    Esc to cancel",640,531,.6f,foam,true)
            "inventory"->{
                text("${keyName(0)}    ${r.main.title}          ${keyName(1)}    ${r.off.title}          Rank    ${r.rank+1}",640,463,.86f,foam,true)
                text("${r.money} gold    /    ${r.potions} flasks    /    Spare   ${r.prize.title}",640,416,.65f,copper,true)
                text("${keyName(2)}   Spring mine       ${keyName(3)}   Brine boosts hits by 15%",640,363,.68f,linen,true)
                text("S + Space   Drop and dive      ${keyName(5)}   Interact",640,323,.68f,linen,true)
            }
            "map"->{
                for(i in 0..5)if(i<=r.zone+1 || r.visited and (1 shl i)>0){
                    bar(110+180*i,352,154f,12,if(i==r.zone)copper else slate);text(rooms[i],187+i*180,407,.64f,linen,true)
                }
                text("Seed  $seed",640,270,.65f,foam,true)
            }
            "dead"->text("Killed by    ${r.cause}     /     Floor ${r.level+1}",640,422,.85f,danger,true)
            "won"->text("Gold  ${r.money}    /    ${r.main.title} and ${r.off.title}",640,422,.85f,copper,true)
            "pause"->text("Tab   Map       I   Equipment       $seed",640,463,.74f,foam,true)
            "exit"->{text("Choose a gift. Enter the Belfry with 100 HP.",640,442,.78f,foam,true);text("${r.main.title}   /   ${r.off.title}     ·     ${r.money} gold     ·     Rank ${r.rank+1}",640,364,.72f,copper,true)}
        }
    }
    val previews=listOf("title","pause","options","controls","map","inventory","exit","dead","won")
    fun capture(file:String){
        val pix=Pixmap.createFromFrameBuffer(0,0,Gdx.graphics.backBufferWidth,Gdx.graphics.backBufferHeight)
        PixmapIO.writePNG(Gdx.files.local("$dir/$file.png"),pix,1,true);pix.dispose()
    }
    var arrived=false
    override fun render(){
        if(qa && scenario=="menus"){run.cause="Pikeman";open(previews[frame])}
        if(arrived){open("inventory")}
        val delta=if(detailed)1f/60 else if(qa)1f/30 else Gdx.graphics.deltaTime.coerceAtMost(.10f)
        if(menu==""){
            elapsed+=if(detailed)1.0 else if(qa)2.0 else delta*60.0
            var n=0
            while(elapsed>=1 && n++<6 && run.state==End.PLAY){
                if(qa)route.play(run,pad) else input()
                run.tick(pad);elapsed--
                if(qa && run.steps%60==0)println("TRACE $frame ${run.steps} ${run.actor.position} hp=${run.hp} phase=${run.boss.phase}")
            }
            if(run.state!=End.PLAY){
                println("STATE $frame ${run.state} ${run.level} ${run.hp} ${run.steps} ${run.parries}")
                if(landing!=null && run.state in listOf(End.DEAD,End.WON))checkpoint(null)
                open(run.state.name.lowercase())
            }
        }
        if(!qa){
            mix+=((if(abs(run.x-run.boss.x)<10 && run.boss.hp>0)1f else 0f)-mix)*min(1f,delta*3)
            val gain=if(menu=="")volume else volume*.34f
            music.volume=(1-mix)*gain;drums.volume=mix*gain
        }
        scene.geometry=debug || "--geometry" in args
        scene.paint(run,if(menu=="")delta else 0f,if(qa || run.freeze>0 || menu!="")1f else elapsed.toFloat())
        ScreenUtils.clear(.02f,.03f,.06f,1f)
        view.apply(true);b.projectionMatrix=view.camera.combined;b.begin();b.color=Color.WHITE
        b.draw(scene.surface,0f,0f,1280f,720f);hud();b.color=Color.WHITE;b.end()
        stage.act(delta);stage.draw()
        if(qa){
            if(scenario=="menus"){
                capture(previews[frame++]);if(frame==previews.size)Gdx.app.exit()
                return
            }
            if(arrived){capture("after");arrived=false;open("");return}
            if(movie || detailed || frame%30==0 || frame in 44..78 || menu!=""){
                capture("n%04d".format(frame))
                println("FRAME $frame $seed $scenario ${run.tick} ${run.act} ${scene.clip} ${scene.index} ${Gdx.graphics.backBufferWidth}x${Gdx.graphics.backBufferHeight} ${scene.heroX} ${scene.heroY} ${run.age} ${run.freeze} ${run.steps} ${run.level} ${run.hp} ${run.potions} ${run.money} ${run.main} ${run.off} ${run.prize} ${run.rank} ${run.zone}")
            }
            frame++
            if(detailed && frame==170){Gdx.app.exit();return}
            if(menu!=""){
                finished++
                if(finished>=if(movie)28 else 2){
                    if(menu=="exit" && scenario!="death"){if(campaign){capture("before");choose(if(param("gift")=="reserve")1 else 0);arrived=true} else start(1)}
                    else {check((scenario=="death" && menu=="dead") || menu=="won");Gdx.app.exit()}
                }
            }
            check(frame<3400){"QA timeout"}
        }
    }
    override fun pause(){if(!qa && menu=="")open("pause")}
    override fun resize(w:Int,h:Int){view.update(w,h,true)}
    override fun dispose(){run.dispose();scene.target.dispose();stage.dispose();skin.dispose();b.dispose();resources.dispose()}
}

