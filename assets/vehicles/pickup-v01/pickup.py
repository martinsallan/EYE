"""Blender 5.3 --background --factory-startup -P pickup.py -- final"""
import bpy as b, bmesh, sys, math
from pathlib import Path
from mathutils import Vector
from math import sin,cos,pi
D=Path(__file__).parent
final='final' in sys.argv
s=b.context.scene
assert b.app.background and not b.data.filepath and set(s.objects.keys())=={'Camera','Cube','Light'}
for o in list(s.objects): b.data.objects.remove(o,do_unlink=True)
b.context.preferences.filepaths.save_version=0
def mat(n,c,metal=0,rough=.55,alpha=1):
 m=b.data.materials.new('MAT-'+n);m.use_nodes=True
 p=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
 color=tuple((v/255)**2.2 for v in bytes.fromhex(c))
 m.diffuse_color=(*color,alpha)
 for k,v in [('Base Color',(*color,1)),('Metallic',metal),('Roughness',rough),('Alpha',alpha)]:p.inputs[k].default_value=v
 return m
red=mat('Goiaba','b44136',.24)
iron=mat('Ferro','493633',.56)
black=mat('Borracha','21212a')
dark=mat('Sombra','19151a')
rim=mat('Marfim','d7b990',.52)
glass=mat('Vidro','617483',.25,.18,.39)
silver=mat('Aluminio','c0afa1',.65,.32)
amber=mat('Ambar','fa8917',.26,.24)
ruby=mat('Rubi','b21c13',.18,.22)
seat=mat('Couro','503731')
lens=mat('Farol','ffedc5',.35,.19)
rust=mat('Oxido','83422b',.4)
body=mat('Lateral','b84134',.16)
group='Carroceria'
def obj(name,pts,faces,m,r=0,origin=None):
 mesh=b.data.meshes.new(name);mesh.from_pydata(pts,[],faces)
 bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(mesh);bm.free()
 center=Vector(origin) if origin!=None else sum((v.co for v in mesh.vertices),Vector())/len(pts)
 for v in mesh.vertices:v.co-=center
 o=b.data.objects.new('GEO-'+name,mesh);o.location=center
 key='COL-'+group
 if key not in b.data.collections:s.collection.children.link(b.data.collections.new(key))
 b.data.collections[key].objects.link(o);mesh.materials.append(m)
 if r:
  mod=o.modifiers.new('Borda','BEVEL');mod.width=r;mod.segments=3;mod.harden_normals=True
  o.modifiers.new('Normal','WEIGHTED_NORMAL')
 return o
def loft(n,rows,m,r=0):
 k=len(rows[0]);end=k*(len(rows)-1)
 f=[list(range(k)),list(range(end,end+k))]
 for j in range(0,end,k):
  for i in range(k):
   a=j+i;c=j+(i+1)%k;f.append([a,c,c+k,a+k])
 return obj(n,sum(rows,[]),f,m,r)
def panel(n,xz,y,w,m,r=0):
 return loft(n,[[(x,t,z) for x,z in xz] for t in (y-w/2,y+w/2)],m,r)
def box(n,p,d,m,r=.01):
 x,y,z=p;a,h,c=[v/2 for v in d]
 return panel(n,[(x-a,z-c),(x+a,z-c),(x+a,z+c),(x-a,z+c)],y,2*h,m,r)
def bar(n,a,c,w,m,r=.006,h=None):
 v=Vector(c)-Vector(a);o=box(n,(Vector(c)+Vector(a))/2,(w,h or w,v.length),m,r)
 o.rotation_euler=v.to_track_quat('Z','Y').to_euler();return o
def cyl(n,p,R,L,m,axis='Y',r=.006,N=32):
 x,y,z=p
 def ring(t):
  return [(x+u,y+t,z+v) if axis=='Y' else (x+t,y+u,z+v) if axis=='X' else (x+u,y+v,z+t) for u,v in [(R*cos(i*2*pi/N),R*sin(i*2*pi/N)) for i in range(N)]]
 return loft(n,[ring(-L/2),ring(L/2)],m,r)
# side drawing: 174 px per unit, ground at row 978, x origin 510
for t in [-1,1]:
 y=t*1.02
 for name,points in [
 ('Cacamba',[(-2.72,.81),(-2.68,1.64),(-2.63,1.68),(-.19,1.68),(-.19,.79),(-.85,.79),(-1,1.13),(-1.1,1.21),(-1.84,1.21),(-1.97,1.14),(-2.13,.81)]),
 ('Porta',[(-.17,.79),(-.17,1.68),(.87,1.68),(.87,.79)]),
 ('Paralama',[(.89,.79),(.89,1.68),(2.42,1.64),(2.36,1.05),(2.24,.91),(2.12,1.13),(2.01,1.21),(1.28,1.21),(1.15,1.14),(1,.79)])]:
  panel(name,points,y,.16,body,.032)
 for a,c in [(-2.68,-.19),(-.17,.87),(.89,2.37)]:
  box('Vinco',((a+c)/2,t*1.102,1.42),(c-a,.056,.074),body,.018)
 # window frame
 panel('Coluna B',[(-.17,1.65),(-.055,2.24),(.099,2.24),(.025,1.65)],t*.976,.144,red,.029)
 panel('Coluna A',[(.81,1.65),(.514,2.24),(.604,2.24),(.938,1.65)],t*.978,.137,red,.02)
 panel('Janela',[(0,1.64),(.08,2.21),(.55,2.21),(.87,1.64)],t*.968,.018,glass,.005)
 for a,c in [(-.84,-.2),(-.16,.85),(.89,.997)]:
  box('Soleira',((a+c)/2,t*1.088,.858),(c-a,.052,.079),body,.019)
box('Teto',(.261,0,2.238),(.748,2.107,.12),red,.056)
box('Piso',(-1.47,0,1.096),(2.4,1.93,.115),red,.024)
box('Tampa',(-2.65,0,1.38),(.118,1.89,.55),red,.027)
box('Fundo',(-.25,0,1.377),(.104,1.94,.584),red)
box('Cabine',(.38,0,1.016),(1.15,1.92,.43),red,.045)
box('Costas',(-.118,0,1.436),(.128,1.97,.48),red)
box('Vigia',(-.065,0,1.932),(.023,1.91,.55),glass).rotation_euler.y=.18
panel('Para-brisa',[(.853,1.65),(.892,1.65),(.58,2.22),(.54,2.22)],0,1.93,glass,.009)
panel('Capo',[(.88,1.647),(.94,1.731),(2.219,1.703),(2.458,1.652),(2.417,1.565),(.88,1.569)],0,2.134,red,.031)
box('Motor',(1.655,0,1.295),(1.49,1.55,.598),iron,.05)
box('Grade',(2.38,0,1.319),(.128,2.02,.535),dark,.03)
for x in [-2.67,2.42]:box('Para-choque',(x,0,.856),(.225,2.25,.19),rim,.032)
for x in (-1.48,1.64):
 cyl('Eixo',(x,0,.5),.076,1.95,iron)
 for t in (-1,1):
  y=.951*t
  group='Roda '+str(x)+' '+str(t)
  cyl('Pneu',(x,y,.5),.485,.36,black,r=.068,N=48)
  cyl('Aro',(x,1.13*t,.5),.274,.044,rim,r=.015)

  group='Roda '+str(x)+' '+str(t)
  def hub(R,Y,L,M):cyl('Cubo',(x,t*Y,.5),R,L,M,r=.005)
  hub(.246,1.153,.018,rust);hub(.212,1.164,.02,rim);hub(.139,1.178,.033,silver);hub(.082,1.21,.08,iron);hub(.066,1.253,.024,silver)
  for i in range(8):
   a=i*pi/4
   for R,Y,d,M in [(.179,1.177,.022,iron),(.108,1.205,.014,rust)]:
    cyl('Porca',(x+R*cos(a),Y*t,.5+R*sin(a)),d,.022,M,N=8,r=.002)
  for i in range(32):
   for j in [-1,1]:
    a=(i+j*.112)*pi/16
    q=box('Banda',(x+.473*cos(a),y+j*.092,.5+.473*sin(a)),(.055,.182,.078),black,.009)
    q.rotation_euler.y=-a
  group='Carroceria'
group='Chassi'
for t in [-1,1]:
 box('Longarina',(-.11,t*.625,.752),(5.14,.137,.189),iron,.02)
 for x in [-1.48,1.64]:
  box('Caixa',(x,t*.75,1.257),(1.245,.402,.095),dark,.055)
  box('Feixe',(x,t*.625,.614),(1.35,.095,.061),iron)
  if t==1:cyl('Diferencial',(x,0,.5),.149,.32,iron,r=.04)
box('Saia',(-2.54,0,1.004),(.294,1.98,.163),iron)
box('Saia',(2.211,0,.99),(.4,2.09,.144),red)
group='Cacamba'
for i in range(-7,8):box('Friso',(-1.414,i*.12,1.158),(2.192,.057,.021),red,.009)
for i in range(-4,5):box('Estampo',(-2.716,i*.18,1.378),(.037,.122,.39),red,.018)
box('Trinco',(-2.75,0,1.53),(.048,.286,.053),silver)
for t in [-1,1]:
 box('Ressalto',(-1.48,t*.737,1.245),(1.31,.491,.266),red,.085)
 box('Aro traseiro',(-2.721,t*1.011,1.296),(.057,.159,.456),iron,.024)
 box('Lanterna',(-2.75,t*1.011,1.296),(.059,.118,.399),ruby,.023)
 box('Re',(-2.782,t*1.011,1.206),(.016,.103,.059),lens)
group='Cabine'
box('Painel',(.745,0,1.481),(.33,1.94,.286),black,.057)
for t in [-1,1]:
 box('Banco',(.248,t*.464,1.307),(.53,.7,.16),seat,.06)
 box('Encosto',(.049,t*.464,1.58),(.16,.704,.64),seat,.071).rotation_euler.y=-.115
 box('Apoio',(.036,t*.464,1.921),(.161,.389,.211),seat,.046)
 box('Macaneta',(-.038,t*1.119,1.57),(.19,.046,.031),silver)
 bar('Borracha',(.667,t*.993,1.675),(.667,t*.993,1.981),.029,black)
 bar('Vedacao',(.852,t*.999,1.673),(.558,t*.999,2.189),.033,black)
 bar('Vedacao',(.029,t*.999,1.674),(.101,t*.999,2.207),.031,black)
 box('Base vidro',(.434,t*.994,1.685),(.84,.045,.019),black)
 bar('Limpador',(.908,t*.47,1.746),(.871,t*.47+.27,1.79),.018,black)
 bar('Palheta',(.866,t*.47-.05,1.785),(.856,t*.47+.46,1.806),.019,black)
for i in range(-2,3):
 box('Base luz',(.519,.401*i,2.301),(.162,.11,.021),iron)
 box('Luz',(.519,.401*i,2.331),(.138,.092,.058),amber,.026)
cyl('Coluna',(.584,.46,1.592),.039,.271,iron,'X')
for i in range(24):
 def point(a):return (.461,.46+.19*cos(a*pi/12),1.627+.19*sin(a*pi/12))
 bar('Volante',point(i),point(i+1),.028,black)
 if i%8==0:bar('Raio',(.461,.46,1.627),point(i),.027,iron)
group='Frente'
for i in range(7):
 box('Grelha',(2.461,0,1.083+i*.076),(.058,1.49,.032),rim,.009)
for i in range(-2,3):box('Travessa',(2.443,i*.264,1.317),(.029,.023,.48),rust)
for t in [-1,1]:
 y=.908*t
 box('Moldura',(2.424,y,1.332),(.146,.351,.45),silver,.051)
 for x,R,M in [(2.498,.153,iron),(2.517,.139,silver),(2.531,.115,lens)]:
  cyl('Farol',(x,y,1.345),R,.031,M,'X',.011)
 for i in range(-3,4):box('Prisma',(2.547,y+i*.028,1.345),(.007,.007,.204-.01*i*i),rim,.002)
 box('Seta',(2.484,y,1.037),(.066,.204,.088),amber,.018)
 box('Friso lateral',(1.977,t*1.109,1.56),(.337,.034,.061),silver)
 box('Refletor',(2.068,t*1.13,1.561),(.127,.024,.047),amber)
 y=t*.406
 bar('Montante',(2.644,y,.816),(2.771,y,1.552),.077,iron,.009)
 bar('Escora',(2.47,y*1.61,.912),(2.733,y,1.418),.044,iron)
 box('Suporte',(2.589,y,.795),(.298,.137,.054),iron)
 cyl('Milha',(2.767,y,1.692),.121,.145,black,'X',.024)
 cyl('Lente',(2.839,y,1.692),.095,.012,dark,'X')
 for z in [.868,1.535]:cyl('Rebite',(2.704 if z<1 else 2.816,y,z),.022,.03,rust,'X',.003,8)
box('Protetor',(2.767,0,1.54),(.077,1.069,.078),iron)
for t in [-1,1]:
 for i in range(3):
  box('Entrada',(.999+.062*i,t*1.103,1.548),(.03,.012,.056),iron,.004).rotation_euler.y=.34
 box('Placa',(-2.79,t*.797,.862),(.046,.298,.138),iron,.01)
 for y in [.089,-.089]:cyl('Fixador',(-2.819,t*.797+y,.862),.019,.019,silver,'X')
box('Perfil',(2.645,0,.808),(.082,.934,.061),iron)

# Tileable enamel and oxidation maps in linear RGB
import numpy as np
N=1024
rng=np.random.default_rng(422)
def noise(k):
 a=rng.normal(size=(k,k));v=np.arange(N)*k/N;i=v.astype(int);f=v-i
 q=a[:,i]*(1-f)+a[:,(i+1)%k]*f
 return q[i]*(1-f[:,None])+q[(i+1)%k]*f[:,None]
field=sum(noise(k)*w for k,w in [(6,.78),(17,.51),(42,.32),(123,.225),(374,.16),(1024,.11)])
fine=noise(223)*.048+noise(1024)*.036
for m,base,border,oxide,cut in [(red,'bb4136','d88662','643732',1.04),(body,'b4433c','d57758','583531',.71),(rim,'e3c9a4','a8542d','592d23',.48),(iron,'473938','9b5b37','542e20',1.22)]:
 def rgb(c):return np.array(list(bytes.fromhex(c)))/255
 if m==body:
  u,v=np.mgrid[:N,:N]/N
  field+=np.maximum(0,.65-u)*1.57-.22
 a=np.where((field>cut)[...,None],rgb(oxide),np.where((field>cut-.122)[...,None],rgb(border),rgb(base)))
 rgba=np.ones((N,N,4),np.float32)
 rgba[:,:,:3]=np.clip(a*(1+fine[...,None]+field[...,None]*.056),0,1)
 im=b.data.images.new(m.name,width=N,height=N);im.pixels.foreach_set(rgba.ravel());im.pack()
 nt=m.node_tree;tex=nt.nodes.new('ShaderNodeTexImage');tex.image=im;tex.location=(-520,200)
 nt.links.new(tex.outputs[0],next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED').inputs[0])
for o in list(s.objects):
 if o.active_material not in [red,body,rim,iron]:continue
 mesh=o.data;uv=mesh.uv_layers.new()
 for face in mesh.polygons:
  axis=max(range(3),key=lambda i:abs(face.normal[i]))
  for j in face.loop_indices:
   x,y,z=mesh.vertices[mesh.loops[j].vertex_index].co+o.location
   uv.data[j].uv=((y if axis==0 else x)*(.17 if o.active_material==body else .38)+.5,(y if axis==2 else z)*.47-.17)
for col in b.data.collections:
 if not col.name.startswith('COL-Roda'):continue
 tire=next(i for i in col.objects if i.name.startswith('GEO-Pneu'))
 for part in col.objects:
  if part!=tire:
   part.parent=tire;part.location-=tire.location

group='Estudio'
floor=box('Areia',(0,0,-.055),(200,200,.1),mat('Papel','eed7bb'),0)
def aim(o,target=(0,0,1.08)):o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler()
for i,(pos,power,size,col) in enumerate([((4,-4,7),830,4,(1,.84,.69)),((-4,1,5),790,4,(1,.89,.74)),((0,5,4),535,5,(.7,.81,1))]):
 l=b.data.lights.new('LGT-Softbox','AREA');l.energy=power;l.size=size;l.color=col
 o=b.data.objects.new(l.name,l);b.data.collections['COL-Estudio'].objects.link(o);o.location=pos;aim(o)
s.world=b.data.worlds.new('Atelie');s.world.color=(.46,.45,.52)
cam=b.data.cameras.new('CAM-Estudo');o=b.data.objects.new(cam.name,cam);s.collection.objects.link(o);s.camera=o
s.render.engine='CYCLES';s.cycles.samples=16 if final else 2;s.cycles.use_denoising=True
s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast'
s.render.resolution_percentage=100
def photo(name,pos,w,h,lens=58):
 o.location=pos;aim(o);cam.lens=lens
 s.render.resolution_x=w;s.render.resolution_y=h
 s.render.filepath=str(D/(name+'.png'));b.ops.render.render(write_still=True)
if not final:photo('base',(6.6,-9,3.44),760,440)

if final:
 for a in b.context.screen.areas:
  if a.type=='VIEW_3D':
   v=a.spaces.active;v.overlay.show_overlays=False;v.shading.color_type='TEXTURE'
   v.region_3d.view_location=(0,0,1.1);v.region_3d.view_distance=7.5
   v.region_3d.view_rotation=Vector((-6,9,-3)).to_track_quat('-Z','Y')
 floor.hide_set(True)
 for item in s.objects:item.select_set(item.type=='MESH' and item!=floor)
 b.ops.export_scene.gltf(filepath=str(D/'pickup.glb'),use_selection=True,export_apply=True,export_format='GLB')
 photo('frente',(7.69,-8.94,3.17),1440,864,62)
 for item in s.objects:item.select_set(False)
 b.ops.wm.save_as_mainfile(filepath=str(D/'pickup-v01.blend'),compress=True)
 photo('traseira',(-7.32,8.92,5.57),1100,690,62)
