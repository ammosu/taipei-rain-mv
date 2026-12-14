// 在黑底單獨燒字，驗證十段歌詞的實際字形涵蓋範圍。
#include <cstdio>
#include <algorithm>
#include <fstream>
#include <string>
#include "cuts.inc"
#include "voicecues.hpp"
using namespace std;
constexpr int W=1080,H=1920;
unsigned char pixels[W*H];
// 去掉小節標題、字幕樣式與排版空格，逐字比對原始歌詞。
string textOf(const char* name,bool ass){
 ifstream in(name);
 string line,result;
 while(getline(in,line)){
  if(ass){
   if(!line.starts_with("Dialogue: "))continue;
   auto end=line.rfind('}');
   if(end==string::npos)return {};
   line.erase(0,end+1);
  }else if(line.empty()||line[0]=='[')continue;
  for(size_t i=0;i<line.size();){
   if(line.compare(i,3,"　")==0){i+=3;continue;}
   char c=line[i++];
   if(c!=' '&&c!='\t'&&c!='\r')result+=c;
  }
 }
 return result;
}
int main(){
 auto lyrics=textOf("lyrics_A.txt",false);
 if(lyrics.empty()||lyrics!=textOf("src/lyrics.ass",true)){
  fprintf(stderr,"字幕與 lyrics_A.txt 不符\n");
  return 2;
 }
 puts("歌詞逐字比對相符");
 auto csv=fopen("work/cues.csv","w");
 if(!csv)return 3;
 fprintf(csv,"line,first_frame,end_exclusive,first_sec,end_sec,voice_estimate_sec,lead_ms,x0,x1,y0,y1\n");
 bool timing=true;
 int L=W,R=-1,B=-1,A=H,frame=0,clips=0,begin=-1;
 int minX=W,maxX=-1,minY=H,maxY=-1;
 while(fread(pixels,1,W*H,stdin)==W*H){
  bool flag=false;
  for(int j=0;j<H;j++){
   for(int i=0;i<W;i++){
    if(pixels[j*W+i]<=8)continue;
    flag=true;L=min(L,i);R=max(R,i);A=min(A,j);B=max(B,j);
   }
  }
  if(flag&&begin<0)begin=frame;
  if(!flag&&begin>=0){
   if(clips>=vocalCount)return 4;
   double onset=onsetMs[clips]/1000.,lead=1000*(onset-begin/30.);
   timing&=lead>=0.&&lead<=150.;
   fprintf(csv,"%d,%d,%d,%.4f,%.4f,%.3f,%.1f,%d,%d,%d,%d\n",clips+1,begin,frame,begin/30.,frame/30.,onset,lead,L,R,A,B);
   printf("字幕 %2d   %05.2f–%05.2f 秒   x %d–%d   y %d–%d   領先約 %.0f ms\n",++clips,begin/30.,frame/30.,L,R,A,B,lead);
   minX=min(L,minX);maxX=max(R,maxX);minY=min(A,minY);maxY=max(B,maxY);
   L=W;R=-1;B=-1;A=H;begin=-1;
  }
  frame++;
 }
 printf("%d 格，所有字幕 x %d–%d，y %d–%d\n",frame,minX,maxX,minY,maxY);
 fclose(csv);
 return !(timing&&begin<0&&frame==MOVIE_END&&clips==vocalCount&&minY>=240&&maxY<=1680&&minX>0&&maxX<W-1);
}
