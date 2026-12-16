import bpy as b, bmesh, math, random, os, sys
from mathutils import Vector as V, Matrix as M, Euler
from math import *
import numpy as np
D=os.path.abspath('build/esc')+'/'
A=os.path.abspath('assets/escultura')+'/'
random.seed(7)
s=b.data.scenes.new('Escultura')
b.context.window.scene=s
col=b.data.collections.new('COL-Escultura')
s.collection.children.link(col)
def obj(name,v,f):
 m=b.data.meshes.new(name);m.from_pydata(v,[],f);m.update()
 bm=bmesh.new();bm.from_mesh(m);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(m);bm.free()
 o=b.data.objects.new('GEO-'+name,m);col.objects.link(o)
 for p in m.polygons:p.use_smooth=True
 return o
def rings(name,rows):
 n=len(rows[0]);l=(len(rows)-1)*n
 return obj(name,sum(rows,[]),[(i+j,i+(j+1)%n,i+n+(j+1)%n,i+j+n) for i in range(0,l,n) for j in range(n)]+[list(reversed(range(n))),list(range(l,l+n))])
def angles(n):return [i*2*pi/n for i in range(n)]
def tube(name,path,n=16,axis=(0,1,0),flute=0):
 rows=[];ps=[V(p[:3]) for p in path]
 for i,p in enumerate(ps):
  w=(ps[min(i+1,len(ps)-1)]-ps[max(0,i-1)]).normalized()
  u=V(axis).cross(w).normalized();v=w.cross(u)
  a=path[i][3];c=path[i][-1]
  rows.append([p+(u*(a*cos(t))+v*(c*sin(t)))*(1+flute*cos(t*5+.3*i)) for t in angles(n)])
 return rings(name,rows)
def oval(name,p,r,n=20):
 x,y,z=p;a,c,d=r
 return rings(name,[[(x+a*cos(t)*cos(q),y+c*sin(t)*cos(q),z+d*sin(q)) for t in angles(n)] for q in np.linspace(-1.52,1.52,14)])
def loft(name,data,n=32):
 return rings(name,[[(x+a*sin(t),y-c*cos(t),z) for t in angles(n)] for z,x,y,a,c in data])
loft('Busto',[(5.96,0,-.5,.16,.22),(6.27,0,-.36,.74,.75),(6.72,0,-.12,1.09,1.15),(7.27,0,0,1.27,1.31),(7.65,0,.02,1.21,1.29),(7.91,0,0,.95,1.1),(8.17,.04,-.6,.56,.62),(8.55,.08,-1.02,.49,.52),(9.12,.03,-1.32,.52,.53)])
tube('Dorso',[(0,.37,7.37,.97,.75),(0,1.22,7.51,.76,.62),(0,1.88,7.62,.61,.51),(0,2.44,7.68,.78,.64),(0,2.79,7.62,.67,.51),(0,3.02,7.57,.3,.31)],24,(0,0,1))
for k in [-1,1]:
 for rear in [0,1]:
  id=('Tras' if rear else 'Frente')+('.L' if k>0 else '.R')
  X,Y,Z=(2.38,3.53,8.62) if rear else (2.23,-1.33,8.56)
  U,W,H=(2.94,5.35,6.45) if rear else (3.49,-3.22,5.98)
  F,G=(2.44,6.04) if rear else (3.12,-4.46+.24*k)
  O=V((k*(.48 if rear else .92),2.29 if rear else -.49,7.5))
  P=V((k*X,Y,Z));Q=V((k*U,W,H));R=V((k*F,G,.89))
  def segment(a,c,widths):
   tube(id,[(*a.lerp(c,t),r,r*.92) for t,r in widths],18,(0,0,1) if a==O else (0,1,0))
  segment(O,P,[(-.12,.31),(.08,.57),(.29,.52),(.47,.44),(.76,.34),(.92,.39),(1,.36),(1.11,.16)])
  segment(P,Q,[(-.085,.12),(-.04,.33),(.025,.405),(.12,.34),(.32,.345),(.62,.273),(.87,.297),(.96,.37),(1.05,.24)])
  segment(Q,R,[(-.059,.14),(-.03,.32),(.026,.389),(.14,.31),(.32,.269),(.57,.203),(.77,.175),(.91,.228),(.99,.205),(1.05,.19)])
  loft(id,[(.13,k*F,G-.19,.43,.42),(.34,k*F,G-.14,.415,.409),(.67,k*F,G,.27,.265),(1,k*F,G,.209,.23),(1.14,k*F,G,.161,.16)])
  for j in range(-2,3):
   length=(1.12 if rear else 1.48)-.117*j*j+.055*j
   tube(id,[(k*(F+j*spread),G-length*t,z,r,r*.93) for t,spread,z,r in [(0,.118,.39,.13),(.36,.175,.297,.136),(.59,.229,.172,.093),(.69,.247,.157,.103),(.91,.29,.093,.09),(1,.305,.071,.059)]],12,(0,0,1))
def head(p):return V((-.034,-1.59,9.48))+Euler((.135,-.21,-.12)).to_matrix()@V(p)

