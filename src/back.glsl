// 將腳底深度上的取樣點沿著觀看射線，移到真正的表面深度。
// 世界的垂直軸向上，圖集 Y 軸向下，光心在人物腰部附近。
vec2 atDistance(vec2 art,float depth){
 const vec2 eye=vec2(903.,3107.-Q_EYE/Q_UNIT);
 return eye+(art-eye)*(1.+depth/railDistance());
}
// 反打。她站在原地，攝影機沿著固定光軸向後走。
void backShot(inout vec3 col,vec2 p,float u,float h){
 float reach=sm(51.33,53.48,T);
 float breatheOut=sm(54.31,56.63,T);
 float z=Q_UNIT*ppm(0.);
 float foot=projectQuay(vec3(0.)).y;
 vec2 origin=vec2(Q_CX,foot-3107.*z);
 bool mirror=p.y>foot;
 vec2 screen=p;
 if(mirror){
  vec2 water=surfaceXZ(p);
  float fall=sm(1.,103.,p.y-foot);
  float n=(noise(water*vec2(7.,36.)+T*.81)-.5)*fall;
  screen=vec2(p.x+29.*n,foot*2.-p.y+51.*n);
 }
 vec2 direct=(screen-origin)/z+vec2(903.,0.);
 // 靴底固定在地面，外套從腰間向鏡頭突出少許。
 vec2 a=atDistance(direct,-.049*rev(1730.,2708.,direct.y));
 if(a.x< -682.||a.x>2160.||a.y< -441.)return;
 vec4 motion=pose(0);
 float wind=motion.y;
 float lean=rev(1178.,2901.,a.y);
 a.y+=motion.x*lean*.29;
 a.x-=lean*(2.7*wind+4.*reach-2.1*breatheOut);
 // 肩帶先抬起，前臂繞移動中的肘關節旋轉，腕和指尖最後才翻開。
 float start=sm(51.25,53.04,T);
 float follow=sm(51.86,53.76,T);
 float retract=sm(54.46,57.21,T);
 float upper=-.131-.059*start+.03*retract+.012*sin(T*2.12);
 vec2 shoulder=vec2(1103.,1035.);
 vec2 rise=vec2(8.,-22.)*(start-.81*retract);
 vec2 elbow=vec2(1184.,1410.);
 vec2 joint=rot(upper)*(elbow-shoulder)+shoulder+rise;
 float pack=rev(603.,824.,a.x)*sm(1348.,1641.,a.y)*rev(1916.,2154.,a.y);
 vec2 body=a+(atDistance(direct,-.106)-direct)*pack;
 float sleeveMix=sm(1007.,1197.,a.x)*sm(869.,1010.,a.y)*rev(1493.,1706.,a.y);
 body=mix(body,rot(-upper)*(a-shoulder-rise)+shoulder,sleeveMix);
 float flutter=.27*rev(571.,1232.,body.x)*sm(1377.,2177.,body.y)*rev(2310.,2553.,body.y);
 body.y+=flutter*(94.*motion.w+44.*sin(body.x*.009+T*4.2));
 body.x+=flutter*(32.*motion.w+26.*cos(body.x*.011+T*4.98));
 body=mix(body,rot(.17*pose(1).w)*(body-vec2(976.,995.))+vec2(976.,995.),rev(514.,788.,body.x)*sm(1286.,1690.,body.y)*rev(1989.,2211.,body.y));
 vec4 torso=layerAt(body,z,BACK_ROW,vec4(122,754,1331,3127));
 // 收起左肘，用手指的握點約束整把傘。手掌和前臂跟隨同一個腕角。
 vec2 elbowL=vec2(506.,1443.);
 float wristL=-.018*reach+.014*breatheOut+.012*sin(T*1.91);
 vec2 grip=elbowL+rot(wristL)*(vec2(347.,1178.)-elbowL);
 float tilt=.205-.19*pose(1).y-.012*reach;
 vec2 shaftSpace=rot(-tilt)*(a-grip);
 vec2 mount=vec2(1000.,57.+1200./.89);
 vec2 scaleU=vec2(1.044,.89);
 vec2 umb=shaftSpace/scaleU+mount;
 // 靠近觀眾的傘緣在鏡頭下比傘頂更高，側邊收束在同一條接縫。
 float bow=sqrt(sat(1.-sq((umb.x-1020.)/995.)));
 float nearDepth=-.108*bow*sm(140.,590.,umb.y);
 vec2 fabric=rot(-tilt)*(atDistance(a,nearDepth)-grip)/scaleU+mount;
 vec4 canopy=layerAt(fabric,z,3584,vec4(0,0,2047,750));
 vec4 lining=canopyInside(umb);
 vec4 v=overInk(torso,lining);
 vec2 handL=rot(-wristL)*(a-elbowL)+elbowL;
 vec4 sleeveL=layerAt(handL,z,ARM_ROW,vec4(250.,1062.,665.,1576.));
 vec4 rod=metalStem(shaftSpace,-1200.,105.,14.9);
 // 拉遠時，極窄的反光低於一個像素。按投影大小加寬金屬高光，保留中央的暗線。
 float small=rev(.183,.332,z);
 float metalX=shaftSpace.x;
 float edgeL=band(metalX+8.9,2.29+2.*small);
 float edgeR=band(metalX-11.1,2.04+1.69*small);
 rod.rgb+=rod.a*(.08+.62*small)*(vec3(.71,.86,.95)*edgeL+vec3(1.,.68,.37)*edgeR);
 // 木柄向左彎回，手指包在把手前方。金屬箍的位置緊貼虎口。
 vec2 hook=shaftSpace-vec2(-53.,164.);
 float curve=abs(length(hook)-53.);
 float handle=max(band(shaftSpace.x,20.)*range(-63.,165.,shaftSpace.y),band(curve,20.)*sm(-1.,1.,hook.y));
 handle=max(handle,box(shaftSpace-vec2(-106.,151.),vec2(20,27),16.));
 vec3 walnut=vec3(.196,.092,.127)+peach*.34*band(shaftSpace.x-13.,3.);
 walnut+=peach*.51*band(curve-15.,1.9)*sm(1.,26.,hook.y);
 walnut+=ice*.19*rev(0.,19.,abs(hook.x+55.))*sm(.0,45.,hook.y);
 rod=overInk(inkLayer(walnut,handle),rod);
 rod=overInk(inkLayer(vec3(.86,.54,.31),box(shaftSpace+vec2(0,72),vec2(21.,8.),3.)),rod);
 rod=overInk(slidingCollar(umb),rod);
 // 背後的圍巾被風吹上肩頭
 vec2 ribbon=a-vec2(-114.,14.);
 vec4 silk=silkTail(ribbon,z);
 v=overInk(silk,v);
 vec2 locks=rot(-.093+.061*reach+.032*sin(T*2.3))*(atDistance(a,-.047)-vec2(894.,845.))+vec2(894.,845.);
 float flow=rev(113.,957.,locks.x)*sm(485.,906.,locks.y);
 locks.y+=flow*(93.*pose(2).x+66.*sin(4.33*T+locks.x*.0071)+22.*sin(6.82*T+locks.y*.011));
 locks.x+=flow*(58.*motion.w+16.*sin(4.3*T));
 vec4 hair=layerAt(locks,z,BACK_HAIR,vec4(4.,382.,1151.,1177.));
 v=overInk(hair,v);
 // 風吹長髮和圍巾向後，傘桿在外側，手指牢牢扣住它。
 v=overInk(rod,v);
 v=overInk(sleeveL,v);
 // 肩至肘部由大衣包覆。前臂繞肘旋轉，手掌略慢，指尖再鬆開。
 float angle=.15-.364*reach+.089*breatheOut-.012*sin(T*2.01)-.019*exp2(-sq((T-53.48)/.32));
 vec2 wrist=vec2(1614.,1419.);
 // 手臂往河面斜伸。與肩膀相連的肘端深度為零，指尖沿深度多伸約二十公分。
 // 手臂斜面和射線相交，迴圈兩次收斂到腕部和掌面的座標。
 vec2 arm=rot(-angle)*(a-joint)+elbow;
 for(int i=0;i<2;i++){
  float lengthAlong=max(0.,arm.x-elbow.x);
  float intoRiver=min(.26,(.00024+.000069*reach)*lengthAlong);
  arm=rot(-angle)*(atDistance(a,intoRiver)-joint)+elbow;
 }
 float handAngle=-.19*(1.-follow)+.025*sin(T*2.24)+.13*sm(55.,57.04,T);
 vec2 palm=rot(handAngle)*(arm-wrist)+wrist;
 palm=mix(arm,palm,sm(1585.,1662.,arm.x));
 palm.y+=(19.*(1.-sm(51.92,53.87,T))+4.*sin(T*3.7))*sm(1729.,1913.,palm.x);
 vec4 sleeve=layerAt(palm,z,REACH_ROW,vec4(1051.,1212.,1964.,1602.));
 v=overInk(sleeve,v);
 vec3 shade=sq(v.rgb/max(v.a,.001));
 float lift=sm(51.,53.,T);
 shade*=.76+.15*lift;
 shade+=teal*.049*bell(a-vec2(522.,1493.),vec2(201.,886.));
 shade+=cherry*.049*bell(a-vec2(1025.,815.),vec2(458.,793.));
 shade+=peach*.089*bell(palm-vec2(1824.,1320.),vec2(141.,83.))*sleeve.a;
 shade+=teal*hair.a*.035*bell(locks-vec2(680.,504.),vec2(210,137));
 if(locks.x>903.&&locks.x<1086.&&locks.y>698.&&locks.y<916.){
  vec2 ear=rot(.046)*(locks-vec2(996.,736.))*.85+vec2(913.,749.);
  jewelry(shade,ear,wind);
 }
 float right=max(0.,torso.a-layerAt(body+vec2(9.,-5.),z,BACK_ROW,vec4(122,754,1331,3127)).a);
 shade+=peach*right*(.21+.41*pc.beat)*(1.-hair.a)*(1.-silk.a)*(1.-sleeve.a);
 float rim=max(0.,sleeve.a-layerAt(palm+vec2(1.,-7.),z,REACH_ROW,vec4(1051.,1212.,1964.,1602.)).a);
 shade+=peach*rim*(.12+.42*sm(1220.,1575.,palm.x));
 // 傘下的臉由環境反射補光。最後疊上近側傘緣，避免頭髮蓋住傘布。
 float occlusion=rev(620.,1110.,umb.y)*range(60.,2005.,umb.x);
 shade*=1.-vec3(.31,.374,.304)*occlusion;
 shade+=peach*.025*bell(a-vec2(1066.,747.),vec2(148.,87.))*hair.a;
 vec3 silkInk=sq(canopy.rgb/max(.001,canopy.a));
 silkInk+=amber*.124*bell(fabric-vec2(1589.,448.),vec2(461.,167.));
 // 雨珠沿弧面滑向傘緣，明暗只作用於朝天的外層帆布。
 if(canopy.a>.01){
  vec2 radial=fabric-vec2(1000.,55.);
  float lane=atan(radial.x,radial.y)*91.;
  float s=floor(lane);
  float speed=.66+.24*h1(s+1.);
  float run=length(radial)/201.-T*speed-h1(s);
  vec2 local=vec2(fract(lane)-.51,fract(run)-.43);
  float sheen=bell(local,vec2(.195,.018))+.103*bell(local-vec2(0.,-.089),vec2(.106,.103));
  silkInk+=ice*sheen*step(.61,h1(s+87.))*sm(134.,389.,radial.y)*.88;
 }
 shade=mix(shade,silkInk*(.83+.115*lift),canopy.a);
 v.a+=canopy.a*(1.-v.a);
 if(!mirror){
  silhouette=v.a;
  dryZone=rainShadow(umb,.015);
 }
 if(mirror){
  paint(shade*.49,v.a*.67*rev(.0,491.,p.y-foot));
 }else{
  paint(shade,v.a);
  // 只讓傘外兩端滴水。手掌在低側傘緣之外，落水不會穿過頭髮和肩膀。
  for(int i=0;i<2;i++){
   vec2 end=i==0?vec2(2012.,577.):vec2(28.,577.);
   float phase=fract(T*(i==0?1.67:1.13)+.41*float(i));
   float dt=max(0.,phase-.58)/(i==0?1.67:1.13);
   vec2 delta=rot(tilt)*((fabric-end)*scaleU);
   delta-=vec2((i==0?21.:-23.)*dt-301.*dt*dt,8.+13.*sm(0.,.58,phase)+7720.*dt*dt);
   delta.y/=1.+10.*dt;
   if(abs(delta.x)<18.&&abs(delta.y)<22.)
    wetBead(col,delta,2.2+5.9*sm(.0,.58,phase),sm(.0,.24,phase)*rev(.68,.98,phase));
  }
  // 前景高亮水珠，沿掌面彈開後再落向地面。
  if(length(palm-vec2(1784.,1348.))<322.){
   for(int j=0;j<8;j++){
    float i=float(j),seed=h1(i+613.);
    float phase=fract(T*(.93+.32*seed)+i*.178);
    vec2 local=palm-vec2(1748.+111.*seed,1351.-41.*sm(.44,1.,seed));
    float dt=phase-.35;
    float fall=-1421.*sq(min(0.,dt));
    vec2 bounce=vec2((seed-.5)*287.*dt,1316.*dt*dt-(269.+174.*seed)*dt);
    vec2 drop=(local-(dt<0.?vec2(-.24*fall,fall):bounce))/vec2(1.,1.+max(-dt*6.,0.));
    col+=ice*bell(drop,vec2(3.6,5.7))*(.53+.89*seed)*sm(.0,.18,phase)*rev(.69,.95,phase)*reach;
    col+=peach*.69*bell(local,vec2(17.,3.))*exp2(-abs(dt)*28.)*reach;
   }
   col+=peach*glow(palm-vec2(1786.,1353.),34.)*(.107+.21*pc.beat)*reach;
  }
 }
 col*=1.-.69*bell(p-vec2(origin.x,foot),vec2(499.*z,9.));
 col*=1.-.78*bell(p-vec2(origin.x-178.*z,foot),vec2(106.*z,3.9));
 col*=1.-.82*bell(p-vec2(origin.x+204.*z,foot),vec2(128.*z,3.9));
}
