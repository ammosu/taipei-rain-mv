// 桌上殘留的水與指尖共用同一橢圓參數。經過的地方只留下不連續的薄膜。
float traceArc(){return 2.285-1.473*sm(24.16,25.48,T);}
vec2 alongCup(float rad){return vec2(111.*cos(rad),34.*sin(rad));}
void residue(inout vec3 wood,vec2 p){
 vec2 ring=p/vec2(111.,34.);
 float angle=atan(ring.y,ring.x);
 float path=rev(2.23,2.435,angle)*sm(traceArc()-.16,traceArc()+.051,angle)*sm(23.82,24.03,T);
 float d=length(ring)+.019*noise(ring*10.);
 float moisture=sm(.26,.66,noise(ring*3.+21.));
 float intact=1.-.94*path;
 wood*=1.-(.37+.45*moisture)*rev(.021,.13,abs(d-1.))*intact;
 wood+=peach*.25*rev(.015,.051,abs(d-1.057))*moisture*intact;
 float thin=sm(.77,1.07,d)*rev(1.06,1.39,d)*path;
 float stria=noise(vec2(d*55.,angle*5.));
 wood*=1.-.28*thin*stria;
 wood+=mix(teal,peach,stria)*thin*sm(.33,.85,stria)*.097;
 // 一點水被推到擦痕邊緣，放手後留在原地。
 vec2 leading=p-alongCup(traceArc())-vec2(4.,1.);
 float z=length(leading/vec2(9.4,4.3));
 float wet=sm(24.06,25.09,T);
 wood*=1.-wet*.6*rev(.47,1.22,z);
 wood+=ivory*.46*wet*bell(leading-vec2(3.,-2.),vec2(3.,1.));
 wood+=teal*.14*wet*bell(leading-vec2(-2.,2.),vec2(4.9,1.4));
 for(int i=0;i<8;i++){
  float seed=h1(21.+float(i));
  vec2 center=alongCup(.804+float(i)*.213+.19*(h1(seed*17.)-.5))*(1.087+.334*seed);
  vec2 dp=(p-center)/vec2(1.,.56);
  float r=1.27+2.84*seed;
  float bead=sm(.0,.3,path)*sm(23.99,24.23,T);
  wood*=1.-.59*circle(dp,r)*bead;
  wood+=peach*bell(dp-vec2(-.16,-r*.67),vec2(.49*r,.39*r))*bead*.49;
 }
}
void drawHand(inout vec3 col,vec2 p){
 if(T<23.29||T>26.51)return;
 float reach=sm(23.29,23.99,T),away=sm(25.67,26.42,T);
 float down=sm(23.56,24.041,T)*rev(25.52,25.96,T);
 float touched=sm(23.91,24.057,T)*rev(25.55,25.727,T);
 float extension=sm(24.19,25.41,T);
 float offset=1.-reach+away;
 vec2 target=alongCup(traceArc());
 target+=vec2(449.*offset,115.*offset-49.*(1.-down));
 float angle=.154-.108*extension+.124*away-.138*reach+.021*sin(4.9*T);
 vec2 pos=rot(-angle)*(p-target);
 vec2 uv=pos/.488+vec2(67.,329.);
 // 只有食指壓低，手腕和其餘手指在皮膚接上時稍稍抬起。
 uv.y+=sm(61.,268.,uv.x)*(17.*down+9.*sin(T*4.12)-7.*extension);
 uv.y+=sm(297.,515.,uv.x)*(23.*extension-13.*sin(T*2.2));
 uv.y+=sm(185.,302.,uv.x)*rev(321.,389.,uv.x)*sm(244.,345.,uv.y)*11.*sin(4.66*T);
 float contact=bell(p-target-vec2(4.,.9),vec2(17.,3.1))*touched;
 float penumbra=bell(p-target-vec2(99.,21.),vec2(131.,34.))*down;
 float armShadow=bell(pos-vec2(244.,35.),vec2(169.,51.));
 col*=1.-.68*contact-.27*penumbra-.36*armShadow;
 col*=1.-.44*down*bell(pos-vec2(101.,27.),vec2(31.,7.));
 if(uv.y>329.&&uv.y<593.&&uv.x>0.&&uv.x<700.){
  vec2 refl=vec2(uv.x,659.-uv.y)+(noise(p*vec2(.025,.34))-.5)*vec2(8.,46.);
  vec4 mirrored=sampleArt(refl);
  col=mix(col,sq(mirrored.rgb)*.27,.35*mirrored.a*down*rev(330.,538.,uv.y));
 }
 if(uv.x<19.||uv.x>992.||uv.y<112.||uv.y>679.)return;
 vec4 hand=sampleArt(uv);
 vec3 skin=sq(hand.rgb/max(.001,hand.a));
 skin*=vec3(.86,.75,.86)*(.93+.12*pc.voice);
 skin+=teal*.074*bell(uv-vec2(128.,214.),vec2(209.,99.));
 skin+=peach*.097*bell(uv-vec2(473.,158.),vec2(178.,91.));
 skin*=1.-.28*touched*bell(uv-vec2(67.,329.),vec2(46.,17.));
 float rim=max(0.,hand.a-sampleArt(uv-vec2(3.1,3.7)).a);
 skin+=ice*.26*rim;
 paint(skin,hand.a);
 col+=peach*.28*bell(p-target-vec2(-5.,-.4),vec2(6.,1.))*touched;
}
