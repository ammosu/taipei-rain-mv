// 從發光體往下投影的霧。用四片不同深度的密度場累積散射和透射率。
// light.xy 是光源相對座標，spread 控制錐角，beam 為逆光中較細的光束。
vec2 mistCone(vec2 light,float lean,float spread){
 float y=max(0.,light.y);
 float x=light.x+lean*y;
 float depth=sm(-16.,28.,light.y)*rev(590.,1414.,y);
 if(depth<.001||abs(x)>350.+spread*y*2.2)return vec2(0.);
 float thickness=0.,trans=1.,beam=0.;
 vec2 wind=vec2(T*.22-.05*pose(0).y,-T*.074);
 vec2 point=vec2(light.x*.0039,light.y*.0095)+wind;
 for(int k=0;k<4;k++){
  float z=float(k)-1.5;
  vec2 tile=point+vec2(z*5.21,z*14.18);
  float n=.31+.56*noise(tile)+.31*noise(tile*2.38);
  float width=54.+spread*y+.077*y*z;
  float axis=(x-.049*y*z+z*5.)/width;
  float ray=noise(vec2(axis*7.+.081*T,z*18.+y*.00086));
  float scatter=exp2(-sq(axis)*2.66)*n*(.059+.153*ray);
  beam+=scatter*trans;
  thickness+=trans*exp2(-sq(axis)*.86)*.068*n;
  trans*=1.-scatter;
 }
 return vec2(thickness,beam)*depth*exp2(-y/493.);
}
// 光源在每一個場景中的實際畫面座標，讓霧、雨和反射都指回同一盞燈。
vec2 bridgeLamp(int s,float u,float h){
 return s==9?quayLamp():bridgeLight();
}
vec3 atmosphere(inout vec3 col,vec2 p,int s,float u,float h){
 vec4 e=pose(PULSE);
 vec3 illumination=ice*.49;
 vec3 scatter=vec3(0.);
 if(s==5||s==9){
  vec2 lamp=p-bridgeLamp(s,u,h);
  vec2 fog=mistCone(lamp,s==5?.184:-.148,.47);
  float halo=(.29*glow(lamp,269.)+1.39*fog.y+fog.x);
  float power=s==5?1.29+.34*e.z:1.07;
  scatter+=peach*power*(fog.x*.22+fog.y*.36);
  illumination+=ivory*halo*3.72*power;
  illumination+=teal*.59*bell(p-vec2(786.,806.),vec2(210,431));
  if(s==5)illumination+=vec3(.46,.22,.37)*(.44+.63*e.x);
 }else if(s==2){
  vec2 local=p-vec2(498.,h-436.);
  illumination+=ivory*bell(local,vec2(611,328))*1.05;
  vec2 head=p-cabToStreet(vec2(1896.,457.),h);
  illumination+=ivory*3.*bell(head,vec2(217.,119.));
  illumination+=pink*1.1*bell(p-vec2(1027.,437.),vec2(111.,369.));
  float inFog=bell(local-vec2(0,283.),vec2(800,194));
  scatter+=peach*inFog*fbm(p*vec2(.0021,.011)+T*vec2(.4,-.08))*.079;
 }else if(s==1){
  vec2 a=p-trackLamp(u,h);
  illumination+=ivory*bell(a,vec2(259,99))*2.73;
  illumination+=pink*bell(p-vec2(790.,677.),vec2(359.,447.))*.67;
 }else if(s==7){
  if(pc.frame<CROSSING_IN){
   illumination+=mix(pink*(1.09+e.z),aqua*(.81+.68*e.y),sm(188.,868.,p.x));
   illumination+=peach*bell(p-vec2(534.,h-67.),vec2(155.,174.))*2.;
  }else{
   illumination+=mix(teal,peach,sm(38.,989.,p.x))*.79;
  }
 }else{
  illumination+=mix(ice*.31,peach,sm(329.,1031.,p.x))*(.44+.82*e.x);
  illumination+=ivory*bell(p-vec2(877.,788.),vec2(238,437))*(1.1+1.69*e.z);
 }
 // 貼地的薄霧，明暗帶隨風漂移，保留字幕位置的暗部。
 if(h<2000.&&s!=7){
  float edge=h-p.y;
  if(edge> -102.&&edge<392.){
   float fog=fbm(p*vec2(.0027,.014)+vec2(.59*T,-.149*T));
   float density=sm(-99.,5.,edge)*rev(27.,386.,edge)*sm(.24,.82,fog);
   scatter+=mix(ice,peach,sm(100,850,p.x))*density*(s==9?.053:.083);
  }
 }
 col+=scatter;
 return illumination;
}
// 雨滴以世界空間的落距來索引。風和攝影機移動改變斜率，不能使水滴跳回起點。
vec3 rainfall(vec2 p,vec3 lit,int s,float h,bool front){
 vec3 col=vec3(0.);
 float wind=pose(0).y;
 vec4 pulse=pose(PULSE);
 float lean=.202+.043*sin(T*.74)+.067*wind;
 float strength=s==9?.76:s>=5?1.22:1.;
 if(s>=5&&s<9)strength*=.82+.34*pc.air+.26*pulse.z;
 if(s==7&&pc.frame>=CROSSING_IN)lean=.068;
 if(front)strength*=.78-.44*bell(p-vec2(531.,841.),vec2(371.,406.));
 if(!front)strength*=.94+.23*pc.air;
 for(int i=0;i<(front?2:4);i++){
  float z=front?float(i+4):float(i);
  float seed=z*47.834+16.;
  vec2 d=vec2(21.+z*z*9.7,112.+z*z*38.);
  float slope=lean+.019*(z-1.)+.025*sin(z*31.+T*.67);
  float bend=17.*sin(p.y*.0017+T*1.16+z*6.)+8.*wind;
  vec2 q=p;
  float rainZ=front?(-1.09-1.13*float(i)):(7.6-2.31*z);
  if(s==9)q=opticalAxis+(p-opticalAxis)*((railDistance()+rainZ)/(4.26+rainZ));
  if(s==5)q=B_AXIS+(p-B_AXIS)*((bridgeDistance()+rainZ)/(3.91+rainZ));
  q.x+=slope*(q.y-798.)+bend+seed*103.;
  float k=floor(q.x/d.x);
  float vel=(742.+z*377.)*(.81+.56*h1(k+seed));
  q.y+=h1(k+seed*1.34)*3147.-T*vel;
  vec2 id=floor(q/d);
  vec2 a=h2(id+seed);
  vec2 b=h2(id+seed*.731);
  vec2 r=(fract(q/d)-.16-.68*a)*d;
  float focus=front?(2.5+7.4*sq(b.x)+3.5*float(i)):.53+z*.224;
  float len=(11.+z*z*3.86)*(.57+.71*b.y);
  float tail=sat(.5-.5*r.y/len);
  float fall=exp2(-sq(r.x/(focus*(1.18-.52*tail)))*1.74)*rev(.19,1.04,abs(r.y/len));
  fall*=.52+.54*sm(.13,.84,1.-tail);
  if(front)fall*=.51;
  float trace=exp2(-sq((r.y-.61*len)/(.19*len))-sq(r.x/focus));
  float gate=step(.093+.096*z,b.y);
  float visible=rev(h-98.+58.*z,h+240.+155.*z,p.y);
  if(s==9)visible=rev(-18.,3.,p.y-projectQuay(vec3(0.,0.,rainZ)).y);
  if(s==5)visible=rev(-14.,5.,p.y-bridgeFloor(rainZ));
  if(s==7)visible=pc.frame<CROSSING_IN?.43:.65;
  float density=(.054+z*.033)*(.34+1.29*b.x*b.x);
  col+=(lit+mix(ice,peach,a.x)*.13)*gate*(fall+trace*.53)*visible*density;
 }
 if(!front&&s!=7){
  // 逆光裡的細小雨線。遠處速度較慢、排列較密，過了護欄就被地面遮住。
  vec2 film=vec2(p.x+(p.y-1000.)*(lean-.053)+13.*wind,p.y);
  film.y-=T*521.+1177.*h1(floor(film.x/11.));
  film/=vec2(11.,97.);
  vec2 seed=h2(floor(film));
  vec2 linePt=fract(film)-.18-.64*seed;
  float stroke=exp2(-d2(linePt/vec2(.051,.151)));
  col+=lit*(.039+.136*seed.x)*stroke*rev(h-251.,h+12.,p.y);
 }
 return col*strength;
}
// 潮濕路面沿著深度拉長反射。亮點取自正片街景，石縫與細水波破壞完整的倒像。
vec3 pavement(vec2 p,vec2 w,float h,float d,float wet,vec2 ripple,int s,float u){
 float grains=noise(w*vec2(.034,.089)+vec2(.49*T,-.84*T));
 float facets=noise(w*vec2(.012,.185)+vec2(-.88*T,.51*T));
 float broken=sm(.17,.76,grains*.65+facets*.45);
 float shift=(grains-.53)*47.+(facets-.5)*31.+ripple.x*26.;
 float lengthening=sm(4.,418.,d);
 float dx=shift*(.22+lengthening);
 vec3 spec=vec3(0.);
 for(int i=0;i<6;i++){
  float r=(float(i)-2.5)/2.5;
  float z=max(8.,d*(1.+.51*r)+(facets-.52)*74.);
  vec3 here=sampleWorld(vec2(p.x+dx+11.*r*facets,(s==9||s==5)?h+z:h-z));
  spec+=max(here-.069,vec3(0.))*.16667;
 }
 spec*=.32*broken;
 if(s==5||s==9){
  float x=p.x-bridgeLamp(s,u,h).x+dx;
  float stripe=exp2(-abs(x)/(29.+.076*d));
  float thin=exp2(-abs(x)/(3.2+.029*d));
  spec+=(s==9?.54:1.)*mix(amber,ivory,broken)*(.066*stripe+.72*broken*broken*stripe+.29*thin)
     *(.19+.81*sm(71.,469.,d))*sm(.17,.54,grains);
  // 車道在鞋尖旁的淺水帶形成散開的反光，往前漸暗。
  float rr=abs(mod(p.x+dx*.52+u*137.,179.)-89.);
  spec+=mix(teal,amber,sat(.48+sin(floor((p.x+dx*.52+u*137.)/179.)*5.51)))
        *exp2(-rr/14.-d/216.)*broken*.29;
 }
 float kick=sm(.42,.95,facets+max(ripple.x,ripple.y)*.16);
 spec+=ice*(.029+spec*.61)*kick*kick*sm(.31,.69,grains);
 return spec*sm(.0,39.,d)*(.32+.68*wet);
}
