vec3 cab(vec2 p,vec3 col,float speed){
 if(p.x>2650.||p.x< -580.||p.y< -181.||p.y>1450.)return col;
 // 濕地上黃色光暈、倒影、輪胎陰影
 float mirrored=step(779.,p.y);
 vec2 v=p;
 float fade=1.;
 if(mirrored>.5){
  float amount=sm(779,920,p.y);
  v.y=1558.-p.y;
  v+=vec2(11.,65.)*amount*(noise(v*vec2(.04,.45)+T*.91)-.5);
  fade=.49*rev(808,1375,p.y);
 }
 col*=1.-bell((p-vec2(1014,767)),vec2(998,80))*.93;
 col+=amber*.19*bell(p-vec2(1830.,742.),vec2(523.,131.));
 col+=cherry*.18*bell(p-vec2(51.,711.),vec2(434.,145.));
 float rear=speed-591.,front=speed+594.;
 float fraction=clamp((v.x-409.)/1185.,-.25,1.25);
 float suspension=mix(damper(rear),damper(front),fraction);
 vec2 road=v;
 for(int i=0;i<2;i++){
  float x=i==0?409.:1594.;
  float delta=axleLevel(i==0?rear:front);
  vec2 z=road-vec2(x,612.+delta);
  vec2 inner=road-vec2(x,582.+suspension);
  paint(rgb(0x0a0f1b),fade*box(inner,vec2(189.,81.),14.));
  paint(rgb(0x0a0f1b),fade*circle(inner+vec2(0.,10.),181.)*rev(606.,650.,road.y));
  if(abs(z.x)>183.||abs(z.y)>183.)continue;
  vec4 wheel=sampleArt(z+vec2(268.,321.));
  float rad=length(z);
  vec3 rubber=sq(wheel.rgb)*.71;
  float phase=speed/171.;
  vec2 spoke=rot(-phase)*z;
  float spin=atan(spoke.y,spoke.x);
  float rib=abs(sin(2.5*spin));
  float halo=sm(32.,45.,rad)*rev(107.,119.,rad);
  vec3 metal=mix(ice,peach,sm(-98.,103.,z.x));
  rubber+=metal*halo*rev(.10,.42,rib)*(.19+.28*sm(-103.,71.,-z.y));
  rubber+=ivory*band(rad-111.,2.3)*(.09+.24*sm(.09,.95,cos(3.*spin)));
  rubber+=metal*band(rad-42.,1.6)*.39;
  rubber+=teal*.041*band(rad-153.,11.)*pow(.5+.5*sin(52.*spin),5.);
  rubber*=1.-.58*sm(49.,159.,z.y);
  paint(rubber,fade*wheel.a);
 }
 v.y-=suspension;
 v.x+=.0019*(v.y-592.)*(damper(front)-damper(rear))*.43;
 if(v.x>0.&&v.x<2047.&&v.y>=0.&&v.y<=845.){
  vec4 a=sampleArt(v+vec2(0,4992));
  vec3 car=sq(a.rgb)*(.65+v.x*.000214);
  float window=(1.-sm(.09,.29,luma(a.rgb)))*rev(332.,352.,v.y);
  vec2 glass=vec2(v.x+speed*.93,v.y);
  float reflection=noise((glass+v.y*.4)*vec2(.009,.002));
  car+=mix(teal,pink,sm(.2,.7,reflection))*sm(.6,.92,reflection)*window*.21;
  car+=peach*.053*noise(vec2(.011*glass.x-.004*v.y,0.))*range(127.,331.,v.y);
  car+=teal*.09*bell(v-vec2(477,273),vec2(266,167));
  car+=.24*vec3(.09,.012,.03)*sm(550,670,v.y);
  // 光從固定的店面門柱與燈箱掃過車窗及漆面。
  float lane=v.x-1000.+speed;
  float wave=lane+.42*(v.y-281.);
  float glints=exp2(-sq((wave-372.)/148.))+.75*exp2(-sq((wave+227.)/72.));
  float reflect=sm(93.,141.,v.y)*rev(292.,356.,v.y);
  car+=mix(ice,peach,sm(-201.,336.,lane))*glints*(.26*reflect+.087+.49*car);
  car*=1.-.39*exp2(-sq((wave+622.)/83.));
  car+=peach*.086*exp2(-sq((v.y-412.+21.*sin(wave*.004))/37.))*sm(-762.,283.,lane);
  car+=peach*box(v-vec2(924,60),vec2(71.,21.),11.)*.63;
  float word=glyph((v-vec2(879,59))/42.,51)+glyph((v-vec2(924,59))/42.,52)+glyph((v-vec2(969,59))/42.,13);
  car=mix(car,rgb(0x1d2135),word);
  float word2=glyph((v-vec2(1037,481))/87.,8)+glyph((v-vec2(1124,481))/87.,9);
  car=mix(car,rgb(0x462635),word2);
  paint(car,fade*a.a);
 }
 vec2 head=v-vec2(1896,457);
 vec2 tail=v-vec2(137,385);
 col+=ivory*fade*(glow(head,31.)*6.4+streak(head,3.1,283.)*1.34+glow(head,137.)*.29);
 col+=cherry*fade*(glow(tail,30.)*4.7+streak(tail,6.,198.)*.72+glow(tail,146.)*.31);
 col+=peach*bell(head-vec2(319.,87.),vec2(316,127))*.16;
 // 車輪捲起細碎的雨水
 vec2 s=road-vec2(361,776);
 if(s.x>591.)s.x-=1185.;
 float spray=bell(s+vec2(132,39),vec2(180,59))*sm(.38,.78,noise(s*.059+vec2(T*18.,T*.76)));
 col+=ice*spray*(.11+.65*sm(.65,.92,noise(s*.241+T*3.6)));
 if(mirrored<.5&&s.y> -197.){
  float aft=-s.x;
  float far=sm(84.,177.,aft)*rev(361.,550.,aft);
  float arch=s.y+17.+.31*(aft-89.)-.00059*sq(aft-125.);
  float turbulent=fbm(s*vec2(.019,.047)+vec2(T*15.,-T*4.8));
  float body=exp2(-sq(arch/(29.+.106*abs(aft))))*far;
  vec3 lit=mix(cherry,ice,sm(44.,389.,p.x));
  col+=lit*body*turbulent*.21;
  vec2 uv=(s+vec2(928.*T,212.*T-.00048*sq(aft-267.)))/vec2(22.,11.);
  vec2 shards=fract(uv)-.5+(h2(floor(uv))-.5)*.59;
  col+=ivory*body*sm(.17,.64,turbulent)*.51*exp2(-d2(shards/vec2(.24,.084)));
 }
 return col;
}
void passingCab(inout vec3 col,vec2 p,float h){
 float t=(T-15.00)/2.7;
 if(t<0.||t>1.)return;
 vec2 carP=streetToCab(p,h);
 vec3 sum=vec3(0);
 int samples=pc.samples>=4?2:7;
 for(int i=0;i<samples;i++){
  float dx=(float(i)-.5*float(samples-1))*(pc.samples>=4?2.:4.5);
  sum+=cab(carP-vec2(dx,0),col,cabTravel()+dx);
 }
 col=sum/float(samples);
}
