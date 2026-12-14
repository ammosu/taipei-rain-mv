#include "cuts.inc"
#include "animation.inc"
#include "rig.inc"
layout(local_size_x=16,local_size_y=16) in;
layout(push_constant) uniform Params{
 float time,bass,voice,air,hit;
 int frame,pass,quality;
 float dt,jx,jy;
 int sampleIndex,samples;
 float beat;
 int kind,layer;
 float fade,relative,stage;
} pc;
layout(std430,binding=0) buffer Scene{vec4 world[];};
layout(std430,binding=1) buffer Front{vec4 exposed[];};
layout(std430,binding=2) buffer Bloom{vec4 blurred[];};
layout(std430,binding=3) readonly buffer Atlas{uint pigment[];};
layout(std430,binding=4) writeonly buffer Film{uint rgba[];};
layout(std430,binding=5) readonly buffer Rig{vec4 poses[];};
layout(std430,binding=6) buffer Previous{vec4 previous[];};
const ivec2 res=ivec2(1080,1920);
const vec2 size=vec2(res);
const float pi=3.14159265359;
// T 專供原分鏡的動畫曲線。音樂、姿勢索引及事件年齡都用輸出時間。
#define SONG_TIME (pc.time+pc.dt)
// 新前奏的風雨與列車正常速度前進。車窗以後才接入原動畫的運鏡曲線。
#define T (pc.frame<GLASS_IN?SONG_TIME:pc.stage)
#define J vec2(pc.jx,pc.jy)
#define sat(x) clamp(x,0.,1.)
#define sm(a,b,x) smoothstep(float(a),float(b),x)
#define rev(a,b,x) (1.-sm(a,b,x))
#define sq(x) ((x)*(x))
#define paint(color,alpha) col=mix(col,(color),sat(alpha))
const vec3 black=vec3(.003,.005,.016),amber=vec3(1.,.412,.126),peach=vec3(1.,.61,.325),teal=vec3(.083,.65,.87),aqua=vec3(.057,.94,.87),blue=vec3(.09,.26,1.),cherry=vec3(1.,.035,.085),pink=vec3(1.,.065,.31),ice=vec3(.53,.86,1.),ivory=vec3(1.,.84,.53);
vec3 rgb(uint h){vec3 c=vec3((h>>16)&255u,(h>>8)&255u,h&255u)/255.;return c*c;}
vec3 rgb(int h){return rgb(uint(h));}
float hash(vec2 p){
 vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
vec2 h2(vec2 p){
 vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));q+=dot(q,q.yzx+33.33);
 return fract((q.xx+q.yz)*q.zy);
}
float h1(float x){return hash(vec2(x,x*.121));}
float noise(vec2 p){
 vec2 a=floor(p),b=fract(p);b=b*b*(3.-2.*b);
 return mix(mix(hash(a),hash(a+vec2(1,0)),b.x),mix(hash(a+vec2(0,1)),hash(a+1.),b.x),b.y);
}
float fbm(vec2 p){
 float a=.0,f=.51;
 for(int i=0;i<5;i++){a+=noise(p)*f;f*=.5;p=mat2(1.63,1.17,-1.17,1.63)*p+3.63;}
 return a;
}
float d2(vec2 v){return dot(v,v);}
mat2 rot(float a){vec2 c=vec2(cos(a),sin(a));return mat2(c.x,c.y,-c.y,c.x);}
float sdf(vec2 p,vec2 halfsize){vec2 d=abs(p)-halfsize;return max(d.x,d.y);}
float sdfR(vec2 p,vec2 halfsize,float r){vec2 d=abs(p)-halfsize+r;return min(max(d.x,d.y),0.)+length(max(d,0.))-r;}
float aa(float d){return rev(-.72,.72,d);}
float rect(vec2 p,vec2 h){return aa(sdf(p,h));}
float box(vec2 p,vec2 h,float r){return aa(sdfR(p,h,r));}
float band(float x,float w){return aa(abs(x)-w);}
float range(float a,float b,float x){return aa(max(a-x,x-b));}
float circle(vec2 p,float r){return aa(length(p)-r);}
float line(vec2 p,vec2 a,vec2 b,float w){
 vec2 d=b-a;return aa(length((p-a)-d*sat(dot(p-a,d)/dot(d,d)))-w);
}
float glow(vec2 p,float r){return 1./(1.+d2(p)/(r*r));}
float bell(vec2 p,vec2 r){return exp2(-d2(p/r));}
float streak(vec2 p,float r,float len){return exp2(-abs(p.x)/len-abs(p.y)/r);}
vec3 flare(vec2 p,vec3 c,float power){
 return c*power*(glow(p,5.)*3.+glow(p,23.)*.35+glow(p,92.)*.054+streak(p,1.8,105.)*.33);
}
vec3 lamp(float u){
 return u<.16?amber:u<.43?peach:u<.52?cherry:u<.61?pink:u<.75?teal:u<.83?aqua:ice;
}
float luma(vec3 c){return dot(c,vec3(.2126,.7152,.0722));}
int idx(ivec2 p){return clamp(p.y,0,1919)*1080+clamp(p.x,0,1079);}
int shot(){
 int n=pc.frame;
 if(n<GLASS_IN)return n<ARCH_IN?10:n<EXPRESS_IN?11:12;
 return n<TRAIN_IN?0:n<SHOP_IN?1:n<TWO_CUPS?2:n<GRIP_IN?3:n<CHORUS_IN?4:n<PORTRAIT_IN?5:n<PUDDLE_IN?6:n<HAND_IN?7:n<RIVER_IN?8:9;
}
float progress(int s){
 if(s==10)return SONG_TIME*30./float(ARCH_IN);
 if(s==11)return (SONG_TIME*30.-ARCH_IN)/float(EXPRESS_IN-ARCH_IN);
 if(s==12)return (SONG_TIME*30.-EXPRESS_IN)/float(GLASS_IN-EXPRESS_IN);
 const int cuts[11]=int[](0,ART_TRAIN,ART_SHOP,ART_TWO,ART_ONE,ART_CHORUS,ART_PORTRAIT,ART_PUDDLE,ART_HAND,ART_RIVER,ART_END);
 float u=(T*30.-cuts[s])/float(cuts[s+1]-cuts[s]);
 return (s==1||s==2||s==7)?u:sat(u);
}
float smoothP(float u){return u*u*(3.-2.*u);}
#include "table.glsl"
vec4 pose(int channel){
 float k=clamp(SONG_TIME*(KEYS_PER_FRAME*30.),0.,float(MOVIE_END*KEYS_PER_FRAME-1));
 int i=int(k)*RIG_LENGTH+channel;
 return mix(poses[i],poses[i+RIG_LENGTH],fract(k));
}
// 事件時間是離散值，快門內以真實時間量測年齡，不對相鄰兩拍取平均。
vec4 beatEvent(int lane){
 int k=clamp(int(SONG_TIME*(KEYS_PER_FRAME*30.)),0,MOVIE_END*KEYS_PER_FRAME-1);
 vec4 e=poses[k*RIG_LENGTH+ECHO_A+lane];
 e.x=SONG_TIME-e.x;
 e.y*=sm(-.048,.031,e.x)*rev(.87,1.28,e.x);
 return e;
}
vec4 artRead(ivec2 p){return unpackUnorm4x8(pigment[clamp(p.y,0,BOOK_HEIGHT-1)*2048+clamp(p.x,0,2047)]);}
vec4 sampleArt(vec2 p){
 ivec2 i=ivec2(floor(p));vec2 u=fract(p);
 return mix(mix(artRead(i),artRead(i+ivec2(1,0)),u.x),mix(artRead(i+ivec2(0,1)),artRead(i+1),u.x),u.y);
}
float glyph(vec2 p,int id){
 if(id<0||max(abs(p.x),abs(p.y))>=.499)return 0.;
 return sampleArt(p*128.+vec2((id%16)*128+64,(id/16)*128+4416)).a;
}
ivec2 levelSize(int k){return (res+(1<<k)-1)>>k;}
int baseIndex(int k){
 int n=0;
 for(int i=1;i<k;i++){ivec2 s=levelSize(i);n+=s.x*s.y;}
 return n;
}
vec3 readMip(ivec2 i,int k){
 ivec2 s=levelSize(k);i=clamp(i,ivec2(0),s-1);
 return blurred[baseIndex(k)+i.y*s.x+i.x].rgb;
}
vec3 mip(vec2 p,int k){
 p=(p+.5)/float(1<<k)-.5;
 ivec2 i=ivec2(floor(p));vec2 u=fract(p);
 return mix(mix(readMip(i,k),readMip(i+ivec2(1,0),k),u.x),mix(readMip(i+ivec2(0,1),k),readMip(i+1,k),u.x),u.y);
}
#include "quay.glsl"
#include "bridge.glsl"
#include "railcam.glsl"
float horizon(int s,float u){
 if(s==1)return railFloor(u);
 if(s==2)return 1261.+40.*u;
 if(s==5)return bridgeFloor(B_RAIL);
 if(s==7)return pc.frame>=CROSSING_IN?2400.:389.+95.*sm(38.12,42.91,T);
 if(s==9)return platform();
 return 2400.;
}
#include "streetcamera.glsl"
#include "parallax.glsl"
#include "drive.glsl"
float moon(vec2 p,float r){
 p/=r;
 return (1.-sm(.98,1.,length(p)))*sm(.85,.879,length(p-vec2(.425,-.32)))+rev(.22,.244,length(p-vec2(.31,-.23)));
}
