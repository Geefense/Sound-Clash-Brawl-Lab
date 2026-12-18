"""Run after extracting V33 next to V33Port. Generate only the preview media."""
from pathlib import Path
import sys, subprocess,shutil
root=Path(__file__).resolve().parent
src=root.parent/'V33'
out=root/'game/bun33'
out.mkdir(parents=True,exist_ok=True)
for n in ('ink','fused'):
 shutil.copyfile(src/f'blast/{n}.png',out/f'{n}.png')
for letter,frames,version in [('A',206,31),('B',166,32)]:
 code=(src/'render.py').read_text()
 code=code.replace("Path('build/Bun-Fi-Bun-V33", "Path('build/Bun-Fi-Bun-V33")
 code=code.replace(' G.glBlendFunc(770',' if mode in (16,32):return\n G.glBlendFunc(770')
 code=code[:code.index(" Image.frombytes")]+'''
 im=Image.frombytes("RGBA",(1280,720),out.raw).transpose(Image.Transpose.FLIP_TOP_BOTTOM).convert("RGB")
 from io import BytesIO
 import struct
 buf=BytesIO()
 im.save(buf,format="JPEG",quality=94,subsampling=0)
 packed=buf.getvalue()
 with open(sys.argv[2],"wb" if i==0 else "ab") as stream:
  stream.write(struct.pack("<I",len(packed)))
  stream.write(packed)
'''
 subprocess.run([sys.executable,'-c',code,letter,str(out/f'{letter}.bin')],cwd=src,check=True)
 subprocess.run(['ffmpeg','-y','-loglevel','error','-i',str(src/f'audio/Bun-Fi-Bun-V{version}.mp4'),'-t',str(frames/60),'-vn','-ac','1',str(out/f'{letter}.wav')],check=True)
