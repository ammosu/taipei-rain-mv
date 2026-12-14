// 保留乾聲的長度與起音，只讓末字在河岸遠景中留下延音。
// 16 條不同延遲經正交 Hadamard 矩陣回授。輸入、混合和收尾都用平滑窗，無循環音檔。
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <vector>
#include "cuts.inc"
using namespace std;
using Stereo=array<float,2>;
constexpr int R=48000,K=16;
using Lines=array<float,K>;
float ease(float a,float b,float t){
 float u=clamp((t-a)/(b-a),0.f,1.f);
 return u*u*(3-2*u);
}
void diffuse(Lines& x){
 for(int step=1;step<K;step*=2)
  for(int i=0;i<K;i+=2*step)for(int j=i;j<i+step;j++){
   float a=x[j],b=x[j+step];
   x[j]=a+b;x[j+step]=a-b;
  }
 for(auto& v:x)v*=.25f;
}
int main(){
 vector<Stereo> dry(SONG_SAMPLES);
 if(fread(dry.data(),sizeof(Stereo),dry.size(),stdin)!=dry.size()||fgetc(stdin)!=EOF)return 1;
 // 延遲錯開到 41–147 ms，兩個不同的正交投影輸出立體聲。
 constexpr array<int,K> len={1999,2287,2437,2789,3083,3217,3671,4019,4373,4733,5231,5557,5879,6143,6661,7027};
 array<vector<float>,K> delay;
 Lines feedback{},damp{},current{};
 for(int c=0;c<K;c++){
  delay[c].resize(len[c]);
  feedback[c]=powf(10.f,-3.f*len[c]/(R*7.8f));
 }
 int start=R*55;
 vector<Stereo> tail(SONG_SAMPLES-start);
 for(int i=start;i<SONG_SAMPLES;i++){
  float t=i/float(R);
  float gate=ease(55.54,55.83,t)*(1-ease(56.46,56.80,t));
  auto [l,r]=dry[i];
  float m=gate*(l+r)*.5f,s=gate*(l-r)*.5f;
  for(int c=0;c<K;c++){
   float x=delay[c][i%len[c]];
   damp[c]+=.75f*(x-damp[c]);
   current[c]=damp[c];
  }
  diffuse(current);
  tail[i-start]={current[7],current[12]};
  for(int c=0;c<K;c++){
   float source=((c&2)?m:-m)+((c&4)?s:-s);
   delay[c][i%len[c]]=source+feedback[c]*current[c];
  }
 }
 // 只調整混響的整體音量，尾音保留原本的動態。最後 0.65 秒漸隱。
 double power=0;
 for(int i=R*57;i<R*58;i++)for(float x:tail[i-start])power+=x*x;
 float gain=powf(10.f,-47.0f/20.f)/sqrt(power/(2*R)+1.e-15);
 for(int i=start;i<SONG_SAMPLES;i++){
  float t=i/float(R);
  float wet=gain*ease(55.93,56.58,t)*(1-ease(58.47,SONG_SAMPLES/float(R),t));
  for(int c=0;c<2;c++)dry[i][c]+=wet*tail[i-start][c];
 }
 return fwrite(dry.data(),sizeof(Stereo),dry.size(),stdout)!=dry.size();
}
