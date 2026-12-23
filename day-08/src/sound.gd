extends Node
var reactions:=0
var voices:Array[AudioStreamPlayer]=[]
func _ready():
	for hz in [104,810,345,154,630]:
		var data=PackedByteArray()
		var count=8200 if hz==104 else 3700
		for i in count:
			var t=float(i)/count
			var x=sin(TAU*hz*i/22050.0*(1.3-t*0.46))
			data.append(int(53*x*(1-t)*(1-t)) & 255)
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_8_BITS
		wav.mix_rate=22050
		wav.data=data
		var v=AudioStreamPlayer.new()
		add_child(v)
		v.stream=wav
		voices.append(v)

func play(index:int):
	if DisplayServer.get_name()=="headless" or OS.get_cmdline_user_args().has("capture"): return
	voices[index].play()

func health_event(_hp:int):
	reactions+=1
	play(0)
