///|
#derive(ToJson,FromJson)
struct Monitor {
  angle : Int
  mirror : Bool
  scale : Int
  fit : String
  light : Int
  contrast : Int
  voice : Bool
  bass : Int
  treble : Int
  delay : Int
  pace : String
  hover : Bool
}

///|
fn Monitor::flat() -> Monitor {
  {angle:0,mirror:false,scale:100,fit:"Contain",light:100,contrast:100,voice:false,bass:0,treble:0,delay:0,pace:"Normal",hover:false}
}

///|
fn Monitor::new() -> Monitor {
  @json.from_json(@json.parse(room_read("monitor"))) catch {_=>Monitor::flat()}
}

///|
enum TuneAction {
  Clock
  Set(Monitor)
}

///|
fn monitor_style(p : Monitor) -> String {
  let x=if p.mirror {-1}else{1}
  let fit=match p.fit {"Crop"=>"cover";"Stretch"=>"fill";_=>"contain"}
  let zoom=p.scale.to_double()/100.0
  let hover=if p.hover {"#watch-frame:not(:hover) video::cue{color:transparent;background:transparent;text-shadow:none}#watch-frame:not(:hover) .player-caption-output{visibility:hidden}"}else{""}
  "#watch-frame{overflow:hidden}#standalone-video{object-fit:\{fit};filter:brightness(\{p.light}%) contrast(\{p.contrast}%);transform:scaleX(\{x}) rotate(\{p.angle}deg) scale(\{zoom})}"+hover
}

///|
fn audio_param(node : @bridge.V,key : String,value : Int) -> Unit {
  @bridge.put(@bridge.get(node,key),"value",@bridge.value(value)) |> ignore
}

///|
fn eq_update(v : @bridge.V,p : Monitor) -> Unit {
  if !@bridge.truth(@bridge.get(v,"_bass")){return}
  audio_param(@bridge.get(v,"_bass"),"gain",p.bass)
  audio_param(@bridge.get(v,"_treble"),"gain",p.treble)
  audio_param(@bridge.get(v,"_voice"),"gain",if p.voice{5}else{0})
  audio_param(@bridge.get(v,"_low"),"frequency",if p.voice{110}else{0})
  @bridge.put(@bridge.get(@bridge.get(v,"_delay"),"delayTime"),"value",@bridge.value(p.delay.to_double()/1000.0)) |>ignore
}

///|
// Only the monitor passes through the filters. The ASR tap stays dry.
fn monitor_chain(v : @bridge.V,ctx : @bridge.V,source : @bridge.V) -> Unit {
  let mut last=source
  if @bridge.truth(@bridge.get(ctx,"createBiquadFilter")) {
    for (key,kind,freq) in [("_low","highpass",0),("_bass","lowshelf",220),("_voice","peaking",2200),("_treble","highshelf",5500)] {
      let node=@bridge.call(ctx,"createBiquadFilter",[])
      @bridge.put(v,key,node)|>ignore
      @bridge.put(node,"type",@bridge.value(kind))|>ignore
      audio_param(node,"frequency",freq)
      @bridge.call(last,"connect",[node])|>ignore
      last=node
    }
    let delay=@bridge.call(ctx,"createDelay",[])
    @bridge.call(last,"connect",[delay])|>ignore
    @bridge.put(v,"_delay",delay)|>ignore
    last=delay
    eq_update(v,Monitor::new())
  }
  @bridge.call(last,"connect",[@bridge.get(ctx,"destination")])|>ignore
}

///|
fn tune_update(_send : @rabbita.Emit[Msg],m : Model,event : TuneAction) -> (@rabbita.Cmd,Model) {
  let v=video_el()
  if !@bridge.truth(v){return (@rabbita.none,m)}
  let base=playback_rate(m)
  if event is Set(p) {
    let old=m.watch.monitor
    ignore(room_store("monitor",Json(p).stringify()))
    if old.voice!=p.voice || old.bass!=p.bass || old.treble!=p.treble || old.delay!=p.delay {
      player_audio_resume()
      if !m.player_captions.enabled {
        ignore(player_audio_poll(-2,false))
        player_audio_stop()
      }
      eq_update(v,p)
    }
    @bridge.put(v,"playbackRate",@bridge.value(base))|>ignore
    return watch_set(m,{..m.watch,monitor:p})
  }
  if @bridge.truth(@bridge.get(v,"paused")) {return (@rabbita.none,m)}
  let t=media_ms(false)
  let prev=@bridge.number(@bridge.get(v,"_lastMonitor")).to_int()
  @bridge.put(v,"_lastMonitor",@bridge.value(t))|>ignore
  let nav=m.watch.nav
  let mut speed=base
  let pace=m.watch.monitor.pace
  if pace=="2× inside A–B" {
    if nav.start is Some(a) && nav.end is Some(b) && a<=t && t<b {speed=2.0}
  }else{
    let lines=watch_lines(m)
    if pace=="Pause after line" && t>prev && t-prev<600 && lines.any(c=>prev<c.end && c.end<=t) {
      @bridge.call(v,"pause",[])|>ignore
    }
    if lines.iter().find_first(c=>c.end>t) is Some(next) && next.start-t>450 {
      if pace=="Skip gaps" {watch_seek(next.start-90)}
      if pace=="Smart" {speed=3.0}
    }
  }
  if @bridge.number(@bridge.get(v,"playbackRate"))!=speed {
    @bridge.put(v,"playbackRate",@bridge.value(speed))|>ignore
  }
  (@rabbita.none,m)
}

///|
fn monitor_controls(send : @rabbita.Emit[Msg],m : Model) -> @rabbita.Html {
  let p=m.watch.monitor
  let set=send.map(v=>Watch(Tune(Set(v))))
  fn pick(label:String,values:Array[String],value:String,edit:(String)->Monitor) -> @rabbita.Html {
    @html.label(class="player-setting",[@html.span(label),@html.select(on_change=set.map(edit),values.map(v=>@html.option(value=v,selected=v==value,v)))])
  }
  fn dial(label:String,values:Array[Int],value:Int,edit:(Int)->Monitor) -> @rabbita.Html {
    pick(label,values.map(v=>v.to_string()),value.to_string(),v=>edit(parse_whole(v,value)))
  }
  let eq=[-9,-6,-3,0,3,6,9]
  @html.div([
    pick("Pace",["Normal","Smart","Skip gaps","Pause after line","2× inside A–B"],p.pace,v=>{..p,pace:v}),
    if p.pace=="2× inside A–B" && m.watch.nav.end is None {@html.p("Set A and B in Navigate.")}
    else if !["Normal","2× inside A–B"].contains(p.pace) && watch_lines(m).is_empty(){@html.button(on_click=send(Watch(Panel("Captions"))),"Prepare captions")}else{@html.nothing},
    @html.div(class="cut-tools",[
      @html.button(on_click=set({..p,angle:(p.angle+90)%360}),"Rotate 90°"),
      @html.button(on_click=set({..p,mirror:!p.mirror}),if p.mirror{"Unmirror"}else{"Mirror"}),
      @html.button(on_click=set({..p,hover:!p.hover}),if p.hover{"Always show captions"}else{"Captions on hover"})
    ]),
    pick("Fit",["Contain","Crop","Stretch"],p.fit,v=>{..p,fit:v}),
    dial("Zoom %",[50,75,100,125,150,200],p.scale,v=>{..p,scale:v}),
    dial("Brightness %",[60,80,100,120,140],p.light,v=>{..p,light:v}),
    dial("Contrast %",[60,80,100,120,140],p.contrast,v=>{..p,contrast:v}),
    @html.button(on_click=set({..p,voice:!p.voice}),if p.voice{"Disable voice boost"}else{"Boost voice & cut rumble"}),
    dial("Bass · dB",eq,p.bass,v=>{..p,bass:v}),
    dial("Treble · dB",eq,p.treble,v=>{..p,treble:v}),
    dial("Audio delay · ms",[0,50,100,150,200,300,500],p.delay,v=>{..p,delay:v}),
    @html.button(on_click=set(Monitor::flat()),"Reset playback")
  ])
}
