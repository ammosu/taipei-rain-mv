// 立體聲中央訊號的時間、頻率與泛音檢視器。每 1/200 秒量一次，寬頻子音另列。
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <vector>
#include "fft.hpp"
#include "cuts.inc"
using namespace std;
using namespace spectrum;
namespace {
constexpr int R=200,H=48000/R,W=R*8,Y=600;
struct RGB {unsigned char r,g,b;};
RGB pixels[Y][W];
void number(int x,int value){
 const int font[10][5]={{7,5,5,5,7},{2,6,2,2,7},{7,1,7,4,7},{7,1,7,1,7},{5,5,7,1,1},{7,4,7,1,7},{7,4,7,5,7},{7,1,2,2,2},{7,5,7,5,7},{7,5,7,1,7}};
 for(int j=0;j<2;j++,x+=8)
 for(int row=0;row<10;row++)
 for(int i=0;i<6;i++)
 if(font[(j==0?value/10:value%10)%10][row/2]&(4>>(i/2)))pixels[row+1][x+i]={255,217,130};
}
unsigned char toByte(float v){return (unsigned char)clamp(v,0.f,255.f);}
float db(float v){return 10*log10f(1.e-12f+v);}
}
int main(){
 vector<array<float,2>> input(SONG_SAMPLES);
 if(fread(input.data(),sizeof(input[0]),input.size(),stdin)!=input.size())return 1;
 FILE *csv=fopen("work/center.csv","w");
 if(!csv)return 2;
 fprintf(csv,"time,midband_db,high_db,low_db,f0_hz,harmonic_db,side_db\n");
 for(int block=0;block*W*H<SONG_SAMPLES;block++){
  for(int i=0;i<W;i++){
   int frame=block*W+i;
   C z[N];
   // 把中、側聲部分別放入實部和虛部，用一次 FFT 看兩條聲道。
   for(int j=0;j<N;j++){
    int ix=frame*H+j-N/2;
    float w=(1.f-cosf(j*float(2*M_PI/N)))/N;
    if(ix<0||ix>=SONG_SAMPLES)z[j]=0.f;
    else {auto [l,r]=input[ix];z[j]=C(l+r,l-r)*w;}
   }
   fft(z);
   float band[1050]{},lo=0,med=0,hi=0,side=0;
   for(int k=1;k<1050;k++){
    float m=norm(z[k]+conj(z[N-k]))*.25f, s=norm(z[k]-conj(z[N-k]))*.25f;
    // 中央訊號佔比低的音符只用來當背景，不讓伴奏蓋住聲母與母音的界線。
    float q=m/(m+5*s+1.e-12f);
    band[k]=m*q*q;
    if(k<12)lo+=m;
    if(k>=15&&k<345){med+=band[k];side+=s;}
    if(k>=345)hi+=band[k];
   }
   float best=0,f0=0;
   for(int f=165;f<640;f+=2){
    float v=0;
    for(int h=1;h<=8;h++){
     float k=f*h*N/48000.f;
     float e=lerp(band[int(k)],band[int(k)+1],k-int(k));
     float off=(band[int(k*.5f*(2*h-1)/h)]+band[int(k*.5f*(2*h+1)/h)])*.5f;
     v+=max(0.f,sqrtf(e)-.52f*sqrtf(off))/sqrtf(h);
    }
    if(v>best)best=v,f0=f;
   }
   if(frame*H<SONG_SAMPLES)fprintf(csv,"%.3f,%.2f,%.2f,%.2f,%.0f,%.2f,%.2f\n",frame/double(R),db(med),db(hi),db(lo),f0,db(best*best),db(side));
   for(int j=0;j<Y;j++){
    float hz=j<300?j*5:j<500?1500+(j-300)*13:4100+(j-500)*81;
    float k=hz*N/48000.f;
    float v=lerp(band[int(k)],band[int(k)+1],k-int(k));
    if(j>=500)for(int l=1;l<7;l++)v+=band[int(k)+l];
    float u=clamp((db(v)+77.f+(j>=300?5.f:0.f))/57.f,0.f,1.f);
    float line=i%R==0?90:i%100==0?52:i%20==0?25:0;
    float b=(j%100==0&&j<=500?15:0);
    pixels[Y-1-j][i]={toByte(330*u*u+line*.7f),toByte(270*powf(u,2.8f)+line+b),toByte(3+250*u-160*u*u+line+b)};
   }
  }
  for(int j=0;j<W;j+=R)number(j+4,(block*W+j)/R);
  char path[96];snprintf(path,sizeof path,"work/spectrum-%02d.ppm",block*W/R);
  FILE *f=fopen(path,"wb");if(!f)return 3;
  fprintf(f,"P6\n%d %d\n255\n",W,Y);fwrite(pixels,1,sizeof pixels,f);fclose(f);
 }
 fclose(csv);
}
