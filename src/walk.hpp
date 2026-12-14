// 地面座標是同一張斑馬線，不含攝影機。每個步態週期包含左右各一次觸地。
// 腳掌在支撐期內只使用當步的落腳位置，擺動期才在兩個落點之間插值。
struct Pt {
 float x,y;
 Pt operator+(Pt a)const{return {x+a.x,y+a.y};}
 Pt operator-(Pt a)const{return {x-a.x,y-a.y};}
 Pt operator*(float k)const{return {x*k,y*k};}
};
struct Walker{
 Pt from,to;
 float radius,period,phase,curve;
 Pt center(float s)const{
  float u=s/3.10f;
  // 整個路口只作輕微的路線與速度調整，步長由速度和步頻決定。
  return from+(to-from)*(u-.022f*sinf(6.283185f*u))+
           Pt{curve*sinf(3.141593f*u),.558f*radius};
 }
 Pt tangent(float s)const{
  Pt d=center(s+.01f)-center(s-.01f);
  return d*(1.f/hypotf(d.x,d.y));
 }
};
constexpr Walker cast[WALKERS]={
 {{  92,  208},{ -61, -915},231,1.154,.151,  38},
 {{  49, -686},{ 186,-2135},177, .957,.385, -27},
 {{-455,-1446},{-539, -495},215,1.160,.382, -65},
 {{ 539,-1279},{ 590, -276},189,1.056,.068, -20},
 {{-512, -347},{-458,  485},197,1.272,.019,  35},
 {{ 560, -396},{ 466,  691},199, .991,.759,  64},
 {{  71,  991},{  -3,  173},188,1.208,.321,  28},
 {{-419,  530},{-358, 1377},174,1.192,.795, -45}
};
constexpr float support=.592f;
struct Step {Pt ankle,knee;float lift,impact;};
Step footAt(const Walker& w,float t,int leg,Pt pelvis){
 float side=leg?1.f:-1.f;
 float phase=w.phase+leg*.5f;
 float step=t/w.period+phase;
 float start=floorf(step);
 float a=step-start;
 float when=(start-phase+.5f*support)*w.period;
 auto landing=[&](float s){
  Pt ahead=w.tangent(s);
  return w.center(s)+Pt{-ahead.y,ahead.x}*(side*w.radius*.133f);
 };
 Pt old=landing(when),next=landing(when+w.period);
 float swing=smooth(support,1.f,a);
 float lift=sinf(swing*3.141593f);
 float impact=smooth(0.f,.037f,a)*(1.f-smooth(.039f,.24f,a));
 Pt dir=w.tangent(t);
 Pt across={-dir.y,dir.x};
 Pt foot=old+(next-old)*swing+across*(side*lift*w.radius*.078f);
 Pt hip=pelvis+across*(w.radius*.129f*side);
 Pt knee=hip+(foot-hip)*.49f+dir*(w.radius*(.089f+.235f*lift));
 knee.y-=w.radius*(.173f+.051f*lift);
 return {foot,knee,lift,impact};
}
void pedestrians(float time,Key& k){
 float t=time-ART_CROSSING/30.f;
 if(t< -1.5f||t>4.7f)return;
 for(int person=0;person<WALKERS;person++){
  auto &w=cast[person];
  Pt dir=w.tangent(t),across={-dir.y,dir.x};
  float cycle=6.2831853f*(t/w.period+w.phase);
  float roll=-sinf(cycle-.16f);
  float up=-cosf(2*cycle-.34f);
  Pt body=w.center(t)+across*(.056f*w.radius*roll)+dir*(w.radius*.018f*sinf(2*cycle+.66f));
  Step l=footAt(w,t,0,body),r=footAt(w,t,1,body);
  float lag=-sinf(cycle-.68f);
  // 俯拍中的頭頂、握傘手、傘尖是三個不同的投影點。掌心在一側肩膀前，
  // 傘向頭部微傾。步態先傳到肩和虎口，再由手腕修正風帶來的偏角。
  float side=(person==1||person==3||person==7)?-1.f:1.f;
  Pt crown=body+across*(.024f*w.radius*lag)+dir*(w.radius*.056f);
  crown.y-=w.radius*(.464f+.037f*up);
  Pt hand=crown+(dir*(.288f+.021f*roll)+across*(side*.215f+.031f*lag)+Pt{0,.119f})*w.radius;
  Pt head=hand+(dir*(-.254f-.014f*lag)+across*(-side*.178f-.023f*roll)+Pt{0,-.214f-.005f*up})*w.radius;
  float twist=.078f*lag+.054f*sinf(1.65f*t+person)+.052f*sinf(cycle-.83f);
  float pitch=.119f*lag+.052f*sinf(1.45f*t+person*.77f);
  int j=WALK_BASE+person*WALK_STRIDE;
  k[j]={head.x,head.y,body.x,body.y};
  k[j+1]={l.ankle.x,l.ankle.y,r.ankle.x,r.ankle.y};
  k[j+2]={l.knee.x,l.knee.y,r.knee.x,r.knee.y};
  k[j+3]={dir.x,dir.y,twist,pitch};
  k[j+4]={l.lift,r.lift,l.impact,r.impact};
  k[j+5]={w.radius,roll,up,cycle};
  k[j+6]={crown.x,crown.y,hand.x,hand.y};
 }
}
