import bpy,json,struct
from mathutils import Vector
d=open('assets/escultura/escultura-v02.glb','rb').read()
j=json.loads(d[20:20+struct.unpack_from('<I',d,12)[0]])
print([(m['name'],j['accessors'][m['primitives'][0]['indices']]['count']//3) for m in j['meshes']])
for o in bpy.context.scene.objects:
 print(o.name,o.type,tuple(round(v,2) for v in o.location),tuple(round(v,2) for v in o.dimensions))
 if o.type=='MESH' and o.dimensions.z>12 and o.location.x<0:
  for z in range(21):
   a=[o.matrix_world@v.co for v in o.data.vertices if round((o.matrix_world@v.co).z)==z]
   if a: print(z,len(a),*[round(x,2) for x in sum(a,Vector())/len(a)])
