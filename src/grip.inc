// GLSL 和 gripcheck.cpp 共用的關節動畫。座標單位同杯蓋，直徑 328。
const float taper=.112, viewTilt=.221;
float bodyRadius(float height){return 155.-taper*height;}
struct Reach {
 vec2 wrist;
 float open,press,age;
};
Reach gesture(){
 float t=SONG_TIME-float(GRIP_IN)/30.;
 float reach=sm(-1.205,-.235,t);
 float hold=sm(-.49,-.09,t);
 // a25 的「握」在約 24 秒進來，與「另一杯」之間留半拍的停頓。
 float tight=sm(1.51,2.055,t)-.39*sm(2.46,3.57,t);
 // 手腕先抬起，指尖碰到杯套才落下。「握」時再收一點，接著回彈。
 float air=1.-hold;
 float x=618.*(1.-reach)+24.*air;
 float y=42.*(1.-reach)-33.*sin(reach*pi)-9.*air;
 return Reach(vec2(x,y),air,tight,t);
}
// 杯的橫截面為圓。在桌面 x,z 解掌指、近端、遠端關節和指尖四個位置。
// 每節骨長恆定。接近時手指張開，抓握時順著杯壁切線彎回，遠端較晚跟上。
vec2 ringPoint(float a){return vec2(cos(a),sin(a));}
struct Knuckles {vec2 a,b,c,d;};
Knuckles fingers(int i,Reach g){
 float delay=float(i)*.038;
 float t=g.age-delay;
 float bend=sm(-.59,-.095,t);
 float lock=sm(-.465,-.056,t);
 float tip=sm(-.42,-.009,t);
 float squeeze=sm(1.49,2.05,t)-.43*sm(2.43,3.49,t);
 float pulse=exp2(-sq((t-.05)/.147))*.020;
 float start=vec4(.34,.35,.35,.31)[i]-.128*(1.-bend)+.073*squeeze+pulse;
 float R=vec4(175.55,173.5,165.3,153.6)[i];
 float ab=vec4(.653,.72,.69,.586)[i];
 float bc=vec4(.443,.481,.451,.39)[i];
 float cd=vec4(.375,.397,.374,.301)[i];
 vec2 a=R*ringPoint(start)+vec2(0.,39.*(1.-bend));
 float t1=mix(.63,start+ab*.5,bend);
 float t2=mix(.94,start+ab+.5*bc+.044,lock);
 float t3=mix(1.23,start+ab+bc+.5*cd+.035,tip);
 vec2 b=a+2.*R*sin(.5*ab)*vec2(-sin(t1),cos(t1));
 vec2 c=b+2.*R*sin(.5*bc)*vec2(-sin(t2),cos(t2));
 vec2 d=c+2.*R*sin(.5*cd)*vec2(-sin(t3),cos(t3));
 return Knuckles(a,b,c,d);
}
// x 為指稿沿骨段的展開位置，z 為該點與杯軸的前後距離。回傳投影高度和粗細。
vec2 digitAxis(int i,Knuckles k,Reach g,float x,float z){
 float w=rev(0.,212.,x);
 float t=g.age;
 float delta=sm(1.50,2.035,t-.043*i)-.43*sm(2.48,3.68,t-.041*i);
 float y=vec4(108.,161.,214.,262.)[i]+viewTilt*(z-k.a.y);
 y+=vec4(-11.,-5.,-1.,6.)[i]*w;
 y+=w*vec4(-22.,-6.,9.,27.)[i]*g.open;
 y+=vec4(1.6,.1,-1.,-3.5)[i]*delta;
 y+=w*(.68*sin(2.46*t+i*.76)+.41*sin(5.18*t+i*1.59));
 float thick=vec4(1.012,1.055,1.015,.866)[i]*(.99+(.014+.035*w)*delta);
 return vec2(y,thick);
}
