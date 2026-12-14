#pragma once
// YuE2。逐段回聽並依中央聲道頻譜標記聲母或連音換字處，單位為毫秒。
// 這些估計值獨立於 ASS，再與 libass 實際亮起的格號比較。
constexpr int onsetMs[]={15625,22035,26795,33180,36105,39635,43675,49890,55280,64475};
constexpr int vocalCount=sizeof(onsetMs)/sizeof(*onsetMs);
