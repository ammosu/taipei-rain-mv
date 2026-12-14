// 字的索引與 art.cpp 的字形順序一致
float word4(vec2 p,ivec4 letters,float spacing,bool vert){
 vec2 a=(vert?p.yx:p)*vec2(1./spacing,1.);
 int i=int(floor(a.x+2.));
 if(i<0||i>=4)return 0.;
 a.x=(fract(a.x+2.)-.5)*spacing;
 return glyph(vert?a.yx:a,letters[i]);
}
void signBoard(inout vec3 col,vec2 p,float scale,vec3 c,ivec4 letters,float alt){
 p/=scale;
 if(abs(p.x)>183.||abs(p.y)>385.)return;
 vec2 h=vec2(67,257);
 float d=sdfR(p,h,8.);
 paint(rgb(0x101329),aa(d-9.));
 paint(rgb(0x321b36)+c*.074,aa(d));
 float tube=band(d+6.,1.9)+band(d+14.,1.1)*alt;
 float g=word4(p/105.,letters,1.103,true);
 col+=c*(tube*1.84+g*3.73+.13*exp2(-abs(d)/29.))*(.82+.11*pc.hit+.31*pc.beat);
 col+=c*bell(p,vec2(107,260))*.193;
}
vec3 products(vec2 p){
 vec3 wall=mix(vec3(.35,.32,.24),vec3(1.52,1.04,.46),sm(0,288,p.y));
 float shelf=floor(p.y/67.);
 float y=mod(p.y,67.);
 float w=17.+9.*h1(shelf+8.);
 float x=p.x+shelf*64.;
 vec2 i=vec2(floor(x/w),shelf);
 vec2 rnd=h2(i);
 float u=hash(vec2(floor(x/104.),shelf));
 vec3 paintbox=lamp(u)*(.3+1.04*rnd.y)+vec3(.069,.061,.027);
 float h=27.+22.*u+6.*rnd.x;
 vec2 q=vec2(mod(x,w)-w*.5,56.-y);
 float lid=box(q-vec2(0,h),vec2(4,3),1.2);
 float body=box(q-vec2(0,h*.5),vec2(.396*w,h*.5),u>.44?2.:6.);
 vec3 col=wall*(.77+.23*noise(p*.039))*.69;
 col=mix(col,vec3(.18,.11,.06),lid);
 paint(paintbox*(1.-.31*q.x/w)+ivory*(.37*band(q.y-21.,6.)+.38*band(q.x+4.,.83)),body);
 paint(vec3(.17,.077,.048),range(56.,67.,y));
 paint(peach*1.53,band(y-65.,1.6));
 paint(ice*1.23,rect(vec2(mod(x,46.)-23.,y-60.),vec2(9.,3.)));
 return col;
}
void hvac(inout vec3 col,vec2 q){
 float m=rect(q,vec2(90.,61.));
 paint(rgb(0x3e4457),m);
 paint(rgb(0x1a2033),band(q.x+44.,1.8)*m);
 vec2 f=q-vec2(22.,0.);
 float r=length(f);
 paint(rgb(0x141b2d),circle(f,50.));
 paint(rgb(0x36354a),band(mod(r,6.)-3.,.86)*circle(f,50.));
 paint(rgb(0x2f3450),band(mod(f.y,13.)-6.,.7)*circle(f,50.));
 paint(rgb(0x4e5269),band(q.y+55.,1.)*m);
}
void bike(inout vec3 col,vec2 p,float scale){
 p/=scale;
 vec3 ink=rgb(0x0b1121);
 for(int j=0;j<2;j++){
  vec2 a=p-vec2(j*190.,0.);float d=length(a);
  paint(ink,band(d-70.,5.));
  paint(rgb(0x776879),band(d-65.,1.5));
  paint(rgb(0x222439),band(sin(atan(a.y,a.x)*12.)*d*.074,.54)*circle(a,66.));
  paint(ink,circle(a,8.));
 }
 paint(ink,line(p,vec2(0),vec2(97.,5.),5.));
 paint(ink,line(p,vec2(0),vec2(61,-94),5.));
 paint(ink,line(p,vec2(98,5),vec2(50,-125),6.));
 paint(ink,line(p,vec2(94,3),vec2(159,-80),6.));
 paint(ink,line(p,vec2(191,0),vec2(139,-137),6.));
 paint(ink,line(p,vec2(139,-137),vec2(181,-163),5.));
 paint(ink,line(p,vec2(60,-90),vec2(159,-80),4.));
 paint(ink,line(p,vec2(27,-123),vec2(74,-122),9.));
 paint(ink,circle(p-vec2(99,4),20.));
 paint(rgb(0xc4715b),line(p,vec2(63,-94),vec2(159,-84),1.2));
}
void shop(inout vec3 col,vec2 p,float u,float h){
 float progress=sm(-.10,1.08,u);
 // 攝影機靠近騎樓。店內、玻璃、門柱及路邊電桿在不同的深度。
 float zoom=1./(1.-.107*progress);
 vec2 q=(p-vec2(540.,h))/zoom;
 q/=1.+.000198*q.x;
 q.x+=554.-137.*progress;
 vec2 poleP=(p-vec2(540.,h))*(1.-.201*progress);
 poleP.x+=552.-195.*progress;
 vec2 tile=vec2(mod(q.x,33.),mod(q.y,14.));
 float darken=1.-.51*max(band(tile.x,1.),band(tile.y,.78));
 col=rgb(0x24273e)*darken*(.81+.42*noise(q*.022));
 col+=rgb(0x471832)*.46*sm(-1100,-602,q.y);
 float w=mod(q.x+84.,465.)-232.;
 float y=mod(q.y+140.,574.)-287.;
 if(q.y< -685.){
  vec2 z=vec2(w,y+31.);
  float light=h1(floor((q.x+84.)/465.)+17.);
  paint(rgb(0x0a1325),rect(z,vec2(177.,145.)));
  vec3 glass=mix(rgb(0x183c51),amber*.73,step(.69,light));
  paint(glass*(.35+.71*noise(q*.008)),rect(z,vec2(164.,134.)));
  paint(rgb(0x141629),band(mod(w,86.)-43.,3.9)*band(y+31.,142.));
  paint(rgb(0x0f1428),band(y+141.,11.));
  paint(rgb(0x111a2b),band(y-43.,6.));
  paint(rgb(0x121428),band(mod(q.x,26.)-13.,2.1)*range(42.,178.,y));
  paint(rgb(0x0c1324),band(y-172.,19.));
  paint(rgb(0x463750),band(y-155.,2.));
  hvac(col,z-vec2(77.,128.));
  if(z.y>114.)paint(rgb(0x192036),band(z.x-142.,5.));
 }
 // 日夜便利商店
 vec2 window=q-vec2(534.,-291.);
 if(abs(window.x)<642.&&abs(window.y)<260.){
  vec3 ceiling=mix(rgb(0xf8a55f),vec3(2.6,1.87,.89),sm(-220,50,window.y));
  col=ceiling*(.8+.24*noise(q*.009));
  for(int i=0;i<4;i++){
   float d=window.y+211.-float(i)*38.+(window.x-100.)*.021;
   col+=ivory*rect(vec2(mod(window.x+float(i)*44.,341.)-171.,d),vec2(123.,5.7))*4.;
   col+=peach*.49*exp2(-abs(d)/14.);
  }
  if(window.y> -65.){
   col=products(window+vec2(32.*progress,65.));
   col=mix(col,amber*.48,.13);
  }
  if(abs(window.x+313.)<149.){
   vec2 menu=window+vec2(313,105);
   paint(rgb(0x502032),rect(menu,vec2(149.,47.)));
   paint(vec3(1.05,.51,.23),rect(menu,vec2(141.,39.)));
   paint(rgb(0x893733),word4(menu/51.,ivec4(49,50,6,7),1.14,false));
  }
  // 左側結帳檯，咖啡機、杯塔與工作中的店員
  vec2 a=window+vec2(309.+12.*progress,43.);
  if(a.x<195.){
   float glance=sm(14.89,15.88,T)*rev(16.83,17.81,T);
   vec2 clerk=a-vec2(44.,13.);
   float shoulder=sm(15.16,15.99,T)*rev(16.9,17.99,T);
   clerk=rot(-.082*shoulder)*(clerk-vec2(0,84))+vec2(0,84);
   vec2 neck=vec2(0,24);
   clerk=mix(clerk,rot(.22-.29*glance)*(clerk-neck)+neck,rev(19.,39.,clerk.y));
   float face=circle(clerk,26.);
   paint(rgb(0x784740),face);
   paint(rgb(0x634040),rect(clerk-vec2(-4.,24.),vec2(10.,14.)));
   paint(rgb(0x142234),circle(clerk+vec2(4.,9.),26.)*rev(1,8,clerk.y));
   paint(rgb(0x233039),circle(clerk+vec2(20.,0.),10.));
   paint(rgb(0x29354a),box(clerk-vec2(9.,10.),vec2(16.,9.),4.));
   paint(rgb(0x162c43),box(clerk-vec2(0.,74.),vec2(49.,46.),32.));
   paint(rgb(0x1d797a),rect(clerk-vec2(0.,77.),vec2(47.,18.)));
   paint(rgb(0xd2945e),rect(clerk-vec2(0.,62.),vec2(46.,3.)));
   paint(rgb(0x162039),box(a-vec2(-119.,46.),vec2(66.,85.),8.));
   paint(rgb(0x374251),box(a-vec2(-119.,-9.),vec2(43.,37.),11.));
   paint(rgb(0x1c162b),rect(a-vec2(-121.,61.),vec2(48.,28.)));
   paint(rgb(0x9e7966),band(a.y-87.,2.7)*band(a.x+119.,55.));
   paint(peach*1.32,rect(a-vec2(-116.,-9.),vec2(29.,12.)));
   paint(ivory*.82,box(a-vec2(-101.,70.),vec2(12.,16.),4.));
   paint(teal*.57,rect(a-vec2(-101.,70.),vec2(13.,7.)));
   paint(rgb(0x173343),box(a-vec2(117.,64.),vec2(53.,39.),6.));
   paint(rgb(0x080f2a),rect(a-vec2(117.,64.),vec2(45.,30.)));
   paint(teal*.76,band(a.y-45.,2.1)*band(a.x-113.,34.));
   paint(teal*.32,band(mod(a.y,9.)-4.,1.8)*band(a.x-110.,27.)*band(a.y-73.,19.));
   paint(ice*.84,band(a.x-99.,6.)*band(a.y-74.,12.));
   if(a.y>95.){
    col=mix(rgb(0x4e3743),rgb(0xc07143),sm(107,256,a.y));
    paint(rgb(0x172b3f),band(a.y-106.,11.));
    paint(peach*.87,band(a.y-121.,1.4));
    paint(rgb(0x186275),band(a.y-167.,29.));
   }
  }
  if(a.x>199.&&a.x<611.){
   float hall=sm(-97,159,a.y);
   col=mix(col,mix(rgb(0x7b5051),rgb(0x382733),sm(52,205,a.y)),.57*hall);
   col+=amber*.27*bell(a-vec2(437.,96.),vec2(130.,164.));
   // 櫥窗上的折價貼紙
   vec2 z=rot(-.085)*(a-vec2(296.,-16.));
   paint(rgb(0xb53d39),circle(z,43.));
   paint(ivory*1.5,glyph((z+vec2(0.,4.))/61.,22));
   paint(peach,band(length(z)-39.,1.));
  }
  float pane=mod(window.x+207.,223.)-111.5;
  paint(rgb(0x0d2636),band(pane,8.5));
  paint(rgb(0x906857),band(pane+6.,1.8));
  paint(rgb(0x172c39),band(window.y+148.,7.));
  paint(rgb(0x153141),band(window.y-192.,9.));
  vec3 tint=teal*(.06+.09*noise(vec2(window.x/48.,1.)));
  col=mix(col,tint,.23);
  col*=1.-.33*sm(-101,170,window.y);
  col+=teal*.079*band(mod(q.x+.36*q.y,250.)-78.,45.);
  paint(rgb(0x1e9290),band(window.y-33.,9.));
  paint(amber,band(window.y-44.,2.2));
  if(abs(window.x-108.)<217.){
   paint(rgb(0x132333),band(window.x-108.,11.));
   paint(rgb(0x162535),band(abs(window.x-108.)-40.,7.)*band(window.y-38.,66.));
   paint(ivory*1.5,rect(window-vec2(51,0),vec2(24.,14.)));
  }
 }else if(q.y> -550.)col+=amber*exp2(-abs(q.y+50.)/233.)*.11;
 paint(rgb(0x131729),rect(q-vec2(532,-558),vec2(719,23)));
 paint(peach*2.8,rect(q-vec2(532,-549),vec2(680,4.5)));
 vec2 fascia=q-vec2(536,-645);
 paint(rgb(0x11142a),rect(fascia,vec2(732.,105.)));
 paint(rgb(0x493e53),band(fascia.y+102.,3.));
 paint(ivory*1.68,rect(fascia,vec2(725.,84.)));
 paint(rgb(0x008487),band(fascia.y-61.,14.));
 paint(rgb(0xc24632),band(fascia.y-38.,5.));
 paint(rgb(0x036967),band(fascia.y+75.,6.));
 vec2 logo=q-vec2(199.,-661.);
 paint(rgb(0x087a80),circle(logo,55.));
 paint(ivory*2.27,moon(logo,42.));
 paint(rgb(0x00434c),glyph((logo-vec2(121,1))/112.,4));
 paint(rgb(0x00434c),glyph((logo-vec2(234,1))/112.,5));
 paint(rgb(0x103747),word4((logo-vec2(493.,9.))/74.,ivec4(0,1,2,3),1.16,false));
 if(abs(q.x-37.)<51.&&q.y> -546.){
  col=rgb(0x142c38)+vec3(.062,.05,.049)*sat((q.x-37.)/51.);
  if(q.y< -411.)col+=amber*.23*sm(-64,51,q.x-37.);
 }
 paint(rgb(0x122135),band(q.y+21.,23.));
 paint(amber*.39,band(q.y+43.,2.));
 paint(rgb(0x423749),band(q.y+10.,4.));
 col+=peach*.15*exp2(-abs(fascia.y)/135.);
 signBoard(col,q-vec2(942.,-817.),.86,vec3(1.,.085,.043),ivec4(4,5,6,7),1.);
 // 前景路邊物件
 bike(col,(q-vec2(120.,-73.)),.96);
 wires(col,mix(q,poleP,.49),-916.,-.39,2.55);wires(col,mix(q,poleP,.77),-1167.,.13,1.65);
 float post=poleP.x-1004.;
 paint(rgb(0x0d1523),band(post,24.));
 paint(rgb(0x65434d),band(post+22.,2.5));
 float stripe=mod(poleP.y+post*.83,64.)-32.;
 paint(rgb(0x9a5a27),band(post,22.)*band(stripe,15.)*range(-312.,-6.,poleP.y));
 paint(rgb(0x0a0e1d),rect(vec2(post+86.,poleP.y+885.),vec2(92.,10.)));
 col+=flare(q-vec2(50.,-542.),peach,1.8);
 col+=flare(q-vec2(907.,-543.),amber,1.5);
 col+=flare(vec2(post+23.,poleP.y+860.),cherry,1.2);
}
// 巷口的紙燈籠。以電線為支點擺動，肋條會沿著燈罩的曲面彎曲。
void paperLanterns(inout vec3 col,vec2 q){
 float x=abs(q.x),side=sign(q.x);
 if(x<152.||q.y< -340.)return;
 float yWire=q.y+121.+.218*x-13.*sin((x-170.)*.009);
 paint(rgb(0x160f20),band(yWire,1.6));
 float serial=floor((x-152.)/101.);
 float center=202.5+101.*serial;
 float seed=h1(serial+18.*side);
 vec2 a=vec2((x-center)*side,q.y+121.+.218*center-13.*sin((center-170.)*.009));
 float size=.72+serial*.093+.029*seed;
 a=rot(.056*sin(T*2.19+seed*1.07+serial*.61)+.038)*a/size;
 paint(black,band(a.x,.98)*range(0.,20.,a.y));
 a.y-=58.;
 paint(rgb(0x4b1929),box(vec2(a.x,abs(a.y)-40.),vec2(15.,5.),1.9));
 paint(amber*.51,rect(vec2(a.x,abs(a.y)-42.),vec2(14.,1.)));
 paint(rgb(0xa92628),box(a-vec2(0,55),vec2(2.6,9.),1.7));
 paint(amber*.92,circle(a-vec2(0,47),2.8));
 float bulge=sqrt(max(.15,1.-sq(a.y/48.)));
 float mask=aa(max(length(a*vec2(1.,.71))-32.,abs(a.y)-39.));
 float phi=asin(clamp(a.x/(32.*bulge),-.999,.999));
 float thread=band(sin(a.y*.59-1.3*cos(phi)),.17);
 float ribs=pow(abs(cos(phi*5.+.67)),30.);
 vec3 silk=cherry*(.77+.44*bulge)+vec3(1.,.32,.04)*bell(a+vec2(4,0),vec2(19,27))*1.64;
 silk*=(1.-.41*ribs-.25*thread)*(.49+.65*cos(phi))*(.8+.18*pc.beat);
 paint(silk,mask);
 col+=amber*.093*glow(a,27.);
 col+=cherry*.17*bell(a,vec2(42.,51.));
}
// 面向鏡頭緩緩靠近的小黃，近處的輪胎和倒影在水邊相接。
void approachingCab(inout vec3 col,vec2 q){
 float v=sat((T*30.-ART_PUDDLE)/float(ART_CROSSING-ART_PUDDLE));
 v=.68*v+.32*smoothP(v);
 float scale=.69/(1.-.43*v);
 vec2 p=(q-vec2(59.-54.*smoothP(v),0))/scale;
 float x=abs(p.x),y=p.y;
 vec2 a=vec2(x,y);
 vec3 ink=rgb(0x0d1223);
 paint(ink,.96*rev(.64,1.17,length(p/vec2(129.,25.))));
 paint(ink,.94*box(p+vec2(0.,14.),vec2(88.,14.),6.));
 if(y> -172.&&x<122.){
  paint(ink,box(a-vec2(79,-21),vec2(12,21),4.));
  float roll=.013*sin(10.24*T)+.009*cos(6.7*T);
  p=rot(roll)*(p+vec2(0,28.))-vec2(0,28.);
  p.y+=.82*sin(T*13.)-2.04*exp2(-sq((T-41.19)/.17));
  x=abs(p.x);y=p.y;a=vec2(x,y);
  paint(ink,box(p-vec2(0,-31),vec2(88,21),7.));
  paint(rgb(0x663d29),line(a,vec2(79,-76),vec2(100,-84),3.2));
  paint(rgb(0xeb962a),box(a-vec2(101,-86),vec2(11.,5.),4.));
  // 擋風玻璃、後視鏡與招牌的倒光
  vec2 roof=vec2(x-.43*(y+113.),y+96.+.00062*x*x);
  float cabin=box(roof,vec2(68,29),12.);
  paint(rgb(0xdda734),cabin);
  paint(ivory*.78,band(roof.y+26.,1.7)*cabin);
  vec3 glass=rgb(0x132137)+.073*teal*sm(-107.,-78.,y);
  glass=mix(glass,ink,max(circle(p-vec2(37,-95),9.5),box(p-vec2(36,-77),vec2(18.,10.),8.)));
  float strip=p.x-.52*(y+94.)-16.*v;
  glass+=.075*ice*band(strip+39.,7.)+.048*peach*band(strip-12.,15.);
  glass+=.13*cherry*band(strip+56.,2.)+.16*teal*band(strip-52.,2.);
  paint(glass,box(roof-vec2(0,2),vec2(62.,25.),9.));
  paint(ink,box(p+vec2(0,109),vec2(9,2.6),1.5));
  paint(ink,box(p+vec2(0,128),vec2(22,6),3.));
  paint(peach*2.27,box(p+vec2(0,131),vec2(18.,5.8),3.));
  paint(rgb(0xb64118),band(y+131.,2.7)*band(x,11.)*band(mod(x,4.)-2.,1.2));
  // 引擎蓋、保險桿及水箱罩
  float arch=y+.00083*x*x;
  float body=box(vec2(p.x,arch+48.),vec2(94.,32.),15.);
  vec3 gold=mix(rgb(0xe4a732),rgb(0x714124),sm(-79,-42,arch));
  gold+=peach*.31*band(arch+76.,2.)+teal*.18*band(p.x-47.,5.);
  gold+=amber*.19*band(arch+62.,1.2);
  gold+=.32*amber*band(x-58.+.81*(y+72.),1.6);
  gold*=1.-.74*band(arch+36.,1.5);
  paint(gold,body);
  paint(ink,box(vec2(x,arch+42.),vec2(46.+.26*(arch+42.),18.),6.));
  paint(rgb(0x676270),band(mod(arch,5.)-2.5,.78)*range(-58.,-26.,arch)*band(x,42.));
  paint(ink,box(a-vec2(66,-54),vec2(23.,9.),5.));
  paint(rgb(0x171724),box(a-vec2(74,-31),vec2(13.,6.),3.));
  paint(peach*.79,box(a-vec2(76,-31),vec2(8.,1.6),1.));
  paint(ice*.5,box(p+vec2(0,35),vec2(16.,5.),1.5));
  paint(ink,band(y+35.,2.)*band(x,13.)*band(mod(x,4.)-2.,1.));
  paint(ivory*3.6,box(a-vec2(67.,-54.),vec2(15.,4.9),3.8));
  paint(amber*2.7,band(x-86.,2.)*band(y+55.,5.));
 }
 col+=flare(vec2(x-67.,y+54.),ivory,2.15);
 col+=peach*.058*bell(p+vec2(0,131),vec2(26,14));
}
void neonAlley(inout vec3 col,vec2 p,float u,float h){
 // 在鏡面座標建構一條狹窄的街道
 vec2 q=alleyPlane(p,h,1.);
 vec2 farView=alleyPlane(p,h,.24);
 vec2 nearView=alleyPlane(p,h,1.27);
 col=sky(farView+vec2(610.,0),-40.,.8);
 towerBlock(col,farView+vec2(31,0),133.,1140.,5.,.42,rgb(0x463966));
 taipei101(col,farView-vec2(63,-1093),1.1,.067);
 towerBlock(col,alleyPlane(p,h,.52)+vec2(52,-20),144.,560.,35.,.22,rgb(0x2f3f71));
 vec2 a=vec2(abs(q.x),q.y);
 if(a.x>203.+.036*(-a.y)){
  float face=mod(a.x+.038*a.y,146.);
  col=rgb(0x17132c)+.023*blue*noise(q*.025);
  col+=.029*pink*noise(q*.009);
  vec2 w=vec2(face-73.,mod(q.y,176.)-88.);
  paint(rgb(0x342b45),rect(w,vec2(56.,72.)));
  paint(rgb(0x0c182d),rect(w,vec2(53.,65.)));
  paint(teal*.21,rect(w,vec2(43.,55.)));
  paint(black,band(w.x,3.));
  paint(black,band(w.y,4.));
  paint(black,band(face,10.));
  paint(rgb(0x0f1228),band(w.y+74.,9.));
 }
 wires(col,nearView+vec2(540,0),-1033.,.092,2.);
 wires(col,q+vec2(540,0),-842.,-.25,1.);
 vec4 e=pose(PULSE);
 vec3 left=pink*(.73+1.55*e.z+.59*e.x);
 vec3 right=aqua*(.67+1.31*e.y+.37*e.x);
 signBoard(col,(q-vec2(-310.,-710.))*rot(-.066),1.29,left,ivec4(8,9,11,12),1.);
 signBoard(col,(q-vec2(298.,-491.))*rot(.08),1.04,right,ivec4(4,5,6,7),.3);
 signBoard(col,(nearView-vec2(495.,-981.))*rot(.104),1.44,cherry,ivec4(28,29,30,27),1.);
 signBoard(col,(nearView-vec2(-439.,-222.))*rot(-.035),.94,amber,ivec4(25,26,17,18),.3);
 col+=left*bell(q-vec2(-310.,-710.),vec2(156.,391.))*.149;
 col+=right*bell(q-vec2(298.,-491.),vec2(175.,326.))*.132;
 col*=1.-.58*sm(-143.,-25.,q.y);
 col+=bokeh(q,vec2(57,38),12.,42.,.76)*1.8*exp2(-abs(q.y+96.)/102.);
 // 巷口的遠緣遮住建築物底部，以斷續的濕亮光帶與水面分開。
 float curb=12.+.055*a.x;
 vec3 road=rgb(0x16142a)+.034*teal*noise(q*vec2(.017,.49));
 road+=.046*cherry*noise(q*vec2(.009,.18));
 road+=.53*mix(pink,teal,sm(-60.,80.,q.x))*band(q.y+curb-4.,.85)*sm(.24,.74,noise(q*.032));
 paint(road,sm(-curb-6.,-curb+3.,q.y));
 paperLanterns(col,alleyPlane(p,h,1.57));
 approachingCab(col,alleyPlane(p,h,.81));
}
