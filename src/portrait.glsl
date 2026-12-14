// 眼眶跟著上眼瞼打開，瞳孔內有遠方路燈的反射
void eye(inout vec3 col,vec2 a,float open,float tension){
 if(any(greaterThan(abs(a-vec2(1020.,666.)),vec2(62.,57.))))return;
 float look=sm(48.3,49.1,T)+.69*sm(32.6,32.79,T)*rev(33.57,33.77,T)-.83*sm(3.31,3.64,T)*rev(4.04,4.5,T);
 look+=.54*sm(2.45,2.59,T)*rev(2.94,3.12,T)-.66*sm(33.84,34.09,T)*rev(34.48,34.74,T);
 float glance=.74*sm(3.76,3.91,T)*rev(4.64,5.02,T)-.7*sm(32.27,32.58,T)*rev(33.1,33.38,T)+.44*sm(33.64,33.74,T);
 float x=(a.x-988.)/64.,v=sat(x);
 float arc=4.*v*(1.-v);
 float lash=665.+11.*arc-3.*v-32.*open*arc-5.*open;
 float lower=664.+11.*arc-2.*v+2.*open*arc;
 float browY=631.-10.*arc+6.*v-tension*(4.+10.*v)+open*3.+look*2.-2.1*sin(T*2.9);
 float y=a.y;
 vec3 ink=rgb(0x281327);
 
 float edge=range(987.,1052.,a.x);
 float brow=band(y-browY,2.9*sqrt(1.-v)+.42)*edge;
 paint(rgb(0x3c1a31),brow*.94);
 float shadow=bell(a-vec2(1018.,653.),vec2(38,19));
 col*=1.-shadow*(.32+.21*open);
 paint(rgb(0x863747),band(y-lash+5.4,.71)*edge*.64*arc);
 vec3 sclera=mix(rgb(0xbb7970),rgb(0xffc59e),sm(636,675,y));
 float inner=aa(max(y-lower,lash-y))*edge*sm(.0,.12,open);
 vec2 iris=(a-vec2(1027.+5.1*look+5.*glance,656.-7.*look+1.2*sin(T*.97)))/vec2(12.3,19.3);
 float r=length(iris);
 vec3 color=mix(rgb(0x211426),rgb(0x805052),sm(-.3,1.,iris.y));
 color+=teal*.19*sm(.21,.89,iris.y);
 color*=1.-.82*rev(.47,.54,r);
 color*=1.-.68*sm(.71,.97,r);
 color+=amber*.29*bell(iris-vec2(.34,.43),vec2(.22,.30));
 color+=ice*2.1*bell(iris-vec2(.03+.12*sin(T*4.),-.3),vec2(.22,.16));
 color+=peach*.67*bell(iris-vec2(-.38+.09*sin(T*2.1),-.01),vec2(.076,.23));
 color+=ice*(.042+.099*pc.beat)*band(r-.69,.075)*sm(.0,.41,iris.y);
 color+=ivory*bell(iris-vec2(.45,-.14),vec2(.086,.082));
 color+=teal*.59*bell(iris-vec2(-.55,.47),vec2(.17,.14));
 paint(mix(sclera,color,rev(.95,1.04,r)),inner);
 paint(rgb(0x882337),band(y-lower,.99)*edge*arc*.73);
 float l=band(y-lash,(1.4+2.87*v+arc)*(.89+.11*open))*edge;
 l=max(l,line(a,vec2(1042.,668.-23.*open),vec2(1058.,656.-6.*open),1.46));
 l=max(l,line(a,vec2(1049.,663.-13.*open),vec2(1053.,654.-4.*open),1.2));
 for(int i=0;i<5;i++){
  float f=float(i)/4.;
  float u=.68+f*.29,z=4.*u*(1.-u),sx=988.+64.*u;
  float sy=665.+11.*z-3.*u-32.*open*z-5.*open;
  l=max(l,line(a,vec2(sx,sy),vec2(sx+5.+3.*f,sy-(4.+6.*f)*(.36+.53*open)),.55+.31*f));
 }
 paint(ink,l);
 col+=peach*.079*bell(a-vec2(1032.,686.),vec2(21.,5.7))*open;
 col+=cherry*.06*bell(a-vec2(1008,701),vec2(34,15));
 col+=peach*.61*band(y-lower-3.,.78)*range(1022.,1038.,a.x)*(.36+.64*open);
}
// 月牙耳墜和雨滴
// 細髮各自有慣性。根部固定，髮尾受側風牽引。
void bangs(inout vec3 col,vec2 a,float wind){
 if(a.x<701.||a.x>1060.||a.y<506.||a.y>959.)return;
 float windAmt=shot()==0?.16:1.;
 float head=sin(.93*T+wind)*windAmt;
 for(int i=0;i<5;i++){
  float n=float(i);
  float v=sat((a.y-(527.+n*13.))/(297.-n*11.));
  float phase=T*(2.46+n*.19)+n*.94-v*3.38;
  float wiggle=(.64*sin(phase)+.27*sin(phase*1.63))*windAmt;
  float offset=(24.*wiggle-22.*wind*windAmt+12.*head)*v*v;
  float x=988.+15.*sin(n*31.)-(32.+n*5.)*sin(v*2.56)-v*n*5.+offset;
  if(i==1)x=1007.-38.*sin(v*3.48)-14.*v+offset*.74;
  if(i==2)x=945.-71.*v-13.*sin(v*5.53)+offset*.88;
  if(i==3)x=879.-108.*v+41.*sin(v*3.42)+offset*1.53;
  if(i==4)x=1020.-56.*v-18.*sin(v*4.6)+offset*.57;
  float w=(i==1?1.67:i==0?2.73:1.28)*(1.-v*.83);
  float inner=sm(.0,.12,v)*rev(.72,1.,v);
  float d=a.x-x;
  float shadow=rev(.0,w+1.95,abs(d-2.8))*inner;
  col*=1.-.20*shadow;
  float cover=rev(-.33,.44,abs(d)-w)*inner;
  vec3 dark=rgb(0x211327)+rgb(0x5d3150)*.42*sm(.32,.89,v);
  paint(dark,cover*.90);
  col+=vec3(.129,.041,.035)*inner*rev(.1,.82,abs(d+w-.28))*exp2(-sq((v-.23-.02*n)/.17));
 }
}
void jewelry(inout vec3 col,vec2 p,float wind){
 if(any(greaterThan(abs(p-vec2(909.,784.)),vec2(49.,60.))))return;
 vec2 q=p-vec2(913,749);
 q=rot(pose(1).z)*q;
 float g=.52+.12*pc.hit+.15*sin(T*6.3)+.39*pc.beat;
 vec3 gold=peach*.81+ivory*g*.71;
 paint(rgb(0x6d3b43),circle(q,7.6));
 paint(gold,circle(q,5.2));
 paint(gold*.55,line(q,vec2(0,3),vec2(0,58),1.2));
 paint(gold,line(q,vec2(1,27),vec2(1,46),.55));
 vec2 m=rot(-.31)* (q-vec2(0,64));
 paint(gold,moon(m,13.4));
 col+=glow(q,4.1)*ivory*.44;
 col+=glow(m+vec2(6,-6),3.1)*ivory*g;
 float sparkle=pow(sat(pc.beat),3.)*sm(30.71,31.47,T);
 vec2 crossLight=rot(.23)*(q-vec2(-6.,65.));
 float ray=streak(crossLight,.63,7.3)+streak(crossLight.yx,.65,8.1);
 col+=ivory*ray*.57*sparkle;
}
float wetBead(inout vec3 col,vec2 p,float r,float intensity){
 vec2 q=p/vec2(r,r*1.31);
 q.x*=1.-q.y*.21;
 float d=length(q);
 float m=rev(.82,1.05,d);
 float light=bell(q-vec2(.33,-.56),vec2(.28,.19))+.38*bell(q-vec2(-.09,.64),vec2(.72,.24));
 col=mix(col,col*vec3(.73,.83,.88)+ice*(.13+.09*q.y),m*intensity);
 col+=ice*(light*1.61+.21*rev(.02,.12,abs(d-.86)))*intensity;
 return intensity*m;
}
void tear(inout vec3 col,vec2 a){
 if(T<34.2||T>38.6||abs(a.x-1020.)>64.)return;
 float fall=sm(35.58,38.12,T);
 float drop=max(T-38.13,0.);
 float y=676.+156.*fall+745.*drop*drop;
 float x=1028.-12.*sin(fall*pi)+22.*pow(fall,4.);
 float f=sat((a.y-676.)/156.);
 float prevX=1028.-12.*sin(f*pi)+22.*pow(f,4.);
 float v=sm(34.28,35.92,T)*rev(38.13,38.19,T);
 float path=rev(.5,3.,abs(a.x-prevX))*range(675.,min(y,830.),a.y);
 col+=ice*(.078+.047*sin(a.y*.145))*path*v;
 col+=peach*bell(a-vec2(1026.,676.),vec2(9.2,2.2))*.29*v;
 wetBead(col,a-vec2(x,y),2.4+3.8*v,v);
}
#include "cloth.glsl"
#include "umbrella.glsl"
vec4 actor(vec2 p,vec2 origin,float zoom,float wind){
 int s=shot();
 vec2 a=shoulderCoord((p-origin)/zoom+vec2(1000.,0.),wind);
 if(s==5)a=balance(a,false);
 vec2 stick=sideRod(a);
 vec2 umbrella=sideRoof(stick);
 vec4 b=s==0?vec4(0):layerAt(umbrella,zoom,3584,vec4(0,0,2047,753));
 vec2 body=headCoord(a,s);
 vec2 coat=coatCoord(a);
 vec4 base=layerAt(coat,zoom,0,vec4(0,786,1770,3400));
 vec4 profile=layerAt(body,zoom,PROFILE_ROW,vec4(0,375,1146,1327));
 vec4 stray=strayHair(body,zoom,s==0?.09:.91);
 vec4 c=overInk(profile,overInk(stray,base));
 vec2 scarf=a-vec2(2.3*wind,-2.2*sin(T*2.13));
 if(s!=0)c=overInk(silkTail(scarf,zoom),c);
 vec4 collar=layerAt(scarf,zoom,SCARF_ROW,vec4(680.,799.,1120.,1112.));
 c=overInk(collar,c);
 float headVis=(1.-collar.a);
 if(s!=0){
  vec2 hand=fingerCoord(a,stick+vec2(1200.,1086.),s);
  vec4 arm=layerAt(hand,zoom,ARM_ROW,vec4(685,521,1308,1605));
  vec4 behind=canopyInside(umbrella);
  c=overInk(c,behind);
  vec4 rod=metalStem(stick,-sideLength,8.,11.);
  rod=overInk(slidingCollar(umbrella),rod);
  c=overInk(rod,c);
  c=overInk(arm,c);
  headVis*=1.-arm.a;
  dryZone=rainShadow(umbrella,.28);
 }
 vec4 v=c;
 vec3 ink=v.rgb/max(v.a,.0001);
 vec3 shade=ink*ink;
 shade*=1.+.075*pc.voice;
 shade+=vec3(.002,.004,.009)*sm(440,2800,a.y);
 shade+=cherry*(.036+.012*pc.bass)*bell(a-vec2(989,753),vec2(430,431));
 shade+=teal*.057*bell(a-vec2(420,1349),vec2(345,727));
 shade+=amber*.032*sm(1065,1450,a.x);
 // 斜擦過的燈光和傘下的柔影
 if(c.a>.1){
  float eyeOpen=.96;
  if(s==6)eyeOpen=rev(34.66,35.24,T)*(.92-.26*sm(33.84,34.56,T));
  if(s==8)eyeOpen=sm(48.26,49.03,T)*.87;
  if(s==0)eyeOpen=rev(4.48,5.13,T)*.89;
  eyeOpen*=1.-sm(3.37,3.50,T)*rev(3.53,3.72,T);
  eyeOpen*=1.-.99*sm(33.18,33.26,T)*rev(33.31,33.48,T);
  eyeOpen*=1.-sm(29.82,29.99,T)*rev(30.05,30.27,T);
  shade*=1.-.22*bell(body-vec2(1004,523),vec2(302,173));
  shade*=1.-.16*bell(body-vec2(963,824),vec2(124,74));
  eye(shade,body,eyeOpen,.14+.76*sm(33.9,35.73,T));
  bangs(shade,body,wind);
  jewelry(shade,body,wind);
  tear(shade,body);
  if(body.x>1028.&&body.x<1096.&&body.y>736.&&body.y<791.){
   float exhale=sm(32.9,33.9,T)*rev(34.28,35.21,T);
   exhale+=sm(47.21,48.97,T)*rev(49.88,50.85,T);
   vec2 m=body-vec2(1061.,762.);
   float lip=rev(.75,1.1,length(vec2(m.x/16.3,(m.y-.071*m.x)/(1.1+exhale*1.6))));
   shade=mix(shade,rgb(0x572036),lip*exhale*.88);
  }
  if(body.y>773.&&body.y<869.&&body.x>839.)shade+=amber*.06*bell(body-vec2(1066,812),vec2(52,37));
  if(body.y>898.&&body.y<1330.){
   float cloth=rev(.04,.16,abs(fract((body.y+.29*body.x)/4.)-.5));
   shade*=1.-cloth*.10*sm(.06,.22,shade.r)*rev(.04,.11,shade.g);
  }
  float rim=max(0.,profile.a-layerAt(body+vec2(4,-1.5),zoom,PROFILE_ROW,vec4(0,375,1146,1327)).a);
  shade+=mix(teal,peach,sm(711,1065,body.x))*rim*headVis*(.48+.3*pc.bass);
  float streakY=552.+36.*sin(.009*body.x+T*.72)+14.*wind;
  float ribbon=bell(body-vec2(822.,streakY),vec2(150.,31.));
  shade+=vec3(.126,.037,.068)*ribbon*(.48+.45*noise(body*.052))*headVis*profile.a;
  if(s==6||s==8){
   // 車窗透出的光沿著臉頰與外套掃過，速度跟著隔拍的鼓點。
   vec4 a=beatEvent(1);
   float axis=p.x+.36*(p.y-954.)-1427.+a.x*1470.;
   float brush=.76*exp2(-sq(axis/143.))+.27*exp2(-sq((axis-352.)/71.));
   shade+=vec3(1.,.61,.28)*(.058+shade)*a.y*brush*.84;
   shade+=ice*pose(PULSE).z*rim*headVis*.94;
  }
 }
 if(s!=0){
  // 近側布沿在所有髮絲前，內側骨架在頭後。傘下上半臉接受一層柔和的紅色反射。
  float penumbra=rev(617.,891.,umbrella.y);
  shade*=1.-vec3(.18,.26,.223)*penumbra;
  shade+=vec3(.016,.003,.005)*penumbra;
 }
 if(b.a>0.){
  vec3 awning=sq(b.rgb/max(b.a,.0001));
  awning+=vec3(1.,.108,.029)*(.19+.11*pc.bass)*bell(umbrella-vec2(1478,278),vec2(711,334));
  float satin=noise(umbrella*vec2(.031,.011));
  awning*=1.+(satin-.5)*.089;
  float rib=band(umbrella.x-(1004.+.218*umbrella.y),.93);
  awning+=amber*streak(umbrella-vec2(1390.,383.),51.,322.)*.069;
  awning+=peach*.11*rib;
  awning+=peach*.34*pose(PULSE).z*bell(umbrella-vec2(1560.,226.),vec2(563.,277.));
  // 在傘布上留下一道水亮的流痕
  float radial=atan(umbrella.x-1001.,umbrella.y-49.);
  float along=length(umbrella-vec2(1001,49));
  float bandN=floor(radial*71.);
  vec2 stream=vec2(radial*71.,along/151.-T*(.49+.48*h1(bandN+61.))-.41*h1(bandN));
  vec2 h=h2(floor(stream)+81.);
  vec2 q=fract(stream)-vec2(.24+.52*h.x,.50);
  q.x+=sin(along*.027+bandN)*.04;
  float lead=bell(q,vec2(.092,.023));
  float trace=bell(q+vec2(0,.117),vec2(.041,.134));
  float t=(lead+.097*trace)*step(.54,h.y)*sm(98,445,along);
  awning+=ivory*t*(.47+.41*pc.hit+.38*pc.beat);
  float alpha=b.a+c.a*(1.-b.a);
  shade=mix(shade,awning,b.a/max(.0001,alpha));
  v.a=alpha;
 }
 return vec4(shade,v.a);
}
void reflection(inout vec3 col,vec2 p,float u){
 // 雙層玻璃的兩道反射，焦點逐漸轉到窗外
 float opacity=sm(1.27,2.79,T)*rev(4.82,7.16,T);
 p=windowFrame(p);
 vec2 origin=vec2(284.+pose(SLING).z,-867.+pose(SLING).w);
 float z=2.41+.073*u;
 vec4 c=actor(p,origin,z,.03);
 float mask=c.a*bell(p-vec2(303.,809.),vec2(441,555))*opacity;
 vec3 mirror=c.rgb*vec3(.82,.64,.70)+teal*.056;
 vec3 ghost=col*.27+mirror*.61;
 col=mix(col,ghost,mask*.95);
 vec2 a=(p-origin)/z+vec2(1000,0);
 col+=peach*.079*glow(a-vec2(1044.,696.),44.)*mask;
}
void drip(inout vec3 col,vec2 p,vec2 origin,float zoom,float wind){
 vec2 q=(p-origin)/zoom+vec2(1000.,0.);
 vec2 a=sideRoof(sideRod(shoulderCoord(q,wind)));
 // 凝聚、拉長、脫離傘緣，自由落下
 for(int i=0;i<3;i++){
  vec2 point=i==0?vec2(1144,655):i==1?vec2(1577,637):vec2(625,640);
  float t=fract(T*(.76+.18*i)+float(i)*.49);
  float drop=max(t-.44,0.);
  if(i==2&&t>.44)continue; // 面向頭髮的布沿只凝結水珠，水沿傘骨流向外端。
  vec2 v=rot(-sideTilt())*((a-point)*sideSize)+vec2(52.*drop*drop,-13.*t-4106.*drop*drop);
  v.y/=1.+drop*6.;
  float radius=(1.2+4.7*sm(.0,.41,t))*(i==2?rev(.235,.44,t):1.);
  if(radius>.01&&abs(v.x)<16.&&abs(v.y)<26.)wetBead(col,v,radius,sm(.05,.35,t)*rev(.89,1.,t));
 }
}
#include "turn.glsl"
#include "back.glsl"
void heroine(inout vec3 col,vec2 p,int s,float u,float h){
 if(s==9){

  backShot(col,p,u,h);
  return;
 }
 if(s==8&&pc.frame>=TURN_IN){turnShot(col,p);return;}
 float zoom;vec2 origin;bool wide=s==5;
 if(s==5){
  vec4 view=bridgeView();
  zoom=.223*view.z;
  h=view.y;
  origin=vec2(view.x,h-zoom*3276.);
 }else if(s==6){
  // 闔眼時連續推鏡，始終以眼角為追焦點，避免臉部位置跳動。
  float k=smoothP(sm(35.433,38.57,T));
  float dolly=sm(34.51,36.25,T);
  float z1=1.14+.64*u,z2=3.49+.63*k;
  zoom=exp(mix(log(z1),log(z2),dolly))*(1.+.013*pose(PULSE).w);
  vec2 nearEye=vec2(492.-81.*u,831.-z1*717.+40.*u)+z1*vec2(28,676);
  vec2 endEye=vec2(478.-103.*k,754.-z2*694.-139.*k)+z2*vec2(28,676);
  origin=mix(nearEye,endEye,dolly)-zoom*vec2(28,676);
 }else{
  float k=sm(45.79,47.95,T);
  zoom=(2.79-.801*k)*(1.+.004*pose(PULSE).w);
  vec2 palm=mix(vec2(1200.,1086.),handleAt(),.49)-vec2(1000.,0.);
  origin=vec2(672.-27.*k,973.+142.*k)-zoom*palm;
 }
 float wind=pose(0).y;
 vec2 q=p;
 if(wide&&p.y>h){
  float w=(noise(pavingCoord(p,s,u,h)*vec2(.019,.27)+T*.94)-.5)*sm(1.,93.,p.y-h);
  q=vec2(p.x+w*24.,2.*h-p.y+w*46.);
 }
 vec4 a=actor(q,origin,zoom,wind);
 silhouette=a.a;
 if(wide&&p.y>h){
  dryZone=0.;
  paint(a.rgb*.52,a.a*.69*rev(23,633,p.y-h));
 }else{
  paint(a.rgb,a.a);
  if(!wide)drip(col,p,origin,zoom,wind);
  if(s==6&&T>38.13){
   float t=max(T-38.13,0.);
   float time0=38.13;
   float tilt=pose(0).z;
   vec2 start=rot(-tilt)*vec2(135,-41)+vec2(915,873);
   vec2 cq=origin+zoom*(start-vec2(1000.,0.)+vec2(.57*(7.1*sin(1.82*time0)+wind*12.3),-pose(0).x));
   cq+=vec2(-93.*t,3478.*t*t);
   vec2 drop=(p-cq)/vec2(1.,1.+1.56*t);
   wetBead(col,drop,24.*rev(.24,.52,t),sm(0.,.05,t));
  }
 }
 if(wide){
  vec2 foot=p-vec2(origin.x-23.*zoom,h-5.*zoom);
  col*=1.-.78*bell(foot-vec2(-227.,-4.)*zoom,vec2(166.*zoom,4.1));
  col*=1.-.79*bell(foot-vec2(112.,-16.)*zoom,vec2(161.*zoom,4.1));
  col*=1.-.81*bell(foot,vec2(405.*zoom,12.));
 }
}
