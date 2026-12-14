// 捷運車窗共用車架座標。燈、樓和近處電桿另用觀察距離決定視差。
vec2 windowFrame(vec2 p){
 vec4 cabin=pose(CABIN);
 vec2 center=vec2(540.,894.);
 return rot(cabin.y)*(p-center-vec2(15.*sin(.42*T)+cabin.x,6.*sin(.72*T)+cabin.z))+center;
}
float rideTrack(){
 // 先等速行駛，到站前漸緩。遠景仍緩緩經過。
 float delta=max(T-4.21,0.);
 return 213.*T-5.34*delta*delta+11.*sin(.93*T);
}
float trackMotion(float u){
 return .28*u+.72*smoothP(sat(u));
}
// 觀景窗外的三個距離共用一段推軌，縱軸 1 是軌道，0 是無窮遠。
// 將地面高度和縮放綁在一起，車頭、燈和高架支架能維持相同的消失線。
float trackFactor(float move){return 1./(1.-.099*move);}
float railFloor(float u){return 928.+342.*trackFactor(trackMotion(u));}
vec2 trackLayer(vec2 p,float move,float ratio){
 vec2 axis=vec2(540.,928.);
 vec2 q=axis+(p-axis)*(1.-.099*move*ratio);
 q.y+=.085*(q.x-540.);
 return q;
}
// 高架軌道投影，先在近端決定視角，遠端的車長和高度同時縮短。
vec2 trackMap(vec2 p,float u,float h){
 vec2 r=p-vec2(540.,h-90.);
 float depth=1.-.000254*r.x;
 return .75*r/depth+vec2(405.+144.*trackMotion(u),0.);
}
float locomotive(float u){
 return -2284.+1151.*u+29.*(1.-cos(3.141593*u));
}
vec2 trackLamp(float u,float h){
 float x=locomotive(u)+4.*644.-11.-405.-144.*trackMotion(u);
 float depth=.75+.000254*x;
 vec2 q=vec2(x/depth,-90.-55./depth);
 q.y-=.085*q.x;
 return vec2(540.,h)+trackFactor(trackMotion(u))*q;
}
