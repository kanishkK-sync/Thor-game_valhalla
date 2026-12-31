"""Blender background CPU baker. Oversample analytic textile and alloy relief at 2048²."""
from pathlib import Path
import numpy as np
import bpy

out = Path(__file__).resolve().parents[1]/"world/materials"
out.mkdir(exist_ok=True)
n=2048
y,x = np.indices((n,n),dtype=np.float32)/n
def save(key, arr):
    rgba = np.ones((n,n,4),np.float32)
    rgba[:,:,:3]=arr
    rgba = rgba.reshape(512,4,512,4,4).mean((1,3))
    img=bpy.data.images.new(key,512,512,alpha=False,is_data=True)
    img.pixels.foreach_set(rgba.ravel())
    img.filepath_raw=str(out/(key+".png"))
    img.file_format='PNG'
    img.save()
def bake(name,h,r):
    dx = (np.roll(h,1,1)-np.roll(h,-1,1))*.5
    dy = (np.roll(h,1,0)-np.roll(h,-1,0))*.5
    v = np.dstack((dx,dy,np.ones_like(h)))
    v /= np.sqrt((v*v).sum(2,keepdims=True))
    save(name+"_n",.5*v+.5)
    save(name+"_r",np.clip(r,.13,1)[:,:,None])
rng=np.random.default_rng(37)
a,b=(x+y)*np.pi*96,(x-y)*np.pi*96
fiber=np.sin(a)*np.sin(b)
rib=(.5+.5*np.cos(a*2))**2*(1+fiber)*.5
h=2.6*rib+1.2*np.sin(b*2)+rng.normal(0,.17,x.shape)
bake("weave",h,.79-.21*rib+.06*np.sin(a*2))
micro=rng.standard_normal(x.shape,dtype=np.float32)
wear=np.zeros_like(x)
for i in range(220):
    cy,cx=rng.uniform(.04,.96,2)
    length=rng.uniform(.002,.072)
    start=int(cy*n)
    row=slice(start-72,start+72)
    wear[row]+=np.exp(-((y[row]-cy+(x[row]-cx)*rng.uniform(-.34,.34))/.00065)**2-((x[row]-cx)/length)**2)
patina=np.sin(28*np.pi*x+np.sin(42*np.pi*y))*np.sin(32*np.pi*y)+np.sin(2*np.pi*7*(x+y))
bake("alloy",.16*micro+.32*np.sin(2*np.pi*(y*191+x*7))-.83*wear,.76+.052*patina+.083*micro-.28*wear)
