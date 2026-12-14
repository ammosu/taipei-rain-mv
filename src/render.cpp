#include "edits.hpp"
#include "retime.hpp"
#include "rig.inc"
// 無視窗的 Vulkan 運算管線。所有畫面留在裝置記憶體，只取回最後的 RGBA。
#include <vulkan/vulkan.h>
#include <cstdio>
#include <cstdlib>
#include <cmath>
#include <cstring>
#include <vector>
#include <array>
#include <bit>
#include <chrono>
#include <algorithm>
#include <stdexcept>
using namespace std;
#define VK(x) do{auto r=(x);if(r){fprintf(stderr,"%s %d\n",#x,int(r));exit(1);}}while(0)
using U=uint32_t;
constexpr int W=1080,H=1920,F=MOVIE_END;
struct Buf {VkBuffer b; VkDeviceMemory m; size_t bytes; void* ptr;};
VkDevice device;
VkPhysicalDeviceMemoryProperties props;
Buf buffer(size_t n,bool mapped){
 Buf a{}; a.bytes=n;
 VkBufferCreateInfo bi{VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};bi.size=n;bi.usage=VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
 VK(vkCreateBuffer(device,&bi,nullptr,&a.b));
 VkMemoryRequirements req;vkGetBufferMemoryRequirements(device,a.b,&req);
 VkMemoryAllocateInfo mi{VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};mi.allocationSize=req.size;
 U required=mapped?VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT|VK_MEMORY_PROPERTY_HOST_COHERENT_BIT:VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT;
 int best=-1;
 for(U i=0;i<props.memoryTypeCount;i++){
  auto flags=props.memoryTypes[i].propertyFlags;
  if((req.memoryTypeBits>>i&1)&&(flags&required)==required){
   int s=(flags&VK_MEMORY_PROPERTY_HOST_CACHED_BIT?2:0)+(flags&VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT?1:0);
   if(s>best){best=s; mi.memoryTypeIndex=i;}
  }
 }
 if(best<0)throw runtime_error("沒有符合需求的 Vulkan 記憶體類型");
 VK(vkAllocateMemory(device,&mi,nullptr,&a.m));VK(vkBindBufferMemory(device,a.b,a.m,0));
 if(mapped)VK(vkMapMemory(device,a.m,0,n,0,&a.ptr));
 return a;
}
vector<U> load(const char* file){
 FILE*f=fopen(file,"rb");if(!f){perror(file);exit(1);}
 fseek(f,0,SEEK_END);long n=ftell(f);rewind(f);
 if(n<=0||n%4)throw runtime_error("二進位資料長度錯誤");
 vector<U>a(n/4);
 if(fread(a.data(),4,a.size(),f)!=a.size()){perror(file);exit(1);}
 fclose(f);return a;
}
struct Push {
 float time,bass,voice,air,hit;
 int frame,pass,quality;
 float dt,jx,jy;
 int sampleIndex,samples;
 float beat;
 int kind,layer;
 float fade,relative,stage;
};
static_assert(sizeof(Push)==76);
int main(int argc,char**argv){
 int first=argc>1?atoi(argv[1]):0,count=argc>2?atoi(argv[2]):F,step=argc>3?atoi(argv[3]):1,q=argc>4?atoi(argv[4]):1;
 if(argc>5)count=argc-5;
 if(q<1||q>32||count<1||step<1)throw runtime_error("請指定正數格數、格距與 1–32 的取樣品質");
 auto audio=load("work/music.bin");
 if(audio.size()!=F*5)throw runtime_error("請重新建置音樂分析資料");
 auto atlas=load("work/art.bin");
 if(atlas.size()!=2048*BOOK_HEIGHT)throw runtime_error("請重新建置繪圖資料");
 auto rig=load("work/rig.bin");
 if(rig.size()!=(F*KEYS_PER_FRAME+1)*4*RIG_LENGTH)throw runtime_error("請重新建置骨架資料");
 VkApplicationInfo ai{VK_STRUCTURE_TYPE_APPLICATION_INFO};ai.apiVersion=VK_API_VERSION_1_1;
 VkInstanceCreateInfo ci{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};ci.pApplicationInfo=&ai;
 VkInstance ins; VK(vkCreateInstance(&ci,nullptr,&ins));
 U np=0; VK(vkEnumeratePhysicalDevices(ins,&np,nullptr));vector<VkPhysicalDevice> all(np);VK(vkEnumeratePhysicalDevices(ins,&np,all.data()));
 VkPhysicalDevice gpu=nullptr;
 for(auto p:all){VkPhysicalDeviceProperties pr;vkGetPhysicalDeviceProperties(p,&pr);if(!gpu||pr.deviceType==VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU)gpu=p;}
 if(!gpu)throw runtime_error("未偵測到可用的 Vulkan 裝置");
 VkPhysicalDeviceProperties pr;vkGetPhysicalDeviceProperties(gpu,&pr);fprintf(stderr,"%s\n",pr.deviceName);
 vkGetPhysicalDeviceMemoryProperties(gpu,&props);
 U nq=0;vkGetPhysicalDeviceQueueFamilyProperties(gpu,&nq,nullptr);vector<VkQueueFamilyProperties> families(nq);vkGetPhysicalDeviceQueueFamilyProperties(gpu,&nq,families.data());
 U family=0;while(family<nq&&!(families[family].queueFlags&VK_QUEUE_COMPUTE_BIT))family++;
 if(family==nq)throw runtime_error("裝置沒有可用的 Vulkan 運算佇列");
 float priority=1;
 VkDeviceQueueCreateInfo qi{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};qi.queueFamilyIndex=family;qi.queueCount=1;qi.pQueuePriorities=&priority;
 VkDeviceCreateInfo di{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};di.queueCreateInfoCount=1;di.pQueueCreateInfos=&qi;
 VK(vkCreateDevice(gpu,&di,nullptr,&device));VkQueue queue;vkGetDeviceQueue(device,family,0,&queue);
 auto grip=load("work/grip.bin");
 if(grip.size()!=2048*4096)throw runtime_error("請重新建置手部繪圖資料");
 constexpr int B=8;
 array<Buf,B> b={buffer(W*H*16,false),buffer(W*H*16,false),buffer(W*H*16,false),buffer(atlas.size()*4,true),buffer(W*H*4,true),buffer(rig.size()*4,true),buffer(W*H*16,false),buffer(grip.size()*4,true)};
 memcpy(b[3].ptr,atlas.data(),atlas.size()*4);
 memcpy(b[5].ptr,rig.data(),rig.size()*4);
 memcpy(b[7].ptr,grip.data(),grip.size()*4);
 VkDescriptorSetLayoutBinding bindings[B]{};
 for(U i=0;i<B;i++)bindings[i]={i,VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,1,VK_SHADER_STAGE_COMPUTE_BIT,nullptr};
 VkDescriptorSetLayoutCreateInfo dli{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};dli.bindingCount=B;dli.pBindings=bindings;
 VkDescriptorSetLayout dl;VK(vkCreateDescriptorSetLayout(device,&dli,nullptr,&dl));
 VkDescriptorPoolSize size{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,B};
 VkDescriptorPoolCreateInfo dpi{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};dpi.maxSets=1;dpi.poolSizeCount=1;dpi.pPoolSizes=&size;
 VkDescriptorPool pool;VK(vkCreateDescriptorPool(device,&dpi,nullptr,&pool));
 VkDescriptorSetAllocateInfo sai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};sai.descriptorPool=pool;sai.descriptorSetCount=1;sai.pSetLayouts=&dl;
 VkDescriptorSet set;VK(vkAllocateDescriptorSets(device,&sai,&set));
 for(U i=0;i<B;i++){
  VkDescriptorBufferInfo info{b[i].b,0,b[i].bytes};
  VkWriteDescriptorSet u{VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET};u.dstSet=set;u.dstBinding=i;u.descriptorCount=1;u.descriptorType=VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;u.pBufferInfo=&info;
  vkUpdateDescriptorSets(device,1,&u,0,nullptr);
 }
 VkPushConstantRange pc{VK_SHADER_STAGE_COMPUTE_BIT,0,sizeof(Push)};
 VkPipelineLayoutCreateInfo pli{VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};pli.setLayoutCount=1;pli.pSetLayouts=&dl;pli.pushConstantRangeCount=1;pli.pPushConstantRanges=&pc;
 VkPipelineLayout layout;VK(vkCreatePipelineLayout(device,&pli,nullptr,&layout));
 vector<VkPipeline> pipes;
 for(auto file:{"work/world.spv","work/lens.spv","work/blur.spv","work/color.spv","work/transition.spv"}){
  auto code=load(file);VkShaderModuleCreateInfo sm{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};sm.codeSize=code.size()*4;sm.pCode=code.data();
  VkShaderModule module;VK(vkCreateShaderModule(device,&sm,nullptr,&module));
  VkComputePipelineCreateInfo pi{VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO};pi.layout=layout;
  pi.stage={VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO,nullptr,0,VK_SHADER_STAGE_COMPUTE_BIT,module,"main",nullptr};
  VkPipeline p;VK(vkCreateComputePipelines(device,VK_NULL_HANDLE,1,&pi,nullptr,&p));pipes.push_back(p);vkDestroyShaderModule(device,module,nullptr);
 }
 VkCommandPoolCreateInfo cp{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};cp.queueFamilyIndex=family;cp.flags=VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
 VkCommandPool cmdpool;VK(vkCreateCommandPool(device,&cp,nullptr,&cmdpool));
 VkCommandBufferAllocateInfo ca{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};ca.commandPool=cmdpool;ca.commandBufferCount=1;
 VkCommandBuffer cmd;VK(vkAllocateCommandBuffers(device,&ca,&cmd));
 auto start=chrono::steady_clock::now();
 for(int j=0;j<count;j++){
  int frame=argc>5?int(round(atof(argv[5+j])*30.)):first+j*step;if(frame>=F||frame<0)break;
  Push pcdata{};
  pcdata.time=frame/30.f;
  pcdata.bass=bit_cast<float>(audio[4*frame]);
  pcdata.voice=bit_cast<float>(audio[4*frame+1]);
  pcdata.air=bit_cast<float>(audio[4*frame+2]);
  pcdata.hit=bit_cast<float>(audio[4*frame+3]);
  pcdata.beat=bit_cast<float>(audio[4*F+frame]);
  pcdata.frame=frame;pcdata.quality=q;
  VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO}; VK(vkBeginCommandBuffer(cmd,&begin));
  vkCmdBindDescriptorSets(cmd,VK_PIPELINE_BIND_POINT_COMPUTE,layout,0,1,&set,0,nullptr);
  // 同一格內以錯開的空間位置取樣，快門開啟時間是 0.45 格。
  // 暫存線性光，再對整格做一次泛光與調色，避免亮點像素閃爍。
  const int samples=pcdata.samples=q>=3?min(q,32):1;
  const auto edit=activeEdit(frame);
  pcdata.kind=edit.kind;
  pcdata.relative=(frame-edit.cut)/30.f;
  if(edit.kind)pcdata.fade=(frame-edit.cut+edit.before)/float(edit.before+edit.after);
  auto dispatch=[&](int pass,int pipe,int scale){
   pcdata.pass=pass;
   vkCmdBindPipeline(cmd,VK_PIPELINE_BIND_POINT_COMPUTE,pipes[pipe]);
   vkCmdPushConstants(cmd,layout,VK_SHADER_STAGE_COMPUTE_BIT,0,sizeof(Push),&pcdata);
   vkCmdDispatch(cmd,((W+scale-1)/scale+15)/16,((H+scale-1)/scale+15)/16,1);
   VkMemoryBarrier bar{VK_STRUCTURE_TYPE_MEMORY_BARRIER};bar.srcAccessMask=VK_ACCESS_SHADER_WRITE_BIT;
   bar.dstAccessMask=pipe==3?VK_ACCESS_HOST_READ_BIT:VK_ACCESS_SHADER_READ_BIT|VK_ACCESS_SHADER_WRITE_BIT;
   vkCmdPipelineBarrier(cmd,VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,pipe==3?VK_PIPELINE_STAGE_HOST_BIT:VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,0,1,&bar,0,nullptr,0,nullptr);
  };
  // 混接區間兩次獨立曝光。第一段留在 previous，第二段放進 exposed。
  auto expose=[&](int selector,int layer){
   pcdata.frame=selector;
   pcdata.layer=layer;
   const bool rack=selector<TRAIN_IN||(selector>=TWO_CUPS&&selector<CHORUS_IN)||
       (selector>=PORTRAIT_IN&&selector<PUDDLE_IN)||(selector>=HAND_IN&&selector<RIVER_IN);
   for(int sample=0;sample<samples;sample++){
    pcdata.sampleIndex=sample;
    if(samples>1){
     pcdata.dt=((sample+.5f)/samples-.5f)*.45f/30.f;
     pcdata.jx=fmodf(.5f+.754877666f*(sample-.5f*(samples-1))+32.f,1.f)-.5f;
     pcdata.jy=fmodf(.5f+.569840296f*(sample-.5f*(samples-1))+32.f,1.f)-.5f;
    }
    pcdata.stage=retime::seconds(frame+pcdata.dt*30.);
    dispatch(0,0,1);
    if(rack)for(int k=1;k<=3;k++)dispatch(-k,2,1<<k);
    dispatch(1,1,1);
   }
  };
  if(edit.kind){
   expose(min(frame,edit.cut-1),1);
   expose(max(frame,edit.cut),2);
  }else expose(frame,0);
  pcdata.frame=frame;
  pcdata.layer=pcdata.sampleIndex=0;
  pcdata.dt=pcdata.jx=pcdata.jy=0;
  pcdata.stage=retime::seconds(frame);
  if(edit.kind)dispatch(9,4,1);
  for(int k=1;k<=6;k++)dispatch(k+1,2,1<<k);
  dispatch(8,3,1);
  VK(vkEndCommandBuffer(cmd));VkSubmitInfo sub{VK_STRUCTURE_TYPE_SUBMIT_INFO};sub.commandBufferCount=1;sub.pCommandBuffers=&cmd;
  VK(vkQueueSubmit(queue,1,&sub,VK_NULL_HANDLE));VK(vkQueueWaitIdle(queue));
  if(fwrite(b[4].ptr,1,W*H*4,stdout)!=W*H*4)return 3;
  if(j%90==0||j+1==count)fprintf(stderr,"frame %d  %.2fs\n",frame,chrono::duration<double>(chrono::steady_clock::now()-start).count());
 }
 for(auto p:pipes)vkDestroyPipeline(device,p,nullptr);
 vkDestroyCommandPool(device,cmdpool,nullptr);vkDestroyPipelineLayout(device,layout,nullptr);vkDestroyDescriptorPool(device,pool,nullptr);vkDestroyDescriptorSetLayout(device,dl,nullptr);
 for(auto a:b){if(a.ptr)vkUnmapMemory(device,a.m);vkDestroyBuffer(device,a.b,nullptr);vkFreeMemory(device,a.m,nullptr);}
 vkDestroyDevice(device,nullptr);vkDestroyInstance(ins,nullptr);
}
