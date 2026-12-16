import bpy,math,json,struct,os
from mathutils import Vector as V
sc=bpy.context.scene
objects=[o for o in sc.objects if o.name.startswith('GEO-')]
assert len(objects)==9
path=os.path.abspath('assets/escultura/escultura-v03')
arm=bpy.data.armatures.new('ARM-Escultura')
rig=bpy.data.objects.new(arm.name,arm)
sc.collection.objects.link(rig)
bpy.ops.object.select_all(action='DESELECT')
rig.select_set(True)
bpy.context.view_layer.objects.active=rig
bpy.ops.object.mode_set(mode='EDIT')
def bone(name,a,b,parent=None):
 q=arm.edit_bones.new(name)
 q.head=a;q.tail=b
 if parent:q.parent=arm.edit_bones[parent]
bone('Origin',(0,0,0),(0,0,1))
bone('Pelvis',(0,-4.49,14.74),(0,-1,14.5),'Origin')
bone('Chest',(0,-1,14.5),(0,1.4,15),'Pelvis')
bone('Neck',(0,1.4,15),(-.14,2.53,17.39),'Chest')
bone('Face',(-.14,2.53,17.39),(-.14,2.8,20),'Neck')
chains={}
for o in objects:
 if '.' not in o.name:continue
 f='Frente' in o.name;s=1 if o.location.x>0 else -1
 n=('F' if f else 'B')+o.name[-1]
 points=[o.location.copy(),V((4.4*s,2.54,16.42) if f else (4.6*s,-6.36,16.78)),V((6.85*s,6.2,12) if f else (5.56*s,-10.73,13)),V((6.08*s,9.55 if s>0 else 8.62,1.04) if f else (4.64*s,-12.42,1.05))]
 points.append(points[-1]+V((0,2.6 if f else 1.9,-.7)))
 parent='Chest' if f else 'Pelvis'
 for i in range(4):
  bone(n+str(i),points[i],points[i+1],parent)
  parent=n+str(i)
 chains[o.name]=n,points
bpy.ops.object.mode_set(mode='OBJECT')
def smooth(x):
 x=max(0,min(1,x));return x*x*(3-2*x)
for o in objects:
 o.select_set(True)
 world=o.matrix_world.copy()
 o.parent=rig;o.matrix_world=world
 m=o.modifiers.new('Stone','ARMATURE');m.object=rig
 def setweight(name,w):
  if w>0:(o.vertex_groups.get(name) or o.vertex_groups.new(name=name)).add([v.index],w,'REPLACE')
 for v in o.data.vertices:
  p=world@v.co
  if o.name in chains:
   n,ps=chains[o.name]
   t=0
   for j in range(1,4):
    axis=((ps[j]-ps[j-1]).normalized()+(ps[j+1]-ps[j]).normalized()).normalized()
    x=(p-ps[j]).dot(axis)
    if j==3:x=max(x,1.1-p.z)
    if j<3 and p.z<9:x=5
    if j==3 and p.z>2:x=-5
    if j==1 and p.z<14 and abs(p.x)>5:x=5
    if x>-.9:t=j-1+smooth(.5+x/1.8)
   i=int(t)
   setweight(n+str(i),1-(t-i));setweight(n+str(i+1),t-i)
  elif o.name in ('GEO-Torso','GEO-Drapeado'):
   neck=smooth((p.z-15)/2)*smooth((p.y-.5)/1.6) if o.name=='GEO-Torso' else 0
   chest=smooth((p.y+3)/3.4)
   setweight('Pelvis',(1-chest)*(1-neck));setweight('Chest',chest*(1-neck));setweight('Neck',neck)
  else:setweight('Face',1)
  assert abs(sum(g.weight for g in v.groups)-1)<1e-5
 print(o.name,len(o.data.vertices),len(o.data.uv_layers),min((world@v.co).z for v in o.data.vertices),max((world@v.co).z for v in o.data.vertices))
bpy.ops.wm.save_as_mainfile(filepath=path+'.blend')
bpy.ops.export_scene.gltf(filepath=path+'.glb',use_selection=True,export_animations=False,export_skins=True,export_yup=True,export_image_format='AUTO')
d=open(path+'.glb','rb').read()
j=json.loads(d[20:20+struct.unpack_from('<I',d,12)[0]])
print('VERIFY',len(d),len(j['skins']),len(j['skins'][0]['joints']),len(j['images']),[(m['name'],j['accessors'][m['primitives'][0]['indices']]['count']//3) for m in j['meshes']])
assert all('WEIGHTS_0' in m['primitives'][0]['attributes'] for m in j['meshes'])
sc.render.engine='CYCLES';sc.cycles.samples=3
sc.render.resolution_x=440;sc.render.resolution_y=360;sc.render.resolution_percentage=100
sc.camera.location=(38,32,13)
sc.camera.rotation_euler=(V((0,0,10))-sc.camera.location).to_track_quat('-Z','Y').to_euler()
sc.camera.data.type='ORTHO';sc.camera.data.ortho_scale=34
for k in range(3):
 for n,axis,a in [('FR1','X',.31),('FR2','X',-.42),('Face','Z',.28),('Chest','X',-.08),('BL1','X',-.19)]:
  q=rig.pose.bones[n];q.rotation_mode='XYZ';q.rotation_euler['XYZ'.index(axis)]=a*k
 sc.render.filepath=os.path.abspath('build/pose%d.png'%k)
 bpy.ops.render.render(write_still=True)
