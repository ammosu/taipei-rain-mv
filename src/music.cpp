#include <algorithm>
#include <array>
#include <cmath>
#include <complex>
#include <cstdio>
#include <vector>
#include <stdexcept>
#include "cuts.inc"
#include "fft.hpp"
using namespace std;
using namespace spectrum;
constexpr int L=MOVIE_END;
static_assert(MOVIE_END==(SONG_SAMPLES+1599)/1600);
float music[L][4],prevBand[N];
// 每秒 120 個位置找鼓點，與 30 fps 的音量包絡分開。
vector<float> beats(const vector<float>& samples){
 constexpr int H=400,R=120,Nb=L*4;
 vector<float> strength(Nb),low(Nb),high(Nb);
 float before[768]{};
 for(int i=0;i<Nb;i++){
  C x[N];
  for(int j=0;j<N;j++){
   int k=i*H-N/2+j;
   x[j]=float(k<0?0:samples[k])*(.5f-.5f*cosf(j*(2*M_PI/N)));
  }
  fft(x);
  for(int k=2;k<768;k++){
   float a=log1pf(abs(x[k]));
   float increase=max(0.f,a-before[k]);before[k]=a;
   if(k<=12)low[i]+=increase;
   if(k>=167)high[i]+=increase;
   strength[i]+=increase*(k<=11?4.f:k<158?.21f:1.f);
  }
 }
 vector<float> novelty(Nb);
 for(int i=1;i<Nb;i++){
  float mean=0;
  for(int j=max(0,i-30);j<=min(Nb-1,i+30);j++)mean+=strength[j]/61;
  novelty[i]=max(0.f,strength[i]-mean*1.15f);
 }
 // 對多個延遲做自相關，避免把半拍混成整拍
 auto corr=[&](float lag){
  int a=int(lag);float sum=0;
  for(int i=Nb-1;i>R*2&&i>a+1;--i)sum+=novelty[i]*lerp(novelty[i-a],novelty[i-a-1],lag-a);
  return sum;
 };
 float tempo=0,score=-1;
 for(int j=6400;j<10600;j++){
  float t=j*.01f,period=R*60/t;
  float s=.73f*corr(period)+corr(2*period)+.57f*corr(3*period)+1.36*corr(4*period);
  if(s>score){tempo=t;score=s;}
 }
 // 以全曲的峰值共同校正拍距和相位。自相關的整數延遲在片尾會累積數格偏差。
 vector<float> comb(Nb);
 for(int i=10;i<Nb-10;i++)
  for(int k=-10;k<=10;k++)comb[i]+=novelty[i+k]*expf(-k*k/16.f);
 float phase=0,lag=0,seed=tempo;
 score=-1;
 for(int h=-140;h<=140;h++){
  float bpm=seed+h*.005f,period=R*60/bpm;
  for(float offset=0;offset<period;offset+=.25f){
   float energy=0;
   for(float q=offset;q<Nb-1;q+=period)
    energy+=lerp(comb[int(q)],comb[int(q)+1],q-int(q));
   if(energy>score){phase=offset;lag=period;tempo=bpm;score=energy;}
  }
 }
 printf("估計速度 %.2f BPM，間隔 %.5f 秒，相位 %.5f 秒\n",tempo,lag/R,phase/R);
 vector<int> peaks;
 for(int i=8;i<Nb-8;i++){
  auto here=novelty.begin()+i;
  if(*here>2&&max_element(here-8,here+9)==here)peaks.push_back(i);
 }
 auto sorted=novelty;sort(sorted.begin(),sorted.end());
 float norm=max(.00001f,sorted[int(.987f*Nb)]);
 FILE*f=fopen("work/beats.csv","w");
 if(!f)throw runtime_error("無法寫入 work/beats.csv");
 fprintf(f,"beat,grid_s,local_peak_s,relative_strength,bass,treble\n");
 vector<float> events(Nb);
 int seq=0;
 // 分拍亦輸出供剪接表查核，較弱的切分鼓不會取代整拍的觸發時間。
 FILE*half=fopen("work/subbeats.csv","w");
 if(!half)throw runtime_error("無法寫入 work/subbeats.csv");
 fprintf(half,"beat,grid_s,local_peak_s,relative_strength,bass,treble,frame\n");
 for(int tick=0;;++tick){
  float j=phase+.5f*lag*tick;
  if(j>=Nb-.5f)break;
  int beat=lround(j),pick=beat;
  float v=0;
  for(int i:peaks){
   float score=novelty[i]*expf(-powf((i-j)/7.5f,2));
   if(score>v){pick=i;v=score;}
  }
  if(v<.08*norm)pick=beat;
  fprintf(half,"%.1f,%.4f,%.4f,%.3f,%.3f,%.3f,%d\n",tick*.5f,j/R,pick/float(R),v/norm,low[pick],high[pick],int(lround(pick*30./R)));
  if(tick%2)continue;
  fprintf(f,"%d,%.4f,%.4f,%.3f,%.3f,%.3f\n",seq++,j/R,pick/float(R),v/norm,low[pick],high[pick]);
  // 鼓組退出後的獨唱仍驅動頻帶亮度，但不觸發鼓點。
  if(j<4*OUTRO_IN)events[pick]=min(1.f,v/norm);
 }
 fclose(half);fclose(f);
 vector<float> accents(L);
 for(int i=0;i<L;i++){
  for(int j=max(0,4*i-76);j<=min(Nb-1,4*i+5);j++){
   float dt=(i*4-j)/float(R);
   accents[i]+=events[j]*(dt>=0?expf(-dt*6.1f):expf(dt*80.f));
  }
 }
 return accents;
}
int main(){
 vector<float> samples(L*1600+N);
 FILE *f=fopen("work/song.raw","rb");
 if(!f){perror("work/song.raw");return 1;}
 auto n=fread(samples.data(),4,samples.size(),f);fclose(f);
 if(n!=SONG_SAMPLES){fprintf(stderr,"音檔長度與分鏡不符，讀到 %zu 個取樣點\n",n);return 2;}
 auto accents=beats(samples);
 for(int i=0;i<L;i++){
  C a[N];
  for(int j=0;j<N;j++){
   int s=i*1600+j-N/2;
   a[j]=(s>=0&&s<(int)n?samples[s]:0.f)*(.5f-.5f*cosf(2*M_PI*j/N));
  }
  fft(a);
  for(int j=2;j<1024;j++){
   float m=abs(a[j]),p=log1pf(m);
   music[i][j<13?0:j<180?1:2]+=m*m;
   music[i][3]+=max(0.f,p-prevBand[j]);
   prevBand[j]=p;
  }
 }
 for(int k=0;k<4;k++){
  vector<float> v;
  for(auto&r:music)v.push_back(r[k]);
  sort(v.begin(),v.end());float norm=max(1.e-12f,v[int(.965*L)]);
  float s=0;
  for(auto&r:music){
   float u=k==3?r[k]/norm:sqrtf(r[k]/norm);
   s=lerp(s,min(1.32f,u),s>u?(k==1?.11f:.24f):(k==1?.32f:.84f));r[k]=s;
  }
 }
 for(int i=1;i<L-1;i++)if(music[i][3]>.65&&music[i-1][3]<music[i][3]&&music[i+1][3]<music[i][3])printf("%.2f ",i/30.);
 puts("");
 for(int i=0;i<L;i+=30){printf("%2d ",i/30);for(int k=0;k<4;k++){float s=0;for(int j=i;j<min(L,i+30);j++)s+=music[j][k];printf("%.2f ",s/30);}puts("");}
 f=fopen("work/music.bin","wb");
 if(!f||fwrite(music,sizeof music,1,f)!=1||fwrite(accents.data(),4,L,f)!=L||fclose(f)){
  perror("work/music.bin");return 3;
 }
}
