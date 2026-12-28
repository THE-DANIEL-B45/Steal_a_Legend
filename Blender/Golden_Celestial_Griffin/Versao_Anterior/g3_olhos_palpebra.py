import bpy, bmesh, math, numpy as np
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
# OPT (True removes faces nobody can see) comes from the caller
for o in list(bpy.data.objects): bpy.data.objects.remove(o,do_unlink=True)
for c in list(bpy.data.collections): bpy.data.collections.remove(c)
for s in list(bpy.data.scenes):
    if len(bpy.data.scenes)>1 and s.name!="Griffin": bpy.data.scenes.remove(s)
scene=bpy.data.scenes[0]; scene.name="Griffin"
for blk in(bpy.data.meshes,bpy.data.materials,bpy.data.cameras,bpy.data.lights,bpy.data.curves,bpy.data.worlds,bpy.data.images):
    for b in list(blk):
        if b.name not in("Render Result","Viewer Node"): blk.remove(b)
def coll(n,p): c=bpy.data.collections.new(n); p.children.link(c); return c
ROOT=coll("Golden_Celestial_Griffin_Root",scene.collection); MODEL=coll("Griffin_Model",ROOT)
PARTS=["Body","Neck","Head","Front_Eagle_Legs","Hind_Lion_Legs","Wings","Tail"]
C={n:coll(n,MODEL) for n in PARTS}; C.update({n:coll(n,ROOT) for n in("Materials","Cameras","Lighting")})
srgb=lambda h:[int(h[i:i+2],16)/255 for i in(0,2,4)]
def lin(h): return [x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in srgb(h)]+[1]
PAL=dict(Ivory=("F3EAD5",.66),White=("FCF7EA",.6),Cream=("E4D6BA",.7),Gold=("EDB93C",.42),Deep_Gold=("C28E26",.45),Beak=("F0B832",.4),Beak_Shade=("D69A24",.45),Leg=("EDB534",.48),Leg_Shade=("C88F24",.55),
  Talon=("96702A",.45),Claw=("8A6428",.5),Eye=("F2AE1F",.3),Eye_Ring=("7A4A12",.45),Pupil=("2A1608",.3),Lash=("2E1F14",.6),Spark=("FFFFFF",.3))
KEYS=list(PAL); UV={k:((i%8+.5)/8,(i//8+.5)/8) for i,k in enumerate(KEYS)}
def image(n,f,data):
    p=np.ones((128,128,4),dtype=np.float32)
    for i,k in enumerate(KEYS): x,y=i%8,i//8; p[y*16:y*16+16,x*16:x*16+16,:3]=f(PAL[k])
    m=bpy.data.images.new(n,128,128); m.colorspace_settings.name="Non-Color" if data else "sRGB"; m.pixels.foreach_set(p.ravel()); m.pack(); return m
IMC,IMR=image("Griffin_Palette",lambda v:srgb(v[0]),False),image("Griffin_Roughness",lambda v:[v[1]]*3,True)
GLOW={"Gold","Deep_Gold","Beak","Beak_Shade","Leg","Eye","Spark"}
IMM=bpy.data.images.new("Griffin_Glow",128,128); IMM.colorspace_settings.name="Non-Color"
_p=np.zeros((128,128,4),dtype=np.float32); _p[...,:3]=1
for i,k in enumerate(KEYS):
    x,y=i%8,i//8; _p[y*16:y*16+16,x*16:x*16+16,3]=1.0 if k in GLOW else 0.0
IMM.pixels.foreach_set(_p.ravel()); IMM.pack()
MT=bpy.data.materials.new("M_Griffin"); MT.use_nodes=True; nt=MT.node_tree; bs=next(x for x in nt.nodes if x.type=='BSDF_PRINCIPLED'); bs.inputs["Specular IOR Level"].default_value=.3; bs.inputs["Emission Color"].default_value=[c*.6 for c in lin("E9B93F")[:3]]+[1]; bs.inputs["Emission Strength"].default_value=1.0
_tm=nt.nodes.new("ShaderNodeTexImage"); _tm.image=IMM; _tm.interpolation='Closest'; nt.links.new(_tm.outputs["Alpha"],bs.inputs["Emission Strength"])
for im,k in((IMC,"Base Color"),(IMR,"Roughness")): t=nt.nodes.new("ShaderNodeTexImage"); t.image=im; t.interpolation='Closest'; nt.links.new(t.outputs[0],bs.inputs[k])
MT.use_backface_culling=True
# ---------- geometry ----------
class Acc:
    """triangle soup; every corner carries its normal so bevels read as soft edges"""
    def __init__(s): s.v=[];s.f=[];s.m=[];s.n=[]
    def add(s,vs,fs,ms,bevel=0):
        ms=ms if isinstance(ms,list) else [ms]*len(fs); bm=bmesh.new(); L=bm.faces.layers.int.new("c"); O=bm.faces.layers.int.new("o")
        b=[bm.verts.new(V((v[0],v[1],max(0,v[2])))) for v in vs]
        for f,m in zip(fs,ms):
            try: q=bm.faces.new([b[i] for i in f]); q[L]=KEYS.index(m); q[O]=1
            except ValueError: pass
        bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5)
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
        if bm.calc_volume(signed=True)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces[:])
        if bevel:
            bm.normal_update(); E=[e for e in bm.edges if len(e.link_faces)==2 and e.calc_face_angle(0)>math.radians(18)]
            r=bmesh.ops.bevel(bm,geom=E,offset=bevel,segments=1,affect='EDGES',clamp_overlap=True,profile=.5)
            for q in r['faces']: q[O]=0
        bm.normal_update()
        VN={v:sum((q.normal*q.calc_area() for q in v.link_faces if q[O]),V()) for v in bm.verts}
        bmesh.ops.triangulate(bm,faces=bm.faces); bm.normal_update(); bm.verts.index_update(); n=len(s.v); s.v+=[x.co.copy() for x in bm.verts]
        for q in bm.faces:
            if q.calc_area()<1e-7: continue
            s.f.append(tuple(x.index+n for x in q.verts)); s.m.append(KEYS[q[L]])
            s.n.append([(VN[x].normalized() if bevel and VN[x].length>1e-9 else q.normal.copy()) for x in q.verts])
        bm.free()
DIRS=[]; ga=math.pi*(3-math.sqrt(5))
for i in range(260): z=1-2*(i+.5)/260; r=math.sqrt(1-z*z); DIRS.append(V((r*math.cos(ga*i),r*math.sin(ga*i),z)))
root=bpy.data.objects.new("Golden_Celestial_Griffin",None); root.empty_display_size=.5; MODEL.objects.link(root); ORG={}
def emit(name,col,a,origin,parent=None):
    vs,fs,ms,ns=a.v,a.f,a.m,a.n
    if OPT:
        T=BVHTree.FromPolygons(vs,fs); keep=[]
        for i,f in enumerate(fs):
            p,q,r=(vs[x] for x in f); n=(q-p).cross(r-p)
            if n.length<1e-9: continue
            n.normalize(); m=(p+q+r)/3; pts=[m]+[m.lerp(x,.92) for x in(p,q,r)]+[m.lerp((x+y)/2,.92) for x,y in((p,q),(q,r),(r,p))]
            if any(d.dot(n)>.02 and T.ray_cast(x+n*.0015,d,30)[0] is None for x in pts for d in DIRS): keep.append(i)
        fs=[fs[i] for i in keep]; ms=[ms[i] for i in keep]; ns=[ns[i] for i in keep]
    ids=sorted({x for f in fs for x in f}); mp={x:k for k,x in enumerate(ids)}; o0=V(origin); me=bpy.data.meshes.new(name); me.from_pydata([vs[x]-o0 for x in ids],[],[tuple(mp[x] for x in f) for f in fs]); l=me.uv_layers.new(name="UVMap")
    ln=[]
    for p,m,n in zip(me.polygons,ms,ns):
        p.use_smooth=True; ln+=n
        for k in p.loop_indices: l.data[k].uv=UV[m]
    me.normals_split_custom_set([tuple(n) for n in ln]); me.materials.append(MT); o=bpy.data.objects.new(name,me); C[col].objects.link(o); ORG[name]=o0; o.parent=bpy.data.objects[parent] if parent else root; o.location=o0-(ORG[parent] if parent else V()); return o
K=.52
OCT=[(-K,1),(K,1),(1,K),(1,-K),(K,-1),(-K,-1),(-1,-K),(-1,K)]
def loft(a,secs,col,bevel=.035,axis=None):
    """secs: (centre, half width x, half depth). Chamfered box tube along the centres"""
    P=[V(s[0]) for s in secs]; vs=[]; n=8
    for i,(p,rx,ry) in enumerate(secs):
        T=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized() if axis is None else V(axis)
        X=V((1,0,0)); X=(X-T*X.dot(T)).normalized(); Y=X.cross(T).normalized()
        vs+=[V(p)+X*rx*u+Y*ry*w for u,w in OCT]
    g=col if callable(col) else (lambda i,j:col); fs=[];ms=[]
    for i in range(len(secs)-1):
        for j in range(n): k=(j+1)%n; fs.append((i*n+j,i*n+k,(i+1)*n+k,(i+1)*n+j)); ms.append(g(i,j))
    fs+=[tuple(range(n))[::-1],tuple(range(len(vs)-n,len(vs)))]; ms+=[g(0,0),g(len(secs)-2,0)]; a.add(vs,fs,ms,bevel)
def solid(a,layers,col,bevel=0):
    """layers: point loops of equal length, stacked"""
    n=len(layers[0]); vs=[p for L in layers for p in L]; fs=[]
    for i in range(len(layers)-1):
        for j in range(n): k=(j+1)%n; fs.append((i*n+j,i*n+k,(i+1)*n+k,(i+1)*n+j))
    fs+=[tuple(range(n))[::-1],tuple(range(len(vs)-n,len(vs)))]; a.add(vs,fs,col,bevel)
def feather(a,base,tip,n,w,t,col,gold=None,cut=.55,chev=.14,pt=.26):
    """broad flat feather with a bevelled rim and a V shaped colour change"""
    base,tip,n=V(base),V(tip),V(n); d=tip-base; L=d.length; d/=L; n=(n-d*n.dot(d)).normalized(); s=d.cross(n)
    R=[(.60,0.0),(1.0,.42),(.90,1-pt),(0.0,1.0)]
    def at(v):
        for (u0,v0),(u1,v1) in zip(R,R[1:]):
            if v0<=v<=v1: return u0+(u1-u0)*(v-v0)/max(1e-9,v1-v0)
        return 0
    def build(poly,c):
        P=lambda u,v,h:base+s*u*w+d*v*L+n*h
        solid(a,[[P(u,v,0) for u,v in poly],[P(u,v,t*.55) for u,v in poly],[P(u*.78,.05+v*.91,t) for u,v in poly]],c)
    left=lambda p:[(-u,v) for u,v in p]
    if not gold: build(R+left(R[:-1])[::-1],col); return
    cut=min(cut,.9); u=at(cut); low=[p for p in R if p[1]<cut-.02]; high=[p for p in R if p[1]>cut+.02]; m=(0,min(cut+chev,.95))
    build(low+[(u,cut),m,(-u,cut)]+left(low)[::-1],col)
    build([m,(u,cut)]+high+left(high[:-1])[::-1]+[(-u,cut)],gold)
def prism(a,A,B,col,bevel=0): solid(a,[list(map(V,A)),list(map(V,B))],col,bevel)
def claw(a,p,d,L,r,col="Talon"):
    p,d=V(p),V(d).normalized(); e=V((0,0,-1)); e=(e-d*e.dot(d)).normalized(); g=d.cross(e)
    ring=lambda c,k:[c+e*r*k,c+g*r*k,c-e*r*k,c-g*r*k]
    pts=[p-d*.05,p+d*L*.55+e*L*.10,p+d*L*.92+e*L*.42]
    vs=ring(pts[0],1)+ring(pts[1],.82)+ring(pts[2],.45)+[p+d*L*.98+e*L*.82]
    fs=[(i*4+j,i*4+(j+1)%4,(i+1)*4+(j+1)%4,(i+1)*4+j) for i in range(2) for j in range(4)]+[(8+j,8+(j+1)%4,12) for j in range(4)]+[(3,2,1,0)]
    a.add(vs,fs,col)

# ---------- torso ----------
TS=[(-1.60,2.50,1.95,.40),(-1.38,2.85,1.58,.70),(-.85,3.02,1.40,.80),(-.30,2.98,1.42,.76),(.25,2.72,1.56,.62),(.85,2.72,1.58,.66),(1.38,2.72,1.52,.68),(1.78,2.45,1.72,.42)]
a=Acc(); loft(a,[((0,y,(t+b)/2),w,(t-b)/2) for y,t,b,w in TS],lambda i,j:"Cream" if i in(3,) and j in(3,4,5) else "Ivory",.05,axis=(0,1,0))
# chest plate
O=[(-.46,2.55),(.46,2.55),(.56,2.05),(.46,1.68),(.20,1.46),(-.20,1.46),(-.46,1.68),(-.56,2.05)]
solid(a,[[V((x,-1.20,z)) for x,z in O],[V((x,-1.50,z)) for x,z in O],[V((x*.72,-1.62,2.0+(z-2.0)*.8)) for x,z in O]],"White",.025)
TB=(list(a.v),list(a.f)); emit("Main_Body","Body",a,(0,.4,2.1))

# ---------- neck and collar ----------
NS=[(2.0,-.80,.50,.66),(2.45,-.86,.70,.76),(2.95,-.86,.69,.68),(3.45,-.88,.59,.55),(3.95,-.92,.50,.48)]
def nk(z):
    z=max(NS[0][0],min(NS[-1][0],z)); i=max(k for k in range(len(NS)-1) if NS[k][0]<=z); p,q=NS[i],NS[i+1]; t=(z-p[0])/(q[0]-p[0]); return [x+(y-x)*t for x,y in zip(p,q)]
a=Acc(); loft(a,[((0,y,z),rx,ry) for z,y,rx,ry in NS],"Ivory",.04,axis=(0,0,1))
U=BVHTree.FromPolygons(TB[0]+a.v,TB[1]+[tuple(i+len(TB[0]) for i in q) for q in a.f])
def outer(t,z):
    o=V((math.sin(t),-math.cos(t),0)); c=V((0,nk(z)[1],z)); p=U.ray_cast(c+o*5,-o)[0]
    if p is None: _,y,rx,ry=nk(z); p=V((rx*math.sin(t),y-ry*math.cos(t),z))
    return p,o
def by(a_,front,side,back): return front+(side-front)*a_/90 if a_<=90 else side+(back-side)*(a_-90)/90
#   tip z front, side, back | length, count, offset, colour, gold, lift
TIER=[(2.00,2.66,3.04,.82,9,0,"Ivory","Gold",.17),(2.38,2.96,3.36,.76,9,.5,"White","Gold",.19),(2.78,3.25,3.70,.70,9,0,"Ivory",None,.19),(3.14,3.55,4.02,.64,9,.5,"White",None,.19),(3.48,3.84,4.28,.56,11,0,"Ivory",None,.17)]
def pt(a_,z,r):
    _,y,rx,ry=nk(z); return V(((rx+r)*math.sin(a_),y-(ry+r)*math.cos(a_),z))
for k,(f,sd_,bk,L,cnt,off,col,gold,lift) in enumerate(TIER):
    for q in range(cnt):
        t=2*math.pi*(q+off)/cnt; t=(t+math.pi)%(2*math.pi)-math.pi; an=abs(math.degrees(t))
        if k==4 and an<128: continue            # the face is there
        if k==3 and an<72: continue
        h=math.pi/cnt; point=.24; gh=.30 if k==0 else .18
        grid=[]
        for c,(da,dz,ridge) in enumerate(((-h,point,0.0),(0,0,.055),(h,point,0.0))):
            a_=t+da; z0=by(min(180,abs(math.degrees((a_+math.pi)%(2*math.pi)-math.pi))),f,sd_,bk)+dz
            rows=[]
            for z in(z0,z0+gh,by(min(180,abs(math.degrees((a_+math.pi)%(2*math.pi)-math.pi))),f,sd_,bk)+L):
                ztip=by(min(180,abs(math.degrees((a_+math.pi)%(2*math.pi)-math.pi))),f,sd_,bk); fr=max(0,min(1,(z-ztip)/L))
                rows.append((a_,z,(lift+ridge)*(1-fr)+ridge*.3*fr+.015))
            grid.append(rows)
        vs=[pt(a_,z,r) for col_ in grid for a_,z,r in col_]+[pt(a_,z,r-.085) for col_ in grid for a_,z,r in col_]
        O=lambda c,r:c*3+r; I=lambda c,r:9+c*3+r; fs=[];ms=[]
        for c in(0,1):
            for r in(0,1):
                m=gold if (gold and r==0) else col
                fs+=[(O(c,r),O(c+1,r),O(c+1,r+1),O(c,r+1)),(I(c,r),I(c,r+1),I(c+1,r+1),I(c+1,r))]; ms+=[m,m]
            fs+=[(O(c,0),I(c,0),I(c+1,0),O(c+1,0)),(O(c,2),O(c+1,2),I(c+1,2),I(c,2))]; ms+=[gold or col,col]
        for r in(0,1):
            m=gold if (gold and r==0) else col
            fs+=[(O(0,r),O(0,r+1),I(0,r+1),I(0,r)),(O(2,r),I(2,r),I(2,r+1),O(2,r+1))]; ms+=[m,m]
        a.add(vs,fs,ms)
emit("Eagle_Neck","Neck",a,(0,-.60,2.55),"Main_Body")

# ---------- head ----------
a=Acc()
HS=[(-1.97,4.16,3.58,.36),(-1.76,4.46,3.46,.58),(-1.38,4.66,3.34,.65),(-.98,4.64,3.30,.62),(-.60,4.34,3.38,.46)]
loft(a,[((0,y,(t+b)/2),w,(t-b)/2) for y,t,b,w in HS],"White",.06,axis=(0,1,0))
SK=BVHTree.FromPolygons(a.v,a.f)
for s in(1,-1):
    def F(p,q,w,col="White",n=None,gold=None,cut=.5,t=.09,pt=.58): feather(a,(p[0]*s,p[1],p[2]),(q[0]*s,q[1],q[2]),n or (s,-.35,.1),w,t,col,gold,cut,.14,pt)
    # cheek points, behind the face
    F((.55,-1.36,4.14),(.90,-.78,4.24),.15,"White"); F((.58,-1.42,3.92),(.99,-.86,3.84),.17,"Ivory")
    F((.57,-1.42,3.70),(.95,-.88,3.46),.17,"White"); F((.50,-1.52,3.52),(.76,-1.14,3.12),.16,"Ivory")
    F((.56,-1.05,4.02),(.84,-.50,3.94),.17,"White"); F((.54,-1.05,3.70),(.80,-.55,3.44),.17,"Ivory")
    # golden ear tufts
    F((.40,-1.25,4.28),(.86,-.48,5.12),.21,"Gold",(s*.55,-1,.1),t=.12,pt=.5)
    F((.50,-1.12,4.26),(1.02,-.32,4.76),.17,"Gold",(s*.6,-1,.1),t=.11,pt=.5)
    F((.54,-1.02,4.18),(1.00,-.38,4.40),.15,"Deep_Gold",(s*.7,-1,.1),t=.10,pt=.5)
    F((.40,-1.35,4.38),(.66,-.92,4.62),.15,"White",(s*.5,-1,.3))
# crown: a few short points
for x,y,z,tx,ty,tz,w in((0,-1.28,4.58,0,-.80,4.90,.17),(.27,-1.22,4.55,.38,-.78,4.82,.15),(-.27,-1.22,4.55,-.38,-.78,4.82,.15)):
    feather(a,(x,y,z),(tx,ty,tz),(x*.4,-.6,1),w,.10,"White",pt=.6)
# beak
def beak(S,col,bev=.022,apex=None,line=None):
    L=[]
    for y,top,mid,bot,w in S:
        side=[(w*.55,top-(top-mid)*.28),(w,mid),(w*.76,mid+(bot-mid)*.82),(w*.72,bot)]
        L.append([V((x,y,z)) for x,z in [(0,top)]+side+[(0,bot-.01)]+[(-x,z) for x,z in side[::-1]]])
    n=len(L[0])
    if apex: L.append([V(apex)]*n)
    ms=[line if line and j in(3,6) else col for i in range(len(L)-1) for j in range(n)]+[col,col]
    solid(a,L,ms,bev)
beak([(-1.66,4.10,3.83,3.58,.40),(-1.86,4.11,3.82,3.58,.385)],"Beak_Shade")
beak([(-1.82,4.08,3.80,3.56,.37),(-2.02,4.04,3.77,3.56,.31),(-2.20,3.92,3.69,3.54,.23),(-2.34,3.73,3.58,3.48,.15),(-2.40,3.56,3.49,3.42,.09)],"Beak",0,(0,-2.43,3.27),"Eye_Ring")
for s in(1,-1):
    prism(a,[V((s*x,y,z)) for x,y,z in((.14,-2.02,3.94),(.18,-1.96,3.91),(.19,-2.08,3.83))],[V((s*x,y,z)) for x,y,z in((.197,-2.025,3.945),(.243,-1.965,3.915),(.252,-2.085,3.835))],"Eye_Ring")
# eyes and brows
for s in(1,-1):
    p=SK.ray_cast(V((.415*s,-8,3.99)),V((0,1,0)))[0]; n=V((.50*s,-1,0)).normalized(); sx=V((0,0,1)).cross(n).normalized(); sx=sx if sx.x*s>0 else -sx; up=V((0,0,1)); p=p+n*.035
    ov=lambda rx,ry,cx=0,cy=0,k=12:[(cx+rx*math.cos(2*math.pi*(i+.5)/k),cy+ry*math.sin(2*math.pi*(i+.5)/k)) for i in range(k)]
    def plate(pts,h0,h1,col,sh=.94):
        c=sum((V(q) for q in pts),V((0,0)))/len(pts); prism(a,[p+sx*x+up*y+n*h0 for x,y in pts],[p+sx*(c.x+(x-c.x)*sh)+up*(c.y+(y-c.y)*sh)+n*h1 for x,y in pts],col)
    plate([(-.175,-.04),(-.12,.11),(.03,.185),(.17,.16),(.25,.10),(.175,.04),(.14,-.10),(.0,-.152),(-.12,-.12)],-.14,.02,"Lash",.97)
    plate(ov(.158,.160,0,-.01),-.02,.040,"Eye_Ring"); plate(ov(.142,.144,0,-.014),0,.052,"Eye"); plate(ov(.070,.088,0,-.005),.02,.064,"Pupil"); plate(ov(.038,.038,-.048,.052,8),.03,.076,"Spark"); plate(ov(.016,.016,.05,-.06,6),.03,.074,"Spark")
    # heavy upper lid: covers the top of the eye so it looks half-open
    plate([(-.17,.04),(-.15,.10),(-.08,.135),(0,.15),(.08,.135),(.15,.10),(.17,.04),(.08,.02),(0,.015),(-.08,.02)],.06,.095,"White",1.0)
    # heavy angular brow: low by the beak, high towards the ear
    B=[(.05,4.04),(.08,4.24),(.30,4.40),(.60,4.49),(.78,4.36),(.60,4.27),(.34,4.11)]
    Yf=[-2.14,-2.12,-2.09,-1.90,-1.60,-1.80,-2.10]
    solid(a,[[V((x*s,y+.34,z)) for (x,z),y in zip(B,Yf)],[V((x*s,y+.04,z)) for (x,z),y in zip(B,Yf)],[V((s*(.38+(x-.38)*.82),y-.03,4.27+(z-4.27)*.72)) for (x,z),y in zip(B,Yf)]],"Ivory",.02)
prism(a,[(-.10,-1.80,4.12),(.10,-1.80,4.12),(.16,-1.70,4.52),(0,-1.66,4.68),(-.16,-1.70,4.52)],[(-.05,-2.06,4.14),(.05,-2.06,4.14),(.10,-1.90,4.46),(0,-1.84,4.58),(-.10,-1.90,4.46)],"White",.02)
emit("Eagle_Head","Head",a,(0,-.95,3.65),"Eagle_Neck")
a=Acc(); beak([(-1.62,3.60,3.50,3.34,.33),(-1.88,3.565,3.47,3.32,.27),(-2.06,3.54,3.46,3.35,.17),(-2.17,3.52,3.47,3.42,.07)],"Beak_Shade"); emit("Lower_Beak","Head",a,(0,-1.60,3.52),"Eagle_Head")

# ---------- front legs (eagle) ----------
for s,N in((1,"Left"),(-1,"Right")):
    a=Acc(); loft(a,[((.62*s,-.66,2.66),.20,.30),((.76*s,-.70,2.30),.31,.45),((.77*s,-.70,1.78),.30,.44),((.72*s,-.70,1.50),.27,.34),((.70*s,-.71,1.12),.245,.30)],"Ivory",.05,axis=(0,0,-1))
    for q in range(9):
        t=2*math.pi*(q+.5)/9; o=V((math.sin(t),-math.cos(t),0)); c=V((.715*s,-.71,0))
        base=c+V((o.x*.25,o.y*.31,1.50+.02*(q%2))); tip=c+V((o.x*.29,o.y*.35,.98+.07*(q%2)))
        feather(a,base,tip,o,.14,.075,"Ivory",pt=.42)
    emit(f"Front_{N}_Leg","Front_Eagle_Legs",a,(.68*s,-.66,2.2),"Main_Body")
    a=Acc(); zs=[1.28,1.045,1.02,.995,.82,.795,.77,.595,.57,.545,.30]; rs=[1,1,.89,1,1,.89,1,1,.89,1,1.04]
    loft(a,[((.70*s,-.71-.13*(1.28-z),z),.232*r,.25*r) for z,r in zip(zs,rs)],lambda i,j:"Leg_Shade" if i in(1,2,4,5,7,8) else "Leg",.018,axis=(0,.13,-1))
    emit(f"Front_{N}_Shank","Front_Eagle_Legs",a,(.70*s,-.70,1.18),f"Front_{N}_Leg")
    a=Acc(); cx,cy=.70*s,-.86
    loft(a,[((cx,cy+.02,.48),.19,.21),((cx,cy,.30),.26,.27),((cx,cy,.07),.27,.25)],"Leg",.04,axis=(0,0,-1))
    for g,L,w in((-37,.52,.132),(0,.58,.142),(37,.52,.132),(180,.30,.12)):
        g=math.radians(g); d=V((math.sin(g),-math.cos(g),0)); b=V((cx,cy,0))+d*.14
        loft(a,[(b+V((0,0,.17)),w*1.05,.155),(b+d*L*.48+V((0,0,.155)),w,.13),(b+d*L*.52+V((0,0,.14)),w*.9,.11),(b+d*L*.57+V((0,0,.14)),w*1.05,.13),(b+d*L+V((0,0,.11)),w*.95,.10)],lambda i,j:"Leg_Shade" if i in(1,2) else "Leg",.025)
        claw(a,b+d*(L-.01)+V((0,0,.15)),d,.27,.075)
    emit(f"Front_{N}_Foot","Front_Eagle_Legs",a,(.70*s,-.83,.36),f"Front_{N}_Shank")

# ---------- hind legs (lion) ----------
for s,N in((1,"Left"),(-1,"Right")):
    a=Acc(); loft(a,[((.50*s,1.14,2.52),.22,.34),((.62*s,1.14,2.12),.32,.50),((.63*s,1.06,1.66),.30,.47),((.63*s,1.08,1.34),.25,.34),((.62*s,1.14,1.16),.21,.25)],"Ivory",.055,axis=(0,0,-1))
    emit(f"Hind_{N}_Leg","Hind_Lion_Legs",a,(.60*s,1.18,2.1),"Main_Body")
    a=Acc(); loft(a,[((.62*s,.98,1.42),.215,.24),((.62*s,1.32,1.20),.23,.27),((.62*s,1.62,.98),.225,.25),((.62*s,1.56,.68),.21,.22),((.62*s,1.40,.34),.215,.23),((.62*s,1.35,.18),.21,.22)],"Ivory",.045)
    emit(f"Hind_{N}_Shank","Hind_Lion_Legs",a,(.62*s,1.10,1.30),f"Hind_{N}_Leg")
    a=Acc(); x=.62*s
    loft(a,[((x,1.64,.17),.25,.17),((x,1.34,.24),.29,.23),((x,1.04,.21),.30,.21)],"Ivory",.045,axis=(0,-1,0))
    for dx in(-.195,0,.195):
        loft(a,[((x+dx,1.10,.20),.098,.18),((x+dx*1.08,.90,.18),.098,.17),((x+dx*1.13,.77,.135),.082,.125)],"Ivory",.028,axis=(0,-1,0))
        claw(a,(x+dx*1.13,.775,.16),(dx*.25,-1,0),.17,.055,"Claw")
    emit(f"Hind_{N}_Paw","Hind_Lion_Legs",a,(x,1.38,.34),f"Hind_{N}_Shank")

# ---------- folded wings (traced on the side view) ----------
def sd(px,py): return ((px-720)/281,(1445-py)/281)
for s,N in((1,"Left"),(-1,"Right")):
    X=lambda x,z:(x+.17+(2.6-z)*.07)*s
    def W(px,py,x): y,z=sd(px,py); return V((X(x,z),y,z))
    n=V((s,0,.10))
    def F(a,b,t,w,x,col="Ivory",gold=None,cut=.55,th=.10):
        feather(a,W(*b,x-.02),W(*t,x+.075),n,w/281,th,col,gold,cut,.12,.30)
    pr=Acc()
    for b,t,w,x,cut in(((880,660),(1215,718),52,.99,.52),((820,715),(1345,776),58,1.01,.56),((780,780),(1405,832),60,1.03,.45),((730,840),(1240,928),58,1.00,.40),((800,620),(1130,660),42,.97,.60)):
        F(pr,b,t,w,x,"Ivory","Gold",cut,.11)
    a=Acc()
    O=[(560,610),(760,570),(940,640),(1080,760),(1040,860),(900,915),(720,880),(590,800)]
    solid(a,[[W(px,py,.82) for px,py in O],[W(px,py,.98) for px,py in O]],"Ivory",.03)
    for b,t,w,x,c in(((760,640),(1035,643),48,1.05,"White"),((700,680),(1015,697),54,1.08,"Ivory"),((660,725),(1005,762),56,1.07,"White"),((650,765),(1142,785),56,1.04,"Ivory"),((620,790),(1072,856),56,1.09,"White"),((600,800),(975,922),54,1.06,"Ivory"),((700,600),(905,588),44,1.04,"Ivory")):
        F(a,b,t,w,x,c)
    for b,t,w,x in(((650,645),(850,648),50,1.16),((635,682),(835,720),54,1.17),((625,722),(800,795),52,1.17),((635,745),(742,852),46,1.15),((665,605),(860,598),42,1.15)):
        F(a,b,t,w,x,"White",th=.085)
    S=[(515,712),(548,625),(610,570),(702,532),(800,545),(895,580),(820,625),(725,640),(670,720),(630,800),(580,812)]
    c=(660,660)
    solid(a,[[W(px,py,.86) for px,py in S],[W(px,py,1.22) for px,py in S],[W(c[0]+(px-c[0])*.80,c[1]+(py-c[1])*.80,1.33) for px,py in S]],"Ivory",.035)
    R=[(-.62,2.55),(-.50,2.95),(.10,2.98),(.55,2.72),(.45,2.42),(-.45,2.36)]
    solid(a,[[V((.55*s,y,z)) for y,z in R],[V((1.10*s,y,z+.04)) for y,z in R]],"Ivory",.04)
    emit(f"{N}_Wing","Wings",a,(.90*s,-.45,2.75),"Main_Body"); emit(f"{N}_Wing_Primary_Feathers","Wings",pr,W(820,700,1.0),f"{N}_Wing")

# ---------- tail ----------
TP=[V(p) for p in((0,1.62,2.38),(0,1.92,1.98),(-.05,2.08,1.46),(-.22,2.30,1.12),(-.50,2.55,.98),(-.78,2.76,1.02))]
RR=[.215,.175,.145,.135,.13,.125]; prev="Main_Body"
for k,(i0,i1) in enumerate(((0,2),(2,3),(3,4),(4,5))):
    a=Acc(); ids=range(i0,i1+1); pts=[(TP[i],RR[i],RR[i]) for i in ids]
    d=(TP[i1]-TP[i1-1]).normalized(); pts.append((TP[i1]+d*.07,RR[i1]*.7,RR[i1]*.7))
    loft(a,pts,"Ivory",.035); emit(f"Tail_{k+1}","Tail",a,TP[i0],prev); prev=f"Tail_{k+1}"
a=Acc(); E=TP[-1]; ax=V((-.56,.66,.30)).normalized(); e1=ax.cross(V((0,0,1))).normalized(); e2=e1.cross(ax)
def ringF(off,cnt,r,L,w,fl,col,gold,cut,ph):
    for q in range(cnt):
        t=2*math.pi*(q+ph)/cnt; nn=e1*math.cos(t)+e2*math.sin(t); b=E+ax*off+nn*r
        feather(a,b,b+(ax+nn*fl).normalized()*L,nn,w,.09,col,gold,cut,.16,.34)
ringF(-.14,6,.07,.60,.18,.45,"Ivory",None,0,0)
ringF(.04,6,.09,.92,.22,.38,"Ivory","Gold",.36,.5)
ringF(.22,4,.05,1.00,.23,.18,"Gold",None,0,.25)
emit("Tail_Feather_Tuft","Tail",a,E,prev)

# ---------- stage ----------
me=bpy.data.meshes.new("Palette_Card"); me.from_pydata([(0,0,0),(2,0,0),(2,0,2),(0,0,2)],[],[(0,1,2,3)]); l=me.uv_layers.new(name="UVMap")
for q,c in zip(l.data,((0,0),(1,0),(1,1),(0,1))): q.uv=c
me.materials.append(MT); o=bpy.data.objects.new("Material_Palette",me); C["Materials"].objects.link(o); o.location=(-3,0,-4); o.hide_render=o.hide_viewport=True
scene.render.engine='BLENDER_EEVEE'; scene.view_settings.view_transform='Standard'; scene.eevee.taa_render_samples=64; scene.eevee.use_raytracing=True
w=bpy.data.worlds.new("Studio_World"); scene.world=w; w.use_nodes=True; nt=w.node_tree; bg=next(n for n in nt.nodes if n.type=='BACKGROUND'); bg.inputs[0].default_value=lin("CFD4DC"); bg.inputs[1].default_value=.62
b2=nt.nodes.new("ShaderNodeBackground"); b2.inputs[0].default_value=lin("DCE0E4"); mx=nt.nodes.new("ShaderNodeMixShader"); lp=nt.nodes.new("ShaderNodeLightPath"); wo=next(n for n in nt.nodes if n.type=="OUTPUT_WORLD")
nt.links.new(lp.outputs["Is Camera Ray"],mx.inputs[0]); nt.links.new(bg.outputs[0],mx.inputs[1]); nt.links.new(b2.outputs[0],mx.inputs[2]); nt.links.new(mx.outputs[0],wo.inputs[0])
def light(n,loc,e,size,h="FFFFFF"):
    l=bpy.data.lights.new(n,"SUN"); l.energy=e; l.angle=math.radians(size); l.color=lin(h)[:3]; o=bpy.data.objects.new(n,l); C["Lighting"].objects.link(o); o.location=loc; o.rotation_euler=(V((0,0,2))-V(loc)).to_track_quat('-Z','Y').to_euler()
light("Key_Light",(5,-9,11),1.75,22,"FFF4E2"); light("Fill_Light",(-10,-7,4),.30,40,"EEF2FF"); light("Golden_Rim_Light",(-6,8,8),1.0,25,"FFE3A8"); light("Side_Light",(11,2,4),.22,40)
me=bpy.data.meshes.new("Studio_Floor"); me.from_pydata([(-200,-200,0),(200,-200,0),(200,200,0),(-200,200,0)],[],[(0,1,2,3)]); m=bpy.data.materials.new("M_Studio_Floor"); m.use_nodes=True; q=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED'); q.inputs["Base Color"].default_value=lin("E6ECF6"); q.inputs["Roughness"].default_value=.95; q.inputs["Specular IOR Level"].default_value=.1; me.materials.append(m); C["Lighting"].objects.link(bpy.data.objects.new("Studio_Floor",me))
def cam(n,loc,tgt,ortho=None,lens=60):
    c=bpy.data.cameras.new(n); o=bpy.data.objects.new(n,c); C["Cameras"].objects.link(o); o.location=loc; o.rotation_euler=(V(tgt)-V(loc)).to_track_quat('-Z','Y').to_euler(); c.clip_end=500
    if ortho: c.type='ORTHO'; c.ortho_scale=ortho
    else: c.lens=lens
cam("CAM_HERO",(11.2,-14.6,5.0),(-.05,.35,2.42),lens=94); cam("CAM_FRONT",(0,-20,2.5),(0,0,2.5),6.9); cam("CAM_SIDE",(20,.55,2.5),(0,.55,2.5),7.2); cam("CAM_BACK",(0,20,2.5),(0,0,2.5),6.9)
scene.camera=bpy.data.objects["CAM_HERO"]; bpy.context.view_layer.update()
MO=[o for o in MODEL.all_objects if o.type=='MESH']; co=[o.matrix_world@v.co for o in MO for v in o.data.vertices]
result={"parts":len(MO),"tris":sum(len(o.data.polygons) for o in MO),"min":[round(min(v[i] for v in co),2) for i in range(3)],"max":[round(max(v[i] for v in co),2) for i in range(3)]}
