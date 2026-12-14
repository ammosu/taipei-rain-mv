// 拿鐵、木桌、背景共用同一台針孔相機。以第一格的桌面投影作為紋理座標。
// 前杯深度 = 1，遠杯深度 = 1.13。兩杯從頭到尾都不必動畫座標。
const vec2 optical=vec2(540.,441.);
const float eyeLevel=739.;
vec4 tableCamera(){
 // 鏡頭沿桌邊繞向遠杯。近杯從畫面左側讓出空間，兩個杯底的世界座標不動。
 float travel=sm(20.39,23.34,SONG_TIME);
 float wait=sm(22.12,27.62,SONG_TIME);
 float early=sm(18.40,21.23,SONG_TIME);
 float push=.036*early+.314*travel+.068*wait;
 vec2 axis=optical-vec2(28.*early+327.*travel+72.*wait,21.*early+172.*travel+56.*wait);
 return vec4(axis,7.*early-9.*travel-19.*wait,push);
}
vec2 tableUV(vec2 p,vec4 cam){
 float dist=eyeLevel/max(11.,p.y-cam.y);
 float depth=dist+cam.w;
 return optical+vec2((p.x-cam.x)*dist+cam.z,eyeLevel)/depth;
}
vec3 cupProjection(vec2 foot,vec4 cam,float scale){
 float depth=eyeLevel/(foot.y-optical.y);
 float inv=1./(depth-cam.w);
 return vec3(cam.xy+vec2((foot.x-540.)*depth-cam.z,eyeLevel)*inv,inv*depth*scale);
}
vec2 roomPoint(vec2 p,float depth){
 vec4 cam=tableCamera();
 return optical+(p-cam.xy)*(1.-cam.w/depth)+vec2(cam.z/depth,0.);
}
