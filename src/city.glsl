// 雲層和山稜，在濕空氣中把遠方的光打散
vec3 sky(vec2 p,float lineY,float heat){
 vec2 z=vec2(p.x*.00135,(p.y-lineY)*.00225);
 float f=sat((p.y-lineY+1390.)*.00078);
 float d=fbm(z*1.24+vec2(-T*.037,7.));
 float m=fbm(z*vec2(1.63,3.9)+d*2.+vec2(-T*.061,29.));
 vec3 a=mix(rgb(0x0c1738),rgb(0x171438),heat);
 vec3 b=mix(rgb(0x124369),rgb(0x464072),heat);
 vec3 c=mix(rgb(0x258aac),rgb(0xdd4968),heat);
 float k=f+(m-.5)*.24+(d-.5)*.3;
 vec3 col=mix(a,b,sm(.0,.7,k));
 col=mix(col,c,sm(.55,1.08,k));
 col+=mix(teal,pink,heat)*(.19*d+.07*m)*sm(.1,.8,k);
 col*=.6+.65*d;
 col+=vec3(.4,.21,.42)*sm(.53,.79,m)*sm(.06,.92,k)*.37;
 col+=mix(peach,vec3(1.,.30,.21),heat)*bell(p-vec2(738,lineY-106.),vec2(395,345))*(.22+.64*heat)*(.65+.65*d);
 col+=teal*bell(p-vec2(54,lineY-235.),vec2(380,610))*(.23+.19*heat);
 for(int j=0;j<3;j++){
  float ridge=lineY-255.+j*99.+(fbm(vec2(p.x/433.+j*5.,32.+j))-.5)*323.;
  paint(mix(rgb(0x183d60),rgb(0x4c3456),heat)*(.93-j*.18),sm(-8,10,p.y-ridge)*(.52+.13*j));
 }
 return col;
}
// 樓的窗格依樓層、棟別、辦公室群組改變照明
void towerBlock(inout vec3 col,vec2 p,float width,float height,float seed,float fog,vec3 airColor){
 float k=floor(p.x/width);
 vec2 rnd=h2(vec2(k,seed));float u=hash(vec2(k+61.4,seed));
 float hw=width*(.29+.204*rnd.x),x=mod(p.x,width)-width*.5;
 float y=p.y+height*(.2+.78*pow(rnd.y,1.5));
 if(y < -115.||abs(x)>hw+1.)return;
 vec2 q=vec2(x,y);
 vec3 base=mix(rgb(0x0e1832),rgb(0x263051),u);
 float side=step(hw*(u*1.2-.71),x);
 base*=.48+.54*side;
 vec3 tint=mix(ice,teal,rnd.x);
 float roof=rect(q-vec2(hw*.16,-8.),vec2(hw*.47,9.));
 roof=max(roof,rect(q-vec2(-hw*.50,-4.),vec2(hw*.22,4.)));
 roof=max(roof,rect(q-vec2(hw*.39,-24.*u),vec2(hw*.065,22.*u)));
 roof=max(roof,rect(q-vec2(hw*.28,-32.*u),vec2(.93,52.*u)));
 paint(mix(base,airColor,fog),roof);
 if(rnd.x>.64){
  vec2 a=q-vec2(hw*.28,-84.*u);
  col+=cherry*(1.-fog)*(.8+.5*sin(4.*T+37.*u))*glow(a,2.8);
 }
 if(y<-.8)return;
 float lead=clamp(width/11.,6.,21.)*(.78+.48*u);
 vec2 wh=vec2(lead*(.62+.32*rnd.x),lead);
 vec2 cell=(q+vec2(hw,3.))/wh;
 vec2 ci=floor(cell),local=fract(cell)-.5;
 vec2 r=h2(ci+vec2(9.*k,seed*23.));
 float floorL=hash(vec2(k+seed,ci.y));
 float room=hash(vec2(k*23.+floor(ci.x/3.),ci.y+seed));
 float on=sm(.55,.70,.52*r.x+.23*floorL+.52*room);
 float windows=rect(local*wh,wh*vec2(.34,.18+.165*rnd.y));
 float shutter=1.-.32*step(.24,fract(cell.y*5.+r.y))*(1.-step(.21,r.y));
 vec3 lit=r.y>.38?tint:peach;
 if(u>.68)lit=mix(lit,amber,.43);
 float variation=(.22+1.86*r.y*r.y)*(.63+.37*side)*(.45+.55*room);
 vec3 face=base+(.005+.007*on)*tint;
 face+=tint*.008*side*(.6+.4*floorL);
 face+=windows*shutter*(lit*on*variation*(.90+.24*pc.voice)+tint*.015*floorL);
 if(shot()==5){
  vec4 a=beatEvent(0);
  float sweep=a.y*exp2(-sq((p.x-.17*p.y+86.-1670.*a.x)/215.));
  face+=sweep*mix(teal,peach,rnd.x)*(windows*(.44+on)*shutter+.023)*(.52+.56*a.z);
 }
 face*=1.-.24*band(mod(q.x,wh.x*4.),1.5);
 face+=tint*band(x-hw+2.,1.)*.072;
 if(u>.74)face+=mix(pink,teal,rnd.y)*band(y-6.,1.4)*(.7+pc.air*.22);
 if(rnd.x>.78)face+=mix(amber,blue,u)*band(mod(y,lead*6.)-1.,.6)*.39;
 if(width>114.&&u<.385&&(shot()!=0||mod(k,3.)==1.)){
  // 樓頂的霓虹直招
  vec2 z=q-vec2(hw*.52,hw*.98);
  if(sdf(z,vec2(hw*.244,hw*.89))<0.){
   vec3 n=u>.26?pink:teal;
   int i=int(floor((z.y+hw*.84)/(.42*hw)));
   const int names[16]=int[](8,9,11,12,4,5,6,7,36,46,37,3,44,45,11,12);
   float g=glyph(vec2(z.x/(.42*hw),fract((z.y+hw*.84)/(.42*hw))-.5),names[clamp(i,0,3)+int(rnd.y*4.)*4]);
   face=n*(.118+g*3.04)+.004;
  }
 }
 paint(mix(face,airColor,fog),aa(max(abs(x)-hw,-y)));
}
void taipei101(inout vec3 col,vec2 P,float scale,float mist){
 // 針尖、觀景台、八層竹節、裙樓
 vec2 p=P/scale;float y=p.y,x=p.x;
 vec3 edge=mix(rgb(0x13bbaa),rgb(0x90f8d3),.46);
 vec3 light=edge*(.86+.27*pc.voice+.25*pc.bass+.31*pc.beat);
 vec3 running=vec3(0.);
 if(shot()==5||shot()==7){
  // 每一竹節頂緣的光向上接力。水窪裡的塔也一起變化。
  float stepY=clamp(floor((y-144.)/72.)*72.+180.,87.,746.);
  for(int i=0;i<2;i++){
   vec4 a=beatEvent(i);
   float dy=846.-a.x*1050.;
   vec3 lightColor=i==0?vec3(.55,1.,.94):vec3(1.,.4,.26);
   float pulse=a.y*(.65+.72*a.z);
   running+=lightColor*pulse*exp2(-sq((stepY-dy)/118.));
   col+=lightColor*pulse*.18*bell(p-vec2(0,dy),vec2(155.,138.));
   col+=lightColor*pulse*exp2(-sq(dy/118.))*(.32*glow(p,67.)+.75*streak(p,1.7,295.));
  }
  light+=running*1.7;
 }
 vec3 dark=rgb(0x102b3d),shade=rgb(0x0c2039);
 col+=teal*bell(p-vec2(0,447),vec2(190,370))*.079;
 col+=flare(p,cherry,.55+.41*sin(T*4.02));
 if(abs(x)>145.||y< -60.)return;
 vec3 c=shade;float mask=0.;
 if(y<155.){
  float halfW=y<77.?1.6:y<98.?4.3:y<124.?10.:17.;
  mask=range(0.,155.,y)*band(x,halfW);
  c+=light*(.4+.39*band(mod(y,12.)-6.,1.8)+1.4*band(y-123.,2.1));
  c+=ivory*band(x+halfW-1.,1.3);
 }
 float iy=y-144.;
 if(iy>=0.&&iy<576.){
  float layer=floor(iy/72.),ly=mod(iy,72.);
  float w=75.-ly*.20+.44*layer;
  float corner=-w*.235;
  mask=band(x,w);
  float side=step(corner,x),v=abs(x-corner)/(w+abs(corner)*(2.*side-1.));
  float xw=fract(v*12.)-.5;
  float yw=mod(ly-7.,8.)-4.;
  float rand=hash(vec2(floor(v*12.)+side*28.,floor(iy/8.)));
  float win=band(xw*8.,2.7)*band(yw,2.3)*step(6.,ly);
  c=mix(shade,dark,side);
  c+=light*(.04+.066*side)*(.54+.46*win);
  c+=mix(teal,ivory,rand*.59)*(.11+.9*step(.65,rand))*win*(.16+.49*side);
  c+=running*win*(.17+.62*rand);
  c+=edge*(.6+.45*side)*band(mod(v*3.,1.)*20.-.6,.68);
  c+=light*(2.21*band(ly-2.6,1.9)+.5*band(ly-6.,1.2)+.33*band(ly-69.,1.1));
  c+=light*(band(abs(x)-w+1.9,1.64)+band(x-corner,1.1))*.85;
  c+=peach*band(ly-2.6,1.6)*band(abs(x)-w+4.,4.)*.7;
  if(ly<4.&&abs(x)<w+4.)mask=1.;
 }
 if(iy>=576.){
  float dy=iy-576.;
  float w=78.+.14*dy;
  mask=band(x,w);
  c=mix(shade,dark,step(-.235*w,x));
  c+=light*band(mod((x/w+.235)*90.,17.5)-2.,1.1)*.4;
  c+=ice*.24*band(mod(dy,9.)-4.,2.5)*step(.43,hash(floor(p/9.)));
  c+=edge*(2.*band(dy-10.,2.)+band(abs(x)-w+2.,1.5)*.85);
  vec2 coin=vec2(x-28.,dy-49.);
  c+=peach*(band(length(coin)-15.,2.2)+rect(coin,vec2(4)))*.76;
 }
 paint(mix(c,vec3(.07,.125,.237),mist),mask);
 col+=glow(p-vec2(0,150),24.)*light*.25;
}
// 遠方車燈及散景
vec3 bokeh(vec2 p,vec2 spacing,float radius,float seed,float fillRate){
 vec2 cell=floor(p/spacing);vec3 col=vec3(0);
 for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){
  vec2 index=cell+vec2(i,j);
  vec2 h=h2(index+seed);
  if(h.y>fillRate)continue;
  vec2 pos=(index+.12+.76*h2(index+seed*2.97))*spacing;
  float r=radius*(.24+.76*h.x);
  vec2 q=(p-pos)/r;
  q.x*=1.08;
  float d=length(q);
  float v=.63*rev(.78,1.063,d)+.27*rev(.021,.186,abs(d-.882));
  float u=hash(index+seed*.186);
  col+=lamp(u)*(v+.159*glow(q,1.26))*(.38+.94*hash(index+seed*1.35));
 }
 return col;
}
void cable(inout vec3 col,vec2 p,float y,float slope,float sag,float w,vec3 ink){
 float x=(p.x-540.)/740.;
 float dy=p.y-y-slope*(p.x-540.)-sag*(1.-x*x);
 paint(ink,band(dy,w));
}
void wires(inout vec3 col,vec2 p,float a,float b,float w){
 for(int i=0;i<5;i++)
  cable(col,p,a-12.*i,b-.016*i,44.+28.*sin(i*5.),w*(i==1?1.67:.75),rgb(0x0b1021));
}
void rail(inout vec3 col,vec2 p,float trainX,float cars,float hue){
 // 高架軌道和電聯車，在透視變換前繪製
 vec3 navy=rgb(0x10182a),light=mix(ice,peach,hue);
 float x=p.x,y=p.y;
 float pillar=mod(x+161.,999.)-499.;
 if(y>0.){
  paint(navy,band(pillar,58.+61.*rev(86,220,y)));
  paint(rgb(0x23293b),band(pillar+41.,12.)*sm(88,155,y));
  paint(rgb(0x142037),range(0.,92.,y));
  paint(navy,range(49.,92.,y));
  paint(rgb(0x455169),range(3.,7.,y));
  paint(rgb(0x292939),band(y-33.,2.));
  paint(amber*.63,band(y-8.,1.5)*band(mod(x,76.)-38.,28.));
  bool verse=shot()==1;
  float spacing=verse?186.:234.;
  float pos=mod(x+27.,spacing)-.5*spacing;
  paint(black,band(pos,3.)*range(7.,86.,y));
  paint(rgb(0x0d1629),range(43.,54.,y));
  paint(rgb(0x334059),band(y-53.,1.1));
  paint(rgb(0x263049),band(y-84.,1.2));
  float bolts=rect(vec2(mod(x,53.)-26.,y-31.),vec2(1.4,2.1));
  paint(rgb(0x7b6d67),bolts);
  paint(black,band(mod(x,117.)-58.,1.3)*range(53.,84.,y));
  int index=int(floor((x+27.)/spacing));
  // 主歌角度較低，亮燈設在軌道上緣，讓最左側也露在水線以上。
  float lampY=verse?28.:76.;
  paint(black,box(vec2(pos,y-lampY+4.),vec2(18.,8.),3.));
  // 光暈跨過兩燈之間的中線。不同的明滅狀態下也要累計相鄰兩束光。
  int reach=verse?1:0;
  for(int j=-reach;j<=reach;j++){
   vec2 d=vec2(pos-j*spacing,y-lampY);
   float on=1.;
   if(verse){
    // 「一／盞／盞／退」依次落在 29.5、30、30.5、31 拍。
    const float times[4]=float[](23.7167,24.0500,24.4583,24.8333);
    float age=SONG_TIME-times[clamp(index+j-1,0,3)];
    on=.012+rev(-.035,.175,age)*(.988+.34*exp2(-sq((age+.04)/.101)));
    on*=rev(.67,1.46,abs(d.x)/spacing);
   }
   if(j==0)paint(peach*3.01*on,box(d,vec2(11.,2.6),1.8));
   col+=flare(d-vec2(0.,1.),hue>.5?amber:teal,on*(.61+.28*pc.hit+.46*pc.beat));
   col+=peach*on*.14*bell(d-vec2(0.,33.),vec2(68.,41.));
  }
 }
 if(y>4.||y< -200.)return;
 paint(black,band(y+4.,3.6));
 paint(rgb(0x605363),band(y+2.,.86));
 float u=x-trainX;
 const float unit=644.;
 if(u< -174.||u>cars*unit+287.)return;
 float id=floor(u/unit);vec2 q=vec2(mod(u,unit)-.5*unit,y+88.);
 // 以每節車廂的前後轉向架位置來估計俯仰，鋼軌和號誌保持不動。
 float mid=trainX+(id+.5)*unit;
 float tiltA=.83*sin(.018*(mid-217.))+.21*sin(.053*(mid-217.));
 float tiltB=.83*sin(.018*(mid+217.))+.21*sin(.053*(mid+217.));
 float roll=mix(tiltA,tiltB,.5+q.x/434.);
 float bounce=roll*(shot()==8?.39:1.);
 y-=bounce;q.y-=bounce;
 float d=sdfR(q,vec2(318,71),16.);
 if(u>0.&&u<cars*unit)paint(black,band(y+77.,57.));
 float bd=aa(d)*range(0.,cars*unit,u);
 vec3 body=mix(rgb(0x646578),rgb(0x151f36),sm(-70,70,q.y));
 body+=teal*.11*band(q.y+67.,1.42);
 body+=rgb(0x44718d)*band(q.y-23.,5.);
 body+=blue*.22*band(q.y-31.,2.);
 body+=light*.30*band(q.y-40.,1.);
 body*=1.-.81*band(q.y+9.,37.);
 body*=1.-.32*band(mod(q.x+57.,161.)-80.,2.);
 float door=mod(q.x+80.5,161.)-80.5;
 body*=1.-.53*band(abs(door)-34.,1.)*range(-51.,54.,q.y);
 body*=1.-.63*band(door,1.4)*range(-51.,54.,q.y);
 vec2 win=vec2(mod(q.x,80.5)-40.25,q.y+12.);
 if(abs(door)<34.)win.x=mod(door,32.)-16.;
 float m=box(win,vec2(abs(door)<34.?11.5:33.,24.),4.);
 float lum=.64+.5*hash(vec2(floor(u/80.5),id));
 vec3 inside=light*(1.24+pc.voice*.22)*lum;
 inside+=ivory*band(win.y+18.,1.5)*1.43;
 inside*=1.-.53*band(mod(q.x,32.)-16.,1.);
 // 乘客、扶手與車內照明
 float cell=floor(u/49.);
 float r=h1(cell+12.);
 vec2 person=vec2(mod(u,49.)-24.5+(r-.5)*14.,y+108.+r*11.);
 float sway=.074*sin(3.72*T+.52*id)+.063*sin(1.83*T+5.9*r);
 person=rot(sway)*(person-vec2(0.,24.))+vec2(0.,24.);
 person.y+=.86*sin(3.45*T+31.*r)+.41*(tiltA-tiltB);
 float tall=step(.47,r);
 float head=circle(person,7.2+1.14*tall);
 float hair=box(person-vec2(-1.,1.),vec2(7.7,8.+4.*tall),5.7);
 float coat=box(person-vec2(0,24.),vec2(13.2,15.),8.);
 float neck=rect(person-vec2(0.,9.),vec2(4.,5.));
 float sil=max(max(head,hair),max(coat,neck));
 float rod=band(mod(u+16.,80.5)-40.,1.24);
 vec2 belt=rot(.154*sin(3.84*T+id*.52+.19*sin(u*.016))+.067*roll)*vec2(mod(u,39.)-19.5,y+127.);
 float strap=band(length(belt-vec2(0.,13.))-4.,.74);
 strap=max(strap,band(belt.x,.65)*range(0.,10.,belt.y));
 inside*=1.-.56*max(rod,strap);
 inside=mix(inside,navy,.83*sil*step(.26,r));
 inside+=amber*.13*band(abs(win.x)-26.,2.);
 inside*=.71+.28*rev(0.,26.,abs(win.y));
 body=mix(body,inside,m);
 // 沿軌道固定的照明和遮蔽，以不同速度掠過金屬與玻璃。
 float spec=mod(x+.33*q.y+48.,517.)-258.5;
 body*=1.-.29*exp2(-sq((spec-103.)/17.));
 body+=mix(teal,peach,hue)*exp2(-sq(spec/44.))*(.071+.129*m+.20*body);
 body+=ice*m*.064*exp2(-sq((spec+78.)/12.));
 body+=ice*.23*band(q.y-54.,1.6);
 body+=teal*.087*band(q.y-60.,1.);
 body+=blue*.32*band(q.y-31.,4.);
 body*=1.-.41*rect(vec2(abs(door)-30.,q.y-24.),vec2(2.,8.));
 body*=1.-.57*band(q.y+48.,1.);
 if(abs(q.x)<303.){
  float code=band(q.y+57.,5.3)*band(door,20.);
  body=mix(body,vec3(.012,.016,.017),code);
  float display=glyph(vec2(door+6.,q.y+57.)/10.,31)+glyph(vec2(door-6.,q.y+57.)/10.,32);
  body+=amber*2.63*code*display;
 }
 if(id==cars-1.&&q.x>244.){
  float cab=box(q-vec2(295.,-10.),vec2(35.,41.),8.);
  body=mix(body,navy+teal*.037,cab);
  body+=ice*.23*rect(q-vec2(289.,-20.),vec2(16.,17.));
  body+=amber*rect(q-vec2(291.,-48.),vec2(19.,2.6));
  body+=ivory*rect(q-vec2(306.,31.),vec2(9.,4.));
  body+=teal*.17*band(q.x-263.,1.6);
 }
 if(id==0.&&q.x< -277.)body=mix(body,navy,rect(q-vec2(-304,-12),vec2(21,32)));
 // 底盤、轉向架與鋼軌的側緣，讓窗口亮光只從車廂的接縫下透出。
 float under=range(0.,cars*unit,u);
 paint(navy,box(vec2(q.x,y+14.),vec2(297.,9.),4.)*under);
 paint(rgb(0x242a40),rect(vec2(q.x,y+9.),vec2(142.,3.))*under);
 paint(body,bd);
 paint(black,range(-20.,0.,y)*band(abs(q.x)-216.,56.)*under);
 if(abs(u)<162.)col+=rev(63,162,abs(u))*flare(vec2(u-10.,p.y+55.),cherry,1.6);
 if(abs(u-unit*cars)<279.)col+=rev(121,279,abs(u-unit*cars))*flare(vec2(u-unit*cars+11.,p.y+55.),peach,3.);
}
void guardrail(inout vec3 col,vec2 p,float height){
 float y=p.y-height;
 float x=mod(p.x,339.)-169.;
 vec3 ink=rgb(0x0a1020);
 paint(ink,band(x,9.5)*range(-182.,6.,y));
 paint(rgb(0x29304d),band(x+7.,1.8)*range(-182.,0.,y));
 paint(ink,band(y+177.,9.));
 paint(rgb(0x917384),band(y+185.,1.45));
 paint(ink,band(y+86.,3.));
 paint(ink,band(y+35.,3.));
 paint(rgb(0x50546d),band(y+89.,.9));
 col+=pink*.15*streak(vec2(x,y+185.),2.,84.);
 // 欄杆後縮，近處留一段帶有反光的濕石面
 float edge=height-p.y;
 float joint=mod(p.x+76.,173.)-86.5;
 float grain=noise(p*vec2(.21,.9));
 vec3 stone=mix(rgb(0x09101f),rgb(0x192139),grain);
 stone+=vec3(.019,.016,.023)*sm(5,35,edge);
 stone+=ice*.064*band(edge-29.,1.23)*grain;
 stone+=amber*.036*band(edge-31.,1.6)*noise(p*.025);
 stone*=1.-.56*band(joint,1.45);
 paint(stone,range(-.6,32.,edge));
 paint(rgb(0x080c19),range(12.,25.,edge));
 col+=mix(pink,ice,sm(0,1100,p.x))*.035*band(edge-1.,1.)*noise(p*.008);
 paint(black,box(vec2(x,edge-30.),vec2(16.,5.),2.));
}
void skyline(inout vec3 col,vec2 p,float h,float shift,float heat,float towerX,float towerY,float sc){
 vec3 fog=mix(rgb(0x367799),rgb(0xb85679),heat)*.65;
 vec2 q=p-vec2(0,h);
 towerBlock(col,q+vec2(shift*.31+55,42),70.,481.,47.,.78,fog);
 towerBlock(col,q+vec2(shift*.39,23),118.,541.,28.,.52,fog);
 if(sc>.01)taipei101(col,p-vec2(towerX,towerY),sc,.12);
 towerBlock(col,q+vec2(shift*.53+161.,15),97.,393.,12.,.36,fog);
 towerBlock(col,q+vec2(shift*.76,-127.),196.,451.,23.,.15,fog);
 towerBlock(col,q+vec2(shift*.97+69.,-206.),171.,352.,39.,.06,fog);
 float y=q.y;
 col+=teal*.067*exp2(-abs(y+113.)*.0039);
 col+=bokeh(vec2(p.x+shift,q.y),vec2(32,47),5.,8.,.63)*.77*exp2(-abs(y)/137.);
 col+=bokeh(vec2(p.x+shift-T*93.,q.y+67),vec2(69,9),4.,39.,.85)*1.4*exp2(-abs(y+66.)/15.);
}
