// 步道兩側的近景扶手。從光心射出射線，解垂直立柱和沿 Z 軸圓管的交點。
// 交點的 Z 值決定遮擋關係。倒影改用地面下的鏡像相機。
float tubeHit(vec2 o,vec2 d,float radius){
 float a=dot(d,d),b=dot(o,d),c=dot(o,o)-radius*radius;
 float delta=b*b-a*c;
 if(delta<0.||a<.0000001)return 1.e5;
 return (-b-sqrt(delta))/a;
}
vec3 wetSteel(vec3 pt,vec3 n,vec3 ray,float side){
 vec3 v=normalize(-ray);
 vec3 ref=reflect(-v,n);
 float edge=1.-sat(dot(v,n));
 float shine=pow(sat(dot(ref,normalize(vec3(-.58,.93,1.)))),48.);
 float streak=exp2(-sq((ref.y-.29)/.078));
 vec3 shade=rgb(0x0d1427)+vec3(.029,.051,.072)*sat(n.y);
 shade+=mix(peach,teal,side)*(.156*pow(edge,3.)+.073*streak);
 shade+=peach*shine*.59;
 float scratches=noise(pt.xz*421.+pt.y*317.);
 float wetline=sm(.69,.89,scratches)*sm(.43,.85,n.y);
 shade+=ivory*(.013*scratches+.38*wetline);
 shade+=mix(amber,ice,side)*pow(sat(dot(n,normalize(vec3(0.,1.,-.38)))),42.)*.27;
 return shade;
}
void gate(inout vec3 col,vec2 p,bool mirror){
 float side=step(Q_CX,p.x);
 float x=side==0.?-.726:1.103;
 float last=side==0.?-.064:-.449;
 float z=railDistance();
 if(abs(p.x-Q_CX)<(abs(x)-.21)*Q_FOCAL/(z+last+.21)||p.y<Q_CY)return;
 vec2 pos=p;
 vec2 ground=surfaceXZ(p);
 float nearest=1.e4;
 for(int i=0;i<4;i++){
  vec2 base=vec2(x,last-1.34*float(i));
  nearest=min(nearest,length(ground-base));
 }
 if(mirror){
  vec2 g=ground;
  pos+=(vec2(noise(g*vec2(24.,41.)+T*.63),noise(g*vec2(14.,79.)+T*.49))-.5)*vec2(23.,36.)*sm(.085,.39,nearest);
 }else{
  col*=1.-.84*exp2(-sq(nearest/.123));
  col+=ice*.042*exp2(-sq((nearest-.124)/.008));
 }
 vec3 ro=vec3(0.,mirror?-Q_EYE:Q_EYE,-z);
 vec3 d=vec3((pos-opticalAxis)/vec2(Q_FOCAL,-Q_FOCAL),1.);
 if(mirror)d.y=-d.y;
 vec3 metal=vec3(0.);
 float tmin=1.e4;
 for(int i=0;i<3;i++){
  float ht=i==0?.655:i==1?.398:.171;
  float rad=i==0?.035:.014;
  float t=tubeHit(ro.xy-vec2(x,ht),d.xy,rad);
  if(t>.04&&t<tmin&&t-z<last){
   vec3 point=ro+t*d;
   vec3 normal=normalize(vec3(point.xy-vec2(x,ht),0.));
   metal=wetSteel(point,normal,d,side);
   tmin=t;
  }
 }
 for(int i=0;i<4;i++){
  vec2 c=vec2(x,last-1.34*float(i));
  // 鋼柱下的兩級圓形錨座。上表面和側面皆參與遮擋與鏡射。
  for(int ring=0;ring<2;ring++){
   float height=ring==0?.019:.052;
   float radius=ring==0?.095:.063;
   float floorY=ring==0?0.:.019;
   float hit=tubeHit(ro.xz-c,d.xz,radius);
   if(hit>.04&&hit<tmin){
    vec3 point=ro+hit*d;
    if(point.y>=floorY&&point.y<=height){
     vec3 n=normalize(vec3(point.x-c.x,0.,point.z-c.y));
     metal=rgb(0x181829)+wetSteel(point,n,d,side)*.47;
     metal+=mix(peach,teal,side)*.24*exp2(-sq((point.y-height)/.0031));
     tmin=hit;
    }
   }
   if(!mirror&&d.y<-.0001){
    float t=(height-ro.y)/d.y;
    vec2 top=(ro+t*d).xz-c;
    float dist=length(top);
    if(t<tmin&&dist<radius){
     float angle=atan(top.y,top.x);
     float nuts=exp2(-sq((dist-.079)/.009)-sq(sin(angle*2.+.4)/.19));
     float rim=exp2(-sq((dist-radius)/.0031));
     metal=rgb(0x293350)*(.69+.43*cos(angle-.46))+.081*ice*rim;
     metal+=peach*nuts*.29;
     tmin=t;
    }
   }
  }
  float t=tubeHit(ro.xz-c,d.xz,.047);
  if(t<.04||t>=tmin)continue;
  vec3 a=ro+t*d;
  if(a.y<0.||a.y>.665)continue;
  tmin=t;
  vec3 n=normalize(vec3(a.x-c.x,0,a.z-c.y));
  metal=wetSteel(a,n,d,side);
  metal+=vec3(.19,.23,.28)*pow(max(0.,dot(n,normalize(vec3(.63-side,0,-1.)))),63.);
  metal+=mix(amber,ice,side)*(.085+.36*sat(n.x*.34-n.z))*rev(.012,.017,abs(a.y-.578));
  metal+=peach*.21*rev(.002,.005,abs(a.y-.622));
  metal*=.61+.39*sm(.0,.14,a.y);
 }
 if(tmin<1.e4)paint(metal,mirror?.74*exp2(-.002*max(0.,p.y-1180.)):1.);
}
