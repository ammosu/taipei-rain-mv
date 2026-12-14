// 濕路上的軸距與透視共用世界座標。畫面左側較近，車往右方駛遠。
const float cabDepth=.000081, focal=.596;
float cabTravel(){
 float time=(T-15.)/2.7;
 return 5810.*(time-.491)+301.*sq(time-.5);
}
vec2 streetToCab(vec2 p,float h){
 float x=(p.x-540.)/(focal-cabDepth*(p.x-540.));
 return vec2(x-cabTravel()+1000.,780.+((p.y-h+314.)*(1.+cabDepth*x)-427.)/focal);
}
vec2 cabToStreet(vec2 p,float h){
 float x=cabTravel()+p.x-1000.;
 return vec2(540.,h-314.)+vec2(focal*x,427.+focal*(p.y-780.))/(1.+cabDepth*x);
}
float axleLevel(float x){
 return -12.3*exp2(-sq((x+228.)/73.))-6.8*exp2(-sq((x-578.)/54.))+1.4*sin(x*.017);
}
float damper(float x){
 // 懸架到達接縫以後才回彈，後輪比前輪晚一段軸距。
 float u=(x+228.)/2160.;
 float v=(x-578.)/2160.;
 return -15.6*sm(.0,.095,u)*cos((u-.095)*23.)*exp2(-max(0.,u-.095)*6.7)
        -9.9*sm(.0,.082,v)*cos((v-.082)*21.)*exp2(-max(0.,v-.082)*7.8);
}
