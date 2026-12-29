///|
struct CutJob {
  reel : Array[Moment]
  cursor : Int32
  action : String
  source : String
  progress : String
  token : Int32
}

///|
fn CutJob::idle(token : Int32) -> CutJob {
  { action: "", source: "", progress: "", token, reel: [], cursor: 0, }
}

///|
fn processing_error(model : Model, message : String) -> (@rabbita.Cmd, Model) {
  (
    @rabbita.none,
    {
      ..model,
      room: {
        ..model.room,
        job: CutJob::idle(model.room.job.token),
        error: message,
      },
    },
  )
}

///|
fn process_cut(
  dispatch : @rabbita.Emit[Msg],
  model : Model,
  event : CutAction,
) -> (@rabbita.Cmd, Model) {
  let room = model.room
  let library_reel = !model.watch.reel.parts.is_empty() &&
    model.watch.reel.parts.all(p => p.key.has_prefix("url:" + film_url_prefix))
  guard room.key != "" ||
    (
      library_reel &&
      (
        event is RunTask("copy" | "precise" | "vertical") ||
        room.job.action != ""
      )
    ) else {
    return (@rabbita.none, model)
  }
  let file = room.file
  let source = if file is Some(_) {
    room.key[5:].to_owned()
  } else {
    model.player_file_url
  }
  let mut job = match event {
    RunTask(action) =>
      CutJob::{
        reel: if action == "copy" || action == "precise" || action == "vertical" {
          model.watch.reel.parts
        } else {
          []
        },
        cursor: 0,
        action,
        source,
        progress: "Checking media…",
        token: room.job.token + 1,
      }
    CancelTask =>
      return processing_error(model, "Stopped. Completed work is kept.")
    TaskReply(t, key, _, _) if t != room.job.token ||
      key != room.key ||
      room.job.action == "" => return (@rabbita.none, model)
    _ => room.job
  }
  let send = fn(stage, result) {
    dispatch(Cut(TaskReply(job.token, room.key, stage, result)))
  }
  let next = fn(cmd, progress) {
    (cmd, { ..model, room: { ..room, error: "", job: { ..job, progress, }, }, })
  }
  let mut offset = match event {
    TaskReply(_, _, _, Err(_)) =>
      return processing_error(
        model, "Mooncast service unavailable. Retry on this computer.",
      )
    TaskReply(_, _, _, Ok({ "error": String(message), .. })) =>
      return processing_error(model, message)
    TaskReply(_, _, "source", Ok({ "offset": Number(n, ..), .. })) => n.to_int()
    TaskReply(
      _,
      _,
      "speech",
      Ok(
        {
          "start": Number(a, ..),
          "end": Number(b, ..),
          "text": String(text),
          "translation": String(tr),
          ..
        },
      ),
    ) => {
      let draft = room.draft.heard(a.to_int(), b.to_int(), text, tr)
      guard draft.speech is Some(pass) && draft != room.draft else {
        return processing_error(
          model, "Unexpected window. Resume from the last saved position.",
        )
      }
      let saved = save_room({ ..room, draft, })
      let updated = { ..model, room: saved, }
      if saved.error != "" || pass.cursor == pass.end {
        display_lines(draft.cues, model.watch.reading)
        return processing_error(updated, saved.error)
      }
      return request_window(dispatch, updated, job, pass)
    }
    TaskReply(_, _, "reel", Ok({ "url": String(url), .. })) =>
      return reel_result(model, job, url)
    TaskReply(_, _, "render", Ok({ "url": String(url), .. })) => {
      let version = room.versions
        .iter()
        .find_first(v => v.url == url)
        .unwrap_or({
          url,
          shape: room.shape,
          draft: room.draft,
          notes: [],
          accepted: false,
        })
      return (
        @rabbita.none,
        {
          ..model,
          room: { ..room.record(version), job: CutJob::idle(job.token), },
        },
      )
    }
    TaskReply(_, _, "tracks", Ok(reply)) =>
      return track_reply(dispatch, model, job.action, reply)
    RunTask(_) => -1
    _ => return processing_error(model, "Unexpected reply. Retry processing.")
  }
  let mut upload_file = file
  let mut upload_id = source
  if !job.reel.is_empty() {
    let ids : Array[String] = []
    for p in job.reel {
      if p.key.has_prefix("file:") && !ids.contains(p.key) {
        ids.push(p.key)
      }
    }
    while job.cursor < ids.length() {
      let key = ids[job.cursor]
      guard model.watch.queue.iter().find_first(item => item.key == key)
        is Some(q) else {
        let name = job.reel
          .iter()
          .find_first(p => p.key == key)
          .map(p => p.name)
          .unwrap_or("source")
        return processing_error(
          model,
          "Reopen " + name + " in the queue to reconnect your reel.",
        )
      }
      if offset < q.file.get_size() {
        upload_file = Some(q.file)
        upload_id = key[5:].to_owned()
        break
      }
      job = { ..job, cursor: job.cursor + 1, }
      offset = -1
    }
    if job.cursor >= ids.length() {
      return next(
        @http.post("/api/player/render")
        .with_json(reel_body(job.reel, job.action, model.watch.library.items))
        .expect_json(r => send("reel", r)),
        if job.action == "copy" {
          "Copying streams…"
        } else {
          "Rendering reel…"
        },
      )
    }
  }
  if upload_file is Some(blob) && offset < blob.get_size() {
    let size = blob.get_size()
    let req = @http.post(
      "/api/player/source/" +
      upload_id +
      "/\{size}/" +
      offset.max(0).to_string(),
    )
    let upload = if offset < 0 {
      req.with_text("")
    } else {
      req.with_blob(
        blob.slice(
          offset,
          end_=@js.Optional::from_option(Some(offset + 4194304)),
        ),
      )
    }
    return next(
      upload.expect_json(r => send("source", r)),
      "Copying to local service · " +
      (offset.max(0).to_double() * 100 / size.to_double()).to_int().to_string() +
      "%",
    )
  }
  if job.action == "ahead" {
    return next_window(dispatch, {
      ..model,
      room: { ..room, job: CutJob::idle(job.token), error: "", },
    })
  }
  if job.action == "speech" && room.draft.speech is Some(pass) {
    return request_window(dispatch, model, job, pass)
  }
  if job.action != "render" {
    return next(
      @http.post("/api/player/tracks")
      .with_json({ "source": job.source, "task": job.action })
      .expect_json(r => send("tracks", r)),
      if job.action == "tracks" {
        "Reading tracks…"
      } else {
        "Processing locally…"
      },
    )
  }
  let body : Json = {
    "source": audio_source(model, job.source),
    "parts": Json(room.draft.parts),
    "srt": subtitles(room.draft.conform(), false),
    "shape": room.shape,
  }
  next(
    @http.post("/api/player/render")
    .with_json(body)
    .expect_json(r => send("render", r)),
    "Rendering MP4…",
  )
}

///|
fn request_window(
  dispatch : @rabbita.Emit[Msg],
  model : Model,
  job : CutJob,
  p : SpeechPass,
) -> (@rabbita.Cmd, Model) {
  let body : Json = {
    "source": audio_source(model, job.source),
    "start": p.cursor,
    "end": (p.cursor + 8000).min(p.end),
    "engine": p.engine,
    "target": p.language,
  }
  let cmd = @http.post("/api/player/window")
    .with_json(body)
    .expect_json(r => {
      dispatch(Cut(TaskReply(job.token, model.room.key, "speech", r)))
    })
  (
    cmd,
    {
      ..model,
      room: {
        ..model.room,
        error: "",
        job: { ..job, progress: "Transcribing " + film_time(p.cursor), },
      },
    },
  )
}

///|
fn cut_export(send : @rabbita.Emit[CutAction], room : CutRoom) -> @rabbita.Html {
  @html.div(class="cut-tools", [
    if room.job.action == "speech" {
      @html.nothing
    } else if room.job.action != "" {
      @html.div(class="cut-tools", [
        @html.span(room.job.progress),
        @html.button(on_click=send(CancelTask), "Stop waiting"),
      ])
    } else {
      @html.div(class="cut-tools", [
        @html.select(
          attrs=@html.Attrs::build().aria_label("Output frame"),
          on_change=send.map(v => Shape(v)),
          [
            ("source", "Original size"),
            ("portrait", "Portrait 720 × 1280"),
            ("wide", "Wide 1280 × 720"),
            ("square", "Square 1080"),
          ].map(t => @html.option(value=t.0, selected=room.shape == t.0, t.1)),
        ),
        @html.button(on_click=send(RunTask("render")), "Export MP4"),
        @html.small(
          "Uses the local service. File copies are cached on this computer.",
        ),
      ])
    },
    if room.output != "" {
      @html.a(
        href=room.output,
        escape=true,
        download="rough-cut.mp4",
        "Download MP4",
      )
    } else {
      @html.nothing
    },
  ])
}
