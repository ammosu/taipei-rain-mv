#pragma once
// 依 a25 中央聲道頻譜逐句標記聲母或第一個發聲段，單位為毫秒。
// 這些頻譜複核的估計值獨立於 ASS，再與 libass 實際亮起的格號比較。
constexpr int onsetMs[]={1045,7305,13535,19055,22335,27355,32575,38850,46000,52650};
constexpr int vocalCount=sizeof(onsetMs)/sizeof(*onsetMs);
