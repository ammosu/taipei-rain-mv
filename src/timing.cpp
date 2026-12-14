// QA 對時圖。每列左邊是起音那格的已燒字幕，右邊取自 vocals.cpp 的中央信號頻譜。
// 僅用於複查，沒有讀回渲染器或輸出到 MV。
#include "voicecues.hpp"
#include <ft2build.h>
#include FT_FREETYPE_H
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <string>
#include <vector>
using namespace std;
namespace {
struct RGB {unsigned char r,g,b;};
constexpr RGB paper{241,244,245},gray{151,176,192},line{46,64,86},ink{10,20,36},mint{77,226,213},gold{255,192,105};
constexpr int W=1760,top=269,rowH=151,H=top+rowH*vocalCount+111;
constexpr int X=322,Y=1085;
RGB img[H][W];
FT_Library lib;
FT_Face fonts[2];
RGB blend(RGB a,RGB b,int w){
 auto mix=[&](int l,int r){return (unsigned char)((l*(255-w)+r*w)/255);};
 return {mix(a.r,b.r),mix(a.g,b.g),mix(a.b,b.b)};
}
void fill(int x,int y,int w,int h,RGB c){
 for(int j=y;j<y+h;j++)fill_n(img[j]+x,w,c);
}
u32string num(double d,int places){
 char s[64];snprintf(s,sizeof s,"%.*f",places,d);
 u32string u;for(const char *p=s;*p;p++)u.push_back(*p);return u;
}
void draw(int x,int y,u32string s,int size,RGB c,bool bold=false){
 auto face=fonts[bold];
 FT_Set_Pixel_Sizes(face,0,size);
 for(auto ch:s){
  if(FT_Load_Char(face,ch,FT_LOAD_RENDER))continue;
  auto g=face->glyph;
  auto& b=g->bitmap;
  for(int r=0;r<(int)b.rows;r++)for(int l=0;l<(int)b.width;l++){
   int i=x+l+g->bitmap_left,j=y+r-g->bitmap_top;
   if(i<0||i>=W||j<0||j>=H)continue;
   img[j][i]=blend(img[j][i],c,b.buffer[r*b.pitch+l]);
  }
  x+=int(g->advance.x>>6);
 }
}
bool plot(int y,double origin,double lead){
 int current=-1;
 vector<RGB> block(1600*600);
 for(int x=0;x<480;x++){
  int bin=int(round(200*origin))+(x/2-80);
  if(current!=bin/1600){
   current=bin/1600;
   char path[128];snprintf(path,sizeof path,"work/spectrum-%02d.ppm",8*current);
   FILE *fin=fopen(path,"rb");if(!fin)return false;
   int w,h,depth;
   if(fscanf(fin,"P6 %d %d %d",&w,&h,&depth)!=3||w!=1600||h!=600||depth!=255)return false;
   fgetc(fin);
   if(fread(block.data(),sizeof(RGB),block.size(),fin)!=block.size())return false;
   fclose(fin);
  }
  for(int j=0;j<100;j++){
   RGB p{};
   for(int r=0;r<6;r++){
    int yy=max(14,j*6+r);
    RGB z=block[yy*1600+bin%1600];
    p.r=max(p.r,z.r);p.g=max(p.g,z.g);p.b=max(p.b,z.b);
   }
   img[y+j][Y+x]=p;
  }
 }
 for(int t=0;t<2;t++){
  int x=Y+160-(t?0:int(lround(.4*lead)));
  auto c=t?gold:mint;
  fill(x-1,y,2,100,c);
  for(int d=0;d<6;d++)fill(x-5+d,y-7+d,11-2*d,1,c);
 }
 return true;
}
}
int main(){
 if(FT_Init_FreeType(&lib)||FT_New_Face(lib,"/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc",3,&fonts[0])||
    FT_New_Face(lib,"/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc",3,&fonts[1]))return 1;
 fill(0,0,W,H,ink);fill(47,47,5,62,mint);
 draw(79,99,U"台北的雨",54,paper,true);
 draw(339,98,U"版本 A  /  歌詞對時",34,gray);
 draw(1320,97,U"YuE2     /     71.079 s     /     30 fps",25,paper,true);
 draw(49,162,U"十段歌詞依演唱順序排列。每列截取人聲起音時的正式成片。",25,gray);
 fill(Y,143,17,17,mint);draw(Y+30,162,U"字幕首格",23,paper);
 fill(Y+190,143,17,17,gold);draw(Y+220,162,U"估計起音",23,paper);
 draw(Y+380,162,U"每小格 0.1 秒",23,gray);
 fill(49,203,W-98,1,line);
 draw(48,248,U"句",22,gray,true);
 draw(112,248,U"ASS 秒數",22,gray,true);
 draw(X,248,U"成片字幕",22,gray,true);
 draw(Y,248,U"中央聲道頻譜",22,gray,true);
 draw(1604,248,U"提前量",22,gray,true);
 FILE *cues=fopen("work/cues.csv","r"),*ass=fopen("src/lyrics.ass","r");
 char tmp[1024];
 if(!cues||!ass||!fgets(tmp,sizeof tmp,cues))return 2;
 int n=0;double a,b;
 while(fgets(tmp,sizeof tmp,ass)){
  int ma,mb;
  if(sscanf(tmp,"Dialogue: 0,0:%d:%lf,0:%d:%lf",&ma,&a,&mb,&b)!=4)continue;
  a+=60*ma;b+=60*mb;
  int id; double t,lead;
  if(n>=vocalCount||!fgets(tmp,sizeof tmp,cues)||sscanf(tmp,"%d,%*d,%*d,%*f,%*f,%lf,%lf",&id,&t,&lead)!=3||id!=n+1)return 3;
  int y=top+n*rowH+22;
  if(n)fill(49,y-23,W-98,1,line);
  draw(49,y+58,(id<10?U"0":U"")+num(id,0),29,mint,true);
  draw(112,y+44,num(a,2)+U"–"+num(b,2),24,paper,true);
  draw(112,y+79,U"起音 "+num(t,3)+U" s",21,gray);
  for(int k=0;k<100;k++)if(fread(img[y+k]+X,sizeof(RGB),720,stdin)!=720)return 4;
  if(!plot(y,t,lead))return 5;
  draw(1604,y+57,num(round(lead),0)+U" ms",25,mint,true);
  n++;
 }
 if(n!=vocalCount||fgetc(stdin)!=EOF)return 6;
 fill(49,H-110,W-98,1,line);
 draw(49,H-51,U"提前量以首個可見字形計算。每段頻譜從估計起音前 0.4 秒延伸至起音後 0.8 秒。",23,gray);
 draw(1475,H-51,U"1080 × 1920    /    TC",22,gray);
 fclose(ass);fclose(cues);for(auto f:fonts)FT_Done_Face(f);FT_Done_FreeType(lib);
 FILE *f=fopen("work/timing.ppm","wb");if(!f)return 7;
 fprintf(f,"P6\n%d %d\n255\n",W,H);
 return fwrite(img,sizeof img,1,f)!=1||fclose(f);
}
