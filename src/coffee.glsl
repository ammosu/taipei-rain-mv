#include "grip.inc"
// 蓋上飲口旁的水珠。水珠留在原處，最後的高光隨窗外燈光轉冷。
void lidDew(inout vec3 col,vec2 p){
 if(abs(p.x)>97.||abs(p.y)>25.)return;
 float cool=sm(22.49,25.98,SONG_TIME);
 for(int j=0;j<9;j++){
  vec2 h=h2(vec2(37.7,j+.48));
  vec2 center=vec2(32.+51.*h.x,-14.8+12.*h.y+5.*sin(j*8.17));
  if(j>=5)center=vec2(25.+39.*h.x,-2.4+7.2*h.y);
  float radius=1.14+sq(h.y)*2.28;
  vec2 r=(p-center)/vec2(radius,radius*.575);
  float d=length(r);
  col*=1.-.59*rev(.66,1.33,length(r-vec2(-.23,.6)));
  vec3 edge=mix(peach,ice,cool);
  col+=edge*.14*sm(.46,.86,d)*rev(.88,1.4,d);
  col+=edge*.63*bell(r-vec2(.4,-.4),vec2(.38,.43));
 }
}
const vec2 leftPort=vec2(72.,-62.);
const vec2 rightPort=vec2(-67.,-41.);
void coffee(inout vec3 col,vec2 p,vec2 pos,float scale,int which){
 // 紙杯橢圓截面，杯套、雙層外翻的杯蓋
 vec2 q=(p-pos)/scale;
 float y=q.y;
 float rx=bodyRadius(y);
 float x=q.x/max(1.,rx),d=abs(x);
 float warp=sqrt(sat(1.-x*x));
 float v=y-34.*warp;
 if(y>394.)return;
 if(y> -5.&&abs(q.x)<163.){
  float grain=noise(q*1.32)-.5;
  float body=aa(max(max(v-352.,-v-21.),abs(q.x)-rx));
  vec3 paper=mix(rgb(0x9b7170),rgb(0xffe6bc),sm(-.98,.93,x));
  paper*=.70+.37*warp-.17*sm(.72,1.,x);
  paper+=ice*.43*pow(sat(-x),7.);
  paper+=amber*.56*pow(sat(x),9.);
  paper*=.72+.28*sm(24,80,v);
  paper*=1.-.28*band(v-339.,2.);
  paper+=ivory*.38*band(v-346.,3.);
  paper*=1.+.066*grain;
  paint(paper,body);
  float label=aa(max(max(v-276.,100.-v),abs(q.x)-rx-3.));
  vec3 sleeve=mix(rgb(0x074052),rgb(0x006c6d),.5+.5*x);
  sleeve*=.49+.59*warp;
  sleeve+=vec3(.06,.06,.043)*pow(sat(x),2.);
  sleeve*=.937+.054*cos(2.3*q.x)+.16*grain;
  sleeve+=peach*(.44*band(v-107.,1.5)+.55*band(v-269.,1.3));
  vec2 logo=vec2(asin(clamp(x,-1.,1.))*137.+(which==0?-21.:10.),v-162.);
  logo.x+=tableCamera().z*(which==0?.068:.059);
  float name=glyph((logo-vec2(-23.,69.))/42.,4)+glyph((logo-vec2(24.,69.))/42.,5);
  sleeve=mix(sleeve,ivory*.91,sat(moon(logo,36.)+name));
  paint(sleeve,label);
 }
 if(y> -104.&&y<78.){
  float ax=q.x/164.;
  float bulge=sqrt(sat(1.-ax*ax));
  float w=y-37.*bulge;
  vec3 plastic=mix(rgb(0x151a2a),rgb(0x503039),.5+.5*ax);
  plastic+=teal*pow(sat(-ax),7.)*.35+amber*pow(sat(ax),8.)*.52;
  plastic+=ice*.028*exp2(-abs(q.x+87.)/9.);
  // 下方止漏環、外緣倒角和上方的圓柱按深度依序遮蔽
  float foot=aa(max(abs(q.x)-160.,max(w-25.,-y-9.)));
  paint(plastic*.81+peach*.39*band(w-23.,1.8),foot);
  float ring=aa(max(abs(q.x)-164.,max(w-14.,-y-7.)));
  paint(plastic*.86+ice*.21*band(w-10.4,1.63),ring);
  float lidTop=length((q+vec2(0,7.))/vec2(164,37));
  paint(plastic*1.08+peach*.34*band((lidTop-.96)*38.,.92),aa((lidTop-1.)*46.));
  float m=q.x/141.;
  float upper=y-34.*sqrt(sat(1.-m*m));
  float cylinder=aa(max(abs(q.x)-141.,max(upper+14.,-53.-y)));
  vec3 side=plastic*(.72+.29*sm(-52,-14,upper));
  side+=ice*.165*band(upper+19.,1.);
  side+=peach*.091*band(upper+49.,.8);
  paint(side,cylinder);
  float topCirc=length((q+vec2(0,53.))/vec2(141,34));
  vec3 top=mix(rgb(0x292035),rgb(0x77454a),.5+.5*ax);
  top+=peach*band((topCirc-.96)*38.,1.45)*.55;
  top+=ice*.19*band((topCirc-.77)*38.,1.28);
  top*=1.-.29*sm(.63,.74,topCirc);
  paint(top,aa((topCirc-1.)*45.));
  // 兩個杯蓋的旋向不同，右杯開口朝鏡頭，蒸氣正好襯著暗藍色的夜空。
  vec2 port=which==0?leftPort:rightPort;
  vec2 notch=rot(-.123)*(q-port);
  paint(black,box(notch,vec2(21.,5.6),5.2));
  paint(peach*.21,box(notch+vec2(0,4.),vec2(15.,.85),.6));
  paint(black,circle(q-vec2(-port.x,-106.-port.y),2.));
  if(which==1)lidDew(col,notch);
 }
}
// 杯口的細氣流在逆光中散開。越靠近杯口越早斷流，最後一縷仍會向上飄。
void latteSteam(inout vec3 col,vec2 q,int i){
 vec2 jet=q-(i==0?leftPort:rightPort);
 float height=-jet.y;
 if(height<0.||height>570.)return;
 float t=SONG_TIME;
 float born=t-.00213*height;
 float hot=rev(22.26+i*.08,24.97+.32*i,born);
 if(hot<.0001)return;
 float x=jet.x;
 float h=height;
 vec2 f=vec2(x*.014+81.*i,(h-t*(146.+i*28.))*.0108);
 float flow=fbm(f*.66+vec2(0.,.25*t))-.5;
 float bend=h*(.123*sin(.017*h-2.25*t+2.42*i)+.082+.37*flow);
 float w=x+bend;
 float streaks=fbm(vec2(w*.034,f.y)+vec2(flow*2.8,.4*i));
 // 微涼時原本寬的霧帶退去，最後一絲比下層晚半秒左右散開。
 float width=(10.+.132*h)*mix(.555,1.,hot);
 float fine=sin(h*.026-t*3.12+4.*flow+i);
 float a=w+width*.58*fine;
 float b=w-width*.68*fine;
 float ribbon=.64*exp2(-sq(a/(.47*width)))+.4*exp2(-sq(b/(.36*width)));
 float veil=.49*exp2(-sq(w/(width*1.24)))*hot;
 float plume=(veil+ribbon)*sm(-2.,17.,h)*rev(139.,502.,h)*(.34+.81*sm(.19,.77,streaks));
 plume*=hot*(.88+.085*pc.voice);
 col+=mix(vec3(.69,.85,1.),vec3(1.,.83,.63),sm(-48.,75.,w))*(i==0?.49:.80)*plume;
}
#include "grip.glsl"
void cafe(inout vec3 col,vec2 p,int s,float u){
 vec4 cam=tableCamera();
 vec2 q=tableUV(p,cam);
 const vec2 a=vec2(339.,1180.-1.04*349.),b=vec2(752.,1089.-322.);
 vec3 front=cupProjection(a+vec2(0.,1.04*349.),cam,1.04);
 vec3 back=cupProjection(b+vec2(0.,322.),cam,.92);
 vec2 lid=back.xy-vec2(0.,back.z*350.);
 vec2 local=(p-lid)/back.z;
 Reach g=gesture();
 float cool=sm(22.39,26.25,SONG_TIME);
 float h=992.;
 if(q.y>h){
  vec2 f=vec2(q.x*.0024,(q.y-h)*.067);
  float n=fbm(f+noise(f)*.51);
  vec3 wood=mix(rgb(0x341c30),rgb(0x995139),n);
  wood*=.67+.16*noise(f*7.)+.17*noise(q*.81);
  wood*=1.-.52*band(mod(q.y-h,198.)-197.,1.2);
  wood+=peach*mix(.51,.27,cool)*bell(q-vec2(1039.,h),vec2(271,311))*(.46+n);
  wood+=teal*.42*bell(q-vec2(22.,h),vec2(144.,223.))*(.65+n);
  wood+=peach*.26*band(q.y-h-11.,2.);
  wood*=1.-.89*sm(h+125.,h+640.,q.y);
  wood*=1.-.65*bell(q-a-vec2(-14.,388.),vec2(194.,53.));
  wood*=1.-.62*bell(q-b-vec2(-14.,347.),vec2(182.,47.));
  float noiseX=(n-.5)*27.;
  for(int j=0;j<2;j++){
   vec2 foot=(q-(j==0?a:b))/(j==0?1.04:.92)-vec2(0.,349.);
   float z=length(foot/vec2(118.,40.));
   float thick=sm(-12,48,foot.y)*rev(44,272,foot.y);
   float v=(foot.x+noiseX)/(111.+max(0.,foot.y)*.116);
   vec3 paintcup=mix(rgb(0xf3c498),rgb(0x055861),sm(65,135,foot.y));
   paintcup+=peach*.27*band(v*128.-91.,6.);
   wood=mix(wood,paintcup,.19*rev(.75,1.18,abs(v))*thick*(.36+.71*n));
   wood*=1.-.81*rev(.86,1.38,z);
   wood*=1.-.41*bell(foot-vec2(-46.,29.),vec2(156.,65.));
  }
  wood*=.973+.048*noise(q*vec2(.034,.68));
  wood+=ivory*.009*pow(noise(q*vec2(.022,.42)),4.);
  wood+=teal*.11*streak(q-vec2(174.,h+103.),151.,32.)*n;
  vec2 arm=local-g.wrist-vec2(266.,364.);
  wood*=1.-.83*bell(arm,vec2(182.,73.));
  wood+=.050*amber*bell(arm-vec2(21.,76.),vec2(142.,67.))*n;
  col=wood*mix(vec3(1.),vec3(.77,.91,1.02),cool);
 }
 vec4 hidden=behindCup(local,g);
 col=hidden.rgb+col*(1.-hidden.a);
 coffee(col,p,lid,back.z,1);
 latteSteam(col,local,1);
 float shadow;
 vec4 hand=onCup(local,g,shadow);
 float paper=aa(abs(local.x)-bodyRadius(local.y)-3.)*range(31.,364.,local.y);
 col*=1.-vec3(.84,.96,.9)*paper*shadow;
 col=col*(1.-hand.a)+hand.rgb;
 // 對焦轉到被握住的杯子，前杯留在近處。光圈取樣只偏移前景。
 float defocus=sm(21.03,22.99,SONG_TIME);
 float j=float(pc.sampleIndex)+.5;
 vec2 offset=rot(2.39996*j)*vec2(13.*defocus*sqrt(j/float(pc.samples)),0.);
 vec2 left=front.xy-vec2(0.,front.z*349.);
 coffee(col,p+offset,left,front.z,0);
 latteSteam(col,(p+offset-left)/front.z,0);
}
