import React,{memo,useCallback,useEffect,useMemo,useState} from "react";
import {View,Text,TextInput,FlatList,Pressable,Dimensions,Alert,ActivityIndicator,StatusBar} from "react-native";
import {Image} from "expo-image";
import AsyncStorage from "@react-native-async-storage/async-storage";
import {Asset} from "expo-asset";
import {SafeAreaView} from "react-native-safe-area-context";
import WallpaperManager, {WallpaperTarget} from "../modules/wallpaper-manager";

const wallpapers = [
  {id:1,title:"والپیپر 01",source:require("../assets/wallpapers-optimized/002704fc-3615-4e2d-b665-86b638ee99dc.webp"),thumbnail:require("../assets/wallpapers-thumbnails/002704fc-3615-4e2d-b665-86b638ee99dc.webp")},
  {id:2,title:"والپیپر 02",source:require("../assets/wallpapers-optimized/025a85fd-5ea1-48e1-a67d-a85a8a8cc3f0.webp"),thumbnail:require("../assets/wallpapers-thumbnails/025a85fd-5ea1-48e1-a67d-a85a8a8cc3f0.webp")},
  {id:3,title:"والپیپر 03",source:require("../assets/wallpapers-optimized/0c269323-3c20-46f0-b973-1b4d1d2d6918.webp"),thumbnail:require("../assets/wallpapers-thumbnails/0c269323-3c20-46f0-b973-1b4d1d2d6918.webp")},
  {id:4,title:"والپیپر 04",source:require("../assets/wallpapers-optimized/1.webp"),thumbnail:require("../assets/wallpapers-thumbnails/1.webp")},
  {id:5,title:"والپیپر 05",source:require("../assets/wallpapers-optimized/1acb98fa-ea4f-4573-8c64-b12db7a7010e.webp"),thumbnail:require("../assets/wallpapers-thumbnails/1acb98fa-ea4f-4573-8c64-b12db7a7010e.webp")},
  {id:6,title:"والپیپر 06",source:require("../assets/wallpapers-optimized/1efc7184-8057-4dfc-be6f-5874fe132a17.webp"),thumbnail:require("../assets/wallpapers-thumbnails/1efc7184-8057-4dfc-be6f-5874fe132a17.webp")},
  {id:7,title:"والپیپر 07",source:require("../assets/wallpapers-optimized/20640430-7c3e-41dc-bb70-bf5a1efd46d2.webp"),thumbnail:require("../assets/wallpapers-thumbnails/20640430-7c3e-41dc-bb70-bf5a1efd46d2.webp")},
  {id:8,title:"والپیپر 08",source:require("../assets/wallpapers-optimized/231f3415-3430-4af8-88a3-a8f79fe1f74f.webp"),thumbnail:require("../assets/wallpapers-thumbnails/231f3415-3430-4af8-88a3-a8f79fe1f74f.webp")},
  {id:9,title:"والپیپر 09",source:require("../assets/wallpapers-optimized/237413ee-0690-4094-94ba-d616cfa66981.webp"),thumbnail:require("../assets/wallpapers-thumbnails/237413ee-0690-4094-94ba-d616cfa66981.webp")},
  {id:10,title:"والپیپر 10",source:require("../assets/wallpapers-optimized/30f0662e-2a3f-4ef4-a19d-9e583bd34034.webp"),thumbnail:require("../assets/wallpapers-thumbnails/30f0662e-2a3f-4ef4-a19d-9e583bd34034.webp")},
  {id:11,title:"والپیپر 11",source:require("../assets/wallpapers-optimized/3967549f-3244-49d7-b062-0766a64e75b5.webp"),thumbnail:require("../assets/wallpapers-thumbnails/3967549f-3244-49d7-b062-0766a64e75b5.webp")},
  {id:12,title:"والپیپر 12",source:require("../assets/wallpapers-optimized/52f3a2b2-0409-4f3c-9096-83188aeba864.webp"),thumbnail:require("../assets/wallpapers-thumbnails/52f3a2b2-0409-4f3c-9096-83188aeba864.webp")},
  {id:13,title:"والپیپر 13",source:require("../assets/wallpapers-optimized/69f50016-0410-4e1f-b3cf-729095ac3915.webp"),thumbnail:require("../assets/wallpapers-thumbnails/69f50016-0410-4e1f-b3cf-729095ac3915.webp")},
  {id:14,title:"والپیپر 14",source:require("../assets/wallpapers-optimized/9465c059-469b-4012-aa8a-b773a3d98be4.webp"),thumbnail:require("../assets/wallpapers-thumbnails/9465c059-469b-4012-aa8a-b773a3d98be4.webp")},
  {id:15,title:"والپیپر 15",source:require("../assets/wallpapers-optimized/IMG_20261008_114905_343.webp"),thumbnail:require("../assets/wallpapers-thumbnails/IMG_20261008_114905_343.webp")},
  {id:16,title:"والپیپر 16",source:require("../assets/wallpapers-optimized/b0272d3b-a543-4675-8cb9-8d0f950ed5e3.webp"),thumbnail:require("../assets/wallpapers-thumbnails/b0272d3b-a543-4675-8cb9-8d0f950ed5e3.webp")},
  {id:17,title:"والپیپر 17",source:require("../assets/wallpapers-optimized/ba16a28f-c7d5-4be9-b237-12aee58de0d5.webp"),thumbnail:require("../assets/wallpapers-thumbnails/ba16a28f-c7d5-4be9-b237-12aee58de0d5.webp")},
  {id:18,title:"والپیپر 18",source:require("../assets/wallpapers-optimized/c16baf83-34a7-424c-b3f7-f597889797a5.webp"),thumbnail:require("../assets/wallpapers-thumbnails/c16baf83-34a7-424c-b3f7-f597889797a5.webp")},
  {id:19,title:"والپیپر 19",source:require("../assets/wallpapers-optimized/c4e7d5b7-85d5-43e3-80c0-1b01505103b8.webp"),thumbnail:require("../assets/wallpapers-thumbnails/c4e7d5b7-85d5-43e3-80c0-1b01505103b8.webp")},
  {id:20,title:"والپیپر 20",source:require("../assets/wallpapers-optimized/cf5da3c3-ab08-4236-a5ce-ee6933aa5009.webp"),thumbnail:require("../assets/wallpapers-thumbnails/cf5da3c3-ab08-4236-a5ce-ee6933aa5009.webp")},
  {id:21,title:"والپیپر 21",source:require("../assets/wallpapers-optimized/e296bf25-8745-470f-bcb6-9908cd03dfa7.webp"),thumbnail:require("../assets/wallpapers-thumbnails/e296bf25-8745-470f-bcb6-9908cd03dfa7.webp")},
  {id:22,title:"والپیپر 22",source:require("../assets/wallpapers-optimized/e29c52e4-e7b8-42ef-8263-eda6f372df78.webp"),thumbnail:require("../assets/wallpapers-thumbnails/e29c52e4-e7b8-42ef-8263-eda6f372df78.webp")},
  {id:23,title:"والپیپر 23",source:require("../assets/wallpapers-optimized/edited-image (1).webp"),thumbnail:require("../assets/wallpapers-thumbnails/edited-image (1).webp")},
  {id:24,title:"والپیپر 24",source:require("../assets/wallpapers-optimized/edited-image (2).webp"),thumbnail:require("../assets/wallpapers-thumbnails/edited-image (2).webp")},
  {id:25,title:"والپیپر 25",source:require("../assets/wallpapers-optimized/edited-image.webp"),thumbnail:require("../assets/wallpapers-thumbnails/edited-image.webp")},
  {id:26,title:"والپیپر 26",source:require("../assets/wallpapers-optimized/f8ae1988-e9e3-4cf3-990e-dc3a77f61988.webp"),thumbnail:require("../assets/wallpapers-thumbnails/f8ae1988-e9e3-4cf3-990e-dc3a77f61988.webp")},
  {id:27,title:"والپیپر 27",source:require("../assets/wallpapers-optimized/fb03508c-b0e1-4ffd-91dd-2cca763109d4.webp"),thumbnail:require("../assets/wallpapers-thumbnails/fb03508c-b0e1-4ffd-91dd-2cca763109d4.webp")},
  {id:28,title:"والپیپر 28",source:require("../assets/wallpapers-optimized/file_0000000018dc81f98132935530ddc946.webp"),thumbnail:require("../assets/wallpapers-thumbnails/file_0000000018dc81f98132935530ddc946.webp")},
  {id:29,title:"والپیپر 29",source:require("../assets/wallpapers-optimized/grok_image_1791451855091.webp"),thumbnail:require("../assets/wallpapers-thumbnails/grok_image_1791451855091.webp")},
  {id:30,title:"والپیپر 30",source:require("../assets/wallpapers-optimized/grok_image_1791451904988.webp"),thumbnail:require("../assets/wallpapers-thumbnails/grok_image_1791451904988.webp")},
  {id:31,title:"والپیپر 31",source:require("../assets/wallpapers-optimized/grok_image_1791451957528.webp"),thumbnail:require("../assets/wallpapers-thumbnails/grok_image_1791451957528.webp")},
  {id:32,title:"والپیپر 32",source:require("../assets/wallpapers-optimized/image (1).webp"),thumbnail:require("../assets/wallpapers-thumbnails/image (1).webp")},
  {id:33,title:"والپیپر 33",source:require("../assets/wallpapers-optimized/image (2).webp"),thumbnail:require("../assets/wallpapers-thumbnails/image (2).webp")},
  {id:34,title:"والپیپر 34",source:require("../assets/wallpapers-optimized/image (3).webp"),thumbnail:require("../assets/wallpapers-thumbnails/image (3).webp")},
  {id:35,title:"والپیپر 35",source:require("../assets/wallpapers-optimized/image.webp"),thumbnail:require("../assets/wallpapers-thumbnails/image.webp")}
];
const C={bg:"#090711",panel:"#171226",panel2:"#211735",purple:"#9B5CFF",pink:"#F044D8",text:"#F8F3FF",muted:"#A99DBB",gold:"#FFC857"};
const W=Dimensions.get("window").width, GAP=10, TILE=(W-36-GAP)/2;

const WallpaperCard=memo(function WallpaperCard({item,favorite,onOpen,onToggle}:{item:any;favorite:boolean;onOpen:()=>void;onToggle:()=>void}){
 return <View style={{width:TILE,marginBottom:15}}>
  <Pressable onPress={onOpen} android_ripple={{color:"#ffffff18"}} style={{borderRadius:16,overflow:"hidden",backgroundColor:C.panel2}}>
   <Image source={item.thumbnail} contentFit="cover" cachePolicy="memory-disk" transition={120} recyclingKey={String(item.id)} style={{width:"100%",height:TILE*1.38,backgroundColor:C.panel2}}/>
  </Pressable>
  <View style={{flexDirection:"row-reverse",justifyContent:"space-between",alignItems:"center",paddingTop:7}}>
   <Text style={{color:C.text,fontSize:12,fontWeight:"700"}}>{item.title}</Text>
   <Pressable onPress={onToggle} hitSlop={10}><Text style={{color:favorite?C.pink:C.muted,fontSize:21}}>{favorite?"♥":"♡"}</Text></Pressable>
  </View>
 </View>;
});

export default function Home(){
 const [query,setQuery]=useState("");
 const [tab,setTab]=useState<"all"|"fav">("all");
 const [favs,setFavs]=useState<number[]>([]);
 const [selected,setSelected]=useState<any>(null);
 const [setting,setSetting]=useState(false);
 const [showTargets,setShowTargets]=useState(false);
 useEffect(()=>{AsyncStorage.getItem("favorites").then(v=>{if(v)setFavs(JSON.parse(v));}).catch(()=>{});},[]);
 const shown=useMemo(()=>wallpapers.filter(x=>(tab==="all"||favs.includes(x.id))&&x.title.includes(query.trim())),[tab,favs,query]);
 const toggle=useCallback(async(id:number)=>{const next=favs.includes(id)?favs.filter(x=>x!==id):[...favs,id];setFavs(next);try{await AsyncStorage.setItem("favorites",JSON.stringify(next));}catch{}},[favs]);
 const setAsWallpaper=async(target:WallpaperTarget)=>{
  if(!selected||setting)return;
  setSetting(true);setShowTargets(false);
  try{
   const asset=Asset.fromModule(selected.source);
   await asset.downloadAsync();
   const uri=asset.localUri||asset.uri;
   if(!uri)throw new Error("فایل تصویر در حافظهٔ برنامه پیدا نشد.");
   const result=await WallpaperManager.setWallpaper(uri,target);
   if(result!==true)throw new Error("سیستم اندروید تأیید نکرد که تصویر تنظیم شده است.");
   const label=target==="home"?"صفحهٔ اصلی":target==="lock"?"صفحهٔ قفل":"صفحهٔ اصلی و قفل";
   Alert.alert("انجام شد","تصویر با موفقیت روی "+label+" تنظیم شد.");
  }catch(error:any){
   const detail=typeof error?.message==="string"?error.message:"خطای ناشناخته";
   Alert.alert("تنظیم والپیپر ناموفق بود","اندروید نتوانست تصویر را تنظیم کند. جزئیات: "+detail);
  }finally{setSetting(false);}
 };
 const header=<View>
  <View style={{padding:18,borderRadius:24,backgroundColor:C.panel,marginBottom:18,borderWidth:1,borderColor:"#55317A"}}>
   <Text style={{color:C.gold,fontSize:12,fontWeight:"800",textAlign:"right",letterSpacing:2}}>NIMA TEKIDO • 4K COLLECTION</Text>
   <Text style={{color:C.text,fontSize:25,fontWeight:"900",textAlign:"right",marginTop:8}}>دنیای والپیپرهای 4K</Text>
   <Text style={{color:C.muted,fontSize:13,textAlign:"right",marginTop:6}}>مجموعه اختصاصی نیما تکیدو · کاملاً آفلاین</Text>
   <View style={{flexDirection:"row-reverse",marginTop:16,gap:8}}><View style={{backgroundColor:"#38234E",paddingHorizontal:12,paddingVertical:8,borderRadius:20}}><Text style={{color:"#E9D7FF"}}>۳۵ تصویر</Text></View><View style={{backgroundColor:"#38234E",paddingHorizontal:12,paddingVertical:8,borderRadius:20}}><Text style={{color:"#E9D7FF"}}>بدون اینترنت</Text></View></View>
  </View>
  <TextInput value={query} onChangeText={setQuery} placeholder="جست‌وجو در والپیپرها..." placeholderTextColor={C.muted} returnKeyType="search" style={{backgroundColor:C.panel,color:C.text,borderRadius:16,padding:14,textAlign:"right",borderWidth:1,borderColor:"#35254A",marginBottom:14}}/>
  <View style={{flexDirection:"row-reverse",gap:9,marginBottom:18}}>{([{id:"all",label:"همه تصاویر"},{id:"fav",label:"علاقه‌مندی‌ها"}] as const).map(x=><Pressable key={x.id} onPress={()=>setTab(x.id)} style={{backgroundColor:tab===x.id?C.purple:C.panel2,paddingVertical:10,paddingHorizontal:17,borderRadius:22}}><Text style={{color:C.text,fontWeight:"700"}}>{x.label}</Text></Pressable>)}</View>
 </View>;
 return <SafeAreaView style={{flex:1,backgroundColor:C.bg}}>
  <StatusBar barStyle="light-content" backgroundColor={C.bg}/>
  <FlatList
   key={tab}
   data={shown}
   numColumns={2}
   keyExtractor={item=>String(item.id)}
   ListHeaderComponent={header}
   ListEmptyComponent={<Text style={{color:C.muted,textAlign:"center",padding:30}}>موردی پیدا نشد.</Text>}
   ListFooterComponent={<Text style={{color:C.muted,textAlign:"center",fontSize:11,marginTop:12,marginBottom:25}}>همه تصاویر پس از نصب، بدون اینترنت در دسترس‌اند.</Text>}
   renderItem={({item})=><WallpaperCard item={item} favorite={favs.includes(item.id)} onOpen={()=>{setSelected(item);setShowTargets(false);}} onToggle={()=>toggle(item.id)}/>}
   columnWrapperStyle={{justifyContent:"space-between"}}
   contentContainerStyle={{padding:18,paddingBottom:24}}
   initialNumToRender={8}
   maxToRenderPerBatch={8}
   updateCellsBatchingPeriod={45}
   windowSize={5}
   removeClippedSubviews
   showsVerticalScrollIndicator={false}
  />
  {selected&&<View style={{position:"absolute",top:0,bottom:0,left:0,right:0,backgroundColor:"#05030BF2",padding:18,justifyContent:"center"}}>
   <Pressable onPress={()=>{setSelected(null);setShowTargets(false);}} style={{alignSelf:"flex-end",padding:12}}><Text style={{color:C.text,fontSize:18}}>✕ بستن</Text></Pressable>
   <Image source={selected.source} contentFit="contain" cachePolicy="memory-disk" style={{width:"100%",height:"68%",borderRadius:18}}/>
   <Text style={{color:C.text,textAlign:"center",fontSize:17,fontWeight:"800",margin:14}}>{selected.title}</Text>
   <Pressable disabled={setting} onPress={()=>setShowTargets(v=>!v)} style={{backgroundColor:C.purple,padding:16,borderRadius:16,alignItems:"center"}}>
    {setting?<ActivityIndicator color="white"/>:<Text style={{color:"white",fontWeight:"900",fontSize:16}}>تنظیم به‌عنوان والپیپر</Text>}
   </Pressable>
   {showTargets&&<View style={{backgroundColor:C.panel,borderRadius:16,padding:12,marginTop:12,borderWidth:1,borderColor:"#55317A"}}>
    <Text style={{color:C.text,textAlign:"center",fontWeight:"800",marginBottom:10}}>تصویر کجا تنظیم شود؟</Text>
    <View style={{flexDirection:"row-reverse",gap:8}}>
     {([{id:"home",label:"صفحه اصلی"},{id:"lock",label:"صفحه قفل"},{id:"both",label:"هر دو"}] as const).map(x=><Pressable key={x.id} disabled={setting} onPress={()=>setAsWallpaper(x.id)} style={{flex:1,backgroundColor:C.panel2,paddingVertical:12,borderRadius:12,alignItems:"center"}}><Text style={{color:C.text,fontWeight:"700",fontSize:12}}>{x.label}</Text></Pressable>)}
    </View>
    <Pressable onPress={()=>setShowTargets(false)} style={{alignSelf:"center",paddingTop:10}}><Text style={{color:C.muted}}>انصراف</Text></Pressable>
   </View>}
  </View>}
 </SafeAreaView>;
}
