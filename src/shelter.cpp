// 解碼後逐格檢查傘下的背影。用手腕與傘尖的幾何位置預測取樣區，
// 再在 RGB 成片中檢查握傘手的暖色、髮頂的紅色傘布與桿身兩側的金屬反光。
#include "rig.inc"
#include "quay.inc"
#include "retime.hpp"
#include <cstdio>
#include <algorithm>
#include <cmath>
#include <array>
using namespace std;
struct V4{float x,y,z,w;};
using Key=array<V4,RIG_LENGTH>;
struct Point{
 double x,y;
 Point operator+(Point b)const{return {x+b.x,y+b.y};}
 Point operator-(Point b)const{return {x-b.x,y-b.y};}
 Point operator*(double v)const{return {x*v,y*v};}
};
Point rot(Point a,double t){return {a.x*cos(t)-a.y*sin(t),a.x*sin(t)+a.y*cos(t)};}
double ease(double a,double b,double t){
 double u=clamp((t-a)/(b-a),0.,1.);
 return u*u*(3.-2.*u);
}
unsigned char pix[1920][1080][3];
double value(Point p,int channel){
 int x=clamp(int(round(p.x-.5)),0,1079),y=clamp(int(round(p.y-.5)),0,1919);
 auto c=pix[y][x];return channel==3?(c[0]+c[1]*2.+c[2])*.25:c[channel];
}
double warmth(Point p){
 double sum=0;
 for(int y=-2;y<=2;y++)for(int x=-2;x<=2;x++){
  Point q=p+Point{double(x),double(y)};
  sum+=value(q,0)-value(q,2);
 }
 return sum/25.;
}
int main(){
 FILE* f=fopen("work/rig.bin","rb"); FILE* out=fopen("work/shelter.csv","w");
 if(!f||!out)return 1;
 fprintf(out,"frame,second,gripX,gripY,crownRedMinusBlue,handRedMinusBlue,stemContrast,visibleSamples\n");
 int n=0,ok=0,minimum=19; double lowCap=1000.,lowHand=1000.;
 for(int i=RIVER_IN;i<=TRACK_END;i++){
  if(fread(pix,sizeof pix,1,stdin)!=1)return 2;
  Key k;
  if(fseek(f,sizeof k*i*KEYS_PER_FRAME,SEEK_SET)||fread(&k,sizeof k,1,f)!=1)return 3;
  double t=retime::seconds(i),m=ease(51.33,53.48,t),b=ease(54.31,56.63,t);
  double d=Q_NEAR+(Q_FAR-Q_NEAR)*ease(Q_T0,Q_T1,t);
  Point pivot{506.,1443.};
  Point hand=pivot+rot({-159.,-265.},-.018*m+.014*b+.012*sin(1.91*t));
  double tilt=.205-.19*k[1].y-.012*m;
  auto project=[&](Point art){
    double lean=1.-ease(1178.,2901.,art.y);
    art=art+Point{lean*(2.7*k[0].y+4.*m-2.1*b),-k[0].x*lean*.29};
    Point eye{903.,3107.-Q_EYE/Q_UNIT};
    return Point{Q_CX,Q_CY}+(art-eye)*(Q_FOCAL*Q_UNIT/(d-.049));
  };
  auto g=project(hand);
  double cloth=warmth(project({883.,411.})),skin=warmth(g);
  double light=0;int visible=0;
  for(int j=0;j<19;j++){
   double y=-113.-j*25.;
   auto rod=[&](double x){return value(project(hand+rot({x,y},tilt)),3);};
   double mid=rod(0.);
   double contrast=max({rod(-9.),rod(-7.),rod(-5.),rod(9.),rod(11.),rod(12.)})-mid;
   light+=contrast;visible+=contrast>7.;
  }
  fprintf(out,"%d,%.3f,%.2f,%.2f,%.2f,%.2f,%.2f,%d\n",i,i/30.,g.x,g.y,cloth,skin,light/19.,visible);
  n++;minimum=min(visible,minimum);
  lowCap=min(lowCap,cloth);lowHand=min(lowHand,skin);
  ok+=cloth>32.&&skin>17.&&visible>=14;
 }
 fclose(f);fclose(out);
 printf("河岸 %d/%d 格，髮頂紅布、握點紅藍差最小 %.1f、%.1f，傘桿最少 %d/19 處可辨反光\n",ok,n,lowCap,lowHand,minimum);
 return ok==n?0:4;
}
