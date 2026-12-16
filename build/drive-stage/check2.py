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
 for yaw in ([0,-22,22] if "Front" in name else [0]):
  for h in [.16,.20,.24,.26]:
   m=Matrix.Translation(o.location+Vector((0,0,h/3.74)))@Matrix.Rotation(radians(yaw),4,"Z")
   pairs=body.overlap(tree(o,m))
   pts=[shell.data.vertices[v].co for j,i in pairs for v in shell.data.polygons[j].vertices]
   print(name,yaw,h,len(pairs), 'outer',sum(abs(p.y)>.99 for p in pts), 'maxY',round(max([abs(p.y) for p in pts] or [0]),3))

