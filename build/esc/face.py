def g(x,c,w):return exp(-((x-c)/w)**2)
def face(x,z):
 a=abs(x);out=0
 def f(cx,cz,w,h):return g(a,cx,w)*g(z,cz,h)
 out+=.075*f(.365,-.123,.22,.19)+.045*f(.17,-.37,.25,.18)+.095*f(0,-.715,.22,.115)
 out-=.098*f(.284,.083,.236,.143)
 out+=.071*f(.26,.255-.23*(a-.24),.238,.078)
 out+=.164*f(0,.003,.09,.317)+.159*f(0,-.158,.109,.092)+.088*f(.124,-.194,.058,.057)
 out-=.074*f(.098,-.213,.032,.023)+.027*f(.171,-.2,.021,.054)
 out+=.035*f(0,-.235,.036,.054)+.019*f(.046,-.305,.024,.059)
 u=(a-.282)/.192;h=max(0,1-u*u);line=.061+.025*u
 if abs(u)<1.2:
  top=line+.094*h;low=line-.056*h
  out+=(.09+.033*h)*g(u,0,1.03)*g(z,line,.111)
  out+=h**.46*(.045*g(z,top,.024)+.023*g(z,low,.019)-.023*g(z,top+.047,.016)-.016*g(z,top-.021,.01))
  out-=.011*g(hypot(a-.28,z-.085),.069,.007)*g(z,.09,.065)
 line=-.426+.043*(a/.298)**2+.014*g(a,.078,.052)
 out+=g(a,0,.224)*(.089*g(z,line+.036,.042)+.094*g(z,line-.051,.05)-.049*g(z,line,.011))
 out-=.036*f(.26,-.391,.036,.037)+.028*f(0,-.56,.163,.043)
 return out
profile=[(-.87,.045,-.29,.075),(-.827,.187,-.247,.236),(-.746,.315,-.193,.37),(-.58,.481,-.093,.529),(-.376,.578,-.025,.67),(-.12,.66,0,.718),(.075,.673,.04,.752),(.35,.685,.046,.78),(.58,.638,.048,.734),(.79,.488,.057,.581),(.93,.284,.083,.36),(.99,.038,.09,.05)]
rows=[]
for z in np.r_[np.linspace(-.87,-.6,14,endpoint=False),np.linspace(-.6,.32,137,endpoint=False),np.linspace(.32,.99,23)]:
 a,y,c=[np.interp(z,*[np.array(profile)[:,i] for i in [0,j]]) for j in (1,2,3)]
 row=[]
 for t in np.r_[np.linspace(-1.31,1.31,146,endpoint=False),np.linspace(1.31,2*pi-1.31,46,endpoint=False)]:
  x=a*sin(t);d=y-c*cos(t)
  if cos(t)>0:d-=face(x,z)*min(1,cos(t)*3)
  row.append(head((x,d,z)))
 rows.append(row)
rings('Rosto',rows)
def lock(name,ps,n=14,axis=(0,1,0),f=0):
 o=tube(name,ps,n,axis,f)
 for v in o.data.vertices:v.co=head(v.co)
for k in [-1,1]:
 for j in range(6):
  path=[]
  for i in range(31):
   t=i/30;q=.072+1.41*t+.083*sin(11*t+j);a=.605+j*.458+(.59-.068*j)*t+.076*sin(12*t+.9*j)+.095*k
   r=.895+.042*sin(18*t+j)+.04*cos(7*t+j)
   x=k*r*sin(a)*sin(q);y=.07-r*cos(a)*sin(q)
   z=1.006*cos(q)-(.68+.233*sin(j*.91))*t**2+.043*sin(16*t+j)
   w=(.053+.144*sin(t*pi)**.64)*(1-.8*t**9)
   path.append((x,y,z,w,w*.77))
  lock('Cabelo',path,22,(sin(k*a),-cos(a),.07),.14)
 for j in range(3):
  path=[]
  for i in range(27):
   t=i/26;a=t*1.76+.025;r=.78+.07*j
   w=.039+.106*sin(t*pi)**.68
   path.append((k*(r*sin(a)+.034*sin(t*16+j)),-.49+.226*j+.326*t-.048*cos(11*t),.808+.06*j-1.28*t**1.8+.058*sin(t*16+j+k),w,w*.91))
  lock('Ondas',path,24,(0,1,0),.14)
 for x,y,z in [(.644,-.037,-.12)]:
  o=oval('Orelha',(x*k,y,z),(.11,.128,.237))
  for v in o.data.vertices:v.co=head(v.co)
o=oval('Nuca',(0,.179,.084),(.779,.796,.889))
for v in o.data.vertices:v.co=head(v.co)

