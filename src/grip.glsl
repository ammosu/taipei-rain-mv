// 獨立的 3 倍向量手稿，RGBA 為已乘覆蓋率的 sRGB，取樣後回到線性光。
layout(std430,binding=7) readonly buffer GripBook{uint gripInk[];};
vec4 gripRead(int k){return unpackUnorm4x8(gripInk[clamp(k,0,2048*4096-1)]);}
vec4 handArt(vec2 base,vec2 p){
 vec2 a=base+3.*p-.5;
 ivec2 i=ivec2(floor(a));vec2 u=fract(a);
 int k=i.x+2048*i.y;
 vec4 c=mix(mix(gripRead(k),gripRead(k+1),u.x),
            mix(gripRead(k+2048),gripRead(k+2049),u.x),u.y);
 c.rgb=c.rgb*c.rgb/max(.001,c.a);
 return c;
}
vec4 skinOver(vec4 a,vec4 b){return a+b*(1.-a.a);}
vec2 wristCoord(vec2 q,Reach g){
 vec2 h=q-g.wrist;
 float arc=sm(130.,439.,h.x);
 float wait=sm(-.12,.41,g.age);
 h.y-=arc*(18.*sin(g.age*3.17)*g.open+
       wait*(5.8*g.press+2.6*sin(g.age*2.3)+.8*sin(g.age*5.8)));
 h.x-=arc*(12.*g.open+wait*(1.7*sin(g.age*2.44)-6.2*g.press));
 return h;
}
vec4 behindCup(vec2 q,Reach g){
 vec2 r=wristCoord(q,g);
 // 虎口沿遠側杯緣轉入。拇指早於小指貼上，收緊時略為下壓。
 float seat=sm(-.56,-.07,g.age);
 r.y+=mix(5.,16.,seat)-3.6*g.press-17.*sm(177.,221.,r.x);
 r=vec2(180.,114.)+rot(.22*g.open-.062*g.press)*(r-vec2(180.,114.));
 if(r.x<0.||r.x>260.||r.y<3.||r.y>245.)return vec4(0.);
 vec4 thumb=handArt(vec2(241.,1870.),r);
 thumb.rgb*=vec3(.93,.78,.82)*mix(1.,.49,seat*rev(144.,192.,q.x));
 return thumb*rev(209.,241.,r.x);
}
// 將近側指面反投影到展開的指節。不同骨段有不同的縮短量及遮光角度。
vec2 fingerCoord(vec2 q,int i,Knuckles k,Reach g){
 vec2 l=k.d,r=k.c;
 float begin=0.,end=60.;
 if(q.x>k.c.x){l=k.c;r=k.b;begin=60.;end=130.;}
 if(q.x>k.b.x){l=k.b;r=k.a;begin=130.;end=205.;}
 if(q.x>k.a.x){l=k.a;r=l+vec2(65.,0.);begin=205.;end=270.;}
 float f=(q.x-l.x)/(r.x-l.x);
 float x=mix(begin,end,f);
 float z=mix(l.y,r.y,sat(f));
 vec2 axis=digitAxis(i,k,g,x,z);
 return vec2(x,(q.y-axis.x)/axis.y);
}
vec4 onCup(vec2 q,Reach g,out float shade){
 shade=0.;
 vec2 h=q-g.wrist;
 if(h.x< -148.||h.x>650.||h.y<3.||h.y>569.)return vec4(0.);
 vec2 r=wristCoord(q,g);
 vec4 result=vec4(0.);
 if(r.x>65.&&r.y>60.&&r.y<574.)result=handArt(vec2(30.,18.),r);
 float touch=1.-g.open;
 // 二次反射讓側光跟隨杯壁，關節之間有窄窄的接觸陰影。
 result.rgb*=.91+.08*sm(158.,298.,r.x);
 result.rgb+=result.a*(ice*.038*bell(r-vec2(167.,107.),vec2(68.,81.))
         +amber*.086*bell(r-vec2(332.,156.),vec2(63.,107.))*(.61+.52*pc.voice));
 if(h.x<251.&&h.y<369.){
  for(int i=3;i>=0;--i){
   Knuckles k=fingers(i,g);
   vec2 v=fingerCoord(h,i,k,g);
   float contact=sm(-.58,-.055,g.age-i*.038);
   float d=sdfR(v-vec2(108.,7.+10.*(1.-contact)),vec2(111.,22.8),21.);
   shade=max(shade,(.09+.91*contact)*(.39*rev(-1.,17.,d)+.41*rev(0.,5.,d)));
   if(v.x< -3.||v.x>271.||abs(v.y)>39.)continue;
   vec4 ink=handArt(vec2(44.,2770.+336.*float(i)),v);
   float seam=rev(158.,237.,v.x)*result.a+(1.-result.a)*rev(185.,206.,v.x);
   ink*=seam;
   ink.rgb*=mix(vec3(1.02,.99,.97),vec3(.85,.79,.87),float(i)/3.);
   // 受光的第二節在窗邊形成小亮帶，指腹接觸處帶一點杯套反色。
   float gleam=bell(v-vec2(134.,-13.),vec2(32.,12.));
   float pad=bell(v-vec2(24.,5.),vec2(35.,19.));
   ink.rgb*=1.-.125*bell(v-vec2(59.,4.),vec2(31.,28.));
   ink.rgb+=ink.a*(peach*.17*gleam+
                    (.023*teal+.115*g.press*vec3(.82,.86,.58))*pad*contact);
   ink.rgb+=ink.a*(ice*.068*exp2(-sq((v.x-18.)/43.))*rev(-19.,2.,v.y)
          +peach*.089*exp2(-sq((v.y+19.)/6.))*sm(-8.,53.,v.x));
   result=skinOver(ink,result);
  }
 }
 result.rgb*=mix(vec3(1.),vec3(.872,.903,.985),sm(36.36,38.93,SONG_TIME));
 shade=max(shade,.31*sm(56.,146.,h.x)*rev(102.,158.,abs(h.y-190.))*touch);
 return result;
}
