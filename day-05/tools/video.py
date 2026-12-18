"""Run from the project directory after capturing --record with stdout in record.log."""
import array, wave, pathlib, sys, subprocess

def samples(name):
    with wave.open('assets/'+name+'.wav','rb') as src:
        assert (src.getframerate(),src.getnchannels(),src.getsampwidth()) == (22050,1,2)
        return array.array('h', src.readframes(src.getnframes()))

music = samples('pulse')
effects = [samples(s) for s in ('chime','leap','blast','hurt','slash','parry','iron','bell','water','tell')]
frames = pathlib.Path(sys.argv[2])
count = len(list(frames.glob('n????.png')))
assert count and all((frames/f'n{i:04}.png').is_file() for i in range(count))
log = pathlib.Path(sys.argv[1] if len(sys.argv)>1 else 'record.log')
mix = array.array('h',(round(.45*music[i%len(music)]) for i in range(count*735)))
for line in log.read_text().splitlines():
    if not line.startswith('EVENT '): continue
    _,frame,k = line.split()
    start = int(frame)*735
    for i,x in enumerate(effects[int(k)], start):
        if i >= len(mix): break
        mix[i] = max(-32768,min(32767,mix[i]+round(x*.60)))
with wave.open(str(frames/'mix.wav'),'wb') as out:
    out.setparams((1,2,22050,0,'NONE','NONE'))
    out.writeframes(mix.tobytes())
cmd='ffmpeg -v error -y -framerate 30 -i frames/n%04d.png -i frames/mix.wav -vf scale=1280:720 -c:v libx264 -preset veryfast -crf 18 -pix_fmt yuv420p -c:a aac -b:a 128k -movflags +faststart -shortest DidiCelis.mp4'.split()
subprocess.run([str(frames/v[7:]) if v.startswith('frames/') else v for v in cmd],check=True)
