package night
import java.nio.file.*
import java.nio.file.StandardCopyOption.*
import java.util.zip.CRC32

// A checkpoint always represents the safe landing after the first gift.
data class Landing(val seed:Int,val coins:Int,val rank:Int,val flasks:Int,val main:Gear,val off:Gear,val spare:Gear,val floor:Int=1){
    constructor(r:Run):this(r.seed,r.money,r.rank,r.potions,r.main,r.off,r.prize,r.level)
    fun gift(choice:Int)=copy(floor=floor+1,rank=rank+if(choice==0)1 else 0,flasks=if(choice==1)3 else 2)
    fun equip(r:Run){
        require(r.level==floor && r.seed==seed)
        r.money=coins;r.rank=rank;r.potions=flasks;r.main=main;r.off=off;r.prize=spare
    }
}
class Harbour(val root:Path){
    val file=root.resolve("landing")
    val backup=root.resolve("landing.bak")
    private fun crc(s:String)=CRC32().apply{update(s.toByteArray())}.value.toString()
    private fun decode(path:Path):Landing? {
        val s=Files.readString(path)
        val body=s.substringBeforeLast('|')
        require(body.startsWith("DC3|") && crc(body)==s.substringAfterLast('|'))
        if(body=="DC3|end")return null
        val v=body.split('|');require(v.size==9)
        return Landing(v[1].toInt(),v[2].toInt(),v[3].toInt(),v[4].toInt(),Gear.valueOf(v[5]),Gear.valueOf(v[6]),Gear.valueOf(v[7]),v[8].toInt()).also {
            require(it.coins in 0..99999 && it.floor in 1..3 && it.rank in 0..10 && it.flasks in 2..3)
        }
    }
    fun read():Landing?=runCatching {
        if(!Files.exists(file))null else if(!Files.readString(file).startsWith("DC3|"))null else
            runCatching{decode(file)}.getOrElse{decode(backup)}
    }.getOrNull()
    fun write(data:Landing?):Boolean=runCatching{
        Files.createDirectories(root)
        val body=data?.run{"DC3|$seed|$coins|$rank|$flasks|$main|$off|$spare|$floor"}?:"DC3|end"
        val tmp=Files.createTempFile(root,"landing",".tmp")
        try{
            Files.writeString(tmp,body+"|"+crc(body));check(decode(tmp)==data)
            if(Files.exists(file)){
                require(Files.readString(file).startsWith("DC3|"))
                if(runCatching{decode(file)}.isSuccess)Files.copy(file,backup,REPLACE_EXISTING)
            }
            try{Files.move(tmp,file,REPLACE_EXISTING,ATOMIC_MOVE)}
            catch(_:AtomicMoveNotSupportedException){Files.move(tmp,file,REPLACE_EXISTING)}
        }finally{Files.deleteIfExists(tmp)}
    }.isSuccess
}
