import bpy as b, bmesh
from mathutils import Vector
obj=b.data.objects["PickupBody"]
bm=bmesh.new()
bm.from_mesh(obj.data)
todo=set(bm.verts)
while todo:
    queue=[todo.pop()]
    for v in queue:
        for e in v.link_edges:
            w=e.other_vert(v)
            if w in todo:
                todo.remove(w)
                queue.append(w)
    lo,hi=[Vector(f(t) for t in zip(*(v.co for v in queue))) for f in (min,max)]
    if hi.x>-.18 and lo.x<.89 and lo.y>.1 and hi.z>.79:
        print(len(queue),*(tuple(round(x,4) for x in p) for p in (lo,hi)))
