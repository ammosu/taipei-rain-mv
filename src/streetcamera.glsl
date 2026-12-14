// 俯拍鏡頭的正、逆投影。收鏡時的推近也用同一個傘尖座標。
vec3 roadView(){
 float t=(T-float(ART_CROSSING)/30.)/3.1;
 float u=smoothP(sat(t));
 return vec3(-.315+.217*u,1.05+.381*u-.011*pose(PULSE).w,698.*t+30.*u);
}
vec2 roadGround(vec2 p){
 vec3 cam=roadView();
 vec2 v=rot(cam.x)*(p-vec2(540.,944.))*cam.y;
 return v/(1.+.000082*v.y)-vec2(0.,cam.z);
}
vec2 roadScreen(vec2 where){
 vec3 cam=roadView();
 vec2 q=where+vec2(0.,cam.z);
 return vec2(540.,944.)+rot(-cam.x)*q/((1.-.000082*q.y)*cam.y);
}
// 鏡頭下降時，先讓傘尖落在傘柄上方。地面在傘頂後方，近端的角速度高得多。
// 以初始鏡頭到傘頂的距離作單位，地面比傘頂深 .42，傘緣深約 .06。
float canopyProgress(){return sat((SONG_TIME*30.-float(HAND_IN-CANOPY_PRE))/float(CANOPY_PRE+CANOPY_POST));}
vec2 crossingRay(vec2 p){
 float k=sm(.0,.795,canopyProgress());
 vec2 tip=pose(WALK_BASE).xy;
 vec2 point=mix(roadScreen(tip),vec2(645.,686.),k);
 vec2 offset=roadGround(p)-roadGround(point);
 return rot(.126*k)*offset;
}
float tipDistance(){return exp(-2.51*sm(.0,.795,canopyProgress()));}
vec2 fabricRay(vec2 offset,float r){
 float d=tipDistance();
 // 求射線與圓頂相交的位置。外緣離相機較遠。
 vec2 q=offset*d;
 for(int i=0;i<3;i++){
  float height=.063*sat(dot(q,q)/(r*r));
  q=offset*((d+height)/(1.+height));
 }
 return q;
}
