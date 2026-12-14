#pragma once
#include "cuts.inc"
// 轉場涵蓋的格號，含起、訖兩端。實際時間仍以前進的輸出時鐘為準。
enum MixKind { Straight, Window, TrackLight, Steam, Skyline, Ripple, Parasol };
struct Edit { int cut,before,after; MixKind kind; };
constexpr Edit changes[]={
 {GLASS_IN,11,10,TrackLight},
 {TRAIN_IN,10,9,Window}, {SHOP_IN,11,10,TrackLight},
 {TWO_CUPS,12,6,Steam}, // 第 993 格字幕首次亮起，雙杯已完全顯現。
 {CHORUS_IN,7,6,Skyline}, {CROSSING_IN,12,12,Ripple},
 {HAND_IN,CANOPY_PRE,CANOPY_POST,Parasol}
};
constexpr Edit activeEdit(int f){
 for(auto e:changes)if(f>=e.cut-e.before&&f<=e.cut+e.after)return e;
 return {0,0,0,Straight};
}
