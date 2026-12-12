///|
struct CutJob {
 action : String
 source : String
 progress : String
 token : Int
}

///|
fn CutJob::idle(token : Int) -> CutJob {
 { action:"",source:"",progress:"",token }
}

///|
fn processing_error(model:Model,message:String) -> (@rabbita.Cmd,Model) {
 (@rabbita.none,{..model,room:{..model.room,job:CutJob::idle(model.room.job.token),error:message}})
}

///|
fn process_cut(dispatch : @rabbita.Emit[Msg],model : Model,event : CutAction) -> (@rabbita.Cmd,Model) {
 let room=model.room
 let file=room.file
 let source=if file is Some(_) {room.key[5:].to_owned()}else{model.player_file_url}
 let job=match event {
   RunTask(action)=>CutJob::{action,source,progress:"Checking media…",token:room.job.token+1}
   CancelTask=>return processing_error(model,"Stopped. Completed work is kept.")
   TaskReply(t,key,_,_) if t!=room.job.token || key!=room.key || room.job.action=="" => return (@rabbita.none,model)
   _=>room.job
 }
 let send=fn(stage,result){dispatch(Cut(TaskReply(job.token,room.key,stage,result)))}
 let next=fn(cmd,progress){(cmd,{..model,room:{..room,error:"",job:{..job,progress}}})}
 let offset=match event {
   TaskReply(_,_,_,Err(_))=>return processing_error(model,"Mooncast service unavailable. Retry on this computer.")
   TaskReply(_,_,_,Ok({"error":String(message),..}))=>return processing_error(model,message)
   TaskReply(_,_,"source",Ok({"offset":Number(n,..),..}))=>n.to_int()
   TaskReply(_,_,"render",Ok({"url":String(url),..}))=>{
    return (@rabbita.none,{..model,room:{..room,job:CutJob::idle(job.token),output:url}})
   }
   RunTask(_)=> -1
   _=>return processing_error(model,"Unexpected reply. Retry processing.")
 }
 if file is Some(blob) && offset<blob.get_size() {
  let size=blob.get_size()
  let req=@http.post("/api/player/source/"+source+"/\{size}/"+offset.max(0).to_string())
  let upload=if offset<0 {req.with_text("")}else{req.with_blob(blob.slice(offset,end_= @js.Optional::from_option(Some(offset+4194304))))}
  return next(upload.expect_json(r=>send("source",r)),"Copying to local service · "+(offset.max(0).to_double()*100/size.to_double()).to_int().to_string()+"%")
 }
 let body : Json={"source":job.source,"parts":Json(room.draft.parts),"srt":subtitles(room.draft.conform(),false),"shape":room.shape}
 next(@http.post("/api/player/render").with_json(body).expect_json(r=>send("render",r)),"Rendering MP4…")
}

///|
fn cut_export(send:@rabbita.Emit[CutAction],room:CutRoom)->@rabbita.Html {
 @html.div(class="cut-tools",[
   if room.job.action!="" {
    @html.div(class="cut-tools",[
      @html.span(room.job.progress),
      @html.button(on_click=send(CancelTask),"Stop waiting"),
    ])
   }else{
    @html.div(class="cut-tools",[
     @html.button(on_click=send(RunTask("render")),"Export MP4"),
     @html.small("Uses the local service. File copies are cached on this computer."),
    ])
   },
   if room.output!=""{
     @html.a(href=room.output,escape=true,download="rough-cut.mp4","Download MP4")
   }else{@html.nothing},
 ])
}
