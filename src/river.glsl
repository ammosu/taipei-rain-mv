// 尾聲的河岸。雲間的月牙、城市、兩層橋和慢慢遠去的黃光。
vec3 nightSky(vec2 p,float h,float u){
 vec2 q=vec2(p.x*.00157,(p.y-h)*.0021);
 float m=fbm(q*vec2(.94,1.79)+vec2(-T*.032,5.14));
 float n=fbm(q*vec2(1.24,2.85)+m*1.56+vec2(-T*.07,1.36));
 float v=sm(-1200,-121,p.y-h+(m-.5)*241.);
 vec3 col=mix(rgb(0x07122e),rgb(0x225179),v);
 col+=teal*.155*sm(-590,73,p.y-h);
 col+=vec3(.093,.054,.136)*bell(p-vec2(912.,h-177.),vec2(402.,349.));
 vec2 lune=p-vec2(498.,h-817.);
 float cover=fbm((q+vec2(4,-.54))*vec2(1.78,5.31)+vec2(-T*.113,5.2));
 float cloud=sm(.36,.74,cover*.39+n*.61);
 col+=ice*.135*glow(lune,152.)*(.51+.51*cloud);
 col*=.72+.47*m;
 col=mix(col,rgb(0x0f193e)+.042*ice*v,.63*cloud);
 float crescent=aa(length(lune)-50.)*aa(52.-length(lune-vec2(17.,-19.)));
 float show=sm(.07,.64,u);
 col+=ivory*crescent*3.19*show*(1.-cloud*.89)*(.72+.28*n);
 col+=peach*glow(lune,54.)*.22*show;
 col+=ice*.074*glow(lune,117.)*show;
 // 山線上的紅色訊號燈和零星聚落
 for(int j=0;j<3;j++){
  float y=h-336.+float(j)*91.+(fbm(vec2(p.x*.0029+float(j)*37.,21.))-.5)*207.;
  float yy=p.y-y;
  paint(mix(rgb(0x21395a),rgb(0x111f3d),float(j)*.44),sm(-3,3,yy)*(.77+.078*j));
 }
 return col;
}
vec3 farBank(vec2 q,float lineY,float u){
 float shift=2.8*u;
 vec3 col=nightSky(q+vec2(shift*.039,0),lineY,u);
 vec2 z=q-vec2(0.,lineY);
 vec3 mist=rgb(0x275275);
 towerBlock(col,z+vec2(17.+shift*.28,4.),64.,257.,92.,.59,mist);
 towerBlock(col,z+vec2(56.+shift*.41,-70.),103.,387.,37.,.41,mist);
 taipei101(col,z-vec2(839.,-674.),.721,.116);
 towerBlock(col,z+vec2(117.+shift*.63,-83.),94.,315.,66.,.16,mist);
 towerBlock(col,z+vec2(71.+shift*.92,-54.),70.,193.,71.,.085,mist);
 towerBlock(col,z+vec2(93.+shift,-32.),53.,121.,5.,.06,mist);
 col+=teal*.045*exp2(-abs(z.y+87.)*.008);
 col+=bokeh(z+vec2(shift+132.,11.),vec2(24,18),5.2,1.,.82)*1.18*exp2(-abs(z.y+18.)/45.);
 col+=bokeh(z-vec2(T*54.,6),vec2(37,5),3.,19.,.84)*1.57*exp2(-abs(z.y+6.)/9.);
 col+=vec3(.086,.045,.069)*bell(z-vec2(907.,-141.),vec2(412.,203.));
 return col;
}
void archBridge(inout vec3 col,vec2 q,float u){
 // 兩道橘紅色鋼拱跨過河
 float x=q.x,y=q.y;
 float unit=1171.;
 float span=mod(x+167.,unit)-.5*unit;
 float a=span/(.48*unit);
 float top=-255.*(1.-a*a);
 float cableX=mod(span+unit*.5,49.)-24.5;
 float cables=band(cableX,1.3)*range(top,-3.,y);
 vec3 rust=rgb(0x672d41);
 float d=(y-top)/sqrt(1.+a*a*.8);
 paint(rgb(0x391e3b),cables);
 paint(rust,band(d+6.,6.)*rev(0,7,y));
 paint(rgb(0xac4f43),band(d+10.,1.2)*rev(-3,2,y));
 float d2=(y-top+18.)/sqrt(1.+a*a*.8);
 paint(rgb(0x552538),band(d2+6.,5.)*rev(-1,4,y));
 paint(rgb(0xd65b42),band(d2+10.,1.35)*rev(-3,3,y));
 paint(rgb(0x13142b),band(y-9.,10.));
 paint(rgb(0x4b3043),band(y-2.,1.5));
 paint(rgb(0x51243b),band(y-14.,2.5));
 paint(rgb(0x1b1931),band(y+13.,1.8));
 paint(rgb(0x120f22),band(cableX,2.1)*band(y+8.,7.));
 col+=amber*.52*streak(vec2(cableX,y+17.),1.1,64.);
 float light=mod(span+unit*.5,98.)-49.;
 col+=flare(vec2(light,d2+9.),vec3(1.,.144,.069),.54)*rev(-1,4,y);
 col+=glow(vec2(cableX,d),2.5)*amber*rev(-1,4,y);
 // 移動的車燈，白紅兩個方向
 float lane=mod(x-T*148.,246.)-123.;
 float lane2=mod(x+T*204.,173.)-86.;
 col+=ivory*streak(vec2(lane,y+8.),1.64,32.)*(1.9+.38*pc.air);
 col+=cherry*streak(vec2(lane2,y+3.),2.21,41.)*2.18;
 if(y>17.){
  float pillar=abs(abs(span)-.5*unit);
  paint(rgb(0x091126),band(pillar,26.+rev(18,68,y)*36.));
  col+=amber*.14*bell(vec2(cableX,y-32.),vec2(16,43));
 }
}
vec3 riverside(vec2 p,float h,float u){
 vec2 q=planeRef(p,Q_CITY);
 float bank=1006.;
 vec2 z=q;
 float depth=z.y-bank;
 float n=noise(q*vec2(.022,.17)+vec2(T*.77,T*1.78));
 float m=fbm(q*vec2(.0051,.101)+vec2(T*.62,-T*.46));
 if(depth>0.){
  z.y=bank-depth*.81+(n-.5)*39.+(m-.5)*82.;
  z.x+=((m-.5)*42.+(n-.5)*19.)*sm(0,134,depth);
 }
 vec3 col=farBank(z,bank,u);
 if(depth>0.){
  col=col*(.27+.17*n)*rev(100,611,depth);
  col+=rgb(0x0c2540)*(.46+.55*n);
  col+=ice*streak(vec2(q.x-421.-127.*(m-.5),depth),273.,72.)*.11*sm(.13,.78,u);
  col+=peach*.128*streak(vec2(q.x-861.-112.*(m-.5),depth),194.,43.);
  col+=teal*bell(vec2(q.x-816.-79.*(m-.5),depth),vec2(60.,395.))*.31*(.55+.77*n);
  col+=aqua*.017*sm(.51,.9,n);
  col+=peach*.19*band(depth-2.,1.1);
 }
 vec2 bridge=planeRef(p,Q_ARCH)-vec2(489.,1112.);
 archBridge(col,bridge,u);
 vec2 train=(planeRef(p,Q_TRACK)-vec2(0,1193))/.492;
 rail(col,train,7141.*u-3608.,5.,.94);
 col+=teal*.023*bell(q-vec2(451.,1101.),vec2(764,118));
 vec2 lights=planeRef(p,12.);
 col+=bokeh(lights+vec2(0.,86.),vec2(67,36),7.,71.,.58)*exp2(-abs(lights.y-1182.)/54.);
 vec2 barrier=quayUV(p,Q_EDGE);
 if(p.y>h)barrier.y=-barrier.y;
 guardrail(col,barrier*vec2(315.,-315.),0.);
 vec2 pole=(quayUV(p,-.42)-vec2(-1.343,.391))*vec2(493.,-493.);
 paint(black,band(pole.x,13.5)*range(-1040.,192.,pole.y));
 paint(rgb(0x33435a),band(pole.x+9.,2.1)*range(-1041.,192.,pole.y));
 paint(black,line(pole,vec2(0,-1035),vec2(211,-1116),11.));
 paint(black,line(pole,vec2(0,-929),vec2(122,-1078),4.));
 paint(black,box(pole-vec2(222,-1110),vec2(63.,15.),11.));
 col+=ivory*box(pole-vec2(224,-1093),vec2(56.,5.),3.)*5.;
 col+=flare(pole-vec2(223,-1092),peach,3.5);
 col+=amber*.24*bell(pole-vec2(221,-961),vec2(183.,286.));
 col+=peach*.057*bell((pole-vec2(218,-748))*vec2(1.,.57),vec2(328,321));
 return col;
}
