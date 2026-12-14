// 傘下不再疊入雨絲。背光雨幕和鏡頭前的亮線，各自使用同一個遮雨區域。
float dryZone=0.;
float silhouette=0.;
vec4 inkLayer(vec3 ink,float cover){return vec4(ink*cover,cover);}
// 畫布採用與 C++ 傘布相同的傘頂 (1000,57)，握點和支架都位於 x=1000 上。
// 遠緣、面向下的傘骨和撐桿置於頭後，近端的六片弧形傘布最後才畫。
float innerRim(float x){
 float s=(x-1020.)/989.;
 float bow=sqrt(sat(1.-s*s));
 return 574.+bow*(214.+14.*cos(s*5.*pi));
}
vec4 canopyInside(vec2 q){
 if(q.y<360.||q.y>817.||q.x<30.||q.x>2011.)return vec4(0.);
 float edge=innerRim(q.x);
 float a=range(33.,2007.,q.x)*range(566.-.92*(edge-574.),edge,q.y);
 if(a==0.)return vec4(0.);
 float w=(q.x-1000.)/980.;
 float rise=sm(540.,801.,q.y);
 vec3 plum=mix(vec3(.124,.054,.167),vec3(.48,.088,.179),rise);
 plum+=vec3(.23,.071,.015)*sm(-.76,.93,w)*sm(453.,735.,q.y);
 plum*=.86+.14*cos(w*22.+.006*q.y);
 float bright=0.,dark=0.;
 for(int i=0;i<9;i++){
  float theta=float(i)*.364-1.456;
  float tip=1020.+985.*sin(theta);
  vec2 hinge=vec2(1000.+(tip-1000.)*.61,550.+77.*cos(theta));
  vec2 point=vec2(tip,innerRim(tip));
  vec2 center=vec2(1000.,709.);
  // 長骨由頂部往外張，短撐從下方滑套接到長骨中段。
  float rib=line(q,vec2(1000.,423.),hinge,4.8);
  rib=max(rib,line(q,hinge,point,4.3));
  rib=max(rib,line(q,center,hinge,3.9));
  dark=max(dark,rib);
  bright=max(bright,line(q,hinge+vec2(0,3),point+vec2(0,3),1.1));
  bright=max(bright,line(q,center+vec2(0,3),hinge+vec2(0,3),1.1));
  bright=max(bright,circle(q-hinge,5.));
 }
 plum=mix(plum,vec3(.068,.049,.122),dark*.92);
 plum+=peach*.39*bright;
 plum+=vec3(.49,.165,.083)*band(q.y-edge+3.,2.7);
 return inkLayer(plum,a);
}
vec4 slidingCollar(vec2 q){
 vec2 s=q-vec2(1000.,704.);
 float r=19.3+6.*rev(-19.,-7.,s.y);
 vec2 v=s+vec2(0.,2.6*sq(s.x/25.));
 float a=max(box(v,vec2(r,29.),7.),box(v+vec2(0,9),vec2(29.,7.),4.));
 float nickel=exp2(-sq((s.x+7.)/4.3));
 float rim=exp2(-sq((s.x-r*.9)/2.5));
 vec3 ink=vec3(.095,.088,.15)+ice*.36*nickel+peach*.31*rim;
 ink+=peach*(.45+.34*nickel)*(band(v.y-17.,2.2)+.75*band(v.y+14.,1.3));
 ink+=vec3(.28,.11,.084)*box(v-vec2(5.,1.),vec2(4.,8.),3.);
 ink+=ivory*.69*circle(v-vec2(4.,-4.),2.);
 return inkLayer(ink,a);
}
vec4 metalStem(vec2 u,float hi,float lo,float width){
 float f=band(u.x,width)*range(hi,lo,u.y);
 float t=u.x/width;
 vec3 steel=vec3(.075,.073,.149)+vec3(.142,.110,.088)*sm(.51,.98,t);
 steel+=vec3(.4,.54,.645)*band(t+.51,.18);
 steel+=vec3(.9,.53,.27)*band(t-.84,.119);
 return inkLayer(steel,f);
}
// 判斷由上方略向左下落的雨絲是否撞到傘布。只在布緣附近柔化交界。
float rainShadow(vec2 q,float slant){
 float x=q.x+slant*(q.y-608.);
 float field=sm(28.,87.,x)*rev(1947.,2013.,x);
 return field*sm(497.,574.,q.y)*rev(2531.,3198.,q.y);
}
