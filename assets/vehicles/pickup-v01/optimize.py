"""blender -b pickup-v01.blend --python-exit-code 1 -P optimize.py"""
import bpy as b
import numpy as np
from pathlib import Path
from math import floor
from mathutils import Vector

D = Path(__file__).parent
assert b.app.background and Path(b.data.filepath) == D / "pickup-v01.blend"
scene = b.context.scene
objects = [o for o in scene.objects if o.type == "MESH" and o.name != "GEO-Areia"]
assert len(objects) == 561
b.context.preferences.filepaths.save_version = 0
# Four repeating maps, eight texels of bleed. Solid paints share a palette strip.
pixels = np.ones((2048, 2048, 4), np.float32)
tiles, palette = {}, {}
for i, key in enumerate(["Goiaba", "Lateral", "Marfim", "Ferro"]):
    image = b.data.images["MAT-" + key]
    data = np.empty(1024*1024*4, np.float32)
    image.pixels.foreach_get(data)
    x, y = i % 2 * 1024, i // 2 * 992
    ix = np.floor(np.arange(-8, 1000)*1024/992).astype(int) % 1024
    iy = np.floor(np.arange(-8, 984)*1024/976).astype(int) % 1024
    pixels[y:y+992, x:x+1008] = data.reshape(1024, 1024, 4)[iy[:, None], ix]
    tiles[key] = (x+8, y+8)
for i, m in enumerate(list(b.data.materials)):
    if not m.name.startswith("MAT-"):
        continue
    pixels[1984:, i*96:i*96+96] = m.diffuse_color
    palette[m.name[4:]] = ((i*96+48)/2048, 2016/2048)
atlas = b.data.images.new("Enamel", 2048, 2048)
atlas.pixels.foreach_set(pixels.ravel())
atlas.pack()
paint = b.data.materials.new("OxidizedEnamel")
paint.use_nodes = True
nodes = paint.node_tree.nodes
shader = next(n for n in nodes if n.type == "BSDF_PRINCIPLED")
tex = nodes.new("ShaderNodeTexImage")
tex.image = atlas
tex.location = (-420, 200)
paint.node_tree.links.new(tex.outputs[0], shader.inputs[0])

# Split only where a triangle crosses the edge of a repeating tile.
def split(poly, axis):
    lo, hi = [], []
    for a, c in zip(poly[-1:] + poly[:-1], poly):
        if a[axis]*c[axis] < 0:
            q = a + (c-a)*(a[axis]/(a[axis]-c[axis]))
            q[axis] = 0
            lo.append(q)
            hi.append(q)
        if c[axis] <= 0:
            lo.append(c)
        if c[axis] >= 0:
            hi.append(c)
    return lo, hi

def bands(poly, axis):
    start = floor(min(v[axis] for v in poly))
    for v in poly:
        v[axis] -= start
    while max(v[axis] for v in poly) > 1:
        for v in poly:
            v[axis] -= 1
        left, poly = split(poly, axis)
        left = [v.copy() for v in left]
        for v in left:
            v[axis] += 1
        if len(left) >= 3:
            yield left
    if len(poly) >= 3:
        yield poly

groups = {}
for o in objects:
    name = o.name.split(".")[0][4:]
    # Drop the side panes for lateral access, simplify small bevels and fasteners.
    if name in ("Janela", "Prisma", "Caixa"):
        continue
    if name in ("Banco", "Encosto", "Apoio"):
        o.location.z -= .15
    if name in ("Encosto", "Apoio"):
        o.location.x -= .054
    if name == "Cabine":
        o.scale.z = .59
        o.location.z = .926
    if name == "Painel":
        o.scale.x = .52
        o.location.x = .819
    if name in ("Volante", "Coluna", "Raio"):
        o.location.x += .137
        o.location.z -= .045
    bevel = o.modifiers.get("Borda")
    if bevel:
        if bevel.width < .014 or name in ("Cubo", "Aro", "Farol", "Milha"):
            o.modifiers.clear()
        else:
            bevel.segments = 2 if name in ("Pneu", "Teto", "Capo", "Ressalto") else 1
    key = o.active_material.name[4:]
    tire = o.parent or o
    group = "Glass" if key == "Vidro" else "PickupBody"
    if tire.name.startswith("GEO-Pneu"):
        group = ("Front" if tire.location.x > 0 else "Rear") + ("Left" if tire.location.y > 0 else "Right")
    groups.setdefault(group, []).append(o)

graph = b.context.evaluated_depsgraph_get()
built = []
for group, items in groups.items():
    origin = (items[0].parent or items[0]).location.copy() if group.startswith(("Front","Rear")) else Vector()
    vertices, faces, coords, indices = [], [], [], {}
    for o in items:
        mesh = o.evaluated_get(graph).data
        key = o.active_material.name[4:]
        for tri in mesh.loop_triangles:
            poly = []
            for j in tri.loops:
                pos = o.matrix_world @ mesh.vertices[mesh.loops[j].vertex_index].co - origin
                uv = mesh.uv_layers.active.data[j].uv if key in tiles else palette[key]
                poly.append(np.array((*pos, *uv)))
            for strip in bands(poly, 3):
                for face in bands([v.copy() for v in strip], 4):
                    ids, uvs = [], []
                    for v in face:
                        p = tuple(round(a, 6) for a in v[:3])
                        if p not in indices:
                            indices[p] = len(vertices)
                            vertices.append(p)
                        if indices[p] in ids:
                            continue
                        ids.append(indices[p])
                        if key in tiles:
                            x, y = tiles[key]
                            uvs.append(((x+992*v[3])/2048, (y+976*v[4])/2048))
                        else:
                            uvs.append(tuple(v[3:]))
                    if len(ids) >= 3:
                        faces.append(ids)
                        coords.extend(uvs)
    mesh = b.data.meshes.new(group)
    mesh.from_pydata(vertices, [], faces)
    mesh.uv_layers.new().data.foreach_set("uv", np.array(coords, np.float32).ravel())
    mesh.materials.append(b.data.materials["MAT-Vidro"] if group == "Glass" else paint)
    obj = b.data.objects.new(group, mesh)
    scene.collection.objects.link(obj)
    obj.location = origin
    built.append(obj)
    print(group, len(mesh.loop_triangles), origin, flush=True)
    assert 0 < len(mesh.loop_triangles) < 20000
for o in objects:
    b.data.objects.remove(o, do_unlink=True)
for o in scene.objects:
    o.select_set(o in built)
b.ops.export_scene.gltf(filepath=str(D/"pickup-game.glb"), use_selection=True, export_format="GLB")
b.ops.wm.save_as_mainfile(filepath=str(D/"pickup-game.blend"), compress=True)
scene.render.resolution_percentage = 45
scene.cycles.samples = 3
scene.render.filepath = str(D.parents[2]/"build"/"pickup-check.png")
b.ops.render.render(write_still=True)
