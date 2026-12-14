// a25 採用封閉 GOP，27.30 秒的 IDR 已含舊杯印，後面幾張河岸畫面也參照它。
// 保留原軌的時間戳和參照順序。僅在換回原畫面的交界，直接寫入解碼後的
// 4:2:0 取樣（H.264 I_PCM）。參照畫面更新完成後，即可繼續複製原始 NAL。
// 本工具只供 66ada4f 的影片使用，輸入尺寸、時間與雜湊由外層流程檢查。
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <iterator>
#include <stdexcept>
#include <string>
#include <vector>
#include "cuts.inc"
using namespace std;
using U=uint8_t;
using Data=vector<U>;
using Off=uint32_t;
constexpr int W=1088,H=1920,bytes=W*H*3/2;
constexpr int first=TWO_CUPS,sky=819,restore=CHORUS_IN+6;
static_assert(first==564 && restore==829 && MOVIE_END==1774);
void check(bool valid,const string&msg){if(!valid)throw runtime_error(msg);}
Data load(const string&name){
 ifstream in(name,ios::binary|ios::ate);
 check(in.good(),name);
 Data result(in.tellg());in.seekg(0);
 in.read((char*)result.data(),result.size());check(in.good(),name);
 return result;
}
void u32(Data&v,Off n){for(int i=3;i>=0;i--)v.push_back(n>>(8*i));}
void set32(Data&v,int k,Off n){for(int i=0;i<4;i++)v.at(k+i)=n>>(24-8*i);}
Off u32at(const Data&v,int k){
 Off n=0;for(int i=0;i<4;i++)n=n*256+v.at(k+i);return n;
}
struct Bits{
 Data b;int pos=0;
 void code(unsigned n,int len=1){
  for(int j=len-1;j>=0;j--){
   if(!pos)b.push_back(0);
   b.back()|=((n>>j)&1)<<(7-pos);pos=(pos+1)%8;
  }
 }
 void ue(unsigned n){++n;int w=0;for(unsigned t=n;t;t>>=1)w++;code(n,2*w-1);}
 void align(){pos=0;}
 Data nal(int head){
  code(1);align();Data out;out.reserve(b.size()+1);out.push_back(head);
  int zero=0;
  for(U u:b){
   if(zero==2&&u<4){out.push_back(3);zero=0;}
   out.push_back(u);zero=(u?0:zero+1);
  }
  return out;
 }
};
Data makePPS(){
 // PPS 1，CAVLC，主動停用濾邊以保留每個取樣值。原片的 PPS 0 不動。
 Bits p;p.ue(1);p.ue(0);p.code(0,2);p.ue(0);p.ue(0);p.ue(0);
 p.code(0,3);p.ue(0);p.ue(0);p.ue(0);p.code(4,3);
 return p.nal(0x68);
}
struct State {int frame,ref,diff1=-1,diff2=-1;};
// 依 66ada4f 的解碼順序、frame_num、nal_ref_idc、短期參照釋放指令排列。
constexpr State states[]={
 {6,2},{7,2,4,2},{8,0},{8,0},
 {8,2},{9,2,5,3},{10,0},{10,0}
};
Data pcm(const U*pic,int frame,State s){
 Bits h;h.b.reserve(bytes+24000);
 h.ue(0);h.ue(7);h.ue(1);h.code(s.frame,4);h.code(2*(frame-sky),6);
 if(s.ref){
  h.code(s.diff1>=0);
  if(s.diff1>=0){h.ue(1);h.ue(s.diff1);h.ue(1);h.ue(s.diff2);h.ue(0);}
 }
 h.ue(0);h.ue(1);
 for(int row=0;row<H/16;row++)for(int col=0;col<W/16;col++){
  h.ue(25);h.align();
  for(int plane=0;plane<3;plane++){
   int side=plane?8:16,stride=plane?W/2:W;
   const U*p=pic+(plane?W*H*(plane+3)/4:0)+side*(row*stride+col);
   for(int y=0;y<side;y++,p+=stride)h.b.insert(h.b.end(),p,p+side);
  }
 }
 auto nal=h.nal(1|(s.ref<<5));
 Data out;u32(out,nal.size());out.insert(out.end(),nal.begin(),nal.end());return out;
}
struct Sample {int pts=0,offset=0,length=0;bool idr=false;};
struct Track {
 Data data; vector<Sample> samples;
 Track(string prefix,int n):data(load(prefix+".mp4")){
  ifstream trace(prefix+".csv");
  string line;
  while(getline(trace,line)){
   int pts,dts,count,pos;char flags;
   check(sscanf(line.c_str(),"%d,%d,%d,%d,%c",&pts,&dts,&count,&pos,&flags)==5,"封包欄位");
   check(!(pts%512)&&dts==(int(samples.size())-2)*512&&count>0&&pos>=0&&
      pos+size_t(count)<=data.size(),"時間基準或資料範圍");
   samples.push_back({pts/512,pos,count,flags=='K'});
  }
  check(int(samples.size())==n,"片段格數 "+prefix);
 }
};
struct Video{
 vector<Sample> out;
 Data bytesOut;
 void append(const U*p,size_t len,int pts,bool idr){
  out.push_back({pts,int(bytesOut.size()),int(len),idr});
  bytesOut.insert(bytesOut.end(),p,p+len);
 }
 void copy(const Track&t,int i,int start=0){
  auto s=t.samples.at(i);append(t.data.data()+s.offset,s.length,s.pts+start,s.idr);
 }
 // FFmpeg 建立的單軌 MP4。保留原始色彩、時間軸、裁邊與長度，重建樣本表。
 void rewrite(const Data&src,Off from,Off to){
  Data&v=bytesOut;
  for(Off pos=from;pos<to;){
   Off width=u32at(src,pos),end=pos+width;
   check(width>=8&&end<=to,"MP4 區塊範圍");
   string key((const char*)&src[pos+4],4);
   int here=v.size();
   auto part=[&](Off a,Off b){v.insert(v.end(),src.begin()+a,src.begin()+b);};
   part(pos,pos+8);
   if(key=="moov"||key=="trak"||key=="mdia"||key=="minf"||key=="stbl"){
    rewrite(src,pos+8,end);
   }else if(key=="stsd"||key=="avc1"){
    int hdr=key=="stsd"?16:86;part(pos+8,pos+hdr);rewrite(src,pos+hdr,end);
   }else if(key=="avcC"){
    Off p=pos+8;check(src.at(p+1)==100&&src.at(p+5)==225,"a25 SPS");
    Off count=p+8+src.at(p+6)*256+src.at(p+7);
    check(src.at(count)==1,"a25 PPS");part(p,count);v.push_back(2);
    Off tail=count+3+src.at(count+1)*256+src.at(count+2);
    part(count+1,tail);
    auto pps=makePPS();v.push_back(0);v.push_back(pps.size());v.insert(v.end(),pps.begin(),pps.end());
    part(tail,end);
   }else if(key=="stss"||key=="ctts"||key=="stco"||key=="stsz"||key=="stsc"){
    u32(v,0);
    if(key=="stsz")u32(v,0);
    int where=v.size(),count=0;u32(v,0);
    for(int i=0;i<int(out.size());i++){
     auto s=out[i];
     if(key=="stss"){if(!s.idr)continue;u32(v,i+1);}
     if(key=="stco")u32(v,s.offset);
     if(key=="stsc"){if(i)break;u32(v,1);u32(v,1);u32(v,1);}
     if(key=="stsz")u32(v,s.length);
     if(key=="ctts"){check(s.pts+2>=i,"負的合成延遲");u32(v,1);u32(v,(s.pts-i+2)*512);}
     count++;
    }
    set32(v,where,count);
   }else part(pos+8,end);
   set32(v,here,v.size()-here);pos=end;
  }
 }
};
int main(){
 try{
  constexpr int bridge=size(states);
  Track original("base/source",MOVIE_END),table("table",sky-first),transition("bridge",restore-sky);
  auto pic=load("base/after.yuv");
  Video film;auto &v=film.bytesOut;
  v.reserve(original.data.size()+50000000);
  check(original.samples.front().offset==48&&string((char*)&original.data[44],4)=="mdat","原始容器配置");
  v.insert(v.end(),original.data.begin(),original.data.begin()+48);
  for(int i=0;i<first;i++)film.copy(original,i);
  for(int i=0;i<sky-first;i++)film.copy(table,i,first);
  for(int i=0;i<restore-sky;i++){
   check(original.samples[sky+i].pts==sky+transition.samples[i].pts,"轉場重排");
   film.copy(transition,i,sky);
  }
  for(int i=restore;i<restore+bridge;i++){
   auto s=original.samples[i];int t=s.pts-sky;
   check(t>=0&&(t+1)*size_t(bytes)<=pic.size(),"橋接影格");
   auto block=pcm(pic.data()+t*bytes,s.pts,states[i-restore]);
   film.append(block.data(),block.size(),s.pts,false);
  }
  for(int i=restore+bridge;i<MOVIE_END;i++)film.copy(original,i);
  array<int,MOVIE_END> counts{};for(auto s:film.out)counts.at(s.pts)++;
  for(int c:counts)check(c==1,"顯示時間戳");
  set32(v,40,v.size()-40);
  film.rewrite(original.data,40+u32at(original.data,40),original.data.size());
  ofstream f("joined-video.mp4",ios::binary);f.write((char*)v.data(),v.size());check(f.good(),"寫入影片");
  printf("共 %d 格，拿鐵 %d..%d，逐像素保留 %d 格，視訊共 %zu 位元組\n",MOVIE_END,first,restore-1,MOVIE_END-(restore-first),v.size());
 }catch(exception&e){cerr<<e.what()<<"\n";return 1;}
}
