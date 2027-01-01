"""Beasts on real skeletons, in the style of the ships. Import inside Blender 4.5 (-b --factory-startup --python).
Everything a beast script writes is in game axes: x forward, y up, z to its right. Meshes come from sculpt.py.
A rig is {bone: (parent, head, tail)}. A clip is {bone: [n quaternions]}: how far the bone has turned from rest,
in game axes, on top of its parent. Library clips (F:/RigLibrary) are read into the same form, so a clip made for
another body only brings its motion, never its mesh or proportions.
Writes tools/beast_src/<name>.glb (mesh, skeleton, clips). Then tools/rig_bake.gd packs it for the game."""
import bpy,sys
import numpy as np
from mathutils import Matrix,Quaternion,Vector
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from sculpt import *
LIBRARY=Path('F:/RigLibrary')
FPS=30
B=Matrix(((1,0,0),(0,0,-1),(0,1,0)))            # game -> Blender
FACE=Matrix(((0,-1,0),(0,0,1),(-1,0,0)))        # library (Blender, looks along -y) -> game (looks along +x)
ONE=Quaternion()
def turn(yaw=0,pitch=0,roll=0):
    """Degrees. yaw: nose to its left, pitch: nose up, roll: right side down."""
    r=np.radians;return Quaternion((0,1,0),r(yaw))@Quaternion((0,0,1),r(pitch))@Quaternion((1,0,0),r(roll))
def wipe():bpy.ops.wm.read_factory_settings(use_empty=True)
# --- clips ------------------------------------------------------------------
def library(path,rename=None,start=0.,end=1.,frames=None,still=()):
    """Motion of a library GLB as turns from ITS rest. Returns {bone:[q]} and the way of its root in body heights."""
    wipe();(bpy.ops.import_scene.fbx if str(path).endswith('fbx') else bpy.ops.import_scene.gltf)(filepath=str(LIBRARY/path));sc=bpy.context.scene
    arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0];a,b=arm.animation_data.action.frame_range
    s,e=a+(b-a)*start,a+(b-a)*end;n=frames or max(2,round((e-s)/sc.render.fps*FPS)+1);out={};way=[]
    # Some files keep the y-up turn on the armature object, some do not.
    face=FACE@arm.matrix_world.to_3x3().normalized()
    rest={p.name:(face@p.bone.matrix_local.to_3x3()@face.transposed()) for p in arm.pose.bones}
    high=max(p.bone.head_local.length for p in arm.pose.bones)
    for k in range(n):
        f=s+(e-s)*k/(n-1);sc.frame_set(int(f),subframe=f-int(f));D={}
        for p in arm.pose.bones:
            D[p.name]=((face@p.matrix.to_3x3().normalized()@face.transposed())@rest[p.name].transposed()).to_quaternion()
            up=D[p.parent.name] if p.parent else ONE;out.setdefault(p.name,[]).append(up.inverted()@D[p.name])
        r=arm.pose.bones[0];way.append(face@(r.matrix.translation-r.bone.matrix_local.translation)/high)
    out={(rename or {}).get(k,k):v for k,v in out.items()}
    for k in still:out.pop(k,None)
    return out,way
def level(clip,only=None):
    """Takes the mean pose out of a clip and leaves the movement."""
    for k,q in clip.items():
        if only and k not in only:continue
        m=unit(sum(np.array(x)*(1 if x.dot(q[0])>=0 else -1) for x in q));m=Quaternion(m).inverted();clip[k]=[m@x for x in q]
    return clip
def swell(clip,by):
    """Scales the turn of every bone. by: number or {bone: number}."""
    return {k:[ONE.slerp(x if x.w>=0 else -x,(by.get(k,1.) if isinstance(by,dict) else by)) if (by.get(k,1.) if isinstance(by,dict) else by)<=1 else Quaternion((x if x.w>=0 else -x).to_axis_angle()[0],(x if x.w>=0 else -x).to_axis_angle()[1]*(by.get(k,1.) if isinstance(by,dict) else by)) for x in q] for k,q in clip.items()}
def loop(clip,over=6):
    """Folds the last frames over the first ones so the clip closes."""
    n=len(next(iter(clip.values())))-over
    return {k:[q[i].slerp(q[i+n],1-i/over) if i<over else q[i] for i in range(n)]+[q[0].slerp(q[n],1.)] for k,q in clip.items()}
def keyed(keys,seconds):
    """keys: [(time 0..1, {bone: turn})]. Smooth curve through the keys."""
    n=round(seconds*FPS)+1;out={}
    for b in {b for _,p in keys for b in p}:
        T=[t for t,p in keys];V=np.array([list(p.get(b,ONE)) for _,p in keys])
        for i in range(1,len(V)):V[i]*=1 if V[i]@V[i-1]>=0 else -1
        M=[np.zeros(4) if i in(0,len(V)-1) else (V[i+1]-V[i-1])/(T[i+1]-T[i-1])*.6 for i in range(len(V))];q=[]
        for k in range(n):
            t=k/(n-1);i=min(len(T)-2,max(0,int(np.searchsorted(T,t,side='right'))-1));h=T[i+1]-T[i];u=(t-T[i])/h
            v=(2*u**3-3*u*u+1)*V[i]+(u**3-2*u*u+u)*h*M[i]+(-2*u**3+3*u*u)*V[i+1]+(u**3-u*u)*h*M[i+1];q.append(Quaternion(v).normalized())
        out[b]=q
    return out
def solve(rig,pose,way=(0,0,0)):
    """{bone: turn} -> {bone: (turn in the world, head)}"""
    W={}
    for b,(up,h,t) in rig.items():
        q=pose.get(b,ONE)
        if up is None:W[b]=(q,Vector(h)+Vector(way))
        else:
            Q,P=W[up];W[b]=(Q@q,P+Q@(Vector(h)-Vector(rig[up][1])))
    return W
def dress(parts,reach,power):
    """Turns every part right side out, then lays one soft shadow over the whole figure."""
    q=[]
    for (t,c),h in parts:
        n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);d=t.mean(1)-t.reshape(-1,3).mean(0)
        q.append(((t[:,::-1].copy() if (n*d).sum()<0 else t,c),h))
    m=shade(join([p for p,_ in q]),reach,power);o=[];i=0
    for (t,_),h in q:o.append(((m[0][i:i+len(t)],m[1][i:i+len(t)]),h));i+=len(t)
    return o
def frame(clip,t):
    """The pose of a clip at 0..1."""
    o={}
    for b,q in clip.items():x=min(max(t,0),1)*(len(q)-1);i=min(int(x),len(q)-2);o[b]=q[i].slerp(q[i+1],x-i)
    return o
def blend(a,b,w):return {k:a.get(k,ONE).slerp(b.get(k,ONE),w) for k in {**a,**b}}
def film(fn,seconds,fps=FPS):
    """fn(0..1) -> pose, written out frame by frame."""
    n=round(seconds*fps)+1;o={}
    for i in range(n):
        for b,q in fn(i/(n-1)).items():o.setdefault(b,[]).append(q)
    return o
def track(keys):
    """[(t, value or vector)] -> a function with soft starts and stops"""
    T=[k[0] for k in keys];V=[np.array(k[1],float) for k in keys]
    def f(t):
        i=min(len(T)-2,max(0,int(np.searchsorted(T,t,side='right'))-1));u=min(1,max(0,(t-T[i])/(T[i+1]-T[i])));return V[i]+(V[i+1]-V[i])*u*u*(3-2*u)
    return f
def glide(keys):
    """Like track, but passes through the middle keys without stopping."""
    T=[k[0] for k in keys];V=np.array([k[1] for k in keys],float);M=[V[0]*0 if i in(0,len(T)-1) else (V[i+1]-V[i-1])/(T[i+1]-T[i-1])*.6 for i in range(len(T))]
    def f(t):
        i=min(len(T)-2,max(0,int(np.searchsorted(T,t,side='right'))-1));h=T[i+1]-T[i];u=min(1,max(0,(t-T[i])/h));return (2*u**3-3*u*u+1)*V[i]+(u**3-2*u*u+u)*h*M[i]+(-2*u**3+3*u*u)*V[i+1]+(u**3-u*u)*h*M[i+1]
    return f
# --- mesh -------------------------------------------------------------------
def bound(rig,parts):
    """parts: [(mesh, bone | {bone:w} | fn(points)->{bone: array} | 'auto')] -> triangles, colours, weights[n*3, bones]"""
    names=list(rig);T=[];C=[];W=[];auto=[]
    for m,how in parts:
        P=m[0].reshape(-1,3);w=np.zeros((len(P),len(names)))
        if how=='auto':auto.append((len(T),m))
        elif isinstance(how,str):w[:,names.index(how)]=1
        else:
            for b,v in (how if isinstance(how,dict) else how(P)).items():w[:,names.index(b)]+=v
        T.append(m[0]);C.append(m[1]);W.append(w)
    if auto:
        arm=skeleton(rig)
        for i,m in auto:
            V,I=np.unique(np.round(m[0].reshape(-1,3),4),axis=0,return_inverse=True);I=I.reshape(-1)
            me=bpy.data.meshes.new('w');me.from_pydata([B@Vector(v) for v in V],[],[tuple(int(x) for x in f) for f in I.reshape(-1,3) if len(set(f.tolist()))==3]);ob=bpy.data.objects.new('w',me);bpy.context.collection.objects.link(ob)
            bpy.ops.object.select_all(action='DESELECT');ob.select_set(True);arm.select_set(True);bpy.context.view_layer.objects.active=arm
            bpy.ops.object.parent_set(type='ARMATURE_AUTO');w=np.zeros((len(V),len(names)))
            for v in me.vertices:
                for g in v.groups:
                    n=ob.vertex_groups[g.group].name
                    if n in names:w[v.index,names.index(n)]=g.weight
            lost=w.sum(1)<.01;print('BIND',len(V),'points,',int(lost.sum()),'without weight')
            if lost.any():
                near=np.argmin(((V[lost][:,None]-V[~lost][None])**2).sum(-1),1);w[lost]=w[~lost][near]
            W[i]=w[I]
    T=np.concatenate(T);C=np.concatenate(C);W=np.concatenate(W)
    # Four bones a point, the same for every copy of it.
    low=np.sort(W,1)[:,-4:-3] if W.shape[1]>4 else 0;W=np.where(W<np.maximum(low,.02),0,W);W/=W.sum(1,keepdims=True);return T,C,W
def posed(rig,mesh,pose,way=(0,0,0),shrink=()):
    T,C,W=mesh;S=solve(rig,pose,way);P=T.reshape(-1,3);out=np.zeros_like(P)
    for i,b in enumerate(rig):
        q,h=S[b];R=np.array(q.to_matrix());out+=W[:,i:i+1]*((P-np.array(rig[b][1]))*(.3 if b in shrink else 1)@R.T+np.array(h))
    return out.reshape(-1,3,3),C
def skeleton(rig,name='rig'):
    d=bpy.data.armatures.new(name);o=bpy.data.objects.new(name,d);bpy.context.collection.objects.link(o);bpy.context.view_layer.objects.active=o;bpy.ops.object.mode_set(mode='EDIT')
    for b,(up,h,t) in rig.items():
        e=d.edit_bones.new(b);e.head=B@Vector(h);e.tail=B@Vector(t)
        if up:e.parent=d.edit_bones[up]
    bpy.ops.object.mode_set(mode='OBJECT');return o
def export(name,rig,mesh,clips):
    """clips: {name: clip or (clip, way of the root in metres)}"""
    wipe();bpy.context.scene.render.fps=FPS;arm=skeleton(rig,name);T,C,W=mesh;n=len(T)
    me=bpy.data.meshes.new(name);me.from_pydata([B@Vector(p) for p in T.reshape(-1,3)],[],np.arange(n*3).reshape(-1,3).tolist())
    c=me.color_attributes.new('Color','FLOAT_COLOR','POINT');c.data.foreach_set('color',np.repeat(np.clip(np.round(C),0,255)/255,3,0).astype('f').ravel());me.color_attributes.active_color=c
    uv=me.uv_layers.new(name='UV');P=T.reshape(-1,3);uv.data.foreach_set('uv',np.stack([P[:,0]*.1+.5,(P[:,1]+P[:,2])*.1+.5],1).astype('f').ravel())
    ob=bpy.data.objects.new(name+'_mesh',me);bpy.context.collection.objects.link(ob);ob.parent=arm
    for i,b in enumerate(rig):
        g=ob.vertex_groups.new(name=b)
        for w in np.unique(np.round(W[:,i],2)):
            if w>0:g.add(np.where(np.round(W[:,i],2)==w)[0].tolist(),float(w),'REPLACE')
    ob.modifiers.new('a','ARMATURE').object=arm;arm.animation_data_create()
    for cn,cl in clips.items():
        cl,way=cl if isinstance(cl,tuple) else (cl,None);ac=bpy.data.actions.new(cn);arm.animation_data.action=ac
        for p in arm.pose.bones:
            if p.name in cl:
                R=(B@Matrix(((1,0,0),(0,1,0),(0,0,1)))).inverted()@p.bone.matrix_local.to_3x3();R=R.to_quaternion();last=None
                for k,q in enumerate(cl[p.name]):
                    l=R.inverted()@q@R
                    if last and l.dot(last)<0:l=-l
                    p.rotation_quaternion=last=l;p.keyframe_insert('rotation_quaternion',frame=k)
            if way is not None and p.parent is None:
                R=p.bone.matrix_local.to_3x3().inverted()
                for k,v in enumerate(way):p.location=R@(B@Vector(v));p.keyframe_insert('location',frame=k)
        tr=arm.animation_data.nla_tracks.new();tr.name=cn;tr.strips.new(cn,0,ac);arm.animation_data.action=None
        for p in arm.pose.bones:p.rotation_quaternion=ONE;p.location=(0,0,0)
    src=Path(__file__).parent/'beast_src';src.mkdir(exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(src/(name+'.glb')),export_format='GLB',export_normals=False,export_materials='NONE',export_vertex_color='ACTIVE',export_animation_mode='NLA_TRACKS',export_force_sampling=True,export_optimize_animation_size=True,export_yup=True,export_skins=True,export_def_bones=False)
    print('RIG',name,n,'triangles',len(rig),'bones',{k:len(next(iter((v[0] if isinstance(v,tuple) else v).values()))) for k,v in clips.items()})
# --- shapes every beast uses --------------------------------------------------
def loft(rings,col,t=0,wear=.06):
    """rings: list of equal point lists. col(i ring, j band) -> colour or (colour, tag)."""
    q=[];c=[]
    for i in range(len(rings)-1):
        for j in range(len(rings[0])-1):
            a,b,d,e=map(np.array,(rings[i][j],rings[i][j+1],rings[i+1][j+1],rings[i+1][j]));k=col(i,j);k,w=k if isinstance(k,tuple) else (k,t);k=hexa(k)
            for tr in(((a,b,d),(a,d,e)) if (i+j)%2 else ((a,b,e),(b,d,e))):
                if np.linalg.norm(np.cross(tr[1]-tr[0],tr[2]-tr[0]))>1e-6:q.append(tr);c.append((*(k*RNG.uniform(1-wear,1+wear*.8)),w))
    return np.array(q,float),np.array(c)
def shard(a,b,w,n,cols,t,thick=.55,belly=.26):
    """A crystal: four long facets from its thickest point to both ends. n: where its ridge points. cols: (lit, side, shade)"""
    a,b,n=A(*a),A(*b),A(*n);d=unit(b-a);u=unit(np.cross(d,n));n=np.cross(u,d);o=a+(b-a)*belly;r=[o+u*w,o+n*w*thick,o-u*w,o-n*w*thick,o+u*w]
    return loft([[a]*5,r,[b]*5],lambda i,j:cols[0] if j==0 else (cols[1] if j==1 else cols[2]),t)
def web(root,tips,cols,t,dip=.30,steps=3,back=None):
    """Skin stretched between fingers, its free edge cut in between them. back: where the skin starts on each finger, 0..1."""
    q=[]
    for k in range(len(tips)-1):
        a,b=A(*tips[k]),A(*tips[k+1]);r=A(*root);m=(a+b)*.5;m=m+(r-m)*dip;n=[r+(a-r)*(back or 0),r+(b-r)*(back or 0)]
        q.append(loft([[n[0],(n[0]+n[1])*.5,n[1]],[r+(a-r)*.62,r+(m-r)*.72,r+(b-r)*.62],[a,m,b]],lambda i,j,k=k:cols[(i+j+k)%2] if i else cols[0],t))
    return join(q)
def teeth(edge,down,n,size,cols,t,inside=.90,big=()):
    """A row along a lip: edge = [(x, y, half width)] from the cheek to the nose. Few and large. big: {place: factor}"""
    E=[A(x,y,w*inside) for x,y,w in edge];s=np.cumsum([0]+[np.linalg.norm(E[i+1]-E[i]) for i in range(len(E)-1)]);o_=[];big=dict(big)
    for k in range(n):
        at=s[-1]*(k+.5)/n;i=max(min(len(E)-2,int(np.searchsorted(s,at)-1)),0);u=(at-s[i])/(s[i+1]-s[i]);p=E[i]*(1-u)+E[i+1]*u;d=unit(E[i+1]-E[i]);l=size*big.get(k,.8+.3*(k%2));o=unit(A(-d[2],0,d[0]));o=o if o[2]>0 else -o
        for side in(-1,1):
            f=A(1,1,side);w=d*(.10+l*.22);b=o*(.06+l*.16);up=A(0,-down*.08,0);base=[p-w+up,p+b+up,p+w+up,p-b+up];tip=p+A(0,down*l,0)+o*.03;o_.append((np.array([(base[m],base[(m+1)%4],tip) for m in range(4)])*f,np.array([(*hexa(cols[0] if m in(0,1) else cols[1]),t) for m in range(4)])))
    return join(o_)
# --- bodies that follow a curve ------------------------------------------------
def thread(knots,lengths):
    """Joints of a chain laid along a smooth curve through the knots, each bone keeping its length."""
    K=np.array(knots,float);K=np.concatenate([[2*K[0]-K[1]],K,[2*K[-1]-K[-2]]]);D=[]
    for i in range(len(K)-3):
        for u in np.linspace(0,1,24,endpoint=False):a,b,c,d=K[i:i+4];D.append(.5*(2*b+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(3*b-a-3*c+d)*u**3))
    D.append(K[-2]);D.append(K[-2]+unit(K[-2]-K[-3])*60);J=[D[0]];i=0
    for l in lengths:
        o=J[-1]
        while i<len(D)-2 and np.linalg.norm(D[i+1]-o)<l:i+=1
        a,b=D[i],D[i+1];lo,hi=0.,1.
        for _ in range(30):
            m=(lo+hi)*.5
            if np.linalg.norm(a+(b-a)*m-o)<l:lo=m
            else:hi=m
        J.append(a+(b-a)*hi)
    return np.array(J)
def ride(J,head,side=(0,0,1)):
    """World turn of every bone of a chain that rests along x. head: +1 when the chain runs toward the head, -1 toward the tail.
    The back stays up where the body lies flat, and is carried over where it stands on end."""
    o=[];side=A(*side)
    for i in range(len(J)-1):
        f=unit(J[i+1]-J[i])*head;h=(f[0]**2+f[2]**2)**.5;b=A(-f[2],0,f[0])*h
        if b@side<0 and h<.75:b=-b
        b=b+side*.55;b=unit(b-f*(b@f));side=b;up=np.cross(b,f);o.append(Matrix(np.stack([f,up,b],1).tolist()).to_quaternion())
    return o
def beat_of(path,bone,part=1.,sweep=False,soft=2):
    """The curve of one library joint: signed turn round its main axis, as a closed beat -1..1 of 0..1.
    part: keep the first share of the clip (one step of several). sweep: its one full swing, run there and back."""
    c,_=library(path);q=[np.array((x if x.w>=0 else -x)[1:]) for x in c[bone]];V=np.array(q)[:max(3,round((len(q)-1)*part)+1)];V=V-V.mean(0);ax=np.linalg.svd(V,full_matrices=False)[2][0];b=V@ax
    if sweep:i,j=sorted((int(b.argmin()),int(b.argmax())));b=np.concatenate([b[i:j+1],b[i+1:j][::-1]])
    else:b=b[:-1]
    for _ in range(soft):b=(np.roll(b,1)+2*b+np.roll(b,-1))/4
    b=b-(b.max()+b.min())/2;b=b/abs(b).max();n=len(b);b=np.append(b,b[0]);return lambda t:float(np.interp(t%1.,np.linspace(0,1,n+1),b))
# --- shapes and the workbench of the bird, the turtle and the queen --------------------
def hull(path,sides,col,t=0,turnby=0.):
    """A body along points in the upright plane. path: [(x, y, half height, half width)], rings stand square to the way."""
    P=np.array(path,float);R=[]
    for i,(x,y,h,w) in enumerate(P):
        d=unit(P[min(i+1,len(P)-1),:2]-P[max(i-1,0),:2]);R.append([A(x-d[1]*h*cos(k/sides*tau+turnby),y+d[0]*h*cos(k/sides*tau+turnby),w*sin(k/sides*tau+turnby)) for k in range(sides+1)])
    return loft(R,col,t)
def plume(a,b,c,prof,up,col,t=0,ridge=.16,curl=0.):
    """A feather along a curve: a lit half, a shaded half, a ridge. prof: [(0..1, half width)]. col(i, side) -> colour."""
    p=arc(a,b,c);R=[]
    for s,w in prof:
        d=unit(p(min(1,s+.02))-p(max(0,s-.02)));side=unit(np.cross(d,A(*up)));n=np.cross(side,d);o=p(s);R.append([o+side*w-n*w*ridge,o+n*w*ridge,o-side*w-n*w*ridge])
    return loft(R,col,t)
def put(m,p,yaw=0,pitch=0,roll=0,s=1.):r=np.radians;return move(m,p,s,r(yaw),r(pitch),r(roll))
def act_by(pose,keys,seconds,lag={},late=.05):
    """keys: [(0..1, {name: number or numbers})] -> (clip, way). lag: {name: how much later, as a share of `late`}."""
    n=round(seconds*FPS)+1;F={k:glide([(t,np.atleast_1d(np.array(v[k],float))) for t,v in keys]) for k in keys[0][1]};C={};way=[];T=[t for t,_ in keys]
    for i in range(n):
        t=i/(n-1);e=max(0,min(1,(t-.86)/.14));d={}
        for k,f in F.items():u=max(0,t-late*lag.get(k,0));d[k]=f(u)*(1-e)+f(t)*e
        for b,q in pose(d).items():C.setdefault(b,[]).append(q)
        way.append(Vector(d['way']))
    return tidy(C),way
def tidy(C):
    for q in C.values():
        for i in range(1,len(q)):
            if q[i].dot(q[i-1])<0:q[i]=-q[i]
    return C
def bench(name,number,rig,build,pose,keys,clips,DO,w=13.,aim=(0,1.,0),face=((1.2,2.4,0),6.),reach=.55,power=.30,hide=(),keep=None,floor=-.35):
    """look: the poses. clips: every clip in eight steps. export: the GLB and the beast at rest (titanN.geo). hide: bones left out of the still copy."""
    parts=dress(build(),reach,power);mesh=bound(rig,parts);print('TRIS',len(mesh[0]),'BONES',len(rig));F='F:/ship-work/beasts3_files/'
    def at(k,skip=hide):
        v={a:np.atleast_1d(np.array(b,float)) for a,b in k.items()};m=posed(rig,mesh,pose(v),v['way'])
        if skip:i=[list(rig).index(b) for b in skip];ok=mesh[2].reshape(-1,3,len(rig))[:,0][:,i].sum(1)<.5;m=(m[0][ok],m[1][ok])
        return m
    cam=lambda m,yaw=-8,w=w:(m,yaw,48,aim,w)
    if 'look' in DO:
        K=list(keys.values());r=at(K[0]);look(F+name+'_look.png',[cam(r),cam(r,60),(r,-14,48,*face),(r,-30,12,*face)]+[cam(at(k)) for k in K[1:]],400,4)
    if 'top' in DO:
        for n,k in keys.items():
            t=at(k)[0];print('TOP',n,np.round(t.reshape(-1,3).min(0),1),np.round(t.reshape(-1,3).max(0),1))
    if 'clips' in DO or 'export' in DO:
        C=clips()
        if 'clips' in DO:
            def one(c,t):
                q,y=C[c];m=posed(rig,mesh,frame(q,t),y[round(t*(len(y)-1))]);i=[list(rig).index(b) for b in hide]
                if i:ok=mesh[2].reshape(-1,3,len(rig))[:,0][:,i].sum(1)<.5;m=(m[0][ok],m[1][ok])
                return m
            look(F+name+'_clips.png',[cam(one(c,k/7),w=w*1.08) for c in C if c not in('coil','hurt') for k in range(8)],200,8)
        if 'export' in DO:export('rig_'+name,rig,mesh,C);save('titan%d'%number,at(list(keys.values())[0]),floor=floor,plain=True)
# --- a look without the game --------------------------------------------------
def look(file,shots,size=480,cols=4):
    """shots: [(mesh, yaw, pitch, aim, width)]. Same light as the ships. Written as one sheet."""
    wipe();sc=bpy.context.scene;sc.render.engine='BLENDER_WORKBENCH';sc.display.shading.light='FLAT';sc.display.shading.color_type='VERTEX';sc.display.shading.show_backface_culling=False;sc.view_settings.view_transform='Raw' if 'Raw' in [i.identifier for i in sc.view_settings.bl_rna.properties['view_transform'].enum_items] else 'Standard'
    sc.render.resolution_x=sc.render.resolution_y=size;sc.display.render_aa='8';cam=bpy.data.objects.new('c',bpy.data.cameras.new('c'));sc.collection.objects.link(cam);sc.camera=cam;cells=[];tmp='F:/ship-work/beasts3_files/_cell.png'
    sc.world=bpy.data.worlds.new('w');sc.display.shading.background_type='VIEWPORT';sc.display.shading.background_color=(.02,.16,.26)
    for m,yaw,pitch,aim,width in shots:
        t,c=m;q=Quaternion((0,1,0),np.radians(yaw))@Quaternion((0,0,1),np.radians(pitch));d=np.array(q@Vector((1,0,0)))
        n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9);n=np.where((n@d)[:,None]<0,-n,n)
        sun=unit(A(-.74,1,.34));lam=np.clip(n@sun,0,1)[:,None];fill=A(.663,.672,.75)+(A(.817,.809,.823)-A(.663,.672,.75))*np.clip(n[:,1:2],0,1);stuff=c[:,3]//24
        lit=np.where(np.isin(stuff,(EYE,GLOW))[:,None],1.05,fill+A(.46,.415,.33)*lam);col=np.clip(c[:,:3]/255*lit,0,1)**2.2
        me=bpy.data.meshes.new('l');me.from_pydata([B@Vector(p) for p in t.reshape(-1,3)],[],np.arange(len(t)*3).reshape(-1,3).tolist());a=me.color_attributes.new('Color','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.repeat(np.concatenate([col,np.ones((len(col),1))],1),3,0).astype('f').ravel())
        o=bpy.data.objects.new('l',me);sc.collection.objects.link(o)
        wp=bpy.data.meshes.new('p');s=30;wp.from_pydata([(-s,-s,0),(s,-s,0),(s,s,0),(-s,s,0)],[],[(0,1,2,3)]);a=wp.color_attributes.new('Color','FLOAT_COLOR','POINT');a.data.foreach_set('color',[.02,.16,.26,1]*4);w=bpy.data.objects.new('p',wp);sc.collection.objects.link(w)
        eye=Vector(aim)+Vector(d)*60;cam.data.type='ORTHO';cam.data.ortho_scale=width;cam.data.clip_end=200;cam.location=B@eye;cam.rotation_euler=(B@Vector(d)).to_track_quat('Z','Y').to_euler();sc.render.filepath=tmp;bpy.ops.render.render(write_still=True)
        im=bpy.data.images.load(tmp,check_existing=False);im.colorspace_settings.name='Non-Color';px=np.empty(size*size*4,'f');im.pixels.foreach_get(px);cells.append(px.reshape(size,size,4)[::-1]);bpy.data.objects.remove(o);bpy.data.objects.remove(w);bpy.data.images.remove(im)
    rows=-(-len(cells)//cols);S=np.ones((rows*size,cols*size,4),'f')
    for i,x in enumerate(cells):S[i//cols*size:(i//cols+1)*size,i%cols*size:(i%cols+1)*size]=x
    im=bpy.data.images.new('s',cols*size,rows*size);im.colorspace_settings.name='Non-Color';im.pixels.foreach_set(S[::-1].ravel());im.filepath_raw=file;im.file_format='PNG';im.save();print('LOOK',file)
