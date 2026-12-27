import json, os, shutil

# tools/pilot_setup.py -> <rfroot>/projects/k06/tools/pilot_setup.py
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
src = os.path.join(ROOT, "projects/k06")
dst = os.path.join(ROOT, "projects/_pilot_k06")
os.makedirs(os.path.join(dst, "scenes-src"), exist_ok=True)
os.makedirs(os.path.join(dst, "assets/audio"), exist_ok=True)
shutil.copy(os.path.join(src, "scenes-src/s01-free.html"), os.path.join(dst, "scenes-src/s01-free.html"))
shutil.copy(os.path.join(src, "assets/audio/s01.mp3"), os.path.join(dst, "assets/audio/s01.mp3"))
shutil.copy(os.path.join(src, "k06-preset.json"), os.path.join(dst, "k06-preset.json"))
am = json.load(open(os.path.join(src, "audio_meta.json")))
am["scenes"] = [s for s in am["scenes"] if s["sceneId"] == "s01"]
json.dump(am, open(os.path.join(dst, "audio_meta.json"), "w"), ensure_ascii=False, indent=2)
sp = json.load(open(os.path.join(src, "scene_specs.json")))
sp["projectId"] = "k06-pilot-s01"
sp["scenes"] = [s for s in sp["scenes"] if s["sceneId"] == "s01"]
sp["transitions"] = []
json.dump(sp, open(os.path.join(dst, "scene_specs.json"), "w"), ensure_ascii=False, indent=2)
print("pilot ready", dst)
