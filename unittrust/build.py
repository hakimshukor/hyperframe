#!/usr/bin/env python3
import argparse, html, json, os, wave
HERE=os.path.dirname(os.path.abspath(__file__))
def duration(path):
    with wave.open(path,'rb') as f:return f.getnframes()/f.getframerate()
def main():
    ap=argparse.ArgumentParser();ap.add_argument('--fake',default='');ap.add_argument('--no-audio',action='store_true');args=ap.parse_args()
    scenes=json.load(open(os.path.join(HERE,'scenes.json'),encoding='utf-8'));n=len(scenes)
    durs=[float(x) for x in args.fake.split(',')] if args.fake else [duration(os.path.join(HERE,'assets',f'vo{i}.wav')) for i in range(1,n+1)]
    if len(durs)!=n:raise SystemExit('duration count != scene count')
    tails=[float(s.get('tail',.3)) for s in scenes];total=round(sum(durs)+sum(tails),2)
    if total>=60:raise SystemExit(f'film is {total:.2f}s; must be under 60s')
    starts=[];t=0
    for d,tail in zip(durs,tails):starts.append(round(t,3));t+=d+tail
    beats=[];audio=[];caps=[]
    for i,(scene,d,s) in enumerate(zip(scenes,durs,starts),1):
        bits=[]
        for j,w in enumerate(scene['text'].split()):bits.append(f'<b>{html.escape(w)}</b>' if j in set(scene.get('em',[])) else html.escape(w))
        caps.append(f'<div class="cap" id="cap{i}">'+ ' '.join(bits) +'</div>')
        beats.append({'s':s,'L':round(d+tails[i-1],3),'dur':round(d,3)})
        if not args.no_audio:audio.append(f'<audio id="vo{i}" class="clip" src="assets/vo{i}.wav" data-start="{s:.2f}" data-duration="{d:.2f}" data-has-audio="true" data-track-index="1"></audio>')
    template=open(os.path.join(HERE,'template2.tpl'),encoding='utf-8').read();doc=template.replace('/*__TIMING__*/null',json.dumps({'total':total,'beats':beats},ensure_ascii=False,separators=(',',':'))).replace('<!--CAPTIONS-->',''.join(caps)).replace('<!--AUDIO-->','\n'.join(audio)).replace('data-duration="0"',f'data-duration="{total:.2f}"',1)
    out=os.path.join(HERE,'index.html');open(out,'w',encoding='utf-8').write(doc)
    print(f'wrote {out}: {total:.2f}s; voice={sum(durs):.2f}s; {n} scenes; audio={not args.no_audio}')
if __name__=='__main__':main()
