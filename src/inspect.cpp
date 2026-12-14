#include "edits.hpp"
// 由縮小後的每格亮度檢查異常的跳格、亮度變化和停格
#include <algorithm>
#include <vector>
#include <cstdlib>
#include <cmath>
#include <cstdio>
using namespace std;
constexpr int W=270,H=480,N=W*H;
unsigned char a[N],b[N],c[N];
int main(){
 vector<float> m,d,peak,acc;
 int count=0,dark=0;
 while(fread(c,1,N,stdin)==N){
  double sum=0,err=0,clip=0,second=0;int lit=0;
  for(int j=0;j<N;j++){
   lit+=c[j]>25;sum+=c[j];err+=abs(c[j]-b[j]);clip+=c[j]>=249;
   second+=abs(int(c[j])+a[j]-2*int(b[j]))*.5;
   a[j]=b[j];b[j]=c[j];
  }
  m.push_back(sum/N);d.push_back(err/N);peak.push_back(100*clip/N);acc.push_back(second/N);
  dark+=lit<N*.02;count++;
 }
 printf("總格數 %d\n",count);if(count!=MOVIE_END)return 1;
 FILE*f=fopen("work/motion.csv","w");
 if(!f){perror("work/motion.csv");return 1;}
 fprintf(f,"frame,t,brightness,abs_change,temporal_acc,white_percent\n");
 for(int i=0;i<count;i++)fprintf(f,"%d,%.4f,%.4f,%.4f,%.4f,%.4f\n",i,i/30.,m[i],d[i],acc[i],peak[i]);
 fclose(f);
 auto mean=[](const vector<float>&v,int l,int r){float x=0;for(int i=l;i<r;i++)x+=v[i];return x/(r-l);};
 int cuts[]={0,ARCH_IN,EXPRESS_IN,GLASS_IN,VERSE_IN,TRAIN_IN,SHOP_IN,TWO_CUPS,GRIP_IN,CHORUS_IN,PORTRAIT_IN,EYE_IN,PUDDLE_IN,CROSSING_IN,HAND_IN,TURN_IN,RIVER_IN,OUTRO_IN,TRACK_END,MOVIE_END};
 puts("段落     平均亮度  白點%  格間變化   最大變化 @秒    二階差分");
 for(int i=1;i<int(sizeof(cuts)/sizeof(*cuts));i++){
  int l=cuts[i-1]+1,r=cuts[i];int j=max_element(d.begin()+l,d.begin()+r)-d.begin();
  printf("%5.2f     %5.1f    %4.2f     %4.2f     %4.2f @%.2f   %.2f\n",(l-1)/30.,mean(m,l,r),mean(peak,l,r),mean(d,l,r),d[j],j/30.,mean(acc,l+1,r));
 }
 int jumps=0,stalls=0,sudden=0;
 for(auto e:changes){
  auto first=d.begin()+e.cut-e.before,last=d.begin()+e.cut+e.after+1;
  int j=max_element(first,last)-d.begin();
  printf("混接 %04d %.3fs 最大格差 %.2f @%.2fs\n",e.cut,e.cut/30.,d[j],j/30.);
 }
 for(int i=1;i<count;i++){
  bool planned=i==ARCH_IN||i==EXPRESS_IN||i==PORTRAIT_IN||i==PUDDLE_IN||i==TURN_IN||i==RIVER_IN;
  if(planned&&d[i]>18){
   printf("直切 %04d %.3fs 差 %.1f\n",i,i/30.,d[i]);jumps++;
  }else if(d[i]>18.f){
   printf("非預期的格差 %04d %.3fs 差 %.1f\n",i,i/30.,d[i]);sudden++;
  }
 }
 for(int i=1;i<count;i++)if(d[i]<.032){printf("停留 %04d %.3fs\n",i,i/30.);stalls++;}
 printf("辨識到 %d 個直切，%d 個疑似停格，%d 個非預期突變，%d 個近黑格\n",jumps,stalls,sudden,dark);
 return jumps!=6||stalls!=0||sudden!=0||dark!=0;
}
