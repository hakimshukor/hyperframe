#!/usr/bin/env python3
import argparse, html, json, os, re, wave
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
        words=scene['text'].split();em=set(scene.get('em',[]));bits=[]
        for j,w in enumerate(words):bits.append(f'<b>{html.escape(w)}</b>' if j in em else html.escape(w))
        caps.append(f'<div class="cap" id="cap{i}">'+ ' '.join(bits) +'</div>')
        beats.append({'s':s,'L':round(d+tails[i-1],3),'dur':round(d,3)})
        if not args.no_audio:audio.append(f'<audio id="vo{i}" class="clip" src="assets/vo{i}.wav" data-start="{s:.2f}" data-duration="{d:.2f}" data-has-audio="true" data-track-index="1"></audio>')
    template=open(os.path.join(HERE,'template2.tpl'),encoding='utf-8').read()
    # Keep the value curve clear of the pots and anchor its dot to the chart origin.
    template=template.replace('left:100px;top:455px;width:880px;height:420px','left:100px;top:330px;width:880px;height:420px')
    template=template.replace('#cdot{position:absolute;width:38px;height:38px','#cdot{position:absolute;left:0;top:0;width:38px;height:38px')
    template=template.replace('M40 330 C190 340 245 280 360 285 S500 315 590 210 S710 170 840 70','M40 220 C190 230 245 180 360 190 S500 210 590 130 S710 100 840 45')
    template=template.replace("{x:19,y:309,opacity:0,scale:.3},{x:819,y:49,opacity:1", "{x:21,y:201,opacity:0,scale:.3},{x:821,y:26,opacity:1")
    doc=template.replace('/*__TIMING__*/null',json.dumps({'total':total,'beats':beats},ensure_ascii=False,separators=(',',':'))).replace('<!--CAPTIONS-->',''.join(caps)).replace('<!--AUDIO-->','\n'.join(audio)).replace('data-duration="0"',f'data-duration="{total:.2f}"',1)
    out=os.path.join(HERE,'index.html');open(out,'w',encoding='utf-8').write(doc)
    print(f'wrote {out}: {total:.2f}s; voice={sum(durs):.2f}s; {n} scenes; audio={not args.no_audio}')
if __name__=='__main__':main()
