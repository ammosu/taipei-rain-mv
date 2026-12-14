#pragma once
#include <complex>
#include <cmath>
namespace spectrum {
using namespace std;
using C=complex<float>;
constexpr int N=4096;
inline void fft(C *a){
 for(int i=1,j=0;i<N;i++){
  int k=N/2;
  for(;j&k;k/=2)j^=k;
  j^=k;if(i<j)swap(a[i],a[j]);
 }
 for(int w=1;w<N;w*=2){
  C step=polar(1.f,float(-M_PI/w));
  for(int i=0;i<N;i+=w*2){
   C r(1);
   for(int j=i;j<i+w;j++,r*=step){
    C x=a[j],y=a[j+w]*r;a[j]=x+y;a[j+w]=x-y;
   }
  }
 }
}
}
