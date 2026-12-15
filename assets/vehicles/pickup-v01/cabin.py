"""blender -b pickup-game.blend --python-exit-code 1 -P cabin.py"""
from pathlib import Path
from math import radians
import bpy as b
import bmesh
from mathutils import Vector, Matrix

folder = Path(__file__).resolve().parent
assert b.app.background and Path(b.data.filepath) == folder / "pickup-game.blend"
scene = b.context.scene
body = b.data.objects["PickupBody"]
mesh = bmesh.new()
mesh.from_mesh(body.data)
origins = {"Shell": Vector(), "DoorL": Vector((.87, 1.10, .79)),
           "DoorR": Vector((.87, -1.10, .79)), "Steering": Vector((.598, .46, 1.582))}
# Identify whole closed islands, including UV cuts. Leave A/B pillars on the cab.
todo = set(mesh.verts)
groups = {}
pulls = []
while todo:
    queue = [todo.pop()]
    for v in queue:
        for e in v.link_edges:
            w = e.other_vert(v)
            if w in todo:
                todo.remove(w)
                queue.append(w)
    lo, hi = [Vector(f(t) for t in zip(*(v.co for v in queue))) for f in (min, max)]
    group = "Shell"
    if .583 < lo.x and hi.x < .613 and lo.y > .25 and hi.y < .67:
        group = "Steering"
    elif .585 < lo.x < .586 and .856 < hi.x < .857 and lo.y > .42:
        for v in queue:
            v.co.z += .035  # center column on the actual rim
    elif lo.x > -.171 and hi.x < .871 and min(abs(lo.y), abs(hi.y)) > .93 and lo.y*hi.y > 0:
        side = 1 if lo.y > 0 else -1
        group = "DoorL" if side == 1 else "DoorR"
        if lo.z > 1.66:
            for v in queue:
                v.co.y += side*.069  # seals clear pillars when swinging
        if lo.z > 1.55 and hi.z < 1.59:
            pulls.append((group, side, queue))
    for v in queue:
        groups[v] = group

assert len(pulls) == 2
for group, side, queue in pulls:
    geom = set(queue)
    for v in queue:
        geom.update(v.link_edges)
        geom.update(v.link_faces)
    for v in bmesh.ops.duplicate(mesh, geom=list(geom))["geom"]:
        if isinstance(v, bmesh.types.BMVert):
            v.co += Vector((.42, -side*.199, -.113))
            groups[v] = group
mesh.verts.index_update()
ids = {v.index: group for v, group in groups.items()}
built = {}
for name, origin in origins.items():
    part = mesh.copy()
    bmesh.ops.delete(part, geom=[v for v in part.verts if ids[v.index] != name], context="VERTS")
    if name != "Shell":
        assert all(e.is_manifold for e in part.edges)
    if name.startswith("Door"):
        for angle in range(0, 77, 2):
            rot = Matrix.Rotation(radians(-angle if name == "DoorL" else angle), 3, "Z")
            rear = [rot @ (v.co-origin) + origin for v in part.verts if v.co.x < 0]
            assert min(p.x for p in rear) > -.19
    part.transform(Matrix.Translation(-origin))
    data = b.data.meshes.new(name)
    part.to_mesh(data)
    part.free()
    data.materials.append(body.active_material)
    obj = b.data.objects.new(name, data)
    scene.collection.objects.link(obj)
    obj.location = origin
    built[name] = obj
    print(name, len(data.loop_triangles), tuple(obj.dimensions), flush=True)
    assert 0 < len(data.loop_triangles) < 20000
assert len(built["Steering"].data.vertices) == 27*8
mesh.free()
b.data.objects.remove(body, do_unlink=True)
for obj in scene.objects:
    obj.select_set(obj.name in built)
b.context.preferences.filepaths.save_version = 0
b.ops.export_scene.gltf(filepath=str(folder/"cabin.glb"), use_selection=True, export_format="GLB")
# Match the two native Studio rails in the editable preview, outside the GLB.
seal = b.data.materials.new("WindowSeal")
seal.use_nodes = True
seal.diffuse_color = (0.015, 0.015, 0.023, 1)
shader = next(n for n in seal.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
shader.inputs["Base Color"].default_value = seal.diffuse_color
for side, name in [(1, "DoorL"), (-1, "DoorR")]:
    b.ops.mesh.primitive_cube_add(size=1)
    rail = b.context.object
    rail.name = name + "Rail"
    rail.parent = built[name]
    rail.location = Vector((.33, side*1.068, 2.197)) - origins[name]
    rail.scale = (.486, .035, .036)
    rail.data.materials.append(seal)
b.ops.wm.save_as_mainfile(filepath=str(folder/"cabin.blend"), compress=True)
for side, name in [(1, "DoorL"), (-1, "DoorR")]:
    built[name].rotation_euler.z = radians(-side*76)
scene.render.resolution_percentage = 36
scene.cycles.samples = 3
scene.render.filepath = str(folder.parents[2]/"build"/"cabin.png")
b.ops.render.render(write_still=True)
