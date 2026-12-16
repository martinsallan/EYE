import bpy,os,json
from mathutils import Matrix,Vector as V
sc=bpy.context.scene
sc.render.engine='CYCLES';sc.cycles.samples=3
sc.render.resolution_x=350;sc.render.resolution_y=290;sc.render.resolution_percentage=100
sc.camera.location=(38,28,12)
sc.camera.rotation_euler=(V((0,0,10))-sc.camera.location).to_track_quat('-Z','Y').to_euler()
sc.camera.data.type='ORTHO';sc.camera.data.ortho_scale=36
rig=bpy.data.objects['ARM-Escultura']
frames=json.load(open('build/pose.json'))
A=Matrix.Rotation(1.57079632679,4,'X')
for i,key in enumerate(['Wake','Pursue','Brace','Rush','Inspect','Windup','Strike','Climb' if 'Climb' in frames else 'Catch']):
 for q in rig.pose.bones:
  if q.name not in frames[key]:continue
  p=frames[key][q.name]
  D=Matrix([p[k:k+3] for k in (3,6,9)]).to_4x4()
  D.translation=V(p[:3])
  q.matrix=A@D@A.inverted()@q.bone.matrix_local
  bpy.context.view_layer.update()
 sc.render.filepath=os.path.abspath('build/anim%d.png'%i)
 bpy.ops.render.render(write_still=True)
