///|
fn capture_fixture_install() -> Unit {
({fn perform() -> @bridge.V {
let f : @bridge.V = @bridge.object([("saved",@bridge.object([("document",@bridge.get(@bridge.global("globalThis"),"document")),("AudioContext",@bridge.get(@bridge.global("globalThis"),"AudioContext")),("state",@bridge.get(@bridge.global("globalThis"),"__mooncastPlayerAudio"))])),("events",@bridge.object([]))])
@bridge.put(f,"video",@bridge.object([("paused",@bridge.value(false)),("seeking",@bridge.value(false)),("currentTime",@bridge.value(0)),("addEventListener",@bridge.value((name : @bridge.V,fn_value : @bridge.V)=>{
@bridge.put(@bridge.get(f,"events"),@bridge.text(name),fn_value)
}))])) |> ignore
@bridge.put(@bridge.global("globalThis"),"document",@bridge.object([("getElementById",@bridge.value(()=>{
@bridge.get(f,"video")
}))])) |> ignore
@bridge.call(@bridge.global("Reflect"),"deleteProperty",[@bridge.global("globalThis"),@bridge.value("__mooncastPlayerAudio")]) |> ignore
@bridge.put(@bridge.global("globalThis"),"AudioContext",@bridge.factory(arguments=>{let instance_7431 = @bridge.call(@bridge.global("Object"),"create",[@bridge.get(@bridge.global("Object"),"prototype")])
@bridge.put(instance_7431,"resume",@bridge.value(()=>{
return @bridge.call(@bridge.global("Promise"),"resolve",[])

})) |> ignore
@bridge.put(instance_7431,"createMediaElementSource",@bridge.value(()=>{
return @bridge.object([("connect",@bridge.value(()=>{
@bridge.missing

}))])

})) |> ignore
@bridge.put(instance_7431,"createGain",@bridge.value(()=>{
return @bridge.object([("gain",@bridge.object([("value",@bridge.value(1))])),("connect",@bridge.value(()=>{
@bridge.missing

}))])

})) |> ignore
@bridge.put(instance_7431,"createScriptProcessor",@bridge.value(()=>{
return @bridge.put(f,"processor",@bridge.object([("connect",@bridge.value(()=>{
@bridge.missing

}))]))

})) |> ignore
@bridge.invoke(@bridge.value(()=>{
@bridge.put(instance_7431,"sampleRate",@bridge.value(16000)) |> ignore
@bridge.put(instance_7431,"destination",@bridge.object([])) |> ignore
@bridge.missing

}),arguments) |> ignore
instance_7431})) |> ignore
@bridge.put(@bridge.global("globalThis"),"__mooncastCaptureFixture",f) |> ignore
@bridge.missing

}
perform()}) |> ignore
}

///|
fn capture_fixture_feed(samples : Int32, volume? : Double = 0.2) -> Unit {
let n = @bridge.value(samples)
({
let f : @bridge.V = @bridge.get(@bridge.global("globalThis"),"__mooncastCaptureFixture")
@bridge.put(@bridge.get(f,"video"),"currentTime",@bridge.add(@bridge.get(@bridge.get(f,"video"),"currentTime"),@bridge.value(@bridge.number(n) / @bridge.number(@bridge.value(16000))))) |> ignore
@bridge.call(@bridge.get(f,"processor"),"onaudioprocess",[@bridge.object([("inputBuffer",@bridge.object([("getChannelData",@bridge.value(()=>{
@bridge.call(@bridge.construct(@bridge.global("Float32Array"),[n]),"fill",[@bridge.value(volume)])
}))]))])]) |> ignore
@bridge.missing

}) |> ignore
}

///|
fn capture_fixture_seek() -> Unit {
@bridge.call(@bridge.get(@bridge.get(@bridge.global("globalThis"),"__mooncastCaptureFixture"),"events"),"seeking",[]) |> ignore
}

///|
fn capture_fixture_restore() -> Unit {
({
let f : @bridge.V = @bridge.get(@bridge.global("globalThis"),"__mooncastCaptureFixture")
@bridge.put(@bridge.global("globalThis"),"document",@bridge.get(@bridge.get(f,"saved"),"document")) |> ignore
@bridge.put(@bridge.global("globalThis"),"AudioContext",@bridge.get(@bridge.get(f,"saved"),"AudioContext")) |> ignore
@bridge.put(@bridge.global("globalThis"),"__mooncastPlayerAudio",@bridge.get(@bridge.get(f,"saved"),"state")) |> ignore
@bridge.call(@bridge.global("Reflect"),"deleteProperty",[@bridge.global("globalThis"),@bridge.value("__mooncastCaptureFixture")]) |> ignore
@bridge.missing

}) |> ignore
}

///|
test "playback capture uses bounded WAV windows retains only latest queued audio and clears on seek" {
  capture_fixture_install()
  defer capture_fixture_restore()
  player_audio_resume()
  assert_eq(player_audio_poll(1, true), "")
  capture_fixture_feed(64000)
  capture_fixture_feed(64000)
  assert_eq(player_audio_poll(1, false), "")
  let raw = player_audio_poll(1, true)
  let chunk = @json.parse(raw)
  guard chunk is { "audio": String(audio), "key": String(key), .. } else {
    fail("Missing WAV")
  }
  assert_true(audio.has_prefix("UklGR"))
  assert_true(audio.length() < 180000)
  assert_eq(key, "1:4:8")
  assert_eq(player_audio_poll(1, true), "")
  capture_fixture_feed(64000)
  capture_fixture_seek()
  assert_eq(player_audio_poll(1, true), "{\"reset\":true}")
  assert_eq(player_audio_poll(2, true), "")
  capture_fixture_feed(16000)
  capture_fixture_feed(2000, volume=0.0)
  guard @json.parse(player_audio_poll(2, true)) is { "key": String(k), .. } else {
    fail("Missing pause-bounded speech")
  }
  assert_eq(k, "2:12:13.125")
  for _ in 0..<4 {
    capture_fixture_feed(9600, volume=0.0)
  }
  assert_eq(player_audio_poll(2, true), "{\"silence\":true}")
  assert_eq(player_audio_poll(2, true), "")
  player_audio_stop()
  capture_fixture_feed(64000)
  assert_eq(player_audio_poll(2, true), "")
}
