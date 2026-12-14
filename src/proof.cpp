// 成片實測。上半張是解碼後的字幕區，下半張是 libass 在黑底上的同一句。
// 以起音當格的字形找筆畫、周圍深色邊線。用同一批位置量出字幕前一格的基線。
#include "cuts.inc"
#include "voicecues.hpp"
#include <array>
#include <cmath>
#include <cstdio>
#include <algorithm>
#include <vector>
using namespace std;
constexpr int W=1080,H=160;
using Strip=array<unsigned char,W*H>;
Strip image,mask,prior;
struct Cue {int enter,start;};
int main(){
 FILE *input=fopen("work/cues.csv","r");
 if(!input)return 1;
 char row[256];if(!fgets(row,sizeof row,input))return 1;
 vector<Cue> cues;
 while(fgets(row,sizeof row,input)){
  int first;double t;
  if(sscanf(row,"%*d,%d,%*d,%*f,%*f,%lf",&first,&t)!=2)return 1;
  cues.push_back({first,int(floor(t*30.))});
 }
 fclose(input);
 if(cues.size()!=vocalCount)return 2;
 FILE *f=fopen("work/burn.csv","w");if(!f)return 1;
 fprintf(f,"line,onset_frame,before_contrast,at_onset_contrast,lit_strokes_fraction\n");
 size_t line=0;bool ok=true;
 for(int n=0;n<MOVIE_END;n++){
  if(fread(image.data(),1,image.size(),stdin)!=image.size()||fread(mask.data(),1,mask.size(),stdin)!=mask.size())return 3;
  if(line==cues.size())continue;
  if(n==cues[line].enter-1)prior=image;
  if(n!=cues[line].start)continue;
  double before=0,during=0,visible=0;int count=0;
  for(int y=5;y<H-5;y++)for(int x=5;x<W-5;x++){
   int k=y*W+x;if(mask[k]<165)continue;
   for(int d:{2,-2,2*W,-2*W,3,-3,3*W,-3*W,4,-4,4*W,-4*W}){
    if(mask[k+d]>16)continue;
    before+=prior[k]-prior[k+d];
    during+=image[k]-image[k+d];
    visible+=image[k]-image[k+d]>52;count++;break;
   }
  }
  if(count<500)return 4;
  before/=count;during/=count;visible/=count;
  ok&=abs(before)<20&&during>85&&visible>.88;
  fprintf(f,"%zu,%d,%.2f,%.2f,%.4f\n",line+1,n,before,during,visible);
  printf("字幕 %2zu  起音格 %4d  筆畫與邊線亮差 %5.1f → %5.1f   可辨 %.1f%%\n",line+1,n,before,during,100*visible);
  line++;
 }
 fclose(f);
 return ok&&line==cues.size()?0:5;
}
