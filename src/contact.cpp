// 從真正交給 GPU 的姿勢檔檢查支撐期，並找出俯拍時每對傘心的最小間隔。
#include "rig.inc"
#include "cuts.inc"
#include <array>
#include <cmath>
#include <cstdio>
#include <algorithm>
using namespace std;
struct V4 {float x,y,z,w;};
using Key=array<V4,RIG_LENGTH>;
int main(){
 FILE *f=fopen("work/rig.bin","rb");
 if(!f)return 1;
 Key k{}; float dx=0,near=10000;
 int events=0,pair1=0,pair2=0;
 float crown=1e5f,shoulders=1e5f,fingers=1e5f;
 float pose[WALKERS][2][2]={};
 bool plant[WALKERS][2]={};
 for(int i=0;i<MOVIE_END*KEYS_PER_FRAME;i++){
  if(fread(&k,sizeof k,1,f)!=1)return 1;
  if(i<(CROSSING_IN-12)*KEYS_PER_FRAME||i>(HAND_IN+CANOPY_POST)*KEYS_PER_FRAME)continue;
  for(int n=0;n<WALKERS;n++){
   int j=WALK_BASE+WALK_STRIDE*n;
   auto tip=k[j],joint=k[j+6],swing=k[j+3],step=k[j+5];
   // 取傘片凹緣的最小半徑，補償傘面隨步態俯仰和剪切的最壞倍率。
   float radius=step.x*.909f/((1.091f+.032f+abs(swing.w))*1.014f);
   auto clearance=[&](float x,float y,float r){
     return radius-hypotf(x-tip.x,y-tip.y)-r*step.x;
   };
   crown=min(crown,clearance(joint.x,joint.y,.215f));
   shoulders=min(shoulders,clearance(joint.x,joint.y+.071f*step.x,.417f));
   fingers=min(fingers,clearance(joint.z,joint.w,.092f));
   for(int leg=0;leg<2;leg++){
    auto a=k[j+1],b=k[j+4];
    float x=leg?a.z:a.x,y=leg?a.w:a.y;
    bool contact=(leg?b.y:b.x)<.00001f;
    auto& p=pose[n][leg];
    if(contact&&!plant[n][leg]){p[0]=x;p[1]=y;events++;}
    if(contact)dx=max(dx,hypotf(x-p[0],y-p[1]));
    plant[n][leg]=contact;
   }
   for(int m=0;m<n;m++){
    int h=WALK_BASE+WALK_STRIDE*m;
    float gap=hypotf(k[j].x-k[h].x,k[j].y-k[h].y)-k[j+5].x-k[h+5].x;
    if(gap<near){near=gap;pair1=m;pair2=n;}
   }
  }
 }
 fclose(f);
 printf("行人 %d 位，支撐期 %d 次，腳掌最大偏移 %.5f 地面單位，傘心距離減半徑和最小 %.2f（%d、%d）\n",WALKERS,events,dx,near,pair1,pair2);
 printf("傘面投影最小餘裕，頭頂 %.2f、肩膀 %.2f、握點 %.2f 地面單位\n",crown,shoulders,fingers);
 return dx>.01f||near<0||events<48||min({crown,shoulders,fingers})<=0;
}
