///|
/// Immutable content identity used across the production graph.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct VersionRef {
  id : String
  version : Int32
  digest : String
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct Asset {
  asset_id : String
  kind : String
  version : Int32
  digest : String
  uri : String
  rights_record_id : String
  immutable : Bool
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct Shot {
  shot_id : String
  order : Int32
  duration_ms : Int32
  character_ids : Array[String]
  location_id : String
  source_asset_ids : Array[String]
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct Scene {
  scene_id : String
  order : Int32
  title : String
  shots : Array[Shot]
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct Episode {
  episode_id : String
  order : Int32
  title : String
  scenes : Array[Scene]
}

///|
/// Canonical project -> episode -> scene -> shot -> asset graph.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct ProjectGraph {
  project_id : String
  revision : Int32
  title : String
  target_duration_seconds : Int32
  maximum_budget_cny : Double
  episodes : Array[Episode]
  assets : Array[Asset]
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct GraphValidation {
  valid : Bool
  errors : Array[String]
  episode_count : Int32
  scene_count : Int32
  shot_count : Int32
  planned_duration_ms : Int32
}
