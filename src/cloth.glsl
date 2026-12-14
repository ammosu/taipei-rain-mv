// 各層採預乘 alpha，在發光項加入前合成。
vec4 overInk(vec4 front,vec4 back){return front+back*(1.-front.a);}
vec4 layerAt(vec2 q,float scale,int row,vec4 bounds){
 if(any(lessThan(q,bounds.xy))||any(greaterThan(q,bounds.zw)))return vec4(0);
 q.y+=float(row);
 vec4 a=sampleArt(q);
 if(scale<.52){
  float d=.245/scale;
  a=(a+sampleArt(q+vec2(d,d))+sampleArt(q+vec2(-d,d))+sampleArt(q+vec2(d,-d))+sampleArt(q-vec2(d,d)))*.2;
 }
 return a;
}
// 依成像位置找出對應的布節，使用端點切線做 Hermite 插值。
vec4 silkTail(vec2 p,float scale){
 if(p.x>810.||p.x< -40.||p.y<315.||p.y>1810.)return vec4(0);
 int lower=0,upper=LINKS;
 for(int i=0;i<5;i++){
  int mid=(lower+upper)/2;
  if(pose(mid+3).x>p.x)lower=mid;else upper=mid;
 }
 vec4 a=pose(lower+3),b=pose(lower+4);
 float du=b.x-a.x;
 float u=(p.x-a.x)/du;
 if(u<0.||u>1.)return vec4(0);
 float t=(float(lower)+u)/float(LINKS);
 float h=mix(a.y,b.y,smoothP(u))+du*u*(1.-u)*(a.z*(1.-u)-b.z*u);
 float slope=mix(a.z,b.z,u);
 float halfWidth=mix(a.w,b.w,u)*sqrt(1.+slope*slope*.8);
 float v=(p.y-h)/halfWidth;
 float flutter=.65+.35*sin(T*7.1-t*9.);
 float l=907.-t*893.+slope*v*19.;
 float fringe=rev(55.,108.,l);
 l+=fringe*(v*5.+sin(v*11.+T*5.9)*5.);
 v+=fringe*.10*sin(l*.092+T*9.6);
 vec4 tex=layerAt(vec2(l,1200.+64.*v),scale,SCARF_ROW,vec4(6,1109,921,1291));
 float fold=cos(t*12.-T*5.32+v*.63);
 vec3 light=vec3(.99,.93,.95)*(.97+.24*fold-.115*slope);
 tex.rgb*=light;
 tex.rgb+=vec3(.23,.105,.055)*tex.a*rev(.0,.058,abs(v+.84))*flutter;
 tex.rgb+=vec3(.08,.031,.04)*tex.a*bell(vec2(v+.4,fold-.99),vec2(.26,.39));
 return tex;
}
vec2 shoulderCoord(vec2 a,float wind){
 float up=rev(1120.,2890.,a.y);
 float amount=shot()==6?.57:shot()==8?.46:1.;
 a.x-=up*amount*(7.1*sin(1.82*T)+wind*12.3);
 a.y+=pose(0).x*up;
 return a;
}
vec2 elbowAt(){
 vec2 shoulder=vec2(854.,1111.);
 return shoulder+rot(-.49*pose(1).x)*(vec2(978.,1455.)-shoulder);
}
vec2 handleAt(){
 return elbowAt()+rot(-.74*pose(1).x)*(vec2(1200.,1086.)-vec2(978.,1455.));
}
// 讓握點向後撐。手握在傘頂中心軸的下端，傘布和金屬桿共用一個傾角。
float sideTilt(){return .104+.236*pose(1).y;}
const vec2 sideSize=vec2(1.159,1.024);
const float sideLength=1150.;
vec2 sideRod(vec2 a){return rot(sideTilt())*(a-handleAt());}
vec2 sideRoof(vec2 rod){
 return (rod+vec2(0.,sideLength))/sideSize+vec2(1000.,57.);
}
vec2 coatCoord(vec2 a){
 float u=rev(699.,1093.,a.x)*sm(1187.,1719.,a.y)*rev(2204.,2491.,a.y);
 vec2 q=mix(a,rot(pose(1).w)*(a-vec2(807.,1037.))+vec2(807.,1037.),u);
 float hem=rev(435.,1072.,a.x)*sm(1462.,2204.,a.y)*rev(2492.,2709.,a.y);
 q.y+=hem*(37.*sin(.009*a.x+T*3.59)+56.*pose(2).x);
 q.x+=hem*(22.*sin(.008*a.x+T*4.61)+52.*pose(0).w);
 return q;
}
vec2 headCoord(vec2 a,int s){
 vec4 k=pose(0);
 float tilt=(k.z+(s==0?pose(CABIN).w:0.))*mix(1.,.12,sm(816.,964.,a.y));
 vec2 body=rot(tilt)*(a-vec2(915.,873.))+vec2(915.,873.);
 float exhale=sm(32.9,33.9,T)*rev(34.28,35.21,T);
 exhale+=sm(47.21,48.97,T)*rev(49.88,50.85,T);
 float jaw=sm(746,786,body.y)*rev(821,871,body.y)*sm(908,1059,body.x);
 body.y-=4.6*jaw*exhale;
 float v=rev(135.,936.,body.x);
 float strength=s==0?.16:1.;
 float flow=sm(441.,811.,body.y)*v*strength;
 float phase=T*4.77-6.89*v+.0017*body.y;
 float breeze=mix(k.w,pose(2).x,sm(.24,.91,v));
 body.y+=flow*(54.*sin(phase)+19.*sin(phase*1.86+.012*a.y)+118.*breeze);
 body.x+=flow*(17.*cos(.008*a.y-T*3.15)+43.*breeze);
 return body;
}
vec2 fingerCoord(vec2 a,vec2 umbrella,int s){
 vec2 fore=rot(.74*pose(1).x)*(a-elbowAt())+vec2(978.,1455.);
 vec2 upper=rot(.49*pose(1).x)*(a-vec2(854.,1111.))+vec2(854.,1111.);
 vec2 hand=mix(upper,fore,sm(904.,1057.,a.x));
 hand=mix(hand,umbrella,sm(1112.,1186.,hand.x)*rev(1131.,1257.,hand.y));
 // 視握力調整四指彎曲程度。金屬桿另以剛體繪製，永遠通過掌心。
 float grip=sm(46.05,47.13,T)*(1.-.74*sm(47.43,49.54,T))+.21*sm(26.56,27.4,T)*rev(28.,30.,T);
 float squeeze=bell(hand-vec2(1227,1092),vec2(56.,57.));
 float delay=sm(1053.,1154.,hand.y)*.203;
 float close=sm(46.01,46.89,T-delay)*rev(47.18,47.88,T-delay);
 hand.x+=(6.*grip+6.7*close+.52*sin(T*9.37))*squeeze;
 hand.y+=(hand.y-1090.)*squeeze*(.13*grip+.149*close);
 float thumb=bell(hand-vec2(1185.,1031.),vec2(25.,22.));
 hand.y+=thumb*(grip*-7.+2.1*sin(T*4.92));
 return hand;
}
// 獨立的飛髮，讓髮尾依各自的相位滯後，在強光前出現纖細的輪廓。
vec4 strayHair(vec2 q,float zoom,float strength){
 if(q.x>799.||q.x<0.||q.y<550.||q.y>1350.)return vec4(0);
 float alpha=0.;
 vec3 color=vec3(0.);
 float wind=pose(2).x*strength;
 for(int i=0;i<12;i++){
  float j=float(i);
  float r=h1(j+11.),v=h1(j+11.73);
  float t=sat((795.-q.x)/(419.+r*349.));
  float h=571.+v*157.+(313.+(r-.5)*191.)*sm(0.,.68,t);
  h+=t*(45.*sin(t*6.9+j*.43)+26.*sin(t*4.-T*4.+r*8.)-wind*117.-31.*sin(T*5.1-t*9.+j*.61));
  float stroke=rev(-1.2/zoom,1.2/zoom,abs(q.y-h)-(.82+3.3*v)*(1.-t));
  stroke*=rev(.77,1.,t)*sm(0.,.31,t)*.85;
  vec3 ink=i%5==0?vec3(.98,.48,.46):mix(vec3(.09,.059,.17),vec3(.47,.15,.24),v*.42);
  color=mix(color,ink,stroke);alpha+=stroke*(1.-alpha);
 }
 return vec4(color,alpha);
}
