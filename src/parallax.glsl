// 每個景深層在同一個攝影機座標內投影；推鏡只明顯影響近處燈和招牌。
vec2 portraitPlane(vec2 p,int s,float invDepth){
 bool side=s==6;
 float push=side?sm(34.51,36.25,T):sm(47.96,50.92,T);
 float ease=side?sm(31.86,38.92,T):sm(45.18,51.54,T);
 float dolly=side?.30*push+.07*ease:.137*push-.059*sm(45.71,47.9,T);
 vec2 axis=side?vec2(474.-65.*push,782.-115.*push):vec2(509.,856.);
 vec2 move=side?vec2(138.,57.)*ease:vec2(-103.,-29.)*ease;
 float rock=.011*sin(ease*pi);
 vec2 q=rot(rock)*(p-axis);
 return axis+q*(1.-dolly*invDepth)+move*invDepth;
}
float lensCircle(int s,float u){
 if(s==6)return 9.7+7.*sm(32.33,35.05,T)+13.*sm(34.65,36.44,T)-4.*sm(37.41,38.38,T);
 return 19.6-6.*sm(46.21,47.85,T)+9.4*sm(47.92,49.64,T);
}
// 水面上下來自同一條視線，遠處的 101 幾乎不位移，近處招牌與燈籠掠過前景。
vec2 alleyPlane(vec2 p,float h,float ratio){
 float t=sm(38.25,42.93,T);
 vec2 q=p-vec2(570.,h);
 float mag=.094*t+.007*pose(PULSE).w;
 return q*(1.-mag*ratio)+vec2(71.*t*ratio,0.);
}
