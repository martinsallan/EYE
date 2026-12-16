import bpy as b, os, math, numpy as np
from mathutils import Vector as V, Matrix as M
D=os.path.abspath('build/esc')+'/'
A=os.path.abspath('assets/escultura')+'/'
b.ops.wm.open_mainfile(filepath=A+'escultura-v01.blend')
s=b.data.scenes['Escultura'];b.context.window.scene=s
col=b.data.collections['COL-Escultura']
cam=s.camera
def aim(o,p,t):
 o.location=p;o.rotation_euler=(V(t)-V(p)).to_track_quat('-Z','Y').to_euler()
def link(name,d):
 o=b.data.objects.new(name,d);s.collection.objects.link(o);return o
def shot(name,p,t,lens,w,h,ortho=0):
 aim(cam,p,t);cam.data.lens=lens;cam.data.type='ORTHO' if ortho else 'PERSP'
 if ortho:cam.data.ortho_scale=ortho
 s.render.resolution_x=w;s.render.resolution_y=h;s.render.filepath=D+name+'.png';b.ops.render.render(write_still=True)
from mathutils import Euler
from math import exp
o=b.data.objects['GEO-Rosto']
f=o.location.z/(8.85+.018)
rot=M.Rotation(math.pi,3,'Z')@Euler((.19,-.218,-.08)).to_matrix()
ctr=M.Rotation(math.pi,3,'Z')@V((-.104,-.30,.63))
def g(x,c,w):return exp(-((x-c)/w)**2)
for v in o.data.vertices:
 x,y,z=rot.transposed()@(v.co/f-ctr)
 a=abs(x)
 def ga(cx,cz,w,h):return g(a,cx,w)*g(z,cz,h)
 t=min(1,max(0,(-y-.07)/.52));t=t*t*(3-2*t)
 cut=.041*g(z,-.25,.52)+.048*ga(0,-.364,.32,.203)+.044*ga(0,-.704,.33,.138)
 cut+=.042*ga(0,.025,.092,.231)+.04*ga(0,-.15,.094,.091)+.042*ga(.26,.218,.21,.075)+.012*ga(0,-.39,.19,.056)
 cut-=.021*ga(.312,-.125,.194,.154)+.042*ga(0,-.555,.242,.09)+.019*ga(0,-.48,.177,.043)
 y+=cut*t
 x*=1-.074*g(z,-.617,.239)-.052*ga(.122,-.172,.092,.099)*t
 z+=.073*g(z,-.85,.204)+.024*ga(0,-.17,.17,.117)*t
 v.co=f*(ctr+rot@V((x,y,z)))
o.data.update()
for part in ['GEO-Rosto','GEO-Cachos','GEO-Coroa']:
 ob=b.data.objects[part]
 for v in ob.data.vertices:
  v.co=f*ctr+M.Rotation(.112,3,'X')@(v.co-f*ctr)
 ob.data.update()
headparts=[b.data.objects['GEO-'+k] for k in ('Rosto','Cachos','Coroa')]
dz=21-max((p.matrix_world@v.co).z for p in headparts for v in p.data.vertices)
print('dz',dz)
for p in headparts:
 for v in p.data.vertices:v.co.z+=dz
 p.data.update()
b.ops.wm.save_as_mainfile(filepath=A+'escultura-v02.blend',compress=True)
s.cycles.samples=10
floor=s.objects['Piso']
floor.rotation_euler.z=math.pi/2
shot('perfil-v02',(-47,2.84,18.63),(0,3.12,18.63),60,850,820,5.34)
floor.rotation_euler.z=0
shot('rosto-v02',(3.6,16.2,17.75),(0,3,18.33),83,850,820)
floor.rotation_euler.z=-math.pi/2
shot('lateral-v02',(60,4,13),(0,0,10.42),58,1020,820,29.9)
floor.rotation_euler.z=0
m=b.data.materials['MAT-Calcario']
nt=m.node_tree
nt.nodes.remove(next(n for n in nt.nodes if n.type=='BUMP'))
b.ops.object.select_all(action='DESELECT')
for o in col.objects:o.select_set(True)
b.ops.export_scene.gltf(filepath=A+'escultura-v02.glb',export_format='GLB',use_selection=True,export_animations=False,export_yup=True,export_image_format='AUTO')
import json
with open(A+'escultura-v02.glb','rb') as h:
 h.seek(12);size=int.from_bytes(h.read(4),'little');h.read(4);data=json.loads(h.read(size))
print(data['materials']);assert 'normalTexture' not in data['materials'][0]
col.hide_render=True
b.ops.import_scene.gltf(filepath=A+'escultura-v02.glb')
new=[o for o in b.context.selected_objects if o.type=='MESH']
assert len(new)==9
for o in new:
 if col in o.users_collection:s.collection.objects.link(o);col.objects.unlink(o)
vs=[o.matrix_world@v.co for o in new for v in o.data.vertices]
print('Height',min(v.z for v in vs),max(v.z for v in vs))
s.cycles.samples=5
shot('verify',(20,52,9.5),(0,0,10.1),65,560,670)

