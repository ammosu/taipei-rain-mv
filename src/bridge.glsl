// 第一段副歌。採用與河岸相同的針孔投影，視高 0.86 m，Z=0 在兩靴之間。
// 校準到運鏡終點。鏡頭只後退，遠處樓群、列車、街燈和護欄各佔一個深度。
const vec2 B_AXIS=vec2(355.,1050.);
const float B_RAIL=.529;
const float B_STOP=4.66;
const float B_LIGHT=.78;
const float B_TRACK=10.3;
float bridgeDistance(){return mix(3.16,B_STOP,sm(26.48,32.45,T));}
float bridgeFloor(float z){return B_AXIS.y+1419./(bridgeDistance()+z);}
float bridgeMag(float z){return (B_STOP+z)/(bridgeDistance()+z);}
vec2 bridgePlane(vec2 p,float z){
 if(p.y>bridgeFloor(B_RAIL))p.y=2.*bridgeFloor(z)-p.y;
 return B_AXIS+(p-B_AXIS)/bridgeMag(z);
}
vec2 bridgeLight(){
 const vec2 emitter=vec2(952.,204.);
 return B_AXIS+(emitter-B_AXIS)*bridgeMag(B_LIGHT);
}
vec4 bridgeView(){
 return vec4(B_AXIS.x,bridgeFloor(0.),bridgeMag(0.),bridgeMag(B_RAIL));
}
vec2 pavingCoord(vec2 p,int s,float u,float h){
 if(s==9)return vec2(410.,0.)+surfaceXZ(p)*vec2(356.,-65.);
 float depth=1419./max(1.,p.y-B_AXIS.y);
 return vec2(400.,0.)+vec2((p.x-B_AXIS.x)/1650.*depth,depth-bridgeDistance())*vec2(354.,-65.);
}
// 重心由一側轉移到另一側，膝蓋吸收上下位移，鞋底絕對不滑。
vec2 balance(vec2 a,bool rear){
 float waist=rear?1640.:1630.;
 float boot=rear?2772.:2898.;
 float z=rev(waist,boot,a.y);
 float leg=sm(2080.,2480.,a.y)*rev(2564.,boot,a.y);
 float roll=rear?sm(51.37,52.89,T)-.61*sm(54.25,56.78,T):
   -.44*sm(26.67,27.82,T)+1.21*sm(28.01,29.88,T)-.89*sm(30.21,31.98,T);
 float settle=rear?sm(51.75,53.41,T)-sm(54.76,57.19,T):
   -.40*sm(27.01,28.02,T)+1.14*sm(28.34,30.13,T)-.92*sm(30.47,32.23,T);
 float amount=rear?49.:68.;
 float hip=roll*amount;
 float knee=leg*roll*(18.+26.*rev(719.,1114.,a.x));
 float shoulder=rev(966.,waist,a.y);
 float compression=sin(roll*pi)*12.+sin(2.2*T)*2.;
 a.x-=(hip*(1.-shoulder)+settle*amount*.65*shoulder)*z+knee;
 a.y-=z*(compression+.051*(a.x-921.)*(roll-settle)*shoulder);
 return a;
}
