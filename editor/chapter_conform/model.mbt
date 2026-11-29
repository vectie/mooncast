///|
/// A deliberately selected chapter draft whose clock starts at this media's zero.
#derive(Eq)
pub(all) struct SourceChapters {
  media_ref_id : String
  draft : @chapters.Draft
}

///|
/// One surviving part of a source chapter. Each cut retains its own marker.
#derive(Eq, ToJson)
pub(all) struct ChapterOrigin {
  output_marker_id : String
  clip_id : String
  media_ref_id : String
  source_marker_id : String
  source_start_tick : Int32
  source_end_tick : Int32
  source_ticks_per_second : Int32
  output_start_tick : Int32
  output_end_tick : Int32
  clipped_at_start : Bool
  clipped_at_end : Bool
}

///|
/// Zero occurrences means the source chapter was removed by the selected cut.
#derive(Eq, ToJson)
pub(all) struct ChapterUse {
  media_ref_id : String
  source_marker_id : String
  output_marker_ids : Array[String]
}

///|
#derive(Eq, ToJson)
pub(all) struct ConformedChapters {
  contract : String
  draft : @chapters.Draft
  origins : Array[ChapterOrigin]
  source_uses : Array[ChapterUse]
}
