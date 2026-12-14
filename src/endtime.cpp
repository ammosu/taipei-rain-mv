// 保留最後一格的編碼長度，在 MP4 的播放清單上只播放到最後一個聲音取樣。
// 此工具只處理本專案以 48 kHz 時基、+faststart 產生的兩個暫存檔。
#include "cuts.inc"
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <stdexcept>
#include <string_view>
using namespace std;
namespace {
constexpr int rate=48000, ticks=rate/30, full=ticks*MOVIE_END;
static_assert(full>=SONG_SAMPLES && full-SONG_SAMPLES<ticks);
fstream file;
void require(bool ok){if(!ok)throw runtime_error("MP4 時基、長度或結構不符合預期");}
uint32_t readBE(streamoff at){
 unsigned char a[4];
 require(bool(file.seekg(at).read(reinterpret_cast<char*>(a),4)));
 return uint32_t(a[0])<<24|uint32_t(a[1])<<16|uint32_t(a[2])<<8|a[3];
}
void writeBE(streamoff at,uint32_t x){
 unsigned char a[4];
 for(int i=3;i>=0;--i){a[i]=x&255;x>>=8;}
 require(bool(file.seekp(at).write(reinterpret_cast<char*>(a),4)));
}
struct Box {
 streamoff data,end;
 uint32_t get(int n)const{require(data+n+4<=end);return readBE(data+n);}
 Box child(string_view key,int index=0)const{
  for(streamoff i=data;i+8<=end;){
   auto size=readBE(i);
   require(size>=8 && i+size<=end);
   char type[4];
   require(bool(file.read(type,4)));
   if(string_view(type,4)==key && index--==0)return {i+8,i+size};
   i+=size;
  }
  throw runtime_error("找不到預期的 MP4 欄位");
 }
};
}
int main(int argc,char**argv)try{
 if(argc!=2||(string_view(argv[1])!="work/mv.new.mp4"&&string_view(argv[1])!="work/lite.new.mp4"))return 2;
 file.open(argv[1],ios::in|ios::out|ios::binary|ios::ate);
 require(bool(file));
 auto moov=Box{0,file.tellg()}.child("moov");
 auto mv=moov.child("mvhd");
 require(mv.get(0)>>24==0&&mv.get(12)==rate&&mv.get(16)==full);
 auto video=moov.child("trak"),audio=moov.child("trak",1);
 auto media=video.child("mdia"),md=media.child("mdhd");
 auto tk=video.child("tkhd"),edit=video.child("edts").child("elst");
 require(media.child("hdlr").get(8)==0x76696465 && audio.child("mdia").child("hdlr").get(8)==0x736f756e);
 require(md.get(0)>>24==0&&md.get(12)==rate&&md.get(16)==full);
 require(tk.get(0)>>24==0&&tk.get(20)==full&&audio.child("tkhd").get(20)==SONG_SAMPLES);
 require(edit.get(0)==0&&edit.get(4)==1&&edit.get(8)==full&&edit.get(16)==65536);
 // mvhd、tkhd 與 elst 都採用影片時基。保留 mdhd、stts、ctts、編碼資料與起始位移。
 for(auto at:{mv.data+16,tk.data+20,edit.data+8})writeBE(at,SONG_SAMPLES);
 file.close();require(bool(file));
 printf("MP4 播放長度 %d/%d 秒，末格播放 %d/%d 秒，共 %d 格\n",SONG_SAMPLES,rate,SONG_SAMPLES-full+ticks,rate,MOVIE_END);
 return 0;
}catch(const exception& e){fprintf(stderr,"%s\n",e.what());return 1;}
