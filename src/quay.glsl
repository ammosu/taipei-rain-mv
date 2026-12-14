#include "quay.inc"
// 固定鏡頭焦距與朝向，只有軌道上的相機沿 Z 軸後退。腳底是世界原點。
// 緩慢起步，勻速離開，到尾音再煞停。以實際距離算每個平面的透視倍率。
const vec2 opticalAxis=vec2(Q_CX,Q_CY);
float railDistance(){
 float a=sm(Q_T0,Q_T1,T);
 return mix(Q_NEAR,Q_FAR,a);
}
float ppm(float z){return Q_FOCAL/(railDistance()+z);}
vec2 projectQuay(vec3 pt){
 return opticalAxis+vec2(pt.x,Q_EYE-pt.y)*ppm(pt.z);
}
vec2 quayUV(vec2 p,float z){
 return (p-opticalAxis)/ppm(z)*vec2(1.,-1.)+vec2(0.,Q_EYE);
}
float platform(){return Q_CY+Q_EYE*ppm(Q_EDGE);}
vec2 surfaceXZ(vec2 p){
 float t=Q_FOCAL*Q_EYE/max(p.y-Q_CY,1.);
 return vec2((p.x-Q_CX)/Q_FOCAL*t,t-railDistance());
}
// 把近平面上的當前像素投回起始畫格。無窮遠的投影不變。
vec2 planeRef(vec2 p,float z){
 // 倒影使用低於水面的虛擬攝影機，各平面有各自的投影中心。
 if(p.y>platform())p.y=2.*(Q_CY+Q_EYE*ppm(z))-p.y;
 return opticalAxis+(p-opticalAxis)*((railDistance()+z)/(Q_NEAR+z));
}
vec2 quayLamp(){return projectQuay(vec3(-.891,2.605,-.42));}
