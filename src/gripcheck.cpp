// 用渲染器的同一份曲線檢查右杯的四指，不依靠影片的顏色推測接觸。
#include "cuts.inc"
#include "edits.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
using namespace std;

struct vec2 {
 float x,y;
 vec2 operator+(vec2 b)const{return{x+b.x,y+b.y};}
 friend vec2 operator*(float k,vec2 p){return{k*p.x,k*p.y};}
};
#define vec4(...) array<float,4>{__VA_ARGS__}
constexpr float pi=3.14159265f;
float mix(float a,float b,float t){return a+(b-a)*t;}
float sm(float a,float b,float x){float t=clamp((x-a)/(b-a),0.f,1.f);return t*t*(3-2*t);}
float rev(float a,float b,float x){return 1-sm(a,b,x);}
float sq(float a){return a*a;}
float SONG_TIME;
#include "grip.inc"

// 橢圓指腹碰到圓錐杯時，找能碰到的最大半徑。杯套增厚 3 單位，蓋沿另算。
float outer(float y,float height,float depth) {
 float k=taper*height;
 float peak=-k/hypot(k,depth);
 auto extent=[&](float dy){return depth*sqrt(max(0.f,1-dy*dy));};
 float body=bodyRadius(y)+hypot(k,depth);
 if(y+height>=100&&y-height<=276){
  float t=clamp(peak,(100-y)/height,(276-y)/height);
  body=max(body,bodyRadius(y+height*t)+3+extent(t));
 }
 if(y-height<26)body=max(body,164+extent(min(0.f,(26-y)/height)));
 return body;
}
int main(){
 constexpr float pads[]={19.5,20,19,16};
 constexpr float xx[]={205,130,60,0};
 const char* names[]={"食指","中指","無名指","小指"};
 bool ok=!activeEdit(GRIP_IN).kind;
 float minSpace=1000,drift=0;
 for(int i=0;i<4;i++){
  float least=1000,apart=0,when=0,rest[3]={};
  // 720 Hz。每一指節再取 65 點，連續檢查靠近、握緊、回彈和等待。
  for(int n=24*TWO_CUPS;n<=24*CHORUS_IN;n++){
   SONG_TIME=n/720.f;
   auto g=gesture();
   auto k=fingers(i,g);
   const vec2 p[]={k.a,k.b,k.c,k.d};
   float gap=1000;
   for(int b=0;b<3;b++){
    const auto a=p[b],c=p[b+1];
    float len=hypot(a.x-c.x,a.y-c.y);
    if(!rest[b])rest[b]=len;
    drift=max(drift,abs(len-rest[b]));
    if(a.x<=c.x)return 2;
    for(int m=0;m<=64;m++){
     float s=m/64.f;
     auto point=(1-s)*a+s*c;
     float x=mix(xx[b],xx[b+1],s);
     auto axis=digitAxis(i,k,g,x,point.y);
     float y=axis.x+g.wrist.y-viewTilt*point.y;
     float radius=outer(y,24*axis.y,pads[i]);
     gap=min(gap,hypot(point.x+g.wrist.x,point.y)-radius);
    }
   }
   if(gap<least){least=gap;when=SONG_TIME;}
   if(g.age>.15f)apart=max(apart,gap);
  }
  minSpace=min(minSpace,least);
  printf("%s　最近 %.3f @ %.3fs，握住後最近點的最大間距 %.3f\n",names[i],least,when,apart);
  if(apart>2.0f)ok=false;
 }
 printf("杯蓋直徑 328，最小指腹餘裕 %.3f，最大指節長度變化 %.6f\n",minSpace,drift);
 return ok&&minSpace>=0&&drift<.001f?0:1;
}
