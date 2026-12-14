// 髮尾、圍巾、耳墜、手臂和傘共用一陣風，各自依質量與阻尼回應。
// 以 240 Hz 積分，每隔兩步存一次姿勢，供著色器在快門內插值。
#include "retime.hpp"
#include "rig.inc"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <vector>

namespace {
using namespace std;
float dt=1.f/240;
float smooth(float a,float b,float v){
 float p=clamp((v-a)/(b-a),0.f,1.f);
 return p*p*(3.f-2*p);
}
float bell(float x){return expf(-x*x);}
struct Spring {
 float x=0,v=0;
 float step(float target,float omega,float damping){
  v+=dt*(omega*omega*(target-x)-2*damping*omega*v);
  return x+=dt*v;
 }
};
struct V4 {float x,y,z,w;};
static_assert(sizeof(V4)==16);
using Key=array<V4,RIG_LENGTH>;
#include "walk.hpp"
// 以每一拍的實測峰值控制空間中的動作，兩條交錯的軌道讓前一拍還有時間消散。
struct Strike { int i; float grid,t,level,low,high; };
vector<Strike> score;
bool readScore(){
 FILE*f=fopen("work/beats.csv","r");
 char line[192];Strike e;
 if(!f||!fgets(line,sizeof(line),f))return false;
 while(fscanf(f,"%d,%f,%f,%f,%f,%f",&e.i,&e.grid,&e.t,&e.level,&e.low,&e.high)==6){
  e.level=clamp(sqrtf(e.level*.43f),0.f,1.f);
  e.low=clamp(sqrtf(e.low*.096f),0.f,1.f);
  e.high=clamp(e.high*.0037f,0.f,1.f);
  score.push_back(e);
 }
 fclose(f);
 return !score.empty()&&score.back().t>MOVIE_END/30.f-1.f;
}
void accent(float t,Key& k){
 float high=0,low=0,lift=0,light=0;
 for(auto e:score){
  if(e.grid>=OUTRO_IN/30.f)break;
  float age=t-e.t;
  if(age<-.13f)break;
  if(age>1.46f)continue;
  k[(e.i&1)?ECHO_B:ECHO_A]={e.t,e.level,e.low,float(e.i)};
  float transient=smooth(-.049f,.025f,age)*expf(-max(0.f,age-.025f)*7.31f);
  float sustain=smooth(-.075f,.078f,age)*expf(-max(0.f,age-.079f)*3.68f);
  high+=transient*e.high;
  low+=sustain*e.low;
  light+=sustain*e.level;
  lift+=(.45f*e.level+.55f*e.low)*smooth(-.10f,.163f,age)*(1.f-smooth(.163f,.752f,age));
 }
 k[PULSE]={light,low,high,lift};
}
// 速度不一的風，加上幾次陣風與拍點。
float breeze(float t){
 return .38f*sinf(t*1.87f)+.23f*sinf(t*3.59f+.3f)+.17f*sinf(t*5.51f+1.5f)
    +.96f*bell((t-27.06f)/.47f)+.9f*bell((t-30.82f)/.31f)+.55f*bell((t-32.4f)/.43f)
    +.72f*bell((t-33.91f)/.41f)+.76f*bell((t-46.32f)/.48f)+.89f*bell((t-49.52f)/.43f)
    +.71f*bell((t-51.37f)/.82f)-.53f*smooth(54,59,t);
}
}
int main(){
 if(!readScore())return 3;
 vector<float> track(5*MOVIE_END);
 FILE *f=fopen("work/music.bin","rb");
 if(!f||fread(track.data(),sizeof(float),track.size(),f)!=track.size())return 1;
 fclose(f);
 vector<Key> keys(MOVIE_END*KEYS_PER_FRAME+1);
 Spring ear,canopy,arm,bag,neck,body,hair,gust,loose;
 Spring strapL,strapR,window,seat,skull;
 Spring yaw,pitch,neckYaw,shoulderYaw,coatLag,temple;
 array<Spring,LINKS> joint{};
 for(int j=-720;j<=MOVIE_END*8;++j){
  float songTime=j/240.f;
  float t=retime::seconds(j/8.);
  dt=retime::seconds(j/8.)-retime::seconds((j-1)/8.);
  int frame=clamp(j/8,0,MOVIE_END-1);
  float beat=track[4*MOVIE_END+frame],voice=track[4*frame+1];
  float open=smooth(22,26,t)*(1-.53f*smooth(52,59,t));
  float wind=gust.step((breeze(t)+.26f*beat)*open,17,.78f);
  float inhale=sin(t*1.79f+.36f*sin(2.13f*t));
  float sigh=bell((t-33.06f)/.63f)-.72f*bell((t-34.56f)/.73f)
       +.96f*bell((t-47.36f)/.52f)-.69f*bell((t-48.55f)/.61f);
  float chest=body.step(6.8f*inhale+10.f*sigh+3.6f*voice,8,.84f);
  float rise=.125f*smooth(27.33f,29.89f,t)-.154f*smooth(30.18f,32.85f,t);
  rise-=.085f*smooth(33.58f,35.48f,t);
  rise+=.244f*smooth(46.95f,49.59f,t)-.05f*smooth(49.63f,51.86f,t);
  rise+=.075f*smooth(51.98f,55.2f,t);
  rise-=.077f*smooth(3.52f,5.22f,t)*(1-smooth(6,8,t));
  float tilt=neck.step(rise+.019f*wind+.021f*inhale+.014f*sin(t*3.09f),9,.82f);
  float lift=arm.step(.058f*wind+.0032f*chest+.076f*bell((t-47.36f)/.76f)-.061f*bell((t-49.96f)/.73f),8.7f,.7f);
  float angle=canopy.step(-.084f*wind+.012f*sin(t*1.63f)-.042f*bell((t-34.5f)/.94f)+.067f*bell((t-48.85f)/1.37f),9,.56f);
  float jewel=ear.step(-.071f-.134f*wind-.49f*tilt+.05f*sin(t*4.21f)-neck.v*.41f,12,.29f);
  float swing=bag.step(.047f*wind+.0011f*chest,6.3f,.41f);
  float strand=hair.step(wind+.083f*sin(t*9.17f),12,.5f);
  float ends=loose.step(strand,8.7f,.49f);
  Key k{};
  k[0]={chest,wind,tilt,strand};
  k[1]={lift,angle,jewel,swing};
  k[2]={ends,ear.v,canopy.v,body.v};
  // 先改變視線及下巴的仰角，耳後和外套吸收轉頭的慣性。
  float intention=.79f-.98f*smooth(47.96f,48.92f,t)+.19f*smooth(49.14f,49.44f,t)-.26f*smooth(49.60f,50.37f,t);
  float turn=yaw.step(intention,12.f,.61f);
  float nod=pitch.step(.96f-1.17f*smooth(48.05f,49.1f,t)+.31f*smooth(49.2f,49.49f,t)-.24f*smooth(49.8f,50.35f,t),12.7f,.74f);
  float twist=neckYaw.step(turn,13.5f,.87f);
  float shoulders=shoulderYaw.step(twist,10.2f,.8f);
  float seam=coatLag.step(shoulders,10.4f,.60f);
  float inertia=temple.step(turn,9.54f,.48f);
  k[HEAD_TURN]={turn,nod,twist,shoulders};
  k[FOLLOW_TURN]={seam,inertia,yaw.v,pitch.v};
  // 吊環長短略有差異，車廂進彎或減速時依各自的阻尼回擺。
  float brake=.068f*smooth(4.04f,5.42f,t)-.057f*smooth(6.61f,7.84f,t);
  float turnG=brake+.039f*sin(2.21f*t)-.047f*bell((t-2.72f)/.35f)+.021f*sin(4.13f*t);
  float roll=window.step(turnG,9.f,.7f);
  float left=strapL.step(turnG,5.49f,.186f);
  float right=strapR.step(turnG*.94f,4.84f,.213f);
  float rest=seat.step(turnG,7.33f,.62f);
  float shift=skull.step(rest,11.23f,.65f);
  k[CABIN]={23.f*roll,roll*.087f,1.14f*sin(9.35f*t)+.35f*sin(16.71f*t),.155f*shift};
  k[SLING]={left+.021f,right+.017f,73.f*rest,17.f*rest+1.31f*sin(2.1f*t)};
  // 以有阻尼的鉸鏈串連布條，每節長度不變，風沿著布面傳播。
  float x=809,y=960,old=0;
  for(int i=0;i<LINKS;i++){
   float u=(i+.5f)/LINKS;
   float w=breeze(t-.46f*u);
   float wave=.22f*sinf(5.41f*t-8.36f*u)+.12f*sinf(9.69f*t-11.11f*u+1.2f);
   float desired=.28f+.29f*sinf(u*4.61f)-.38f*w+wave*(.59f+u*.69f);
   if(i)desired=lerp(desired,old,.37f);
   float bend=joint[i].step(desired,15.1f-u*5.f,.67f);
   bend=.99f*tanhf(bend);
   float width=54.f+14.f*sinf(4.28f*t-7.84f*u)+7.f*cosf(6.f*u-1.2f*t);
   k[i+3]={x,y,-tanf((i?old+bend:2*bend)*.5f),width};
   x-=34.4f*cosf(bend);
   y+=34.4f*sinf(bend);
   old=bend;
  }
  k[LINKS+3]={x,y,-tanf(old),k[LINKS+2].w};
  if(j>=0&&j%2==0){accent(songTime,k);pedestrians(t,k);keys[j/2]=k;}
 }
 f=fopen("work/rig.bin","wb");
 if(!f||fwrite(keys.data(),sizeof(Key),keys.size(),f)!=keys.size()||fclose(f))return 2;
}
