// 前奏借用片尾的河岸和城際列車。先看水中的月，再把同一片天空翻回來。
// 水面波動在鏡頭著色器內另取樣，這裡先畫一張完全平靜的鏡像。
vec3 moonInWater(vec2 p,float u){
 float ease=smoothP(sat(u));
 vec2 v=rot(-.072+.029*ease)*(p-vec2(382.,1192.));
 float z=1.-.000105*v.y;
 vec2 skyP=v*vec2(.667,-.63)*mix(1.04,.93,ease)/z+vec2(498.,189.);
 vec3 col=farBank(skyP,1006.,.92);
 vec2 arch=rot(.03)*(p-vec2(570.,-11.-88.*ease))*vec2(.647,-.716)*mix(1.08,.82,ease);
 archBridge(col,arch+vec2(418.,0.),u);
 col+=bokeh(skyP,vec2(216.,128.),45.,33.,.80)*.22*exp2(-abs(skyP.y-955.)/226.);
 col+=teal*.094*bell(v-vec2(517.,-401.),vec2(106.,553.));
 col+=amber*.122*bell(v-vec2(-303.,-686.),vec2(130.,617.));
 return col;
}
// 隔河看向橋，月、遠岸、鋼拱及軌道分別投影，水中對應同一個消失點。
vec3 railOverRiver(vec2 p,float u){
 float ease=smoothP(sat(u)),dolly=.41*u+.59*ease;
 float y=1003.+97.*ease;
 vec2 r=p-vec2(540.,y);
 float depth=r.y-349.+87.*dolly;
 float wet=sm(-1.,2.,depth);
 float n=noise(p*vec2(.025,.169)+vec2(T*.88,T*1.77));
 float m=fbm(p*vec2(.0057,.082)+vec2(T*.81,-T*.39));
 vec2 wave=vec2(42.*(m-.5)+19.*(n-.5),64.*(m-.5)+28.*(n-.5));
 r+=wet*(wave*sm(-2.,11.,depth)-vec2(0.,2.*depth));
 // 橋墩的橫向視差大於城景，仍然共用水平線。
 vec2 skyP=r*(1.-.012*dolly)+vec2(595.-9.*dolly,1035.);
 vec3 col=farBank(skyP,1006.,.84);
 col+=ice*.047*bell(skyP-vec2(501.,198.),vec2(428.,386.));
 vec2 arch=r*(.921-.085*dolly)+vec2(360.+113.*dolly,-85.);
 archBridge(col,arch,u);
 vec2 train=r*(1.52-.37*dolly)+vec2(427.+247.*dolly,-239.+32.*dolly);
 float x=(SONG_TIME-4.905)*306.+(SONG_TIME-5.)*7.;
 rail(col,train,x-5.*644.,5.,.94);
 col+=peach*.11*bell(train-vec2(x,-62.),vec2(200,113));
 col+=bokeh(train,vec2(96.,52.),8.,71.,.66)*.65*exp2(-abs(train.y-106.)/56.);
 if(depth>0.){
  col*=vec3(.52,.57,.68)*(.48+.61*n)*rev(49.,801.,depth);
  col+=rgb(0x0c2540)*(.46+.55*n);
  col+=teal*.247*bell(vec2(r.x-253.-wave.x,depth),vec2(56.,453.))*(.48+.6*n);
  col+=peach*.12*bell(vec2(train.x-x-wave.x*2.,depth),vec2(94.,290.))*(.32+n);
  col+=ivory*band(depth-2.,1.1)*.084;
 }
 // 視線越過近岸欄杆，鏡頭向前上升，近處反光滑出畫面。
 vec2 railing=(p-vec2(540.,1766.+546.*ease))*(.78-.33*dolly)+vec2(132.+323.*dolly,0.);
 guardrail(col,railing,158.);
 return col;
}
// 月台視角。從迎面看見車燈到近看車窗，轉向架和人影沿用正片的運動。
// 在軌道面上作投影反解，讓近端車窗放大、移動也加快。
vec3 expressWindow(vec2 p,float u){
 float ease=smoothP(sat(u));
 float walk=.32*u+.68*ease;
 vec2 q=p-vec2(540.,980.);
 vec2 town=rot(.036-.024*ease)*q*(.82-.023*walk)+vec2(603.+43.*walk,947.);
 vec3 col=nightSky(town,1198.,0.);
 skyline(col,town,1191.,79.+31.*walk,.21,0.,0.,0.);
 towerBlock(col,town+vec2(310.+92.*walk,-1131.),213.,821.,31.,.36,rgb(0x343d64));
 col*=.57;
 col+=teal*.028+pink*.048*bell(q-vec2(-406.,-418.),vec2(420.,486.));
 col+=bokeh(town+vec2(73.*walk,0.),vec2(89.,69.),14.,9.7,.41)*.44*exp2(-abs(town.y-704.)/239.);
 float z=mix(.426,.213,walk);
 vec2 v=q+vec2(0.,43.);
 v.y+=v.x*(.253-.118*ease);
 vec2 r=v*z/(1.-v.x*(.00071-.00034*ease))+vec2(391.+531.*walk,-98.);
 float head=436.+u*1094.;
 rail(col,r,head-5.*644.,5.,.84);
 wires(col,r,-183.,-.018,1.04);
 vec2 lampPos=r-vec2(head-11.,-55.);
 col+=peach*.61*bell(lampPos,vec2(86.,67.));
 col+=peach*.74*streak(lampPos,3.1,193.);
 col+=teal*bell(q+vec2(467.,127.),vec2(427.,819.))*.057;
 col+=bokeh(r+vec2(21.,18.),vec2(80.,41.),14.,52.,.66)*exp2(-abs(r.y-133.)/109.)*.61;
 return col;
}
