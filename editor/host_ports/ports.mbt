///|
pub(open) trait EditorClock {
  fn now_rfc3339(Self) -> String
}

///|
pub(open) trait EditorIdSource {
  fn next_id(Self, scope~ : String) -> String
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct ResolvedContent {
  digest : String
  content_key : String
  safe_path : String
  size_bytes : Int32
  mime_type : String
  immutable : Bool
}

///|
pub(open) trait ContentPathResolver {
  fn resolve_content(Self, digest~ : String) -> ResolvedContent?
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct ContentWriteRequest {
  content_key : String
  expected_digest : String
  mime_type : String
  temporary_path : String
  immutable : Bool
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct ContentWriteReceipt {
  content_key : String
  digest : String
  size_bytes : Int32
  safe_path : String
  immutable : Bool
}

///|
pub(open) trait ContentMaterializer {
  fn materialize_content(Self, request~ : ContentWriteRequest) -> ContentWriteReceipt
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct FileReadRequest {
  safe_path : String
  maximum_bytes : Int32
  expected_digest : String?
}

///|
pub(open) trait EditorFileReader {
  fn read_file(Self, request~ : FileReadRequest) -> Bytes
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct MediaToolPort {
  ffmpeg : String
  ffprobe : String
  provider_ref : String
  provider_version : String
  publication_authority : Bool
  provider_authority : Bool
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct JobWakeRequest {
  project_id : String
  job_id : String
  kind : String
  observation_ref : String
}

///|
pub(open) trait EditorWorkerWakePort {
  fn wake(Self, request~ : JobWakeRequest) -> Unit
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct EditorCliRequest {
  command : String
  payload_path : String
  output_root : String
}

///|
pub(open) trait EditorCliPort {
  fn submit_cli(Self, request~ : EditorCliRequest) -> Int32
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct StreamDescriptor {
  transport : String
  path_template : String
  event_contract : String
  heartbeat_seconds : Int32
  replay_cursor_parameter : String
}
