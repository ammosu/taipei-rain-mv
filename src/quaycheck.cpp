// 從最終 MP4 量測塔頂航障燈與兩側靴筒。投影預測只用來定義搜尋窗。
// 計算側邊緣的明暗轉折，取各水平掃描線的中位數來降低雨絲和反光的影響。
#include "quay.inc"
#include "retime.hpp"
#include <cstdio>
#include <cmath>
#include <algorithm>
#include <vector>
using namespace std;
unsigned char pic[1920][1080][3];
double light(int x,int y){
 auto c=pic[y][x];
 return (c[0]+c[1]*2.+c[2])/4;
}
double shaft(double x0,double foot,double scale){
 vector<double> loc;
 for(int y=lround(foot-265.*scale);y<=foot-145.*scale;y++){
  int r=max(2,int(14.*scale)),edges[2];
  for(int k=0;k<2;k++){
   int sign=k?1:-1;
   double best=-1000.;
   for(int i=int(42*scale);i<120*scale;i++){
    int x=lround(x0)+sign*i;
    double score=0;
    for(int j=1;j<=r;j++)score+=light(x+j*sign,y)-light(x-j*sign,y);
    if(score>best){best=score;edges[k]=x;}
   }
  }
  loc.push_back(.5*(edges[0]+edges[1]));
 }
 sort(loc.begin(),loc.end());return loc[loc.size()/2];
}
// 搜尋扶手端柱垂直反光的位置，兩邊都已進入畫面才量。條紋兩側必須同時
// 比反光暗，避免把後方列車的明亮車窗或一側燈緣誤認成反光。
int railStripe(double d,bool left){
 double scale=Q_FOCAL/(d-(left?.06:.45));
 int around=lround(Q_CX+(left?-.72:1.10)*scale);
 int width=lround(.028*scale);
 int lo=lround(Q_CY+.32*scale),hi=lround(Q_CY+.72*scale);
 double best=-1e9; int mark=0;
 for(int x=around-26;x<=around+26;x++){
  if(x<width || x+width>=1080)continue;
  double score=0.;
  for(int y=lo;y<hi;y++){
   double a=light(x-width,y), b=light(x+width,y);
   score+=clamp(light(x,y)-max(a,b),-22.,65.);
  }
  if(score>best){best=score;mark=x;}
 }
 return mark;
}
int main(){
 auto out=fopen("work/quay-track.csv","w"); if(!out)return 1;
 fprintf(out,"frame,sec,tipX,tipY,leftBoot,rightBoot,bootSeparation,axisX,referenceSoleY,leftRailStripe,rightRailStripe\n");
 double xmin=1e5,xmax=0,first=0,last=0;
 for(int n=RIVER_IN;n<=TRACK_END;n++){
  if(fread(pic,1,sizeof(pic),stdin)!=sizeof(pic))return 2;
  double t=n/30.,u=clamp((retime::seconds(n)-Q_T0)/(Q_T1-Q_T0),0.,1.);
  double d=Q_NEAR+(Q_FAR-Q_NEAR)*u*u*(3.-2.*u),s=Q_FOCAL/d;
  double foot=Q_CY+s*Q_EYE,scale=Q_UNIT*s,sx=0,sy=0,w=0;
  for(int y=304;y<364;y++)for(int x=808;x<869;x++){
   auto c=pic[y][x];double a=max(0.,c[0]-.5*(c[1]+c[2])-26);
   sx+=a*a*(x+.5);sy+=a*a*(y+.5);w+=a*a;
  }
  if(w<=0){fprintf(stderr,"frame %d: cannot find tower light\n",n);return 3;}
  double L=shaft(Q_CX-168.*scale,foot,scale),R=shaft(Q_CX+171.*scale,foot,scale);
  double mid=(L+R)/2;
  xmin=min(xmin,mid);xmax=max(xmax,mid);last=R-L;
  if(n==RIVER_IN)first=last;
  fprintf(out,"%d,%.3f,%.3f,%.3f,%.2f,%.2f,%.2f,%.2f,%.2f,",n,t,sx/w,sy/w,L,R,last,mid,foot);
  if(retime::seconds(n)>=53.4)fprintf(out,"%d,%d\n",railStripe(d,true),railStripe(d,false));
  else fprintf(out,",\n");
  if(n==RIVER_IN||n%60==0||n==TRACK_END)
    printf("%6.3f s  航障燈 (%6.2f, %6.2f)   靴筒間距 %6.2f  中點 %6.2f px\n",t,sx/w,sy/w,last,mid);
 }
 fclose(out);
 printf("%d 格，兩靴中點範圍 %.2f–%.2f px，末格間距／首格間距 %.2f%%\n",TRACK_END-RIVER_IN+1,xmin,xmax,last/first*100.);
}
