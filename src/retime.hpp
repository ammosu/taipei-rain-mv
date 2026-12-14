#pragma once
#include "cuts.inc"
#include "animation.inc"
#include <cstddef>
// 在每兩個鏡頭之間作單調三次 Hermite 插值。接點的速度取兩側斜率的調和平均。
// 渲染器的每個快門樣本、240 Hz 的物理解算與成片追蹤器共用同一條曲線。
namespace retime {
struct Anchor {int output,art;};
constexpr Anchor anchors[]={
 {GLASS_IN,0},{VERSE_IN,80},{TRAIN_IN,ART_TRAIN},{SHOP_IN,ART_SHOP},{TWO_CUPS,ART_TWO},{GRIP_IN,ART_ONE},
 {CHORUS_IN,ART_CHORUS},{PORTRAIT_IN,ART_PORTRAIT},{EYE_IN,ART_EYE},
 {PUDDLE_IN,ART_PUDDLE},{CROSSING_IN,ART_CROSSING},{HAND_IN,ART_HAND},
 {TURN_IN,ART_TURN},{RIVER_IN,ART_RIVER},{TRACK_END,ART_TRACK_END},{MOVIE_END,ART_END}
};
constexpr int last=sizeof(anchors)/sizeof(Anchor)-1;
constexpr double slope(int i){
 auto a=anchors[i],b=anchors[i+1];
 return double(b.art-a.art)/(b.output-a.output);
}
constexpr double velocity(int i){
 if(i==0||i==last)return slope(i==0?0:last-1);
 double l=slope(i-1),r=slope(i);
 return 2*l*r/(l+r);
}
constexpr double seconds(double frame){
 if(frame<GLASS_IN)return (frame-GLASS_IN)*velocity(0)/30.;
 if(frame>=MOVIE_END)return (ART_END+(frame-MOVIE_END)*velocity(last))/30.;
 int i=0;
 while(frame>=anchors[i+1].output)i++;
 auto a=anchors[i],b=anchors[i+1];
 double n=b.output-a.output,u=(frame-a.output)/n;
 double smooth=u*u*(3-2*u);
 return (a.art+(b.art-a.art)*smooth+n*u*(1-u)*((1-u)*velocity(i)-u*velocity(i+1)))/30.;
}
static_assert([]{
 for(int i=0;i<last;i++){
  if(anchors[i+1].output<=anchors[i].output||anchors[i+1].art<=anchors[i].art)return false;
  if(seconds(anchors[i].output)!=anchors[i].art/30.)return false;
 }
 return true;
}());
}
