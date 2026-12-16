def aim(o,p,t):
 o.location=p;o.rotation_euler=(V(t)-V(p)).to_track_quat('-Z','Y').to_euler()
def link(name,d):
 o=b.data.objects.new(name,d);s.collection.objects.link(o);return o
cam=link('CAM-Aprovacao',b.data.cameras.new('CAM'))
s.camera=cam
s.world=b.data.worlds.new('Fundo');s.world.color=(.19,.17,.175)
s.render.engine='CYCLES';s.cycles.samples=5;s.cycles.max_bounces=2;s.cycles.use_denoising=True
s.render.resolution_percentage=100
for x,y,z,p,c in [(-7,-9,15,2200,(1,.83,.68)),(8,-6,9,780,(.64,.74,1)),(3,6,14,2750,(1,.92,.82))]:
 l=link('LGT-Studio',b.data.lights.new('LGT','AREA'));aim(l,(x,y,z),(0,0,6));l.data.energy=p;l.data.size=6;l.data.color=c
def matte(name,c):
 m=b.data.materials.new('MAT-'+name);m.use_nodes=True
 bs=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED');bs.inputs[0].default_value=(*c,1);bs.inputs['Roughness'].default_value=.89
 return m
floor=link('Piso',b.data.meshes.new('piso'));floor.data.from_pydata([(-200,-200,-.005),(200,-200,-.005),(200,200,-.005),(-200,200,-.005)],[],[(0,1,2,3)]);floor.data.materials.append(matte('Grafite',(.055,.049,.055)))
def shot(name,p,t,lens,w,h,ortho=0):
 aim(cam,p,t);cam.data.lens=lens;cam.data.type='ORTHO' if ortho else 'PERSP'
 if ortho:cam.data.ortho_scale=ortho
 s.render.resolution_x=w;s.render.resolution_y=h;s.render.filepath=D+name+'.png';b.ops.render.render(write_still=True)

