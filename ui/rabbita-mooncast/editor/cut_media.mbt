///|
struct PreviousSource {
  name : String
  url : String
  file : @dom.Blob?
  speed : String
  target : String
}

///|
extern "js" fn reset_file_input() -> Unit =
  #|()=>{const f=globalThis.document?.getElementById("standalone-player-file");if(f) f.value=""}

///|
extern "js" fn object_url(blob : @dom.Blob) -> String =
  #|blob => URL.createObjectURL(blob)

///|
extern "js" fn digest_slice(
  blob : @dom.Blob,
  offset : Int32,
) -> @js.Promise[String] =
  #|(b,i) => b.slice(i,i+4194304).arrayBuffer().then(buf => crypto.subtle.digest("SHA-256",buf))
  #| .then(h=>Array.from(new Uint8Array(h),x=>x.toString(16).padStart(2,"0")).join("")).catch(()=>"")

///|
extern "js" fn media_ms(duration : Bool) -> Int32 =
  #|d => { const v=globalThis.document?.getElementById("standalone-video"); return Math.round((d?v?.duration:v?.currentTime)*1000)||0 }

///|
extern "js" fn room_store(key : String, data : String) -> Bool =
  #|(k,s) => {try {localStorage.setItem("mooncast.cut.v1:"+k,s);return true} catch {return false}}

///|
extern "js" fn room_read(key : String) -> String =
  #|k => {try {return localStorage.getItem("mooncast.cut.v1:"+k)||""} catch {return ""}}

///|
extern "js" fn bind_position(url : String, key : String, rate : Double) -> Unit =
  #|(url,key,rate)=>{ if (!globalThis.document) return;
  #| requestAnimationFrame(()=>{
  #|   const v=document.getElementById("standalone-video"); if(!v||v.getAttribute("src")!==url||v.dataset.binding===key)return;
  #|   v.dataset.binding=key; v.playbackRate=rate; let last=-1;
  #|   const k="mooncast.position:"+key;
  #|   const restore=()=>{try{const pos=Number(localStorage.getItem(k));if(!v.currentTime&&pos>0&&pos<v.duration) v.currentTime=pos}catch{}};
  #|   if(v.readyState)restore();else v.addEventListener("loadedmetadata",restore,{once:true});
  #|   const save=()=>{if(!v.duration||v._cut)return;try{localStorage.setItem(k,String(v.currentTime))}catch{}};
  #|   v.addEventListener("pause",save);v.addEventListener("timeupdate",()=>{const t=Math.floor(v.currentTime/2);if(t!==last){save();last=t}});
  #| })}

///|
extern "js" fn audition(json : String) -> Unit =
  #|json=>{const v=globalThis.document?.getElementById("standalone-video");if(!v)return;
  #| const parts=JSON.parse(json), prior=v._cut?.prior??v.currentTime;
  #| if(v._cut){v._cut.restore();cancelAnimationFrame(v._cut.frame);v.removeEventListener("ended",v._cut.next);v._cut=null;v.pause();v.currentTime=prior}
  #| if(!parts.length)return;
  #| let i=-1;
  #| const tick=()=>{if(v._cut!==state||!v.isConnected)return;
  #|   if(!v.seeking&&v.currentTime*1000>=parts[i].end){next();return}
  #|   state.frame=requestAnimationFrame(tick)};
  #| const edits=new Map();
  #| const restore=()=>{for(const [cue,text] of edits)cue.text=text;edits.clear()};
  #| const next=()=>{cancelAnimationFrame(state.frame);restore();
  #|   if(parts[0].repeat)i=-1;if(++i>=parts.length){v.pause();v.removeEventListener("ended",next);v._cut=null;v.currentTime=prior;return}
  #|   for(const [id,text] of Object.entries(parts[i].overrides??{})){
  #|     const cue=v._cueById?.get(id);if(cue){edits.set(cue,cue.text);cue.text=text.replaceAll("<","&lt;")}
  #|   }
  #|   v.currentTime=parts[i].start/1000;v.play().catch(()=>{});state.frame=requestAnimationFrame(tick)};
  #| const state=v._cut={prior,next,restore};v.addEventListener("ended",next);next()}
