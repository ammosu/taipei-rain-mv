// 回望，在同一張臉上分開計算遠眼、近眼的透視縮短、視線和眼瞼。
void secondEye(inout vec3 col,vec2 p,vec2 center,float w,bool farEye,float opened,float turn,vec2 sight){
 vec2 q=p-center;
 float side=farEye?-1.:1.;
 float x=q.x*side/w;
 if(abs(x)>1.59||abs(q.y)>128.)return;
 float e=clamp(x,-1.,1.);
 float arc=1.-e*e;
 float taper=sqrt(arc);
 float y=q.y;
 float lower=6.5*e+arc*17.+.5;
 float upper=lower-opened*(arc*36.+taper*29.)*(1.-.116*e);
 float span=aa(abs(q.x)-w);
 float tail=rev(1.,1.36,abs(x));
 float arcEyebrow=-85.+11.*sq(x+.1)+(-5.3-7.*(1.-turn))*x+8.*opened+6.*sm(49.5,50.87,T);
 float brow=arcEyebrow+8.*sm(-1.18,-.63,-x);
 float thickness=(6.1+.86*x)*sm(-1.4,-.37,x)*rev(.67,1.1,x);
 col*=1.-.19*bell(vec2(x,y+37.),vec2(.93,28.));
 paint(rgb(0x4a2333),band(y-brow,thickness)*range(-1.35,1.06,x)*rev(.9,1.19,x));
 paint(rgb(0x512038),band(y-upper+14.,1.49)*span*arc*.63);
 paint(rgb(0x9b4953),band(y-upper+21.,1.)*span*arc*.32);
 float inside=aa(max(y-lower,upper-y))*span*sm(.0,.14,opened);
 vec3 white=mix(rgb(0xb26a67),rgb(0xffddba),sm(-36.,14.,y));
 white*=.63+.36*sm(0.,19.,y-upper);
 float irisSize=farEye?33.5:38.;
 vec2 iris=(q-vec2(sight.x*irisSize+(farEye?-8.:5.),-8.+sight.y*24.))/vec2(irisSize,44.);
 float d=length(iris);
 float phi=atan(iris.y,iris.x);
 vec3 irisCol=mix(rgb(0x190f2b),rgb(0x985454),sm(-.51,.96,iris.y));
 irisCol+=teal*.24*sm(.13,.93,iris.y);
 irisCol*=.94+.06*sin(phi*29.-d*4.)+.03*cos(phi*61.);
 irisCol*=1.-.82*sm(.76,.96,d);
 irisCol*=1.-.91*rev(.4,.51,d);
 irisCol+=vec3(.64,.27,.1)*bell(iris-vec2(-.23,.64),vec2(.43,.13));
 irisCol+=teal*.42*bell(iris-vec2(.39,.47),vec2(.18,.09));
 irisCol+=peach*.32*exp2(-sq((d-.51)/.061))*sm(.11,.41,iris.y);
 // 濕潤角膜反射燈列，隨火車而移
 vec2 g=iris-vec2(.28+.19*sin(3.*T),-.31+.04*sight.y);
 irisCol+=ice*2.71*bell(g,vec2(.158,.108));
 irisCol+=ivory*1.9*bell(g-vec2(.226,.094),vec2(.063,.062));
 irisCol+=peach*.21*bell(g+vec2(.77,-.263),vec2(.075,.188));
 vec2 city=g+vec2(.78,-.14);
 float windows=band(mod(city.x+.017*T,.14)-.07,.025)*rev(.026,.058,abs(city.y));
 irisCol+=peach*(.21+.54*pc.beat)*bell(city,vec2(.33,.11))*windows;
 irisCol+=teal*.45*bell(iris-vec2(.12,.68),vec2(.077,.041));
 paint(mix(white,irisCol,rev(.949,1.,d)),inside);
 float wet=rev(.23,1.,abs(x-.02))*span;
 paint(rgb(0x9c424b),band(y-lower,1.34)*span*taper*.96);
 col+=peach*.36*band(y-lower-2.7,1.07)*wet;
 col+=ivory*bell(q-vec2(-w*.32*side,lower+3.),vec2(11.,1.67))*.43;
 // 上眼瞼曲線在眼尾延伸，睫毛依開合角度轉動
 float lash=band(y-upper-1.,(2.92+4.3*taper-2.23*e))*span;
 vec2 tailP=vec2(q.x*side,y);
 float yTip=-4.-23.*opened;
 vec2 sweep=tailP-vec2(-w+1,-6.);
 vec2 tip=vec2(-18.,yTip+6.);
 float param=sat(dot(sweep,tip)/dot(tip,tip));
 lash=max(lash,aa(length(sweep-tip*param)-4.4*(1.-param)));
 for(int j=0;j<7;j++){
  float n=float(j)/6.;
  float v=-.99+.52*n;
  float l=1.-v*v;
  float h=6.5*v+l*17.+.5-opened*(l*36.+sqrt(l)*29.)*(1.-.116*v);
  vec2 a=vec2(w*v,h),delta=vec2(-21.+8.*n,-(18.-4.*n)*(.11+.87*opened)+9.*(1.-opened));
  vec2 rel=tailP-a;
  float f=sat(dot(rel,delta)/dot(delta,delta));
  lash=max(lash,aa(length(rel-delta*f)-(1.-f)*3.41));
 }
 paint(rgb(0x291227),lash);
 col+=amber*.083*bell(vec2(x+.5,y-upper+3.),vec2(.25,1.5))*tail;
}
void turnFeatures(inout vec3 col,vec2 a,float turn,float yaw){
 if(a.x<827.||a.x>1276.||a.y<391.||a.y>880.)return;
 vec2 q=a;
 // 兩頰隨頭部旋轉而產生不同的水平視差，鼻尖最近。
 q.x-=yaw*(4.+20.*bell(a-vec2(1111,673),vec2(113,127)));
 q.y+=.037*(q.x-1088.)*yaw;
 float reopen=sm(48.12,48.78,T);
 float hesitate=sm(49.07,49.17,T)*rev(49.21,49.39,T);
 float relax=sm(49.81,50.74,T);
 float open=(.81+.17*sm(49.2,49.78,T)-.11*relax)*reopen*(1.-.85*hesitate);
 vec2 sight=vec2(.64-.77*sm(48.45,48.91,T)+.29*sm(49.35,49.53,T),.57-.56*sm(48.31,48.93,T)-.38*sm(49.33,49.82,T));
 sight.x+=.095*sm(49.83,49.94,T)+.06*sin(T*2.92);
 vec2 eyeA=vec2(969.+yaw*7.,589.);
 vec2 eyeB=vec2(1181.-yaw*2.,586.);
 // 暖色自顴骨向外過渡
 col=mix(col,rgb(0xd94d56),bell(q-vec2(936,661),vec2(90,43))*.22);
 col=mix(col,rgb(0xdc6b54),bell(q-vec2(1201,646),vec2(40,39))*.17);
 secondEye(col,q,eyeA,80.+yaw*2.,false,open,turn,sight);
 secondEye(col,q,eyeB,52.-yaw*11.,true,open,turn,sight);
 // 鼻樑、鼻翼及鼻尖下方的淺暗面
 float y=q.y;
 float bridge=1104.+37.*sm(588.,682.,y);
 float d=bridge-q.x;
 col+=ivory*.13*band(d-5.,3.3)*sm(594,657,y)*rev(667,685,y);
 paint(rgb(0x904149),band(d,1.21)*sm(609,655,y)*rev(680,689,y)*.6);
 vec2 n=q-vec2(1112.,693.);
 paint(rgb(0xb85254),aa(abs(n.y+2.+.18*n.x)-12.+.31*abs(n.x))*.37);
 paint(rgb(0x944452),band(n.y-3.+.15*n.x+1.14*sq((n.x+17.)/6.7),1.73)*range(-28.,-9.,n.x)*.87);
 paint(rgb(0x954751),line(n,vec2(16.,-1.),vec2(26,-8),1.2)*.71);
 col+=peach*.26*bell(n-vec2(17.,-15.),vec2(8.,4.71));
 // 先略張唇換氣，最後一個音慢慢闔上
 vec2 mouth=q-vec2(1081.,774.);
 float x=mouth.x/67.;
 float profile=rev(.9,1.,abs(x));
 float curve=max(0.,1.-x*x);
 float breath=sm(47.91,48.71,T)*rev(49.52,50.48,T);
 float gap=1.9+4.7*breath;
 float edge=1.68*sin(5.1*x)-3.27*exp2(-sq((x-.34)/.196))+1.96*exp2(-sq((x+.31)/.23));
 float mid=mouth.y-2.4*x-edge*.64-(3.2-10.6*relax)*x*x;
 float lip=band(mid+3.*curve,curve*(10.1+1.6*breath)-edge*.68);
 paint(rgb(0xb54f54),lip*profile*.72);
 paint(rgb(0xe58070),band(mid-gap*curve-6.,7.91*curve)*profile*.51);
 paint(rgb(0x753043),band(mid,gap*curve+.43)*profile);
 col+=peach*.36*bell(mouth-vec2(4.,gap+10.),vec2(18.,2.41));
 col+=peach*.31*bell(mouth-vec2(17.,gap+8.),vec2(6.,1.51));
 col*=1.-.139*bell(mouth-vec2(0,30),vec2(34,5.2));
 // 水痕飄過頰面，餘光閃在下眼瞼
 float path=942.+.13*(q.y-613.)+3.*sin(.044*q.y);
 float wetX=path-q.x;
 float residue=sm(603.,616.,q.y)*rev(744.,812.,q.y)*rev(48.3,51.,T);
 col+=ice*.061*residue*band(wetX,2.3);
 col+=peach*.16*residue*band(wetX-2.,.76);
 wetBead(col,vec2(-wetX,q.y-646.-70.*sm(47.9,51.01,T)),5.6,.7*residue);
}
void hairAtTemple(inout vec3 col,vec2 q,float wind){
 if(q.y<260.||q.y>930.||q.x<538.||q.x>1230.)return;
 for(int j=0;j<12;j++){
  float i=float(j),v=h1(i+70.);
  float u=sat((q.y-302.-v*81.)/(382.+124.*v));
  float flow=sin(T*(3.41+v)-u*6.+i)*23.+8.*sin(T*4.6-u*7.);
  float x=1032.+v*50.-(155.+127.*v)*sin(u*2.51)+(.82*flow-35.*wind)*u*u;
  if(j>4)x-=71.+i*.74;
  if(j==0)x=1112.+51.*sin(u*4.2)+68.*u+flow*u;
  if(j==1)x=967.-169.*sin(u*3.6)+flow*u-53.*u;
  if(j==2)x=896.-214.*sin(u*2.01)+flow*u*.78-39.*wind*u;
  if(j==9)x=1048.-201.*sin(u*3.11)+flow*u-28.*wind*u;
  if(j==10)x=1014.-153.*sin(u*3.13)+flow*u*.7-19.*wind*u;
  if(j==11)x=931.-76.*sin(u*4.47)+flow*u*.85-72.*u;
  float d=q.x-x;
  float radius=(j>8?2.1:.91+v*2.79)*(1.-.93*u);
  float alpha=sm(.0,.16,u)*rev(.82,1.,u);
  if(j==0)alpha*=rev(.29,.41,u);
  if(j==1)alpha*=rev(.79,.95,u);
  if(j>8)alpha*=.68;
  col*=1.-.15*alpha*rev(.4,4.3+radius,abs(d+5.));
  paint(rgb(0x291932),alpha*band(d,radius)*.92);
  col+=pink*.096*alpha*band(d-radius,.46);
 }
}
void turnShot(inout vec3 col,vec2 p){
 float t=sm(47.9,51.04,T);
 float spin=sm(47.81,49.1,T);
 vec4 angles=pose(HEAD_TURN),lag=pose(FOLLOW_TURN);
 float yaw=angles.x;
 float zoom=(1.107+.207*t)*(1.+.004*pose(PULSE).w);
 vec2 screen=vec2(480.,743.);
 vec2 a=(p-screen)/zoom+vec2(1040.,590.);
 vec4 motion=pose(0);
 float wind=motion.y;
 a.x-=wind*4.;
 a.y+=motion.x*.84;
 vec2 pivot=vec2(944.,906.);
 float incline=.057-.126*angles.z+.041*sm(49.58,50.65,T)+.009*sin(T*3.1);
 vec2 q=rot(incline)*(a-pivot)+pivot;
 // 以橢球深度估計下巴、眼窩、顴骨和耳側的前後關係。
 // 反投影偏航與俯仰。中央五官轉過的距離大於兩耳和輪廓。
 vec2 sphere=(q-vec2(964.,582.))/vec2(329.,384.);
 float volume=pow(sat(1.-dot(sphere,sphere)),1.15);
 float face=sm(706.,920.,q.x)*rev(787.,941.,q.y);
 float depth=(49.*volume+12.*face);
 q.x-=yaw*depth+angles.z*7.;
 q.y-=angles.y*(29.*volume+12.*face)+5.*yaw*sphere.x;
 q.y+=sm(727.,906.,q.y)*angles.y*14.;
 float hair=sm(417.,926.,q.y)*rev(366.,879.,q.x);
 q.y+=hair*(106.*pose(2).x+57.*sin(q.x*.009+T*4.));
 q.x+=hair*(35.*motion.w+15.*cos(q.y*.007-T*3.12));
 q.x+=hair*61.*(lag.y-yaw);
 q.y+=hair*26.*lag.z;
 vec4 head=layerAt(q,zoom,TURN_ROW,vec4(0,65,1374,1447));
 vec2 suit=a;
 float shoulder=angles.w;
 float coat=mix(shoulder,lag.x,sm(1062.,1359.,a.y));
 float torsoMotion=mix(angles.z,coat,sm(793.,1073.,a.y));
 vec2 chest=vec2(931.,1194.);
 suit=rot(-.069*coat)*(a-chest)+chest;
 suit.x=chest.x+(suit.x-chest.x)*(1.+.086*coat)-torsoMotion*29.;
 suit.y+=coat*(13.+.049*(suit.x-940.));
 suit.y+=sin(T*2.07)*5.*sm(891.,1292.,a.y);
 // 手掌的支點加回傘柄，肩轉時不再帶著整把傘橫移。
 vec2 grip=vec2(1386.,1270.)+vec2(-12.*lag.x+4.*wind,17.*lag.x+6.*motion.w);
 vec2 hold=a-grip+vec2(1386.,1270.);
 suit=mix(suit,hold,sm(1148.,1324.,a.x)*sm(1030.,1221.,a.y));
 vec4 torso=layerAt(suit,zoom,FRONT_ROW,vec4(16,602,1600,2144));
 vec2 scarfPos=vec2((suit.x-647.)*.84+785.,suit.y-26.);
 vec4 scarf=silkTail(scarfPos,zoom*.9);
 // 回眸時讓握點留在拇指根部，傘只受風和腕部輕微影響。
 float tilt=.024+.043*sm(48.58,49.69,T)+.116*pose(1).y+.022*(lag.x-shoulder);
 vec2 stick=rot(tilt)*(a-grip);
 vec2 canopy=(stick+vec2(0.,1923.))/vec2(1.89,1.66)+vec2(1000.,57.);
 vec4 b=layerAt(canopy,zoom*1.66,3584,vec4(0,0,2047,754));
 vec4 inside=canopyInside(canopy);
 vec4 stem=metalStem(stick,-1923.,31.,16.2);
 inside=overInk(slidingCollar(canopy),overInk(stem,inside));
 paint(sq(inside.rgb/max(.001,inside.a))*.77,inside.a);
 // 髮尾在肩後，臉與顳髮在圍巾前。
 vec4 below=overInk(torso,overInk(scarf,head));
 float front=sm(641.,777.,q.x)*rev(892.,961.,q.y);
 vec4 figure=mix(below,overInk(head,below),front);
 vec3 shade=sq(figure.rgb/max(figure.a,.001));
 shade+=teal*.066*bell(q-vec2(585.,867.),vec2(220.,521.));
 shade+=cherry*.073*bell(q-vec2(1131.,679.),vec2(467.,422.));
 shade*=1.-.31*bell(q-vec2(1083.,386.),vec2(331.,164.));
 shade*=.86+.11*sm(588,890,q.x);
 if(head.a>.01){
  turnFeatures(shade,q,spin,yaw);
  hairAtTemple(shade,q,wind);
  vec2 ear=rot(.05*sin(T*2.1)+.126*(lag.y-yaw)-.048*lag.z)*(q-vec2(779.,708.))*.6+vec2(913.,749.);
  jewelry(shade,ear,wind);
 }
 float rim=max(0.,head.a-layerAt(q+vec2(7.7,-3.7),zoom,TURN_ROW,vec4(0,65,1374,1447)).a);
 shade+=mix(ice,peach,sm(632,824,q.x))*rim*.67*mix(1.-torso.a,1.,front);
 float satin=bell(q-vec2(866.,301.+45.*sin(q.x*.009+T*.63)),vec2(287.,56.));
 shade+=vec3(.091,.027,.059)*satin*head.a*(.39+.49*noise(q*.063));
 shade+=cherry*.078*bell(q-vec2(742.,741.),vec2(94.,89.))*pc.beat;
 shade*=1.-.22*sm(1003.,1232.,q.x)*rev(319.,952.,q.y)*max(0.,yaw);
 float key=1090.-217.*(T-48.71);
 float across=bell(vec2(q.x-key+.45*(q.y-610.),0),vec2(118.,1.));
 shade+=across*(shade+.027)*vec3(.43,.29,.22)*(.5+.5*pc.beat);
 shade+=pose(PULSE).y*bell(q-vec2(1178.,553.),vec2(316.,495.))*peach*(shade+.045)*.305;
 shade+=.1*teal*bell(q-vec2(677.,833.),vec2(99,291))*sm(49.21,50.11,T);
 float softShadow=rev(636.,874.,canopy.y);
 shade*=1.-vec3(.18,.28,.24)*softShadow;
 shade+=vec3(.024,.005,.01)*softShadow;
 paint(shade,figure.a);
 // 最靠近觀眾的濕傘緣在前額上方穿過，始終擋住頭頂。
 vec3 roof=sq(b.rgb/max(.001,b.a))*.81+cherry*.083;
 roof+=peach*.057*bell(canopy-vec2(1116.,544.),vec2(192.,113.));
 paint(roof,b.a);
 dryZone=rainShadow(canopy,.217);
 silhouette=1.-(1.-figure.a)*(1.-inside.a)*(1.-b.a);
}
