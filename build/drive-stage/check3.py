import bpy as b
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
from math import radians
def tree(o,m):
 return BVHTree.FromPolygons([m@v.co for v in o.data.vertices],[p.vertices[:] for p in o.data.polygons])
shell=b.data.objects["Shell"]
body=tree(shell,shell.matrix_world)
for name in ["FrontLeft","RearLeft","FrontRight","RearRight"]:
 o=b.data.objects[name]
 for yaw in ([0,-24,24] if "Front" in name else [0]):
  for h in [.25]:
   m=Matrix.Translation(o.location+Vector((0,0,h/3.74)))@Matrix.Rotation(radians(yaw),4,"Z")
   pairs=body.overlap(tree(o,m))
   pts=[shell.data.vertices[v].co for j,i in pairs for v in shell.data.polygons[j].vertices]
   print(set(tuple(round(x,2) for x in p) for p in pts if abs(p.y)>1));print(name,yaw,h,len(pairs), 'outer',sum(abs(p.y)>.99 for p in pts), 'maxY',round(max([abs(p.y) for p in pts] or [0]),3))


