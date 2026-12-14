// 將已編碼成片的單聲道解碼訊號與 FLAC 做互相關，找出前後 20 ms 內的最佳偏移。
#include "cuts.inc"
#include "voicecues.hpp"
#include <cstdio>
#include <cmath>
#include <vector>
using namespace std;
int main(){
 constexpr int n=SONG_SAMPLES;
 vector<float> ref(n),aac(n);
 FILE*f=fopen("work/song.raw","rb");
 if(!f||fread(ref.data(),4,n,f)!=size_t(n))return 1;
 fclose(f);
 if(fread(aac.data(),4,n,stdin)!=size_t(n))return 1;
 bool ok=true;
 auto check=[&](int begin,int end){
  int lag=0;double peak=0;
  for(int d=-960;d<=960;d++){
   double xx=0,yy=0,xy=0;
   for(int i=begin;i<end;i+=17){
    double x=ref[i],y=aac[i+d];xx+=x*x;yy+=y*y;xy+=x*y;
   }
   double r=xx*yy>0 ? xy/sqrt(xx*yy) : 0;
   if(r>peak){peak=r;lag=d;}
  }
  printf("%.3fs–%.3fs lag %d, correlation %.5f\n",begin/48000.,end/48000.,lag,peak);
  if(lag!=0||peak<.99)ok=false;
 };
 for(int sec: {2,15,28,42,54})check(sec*48000,(sec+3)*48000);
 // 再以字頭前 100 ms 到起音後 700 ms 檢查十個換句點。
 for(int ms:onsetMs)check((ms-100)*48,(ms+700)*48);
 return ok?0:2;
}
