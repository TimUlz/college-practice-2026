package night
import com.badlogic.gdx.backends.lwjgl3.*

fun main(args:Array<String>) {
    val cfg=Lwjgl3ApplicationConfiguration().apply {
        setTitle("Didi Celis")
        setWindowPosition(42,55)
        if("--qa" in args) setWindowedMode(640,360) else setWindowedMode(1280,720)
        setWindowSizeLimits(640,360,-1,-1)
        useVsync("--qa" !in args)
        setForegroundFPS(if("--qa" in args) 0 else 60)
        setIdleFPS(60)
        setBackBufferConfig(8,8,8,8,16,0,0)
        if("--qa" in args) disableAudio(true)
    }
    Lwjgl3Application(Game(args),cfg)
}
