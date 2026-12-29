///|
struct QueueItem {
  sidecar : @dom.Blob?
  file : @dom.Blob
  name : String
  duration : Int32
  key : String
}

///|
#derive(ToJson, FromJson)
struct RecentFile {
  name : String
  key : String
}

///|
enum QueueAction {
  Prepare(Bool)
  Prepared(Bool, Result[Array[QueueItem], Error])
  ImportFiles(String)
  Dropped(Array[@bridge.V], Array[@dom.Blob])
  OpenFiles(Result[Array[@dom.Blob], Error])
  Measured(@dom.Blob, Result[Int32, Error])
  SelectItem(Int32, Int32?, Bool)
  Reorder(Int32, Int32)
  RemoveItem(Int32)
  Tape(Int32)
}

///|
fn queue_index(m : Model) -> Int32 {
  guard m.room.file is Some(file) else { return -1 }
  for i, item in m.watch.queue {
    if @bridge.equal(@bridge.value(file), @bridge.value(item.file)) {
      return i
    }
  }
  -1
}

///|
fn queue_identified(w : Watch, key : String, m : Model) -> Watch {
  let index = queue_index(m)
  if index < 0 {
    return w
  }
  let queue = w.queue.copy()
  queue[index] = { ..queue[index], key, }
  let recent : Array[RecentFile] = [{ key, name: m.player_file_name, }]
  for item in watch_history() {
    if item.key != key && recent.length() < 30 {
      recent.push(item)
    }
  }
  ignore(room_store("recent", Json(recent).stringify()))
  { ..w, queue, }
}

///|
fn watch_history() -> Array[RecentFile] {
  @json.from_json(@json.parse(room_read("recent"))) catch {
    _ => []
  }
}

///|
fn queue_drop(
  send : @rabbita.Emit[Msg],
  event : @dom.DragEvent,
) -> @rabbita.Cmd {
  event.prevent_default()
  let transfer = @bridge.value(event.get_data_transfer())
  let entries = @bridge.entries(@bridge.get(transfer, "items"))
    .map(item => @bridge.method_if(item, "webkitGetAsEntry", []))
    .filter(e => @bridge.truth(e))
  let files : Array[@dom.Blob] = @bridge.entries(@bridge.get(transfer, "files")).map(x => {
      x.cast()
    },
  )
  if files.is_empty() && entries.is_empty() {
    return @rabbita.none
  }
  send(Watch(Queue(Dropped(entries, files))))
}

///|
async fn queue_read(entry : @bridge.V, operation : String) -> @bridge.V {
  @bridge.resolve(
    @bridge.construct(@bridge.global("Promise"), [
      @bridge.value(fn(done : @bridge.V, _reject : @bridge.V) {
        @bridge.call(entry, operation, [
          done,
          @bridge.value(fn(_e : @bridge.V) {
            @bridge.invoke(done, [@bridge.null_value]) |> ignore
          }),
        ])
        |> ignore
      }),
    ]),
  )
}

///|
async fn queue_files(entries : Array[@bridge.V]) -> Array[@dom.Blob] {
  let files = []
  let work = entries.copy()
  while work.pop() is Some(entry) {
    if @bridge.truth(@bridge.get(entry, "isDirectory")) {
      let reader = @bridge.call(entry, "createReader", [])
      while true {
        let group = queue_read(reader, "readEntries")
        if !@bridge.truth(group) {
          break
        }
        let next = @bridge.entries(group)
        if next.is_empty() {
          break
        }
        work.append(next)
      }
    } else {
      let file = queue_read(entry, "file")
      if @bridge.truth(file) {
        files.push(file.cast())
      }
    }
  }
  files
}

///|
// Measure one header at a time; the rest of a large folder stays unopened.
fn queue_measure(
  send : @rabbita.Emit[Msg],
  queue : Array[QueueItem],
) -> @rabbita.Cmd {
  guard queue.iter().find_first(i => i.duration < 0) is Some(item) else {
    return @rabbita.none
  }
  @rabbita.attempt(r => send(Watch(Queue(Measured(item.file, r)))), async fn() {
    let url = object_url(item.file)
    let v = @bridge.call(@bridge.global("document"), "createElement", [
      @bridge.value("video"),
    ])
    let result = @bridge.resolve(
      @bridge.construct(@bridge.global("Promise"), [
        @bridge.value(fn(done : @bridge.V, _reject : @bridge.V) {
          let finish = @bridge.value(fn() {
            @bridge.invoke(done, [@bridge.get(v, "duration")]) |> ignore
          })
          @bridge.put(v, "preload", @bridge.value("metadata")) |> ignore
          @bridge.put(v, "onloadedmetadata", finish) |> ignore
          @bridge.put(v, "onerror", finish) |> ignore
          @bridge.put(v, "src", @bridge.value(url)) |> ignore
        }),
      ]),
    )
    @bridge.call(v, "removeAttribute", [@bridge.value("src")]) |> ignore
    @bridge.call(v, "load", []) |> ignore
    @bridge.call(@bridge.global("URL"), "revokeObjectURL", [@bridge.value(url)])
    |> ignore
    let d = @bridge.number(result)
    if d > 0 && d < 2147483 {
      (d * 1000 + 0.5).to_int()
    } else {
      0
    }
  })
}

///|
fn queue_at(durations : Array[Int32], time : Int32) -> (Int32, Int32)? {
  let mut offset = time
  for i, d in durations {
    if d <= 0 {
      return None
    }
    if offset < d || i + 1 == durations.length() {
      return Some((i, offset.max(0).min(d)))
    }
    offset -= d
  }
  None
}

///|
fn queue_update(
  send : @rabbita.Emit[Msg],
  m : Model,
  a : QueueAction,
) -> (@rabbita.Cmd, Model) {
  let w = m.watch
  let queue = w.queue.copy()
  match a {
    Prepare(append) => {
      if w.preparing {
        return (@rabbita.none, m)
      }
      let cmd = @rabbita.attempt(r => send(Watch(Queue(Prepared(append, r)))), async fn() {
        let ready = []
        for q in queue {
          let key = if q.key == "" { player_file_key(q.file) } else { q.key }
          ready.push({ ..q, key, })
        }
        ready
      })
      return (cmd, { ..m, watch: { ..w, preparing: true, }, })
    }
    Prepared(append, result) => {
      let next = { ..m, watch: { ..w, preparing: false, }, }
      guard result is Ok(ready) else {
        return processing_error(
          next, "Cannot read the queue. Use files up to 2 GB each.",
        )
      }
      guard queue.length() == ready.length() else {
        return processing_error(next, "Queue changed. Try again.")
      }
      let parts = []
      for i, item in ready {
        if !@bridge.equal(
            @bridge.value(item.file),
            @bridge.value(queue[i].file),
          ) {
          return processing_error(next, "Queue order changed. Try again.")
        }
        let lines = try {
          let (draft, _) = decode_draft(room_read(item.key))
          draft.cues
        } catch {
          _ => []
        }
        parts.push(Moment::{
          key: item.key,
          name: item.name,
          start: 0,
          end: item.duration,
          duration: item.duration,
          lines,
          note: "",
          still: "",
        })
      }
      let linked = { ..next, watch: { ..next.watch, queue: ready, }, }
      if append {
        return save_sequence(linked, [..w.reel.parts, ..parts])
      }
      return watch_set(linked, { ..linked.watch, panel: "Reel", })
    }
    ImportFiles(id) => {
      let files = selected_video_blobs(id).iter().collect()
      @bridge.put(watch_el(id), "value", @bridge.value("")) |> ignore
      return queue_update(send, m, OpenFiles(Ok(files)))
    }
    Dropped(entries, files) => {
      if entries.is_empty() {
        return queue_update(send, m, OpenFiles(Ok(files)))
      }
      return (
        @rabbita.attempt(r => send(Watch(Queue(OpenFiles(r)))), async fn() {
          queue_files(entries)
        }),
        m,
      )
    }
    OpenFiles(Ok(files)) => {
      let media = files.filter(f => {
        let mime = f.get_type()
        mime.has_prefix("video/") ||
        mime.has_prefix("audio/") ||
        [
          "mp4", "mkv", "mov", "webm", "m4v", "avi", "flv", "wmv", "ts", "mpg", "m2ts",
          "wav", "m4a", "mp3", "ogg", "flac", "opus",
        ].contains(
          selected_blob_name(f)
          .to_lower()
          .split(".")
          .last()
          .unwrap_or("")
          .to_owned(),
        )
      })
      if media.is_empty() {
        return processing_error(m, "Choose a folder containing audio or video.")
      }
      media.sort_by((a, b) => {
        @bridge.call(@bridge.value(selected_blob_name(a)), "localeCompare", [
          @bridge.value(selected_blob_name(b)),
          @bridge.value("en"),
          @bridge.object([("numeric", @bridge.value(true))]),
        ]).cast()
      })
      let start = queue.length()
      for f in media {
        queue.push({
          sidecar: files
          .iter()
          .find_first(s => {
            subtitle_pair(selected_blob_name(f), selected_blob_name(s))
          }),
          file: f,
          name: selected_blob_name(f),
          duration: -1,
          key: "",
        })
      }
      let (cmd, next) = queue_update(
        send,
        { ..m, watch: { ..w, queue, }, },
        SelectItem(start, None, false),
      )
      return (@rabbita.batch([cmd, queue_measure(send, queue)]), next)
    }
    OpenFiles(Err(_)) =>
      return processing_error(m, "Choose the folder with Open folder.")
    Measured(file, r) => {
      for i, item in queue {
        if @bridge.equal(@bridge.value(file), @bridge.value(item.file)) {
          queue[i] = { ..item, duration: r.unwrap_or(0), }
          break
        }
      }
      return (queue_measure(send, queue), { ..m, watch: { ..w, queue, }, })
    }
    SelectItem(i, t, play) if queue.get(i) is Some(item) => {
      if i == queue_index(m) {
        if t is Some(ms) {
          watch_seek(ms)
        }
        if play {
          @bridge.call(video_el(), "play", []) |> ignore
        }
        return (@rabbita.none, m)
      }
      let (cmd, next) = open_source(
        send,
        m,
        object_url(item.file),
        item.name,
        Some(item.file),
      )
      let pending = if t is Some(ms) {
        Some((ms, play))
      } else if play {
        Some((-1, true))
      } else {
        None
      }
      return (
        cmd,
        {
          ..next,
          previous_source: None,
          watch: {
            ..next.watch,
            pending,
            panel: if w.panel == "Queue" {
              "Queue"
            } else {
              ""
            },
          },
        },
      )
    }
    Reorder(i, j) if queue.get(i) is Some(item) && queue.get(j) is Some(_) => {
      ignore(queue.remove(i))
      queue.insert(j, item)
    }
    RemoveItem(i) if i != queue_index(m) && queue.get(i) is Some(_) =>
      ignore(queue.remove(i))
    Tape(ms) =>
      if queue_at(queue.map(q => q.duration), ms) is Some((i, t)) {
        return queue_update(
          send,
          m,
          SelectItem(
            i,
            Some(t),
            !@bridge.truth(@bridge.get(video_el(), "paused")),
          ),
        )
      }
    _ => ()
  }
  watch_set(m, { ..w, queue, })
}

///|
fn watch_queue(dispatch : @rabbita.Emit[Msg], m : Model) -> @rabbita.Html {
  let send = dispatch.map(a => Watch(Queue(a)))
  let q = m.watch.queue
  let active = queue_index(m)
  let mut offset = 0
  for i, item in q {
    if i < active {
      offset += item.duration.max(0)
    }
  }
  let total = q.fold(init=0, fn(sum, item) { sum + item.duration.max(0) })
  let recent = watch_history().filter(h => !q.any(item => item.key == h.key))
  @html.div([
    if q.is_empty() {
      @html.p("Open files or a folder to play them in order.")
    } else if q.any(item => item.duration <= 0) {
      @html.p(
        if q.any(item => item.duration < 0) {
          "Reading durations…"
        } else {
          "Open unsupported files in Tracks to convert them."
        },
      )
    } else if q.length() > 1 {
      @html.label([
        @html.span("Continuous timeline · " + film_time(total)),
        @html.input(
          id="watch-tape",
          input_type=@html.Range,
          min=0,
          max=total,
          step=1,
          value=(offset + media_ms(false)).to_string(),
          attrs=@html.Attrs::build()
            .style("width", "100%")
            .attribute("data-offset", offset.to_string()),
          on_change=send.map(value => {
            Tape(@string.parse_int(value) catch { _ => 0 })
          }),
        ),
      ])
    } else {
      @html.nothing
    },
    if !q.is_empty() && q.all(item => item.duration > 0) {
      @html.div(class="cut-tools", [
        @html.button(
          disabled=m.watch.preparing,
          on_click=send(Prepare(true)),
          if m.watch.preparing {
            "Checking files…"
          } else {
            "Append queue to reel"
          },
        ),
        if !m.watch.reel.parts.is_empty() && q.any(item => item.key == "") {
          @html.button(
            disabled=m.watch.preparing,
            on_click=send(Prepare(false)),
            "Reconnect saved reel",
          )
        } else {
          @html.nothing
        },
      ])
    } else {
      @html.nothing
    },
    @html.div(
      class="cut-rows",
      q.mapi((i, item) => {
        @html.div([
          @html.div(class="cut-tools", [
            @html.button(
              attrs=@html.Attrs::build().aria_pressed((active == i).to_string()),
              on_click=send(SelectItem(i, None, true)),
              item.name,
            ),
            @html.small(
              if item.duration > 0 {
                film_time(item.duration)
              } else {
                ""
              },
            ),
          ]),
          if q.length() > 1 {
            @html.div(class="cut-tools", [
              @html.button(
                disabled=i == 0,
                on_click=send(Reorder(i, i - 1)),
                "Earlier",
              ),
              @html.button(
                disabled=i + 1 == q.length(),
                on_click=send(Reorder(i, i + 1)),
                "Later",
              ),
              if i != active {
                @html.button(on_click=send(RemoveItem(i)), "Remove")
              } else {
                @html.nothing
              },
            ])
          } else {
            @html.nothing
          },
        ])
      }),
    ),
    if recent.is_empty() {
      @html.nothing
    } else {
      @html.details([
        @html.summary("Recently watched"),
        @html.p("Reopen the same file to resume."),
        @html.div(recent.map(item => @html.p(item.name))),
      ])
    },
  ])
}
