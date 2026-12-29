///|
/// Ephemeral editor state. Durable editorial truth is never synthesized here;
/// it is replaced by project-scoped server snapshots after every mutation.
#derive(Eq)
enum MonitorMode {
  SourceMonitor
  ProgramMonitor
}

///|
#derive(Eq)
enum ProgramSurface {
  InteractiveProxy
  AuthoritativePreview
}

///|
#derive(Eq)
enum TimelineDragMode {
  DragMove
  DragTrimStart
  DragTrimEnd
}

///|
#derive(Debug, Eq)
enum WorkspaceLens {
  GraphLens
  EditorLens
  ReviewLens
  PlayerLens
}

///|
#derive(Debug, Eq)
enum WorkspaceRecipe {
  CombineVideosRecipe
  BriefToDeliveryRecipe
}

///|
#derive(Debug, Eq, ToJson, FromJson)
enum WorkspaceArtifactKind {
  TextArtifact
  ImageArtifact
  AudioArtifact
  VideoArtifact
  MediaCollection
  ShotCollection
  TimelineArtifact
  ReviewDecisionArtifact
  DeliveryPackageArtifact
  DataArtifact
  AnyArtifact
}

///|
#derive(Debug, Eq, ToJson, FromJson)
enum WorkspacePortCardinality {
  One
  Many
}

///|
#derive(Debug, Eq, ToJson, FromJson)
enum WorkspaceNodeKindSummary {
  InputNode
  OperationNode
  ControlNode
  HumanGateNode
  OutputNode
  CapsuleNode
}

///|
#derive(Debug, Eq, ToJson, FromJson)
enum WorkspaceAuthoritySummary {
  CognitiveMaintenance
  ExternalEffect
  Observe
  PhysicalEffect
  SandboxExecution
  WorkspaceMutation
}

///|
#derive(Debug, Eq, ToJson, FromJson)
struct WorkspacePortSummary {
  port_id : String
  label : String
  schema_id : String
  artifact_kind : WorkspaceArtifactKind
  cardinality : WorkspacePortCardinality
  required : Bool
}

///|
#derive(Debug, Eq, ToJson, FromJson)
enum WorkspaceParameterValueKind {
  TextValue
  IntegerValue
  NumberValue
  BooleanValue
  JsonValue
  AssetReferenceValue
  ProviderValue
  ModelValue
}

///|
#derive(Debug, Eq, ToJson, FromJson)
enum WorkspaceParameterControl {
  TextFieldControl
  TextAreaControl
  NumberFieldControl
  SliderControl
  SelectControl
  CheckboxControl
  JsonEditorControl
  AssetPickerControl
  ProviderPickerControl
  ModelPickerControl
}

///|
#derive(Debug, Eq, ToJson, FromJson)
struct WorkspaceParameterOption {
  value : String
  label : String
}

///|
#derive(Debug, Eq, ToJson, FromJson)
struct WorkspaceParameterDefinition {
  parameter_id : String
  label : String
  description : String
  value_kind : WorkspaceParameterValueKind
  control : WorkspaceParameterControl
  default_value : Json?
  required : Bool
  advanced : Bool
  minimum : Double?
  maximum : Double?
  step : Double?
  options : Array[WorkspaceParameterOption]
}

///|
#derive(Debug, Eq, ToJson, FromJson)
struct WorkspaceDefinitionSummary {
  definition_id : String
  display_name : String
  category : String
  node_kind : WorkspaceNodeKindSummary
  tool_id : String
  inputs : Array[WorkspacePortSummary]
  outputs : Array[WorkspacePortSummary]
  parameters : Array[WorkspaceParameterDefinition]
  authority : WorkspaceAuthoritySummary
  execution_owner : String
  idempotent : Bool
  review_required : Bool
  evidence_outputs : Array[String]
}

///|
#derive(Debug, Eq, ToJson, FromJson)
struct WorkspaceNodeParameterSummary {
  key : String
  value : Json
}

///|
#derive(Debug, Eq, ToJson, FromJson)
struct WorkspaceGraphNodeSummary {
  node_id : String
  definition_id : String
  title : String
  x : Int32
  y : Int32
  parameters : Array[WorkspaceNodeParameterSummary]
  collapsed : Bool
}

///|
#derive(Debug, Eq, ToJson, FromJson)
struct WorkspaceGraphEdgeSummary {
  edge_id : String
  source_node_id : String
  source_port_id : String
  target_node_id : String
  target_port_id : String
}

///|
#derive(Debug, Eq, ToJson, FromJson)
struct WorkspaceGraphSummary {
  contract : String
  graph_id : String
  project_id : String
  revision : Int32
  title : String
  nodes : Array[WorkspaceGraphNodeSummary]
  edges : Array[WorkspaceGraphEdgeSummary]
  output_node_ids : Array[String]
  created_by : String
  created_at : String
}

///|
/// Decode the catalog envelope separately from contributed definitions so one
/// future or malformed extension cannot hide every usable workspace node.
#derive(FromJson)
struct WorkspaceCatalogRawPayload {
  definitions : Array[Json]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceCapsuleSummary {
  capsule_id : String
  version : Int32
  title : String
  summary : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceCapsulePayload {
  capsules : Array[WorkspaceCapsuleSummary]
}

///|
struct WorkspaceNodePosition {
  x : Int32
  y : Int32
}

///|
struct WorkspaceCanvasDrag {
  node_id : String
  origin_client_x : Int32
  origin_client_y : Int32
  origin_x : Int32
  origin_y : Int32
  preview : WorkspaceNodePosition
}

///|
#derive(FromJson)
#warnings("-unused_field")
enum WorkspaceNodeRunState {
  Blocked
  Ready
  Running
  Cached
  Succeeded
  Failed
  Cancelled
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceNodeAttemptSummary {
  attempt : Int32
  state : WorkspaceNodeRunState
  started_at : String
  finished_at : String
  output_digest : String
  output_ref : String
  error_code : String
  error_message : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceNodeRunSummary {
  node_id : String
  state : WorkspaceNodeRunState
  progress_numerator : Int32
  progress_denominator : Int32
  retry_count : Int32
  maximum_retries : Int32
  attempts : Array[WorkspaceNodeAttemptSummary]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceRunPayload {
  run_id : String
  state : Json
  nodes : Array[WorkspaceNodeRunSummary]
  updated_at : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceRunEventSummary {
  event_id : String
  event_name : String
  run : WorkspaceRunPayload
  recorded_at : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceRunEventPayload {
  events : Array[WorkspaceRunEventSummary]
  last_event_id : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceRunBlockerSummary {
  node_id : String
  execution_owner : String
  reason : String
  required_action : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceRunAdvancePayload {
  run : WorkspaceRunPayload
  executed_node_ids : Array[String]
  blockers : Array[WorkspaceRunBlockerSummary]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceRunListPayload {
  runs : Array[WorkspaceRunPayload]
  total : Int32
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceProposalSummary {
  proposal_id : String
  base_graph_revision : Int32
  explanation : String
  affected_node_ids : Array[String]
  provider_ids : Array[String]
  expected_cost_cny : Double
  required_approvals : Array[String]
  applied : Bool
  created_by : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceShareSummary {
  share_id : String
  expires_at : String
  revoked : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceShareCreatedPayload {
  share : WorkspaceShareSummary
  access_path : String
  token : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceAssetArtifactSummary {
  artifact_id : String
  version : Int32
  kind : WorkspaceArtifactKind
  digest : String
  uri : String
  preview_uri : String
  provider : String
  node_id : String
  qc_state : String
  rights_state : String
  created_at : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceAssetEntrySummary {
  artifact : WorkspaceAssetArtifactSummary
  tags : Array[String]
  deleted : Bool
  updated_at : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceAssetLibraryPayload {
  entries : Array[WorkspaceAssetEntrySummary]
  total : Int32
  offset : Int32
  limit : Int32
  has_more : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceArtifactComparisonPayload {
  baseline_artifact_id : String
  comparable : Bool
  differences : Array[String]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceCommentSummary {
  comment_id : String
  target_id : String
  body : String
  actor : String
  created_at : String
  resolved : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspacePresenceSummary {
  actor_id : String
  display_name : String
  target_id : String
  lease_expires_at : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceFeaturesPayload {
  comments : Array[WorkspaceCommentSummary]
  presence : Array[WorkspacePresenceSummary]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceProposalPayload {
  proposals : Array[WorkspaceProposalSummary]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceAgentAssistPayload {
  diagnosis : Array[String]
  execute_authority : Bool
  publication_authority : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceGraphDiffSummary {
  changed_graph_fields : Array[String]
  added_node_ids : Array[String]
  removed_node_ids : Array[String]
  modified_node_ids : Array[String]
  added_edge_ids : Array[String]
  removed_edge_ids : Array[String]
  modified_edge_ids : Array[String]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceProposalReviewPayload {
  current_graph_revision : Int32
  stale : Bool
  diff : WorkspaceGraphDiffSummary
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceSearchSummary {
  project_id : String
  target_id : String
  title : String
  detail : String
  score : Int32
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct WorkspaceSearchPayload {
  matches : Array[WorkspaceSearchSummary]
}

///|
struct TimelineDrag {
  clip_id : String
  mode : TimelineDragMode
  origin_client_x : Int32
  preview_delta_ticks : Int32
}

///|
struct AssetFilters {
  search : String
  kind : String
  qc : String
  rights : String
  placement : String
}

///|
struct InspectorDraft {
  transition : String
  transition_seconds : String
  brightness : String
  contrast : String
  saturation : String
  gamma : String
  opacity : String
  scale : String
  position_x : String
  position_y : String
  rotation : String
  mask_shape : String
  mask_x : String
  mask_y : String
  mask_width : String
  mask_height : String
  mask_feather : String
  mask_invert : Bool
  speed_midpoint : String
  overlay_text : String
  overlay_position : String
  overlay_size : String
  overlay_color : String
  overlay_background : String
  track_volume_db : String
  track_pan : String
  track_muted : Bool
  keyframe_channel : String
  keyframe_value : String
  keyframe_interpolation : String
}

///|
struct IntakeDraft {
  selected_blob : @dom.Blob?
  role : String
  file_name : String
  mime_type : String
  size_bytes : String
  sha256 : String
  duration_seconds : String
  owner : String
  basis : String
  territory : String
  channels : String
  rights_ref : String
  source_kind : String
  source_ref : String
  pasted_content : String
}

///|
struct LocalMediaSelection {
  blob : @dom.Blob
  file_name : String
  mime_type : String
  size_bytes : Int32
  sha256 : String
}

///|
struct UtilityConcatInput {
  blob : @dom.Blob
  file_name : String
  mime_type : String
  size_bytes : Int32
  sha256 : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct UtilityConcatJobInput {
  index : Int32
  file_name : String
  mime_type : String
  size_bytes : Int32
  sha256 : String
  uploaded : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct UtilityConcatJob {
  contract : String
  job_id : String
  idempotency_key : String
  state : String
  inputs : Array[UtilityConcatJobInput]
  uploaded_count : Int32
  expected_count : Int32
  output_digest : String
  output_size : Int32
  media_url : String
  error : String
  created_by : String
  created_at : String
  updated_at : String
  publication_authority : Bool
  provider_authority : Bool
}

///|
struct UtilityConcatState {
  files : Array[UtilityConcatInput]
  job_id : String
  phase : String
  completed : Int32
  output_digest : String
  output_size : Int32
  media_url : String
  error : String
}

///|
struct ExportState {
  output_preset : String
  actor : String
  authority_ref : String
  job_id : String
  download_url : String
  promoted : Bool
  handed_off : Bool
  receipt_state : String
  canonical_revision : Int32
  timeline_revision : Int32
  output_digest : String
  render_plan_digest : String
  handoff_record_id : String
  handoff_record_digest : String
  handoff_request_id : String
  handoff_status : String
}

///|
#derive(FromJson)
struct ExportReceiptView {
  digest : String
  plan_digest : String
  output_ref : String?
}

///|
#derive(FromJson)
struct EditorJobResultView {
  export_receipt : ExportReceiptView?
}

///|
/// Accepts both the native direct job response and the legacy data-wrapped
/// transport while keeping the editor state typed.
#derive(FromJson)
struct EditorJobPayload {
  session_id : String?
  job_id : String?
  state : String?
  status : String?
  attempts : Int32?
  max_attempts : Int32?
  output_digest : String?
  media_url : String?
  result : EditorJobResultView?
}

///|
#derive(FromJson)
struct EditorJobResponse {
  data : EditorJobPayload?
  session_id : String?
  job_id : String?
  state : String?
  status : String?
  attempts : Int32?
  max_attempts : Int32?
  output_digest : String?
  media_url : String?
  result : EditorJobResultView?
  error : @api.ApiErrorBody?
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ImmutableRecordView {
  contract : String
  record_type : String
  record_id : String
  payload_digest : String
  envelope_digest : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ImmutablePutView {
  envelope : ImmutableRecordView?
  created : Bool?
  error : @api.ApiErrorBody?
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct MasterPromotionResponse {
  contract : String?
  master_id : String?
  project_id : String?
  job_id : String?
  digest : String?
  size : Int32?
  video_ref : String?
  subtitle_ref : String?
  plan_digest : String?
  actor : String?
  authority_ref : String?
  publication_authority : Bool?
  error : @api.ApiErrorBody?
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct NativeProjectSummary {
  project_id : String
  revision : Int32
  timeline_id : String
  duration_ticks : Int32
  updated_at : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct NativeTakeRecord {
  take_id : String
  project_id : String
  media_ref_id : String
  media_digest : String
  mime_type : String
  role : String
  source_url : String
  thumbnail_url : String
  analysis_url : String
  proxy_state : String
  identity : @api.Identity
  approved : Bool
  already_placed : Bool
  track_id : String
  track_kind : String
  add_clip_template : @api.AddClipTemplate?
}

///|
#derive(FromJson)
struct NativeTickRange {
  start_tick : Int32
  duration_ticks : Int32
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct NativeReviewComment {
  comment_id : String
  range : NativeTickRange
  text : String
  revision_round : Int32
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct NativeEditorOpen {
  project_id : String
  revision : Int32
  snapshot : @api.CanonicalSnapshot
  command_log : Array[@api.CommandRecord]
  media_bindings : Array[Json]
  takes : Array[NativeTakeRecord]
  review_comments : Array[NativeReviewComment]
  production_source : @api.ProductionSource?
  master_promotion : @api.MasterPromotion?
  publication_authority : Bool
  provider_authority : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct NativeWaveform {
  state : String
  peaks : Array[Int32]
  digest : String?
}

///|
#derive(FromJson)
struct NativeMediaAnalysis {
  contract : String
  state : String
  source_digest : String
  analysis_digest : String?
  thumbnail_url : String?
  duration_seconds : Double?
  thumbnail : Json
  waveform : NativeWaveform
  video : Json
  audio : Json
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct NativePreparedIntake {
  intake_id : String
  upload_url : String
  status : String
}

///|
struct Model {
  bootstrapped : Bool
  catalog_state : ProjectCatalogState
  catalog_generation : Int32
  catalog_auto_open : Bool
  loading : Bool
  busy : Bool
  projects : Array[@api.ProjectSummary]
  project_id : String
  selected_project_id : String?
  project_drafts : Map[String, EditorProjectDraft]
  workspace_lens : WorkspaceLens
  selected_workspace_recipe : WorkspaceRecipe
  selected_workspace_node : String
  selected_workspace_node_ids : Array[String]
  selected_workspace_edge : String
  workspace_catalog : Array[WorkspaceDefinitionSummary]
  workspace_capsules : Array[WorkspaceCapsuleSummary]
  workspace_graph : WorkspaceGraphSummary?
  workspace_graph_undo : Array[WorkspaceGraphSummary]
  workspace_graph_redo : Array[WorkspaceGraphSummary]
  workspace_clipboard_nodes : Array[WorkspaceGraphNodeSummary]
  workspace_clipboard_edges : Array[WorkspaceGraphEdgeSummary]
  workspace_graph_dirty : Bool
  workspace_graph_saving : Bool
  workspace_node_palette_search : String
  workspace_parameter_key : String
  workspace_parameter_value : String
  workspace_parameter_type : String
  workspace_connect_port : String
  workspace_canvas_drag : WorkspaceCanvasDrag?
  workspace_canvas_zoom : Double
  workspace_assets : Array[WorkspaceAssetEntrySummary]
  selected_workspace_asset_ids : Array[String]
  workspace_asset_total : Int32
  workspace_asset_offset : Int32
  workspace_asset_limit : Int32
  workspace_asset_has_more : Bool
  workspace_asset_query : String
  workspace_asset_kind : String
  workspace_asset_tag : String
  workspace_asset_comparison : String
  workspace_dragged_asset : String
  workspace_connect_from : String
  workspace_app_view : Bool
  workspace_search : String
  workspace_search_results : Array[WorkspaceSearchSummary]
  workspace_comment : String
  workspace_public_input : String
  workspace_activity : Array[String]
  workspace_comments : Array[WorkspaceCommentSummary]
  workspace_presence : Array[WorkspacePresenceSummary]
  workspace_run_id : String
  workspace_run_state : String
  workspace_run_nodes : Array[WorkspaceNodeRunSummary]
  workspace_run_blockers : Array[WorkspaceRunBlockerSummary]
  workspace_run_history : Array[WorkspaceRunPayload]
  workspace_run_last_event_id : String
  workspace_proposals : Array[WorkspaceProposalSummary]
  workspace_proposal_review : WorkspaceProposalReviewPayload?
  workspace_agent_instruction : String
  workspace_agent_diagnosis : Array[String]
  workspace_share_url : String
  workspace_share_id : String
  workspace_actor_id : String
  workspace_actor_name : String
  production_project_id : String
  workspace : @api.WorkspaceSnapshot?
  selected_take_id : String
  selected_clip_ids : Array[String]
  selected_transition_id : String
  playhead_ticks : Int32
  last_animation_ms : Double?
  monitor_mode : MonitorMode
  program_surface : ProgramSurface
  playing : Bool
  playback_speed : String
  player_file_url : String
  player_file_name : String
  room : CutRoom
  watch : Watch
  previous_source : PreviousSource?
  story : Story
  player_captions : PlayerCaptions
  preview_height : Int32
  output_height : Int32
  local_caption_live : Bool
  local_caption_translate : Bool
  local_caption_key : String
  local_caption_pending : String
  local_caption_text : String
  local_caption_error : String
  solo_track_id : String
  muted : Bool
  volume : String
  loop_enabled : Bool
  loop_in : Int32
  loop_out : Int32?
  zoom : Double
  ripple : Bool
  slide_offset_frames : String
  snap : Bool
  blade : Bool
  multi_select : Bool
  timeline_drag : TimelineDrag?
  timeline_scroll_x : Int32
  viewport_width : Int32
  filters : AssetFilters
  inspector : InspectorDraft
  intake : IntakeDraft
  utility_concat : UtilityConcatState
  pending_intake_id : String
  review_comment : String
  analysis : @api.MediaAnalysis?
  preview_job : EditorJobPayload?
  preview_job_id : String
  preview_generation : Int32
  open_generation : Int32
  export_state : ExportState
  export_generation : Int32
  request_sequence : Int32
  undo_stack : Array[String]
  redo_stack : Array[String]
  status : String
  error : String
  conflict : String
  retry : PendingAction?
}

///|
enum PendingAction {
  RetryCatalog
  RetryOpen(String)
  RetryCommand(String, Json)
  RetryComment(String)
  RetryPreview
}

///|
// Whitebox catalog transitions inspect this private state directly.
#warnings("-unused_value")
#derive(Debug, Eq)
priv enum ProjectCatalogState {
  CatalogIdle
  CatalogLoading
  CatalogReady
  CatalogEmpty
  CatalogFailed
}

///|
fn initial_inspector() -> InspectorDraft {
  {
    transition: "cross-dissolve",
    transition_seconds: "0.5",
    brightness: "0",
    contrast: "1",
    saturation: "1",
    gamma: "1",
    opacity: "1",
    scale: "1",
    position_x: "0",
    position_y: "0",
    rotation: "0",
    mask_shape: "rectangle",
    mask_x: "0.1",
    mask_y: "0.1",
    mask_width: "0.8",
    mask_height: "0.8",
    mask_feather: "0.05",
    mask_invert: false,
    speed_midpoint: "50",
    overlay_text: "",
    overlay_position: "bottom",
    overlay_size: "48",
    overlay_color: "#ffffff",
    overlay_background: "#000000",
    track_volume_db: "0",
    track_pan: "0",
    track_muted: false,
    keyframe_channel: "opacity",
    keyframe_value: "1",
    keyframe_interpolation: "linear",
  }
}

///|
fn initial_model() -> Model {
  {
    bootstrapped: false,
    catalog_state: CatalogIdle,
    catalog_generation: 0,
    catalog_auto_open: false,
    loading: false,
    busy: false,
    projects: [],
    project_id: "project-mc3a",
    selected_project_id: None,
    project_drafts: {},
    workspace_lens: EditorLens,
    selected_workspace_recipe: CombineVideosRecipe,
    selected_workspace_node: "concat",
    selected_workspace_node_ids: ["concat"],
    selected_workspace_edge: "",
    workspace_catalog: [],
    workspace_capsules: [],
    workspace_graph: None,
    workspace_graph_undo: [],
    workspace_graph_redo: [],
    workspace_clipboard_nodes: [],
    workspace_clipboard_edges: [],
    workspace_graph_dirty: false,
    workspace_graph_saving: false,
    workspace_node_palette_search: "",
    workspace_parameter_key: "",
    workspace_parameter_value: "",
    workspace_parameter_type: "string",
    workspace_connect_port: "",
    workspace_canvas_drag: None,
    workspace_canvas_zoom: 1.0,
    workspace_assets: [],
    selected_workspace_asset_ids: [],
    workspace_asset_total: 0,
    workspace_asset_offset: 0,
    workspace_asset_limit: 20,
    workspace_asset_has_more: false,
    workspace_asset_query: "",
    workspace_asset_kind: "",
    workspace_asset_tag: "",
    workspace_asset_comparison: "",
    workspace_dragged_asset: "",
    workspace_connect_from: "",
    workspace_app_view: false,
    workspace_search: "",
    workspace_search_results: [],
    workspace_comment: "",
    workspace_public_input: "",
    workspace_activity: ["Workspace opened · graph revision 1"],
    workspace_comments: [],
    workspace_presence: [],
    workspace_run_id: "",
    workspace_run_state: "idle",
    workspace_run_nodes: [],
    workspace_run_blockers: [],
    workspace_run_history: [],
    workspace_run_last_event_id: "",
    workspace_proposals: [],
    workspace_proposal_review: None,
    workspace_agent_instruction: "",
    workspace_agent_diagnosis: [],
    workspace_share_url: "",
    workspace_share_id: "",
    workspace_actor_id: "local-operator",
    workspace_actor_name: "Local operator",
    production_project_id: "",
    workspace: None,
    selected_take_id: "",
    selected_clip_ids: [],
    selected_transition_id: "",
    playhead_ticks: 0,
    last_animation_ms: None,
    monitor_mode: ProgramMonitor,
    program_surface: InteractiveProxy,
    playing: false,
    playback_speed: "1",
    player_file_url: "",
    player_file_name: "",
    room: CutRoom::new(),
    watch: Watch::new(),
    previous_source: None,
    story: Story::new(),
    player_captions: PlayerCaptions::new(),
    preview_height: 540,
    output_height: 1080,
    local_caption_live: false,
    local_caption_translate: false,
    local_caption_key: "",
    local_caption_pending: "",
    local_caption_text: "",
    local_caption_error: "",
    solo_track_id: "",
    muted: false,
    volume: "1",
    loop_enabled: false,
    loop_in: 0,
    loop_out: None,
    zoom: 1.0,
    ripple: true,
    slide_offset_frames: "1",
    snap: true,
    blade: false,
    multi_select: false,
    timeline_drag: None,
    timeline_scroll_x: 0,
    viewport_width: 1280,
    filters: {
      search: "",
      kind: "all",
      qc: "all",
      rights: "all",
      placement: "all",
    },
    inspector: initial_inspector(),
    intake: {
      selected_blob: None,
      role: "voice",
      file_name: "",
      mime_type: "audio/wav",
      size_bytes: "0",
      sha256: "",
      duration_seconds: "5",
      owner: "Mooncast operator",
      basis: "commissioned and cleared",
      territory: "worldwide",
      channels: "master, social cuts",
      rights_ref: "",
      source_kind: "local_upload",
      source_ref: "",
      pasted_content: "",
    },
    utility_concat: {
      files: [],
      job_id: "",
      phase: "idle",
      completed: 0,
      output_digest: "",
      output_size: 0,
      media_url: "",
      error: "",
    },
    pending_intake_id: "",
    review_comment: "",
    analysis: None,
    preview_job: None,
    preview_job_id: "",
    preview_generation: 0,
    open_generation: 0,
    export_state: {
      output_preset: "horizontal-1080p",
      actor: "creative-director",
      authority_ref: "",
      job_id: "",
      download_url: "",
      promoted: false,
      handed_off: false,
      receipt_state: "idle",
      canonical_revision: 0,
      timeline_revision: 0,
      output_digest: "",
      render_plan_digest: "",
      handoff_record_id: "",
      handoff_record_digest: "",
      handoff_request_id: "",
      handoff_status: "not-prepared",
    },
    export_generation: 0,
    request_sequence: 0,
    undo_stack: [],
    redo_stack: [],
    status: "Preparing editor authority…",
    error: "",
    conflict: "",
    retry: None,
  }
}

///|
fn timeline(model : Model) -> @api.Timeline? {
  match model.workspace {
    None => None
    Some(workspace) =>
      match workspace.snapshot {
        Some(snapshot) => Some(snapshot.timeline)
        None => workspace.timeline
      }
  }
}

///|
fn takes(model : Model) -> Array[@api.TakeVariant] {
  model.workspace.bind(workspace => workspace.take_variants).unwrap_or([])
}

///|
fn tracks(model : Model) -> Array[@api.Track] {
  timeline(model).map(value => value.tracks).unwrap_or([])
}

///|
fn clips(model : Model) -> Array[@api.Clip] {
  flatten_tracks(tracks(model))
}

///|
fn selected_take(model : Model) -> @api.TakeVariant? {
  takes(model).iter().find_first(take => take.take_id == model.selected_take_id)
}

///|
fn selected_clip(model : Model) -> @api.Clip? {
  guard model.selected_clip_ids.length() > 0 else { None }
  let selected = model.selected_clip_ids[0]
  clips(model).iter().find_first(clip => clip.clip_id == selected)
}

///|
fn track_for_clip(model : Model, clip_id : String) -> @api.Track? {
  tracks(model)
  .iter()
  .find_first(track => track.clips.any(clip => clip.clip_id == clip_id))
}

///|
fn duration_ticks(model : Model) -> Int32 {
  clips(model).fold(init=0, (maximum, clip) => {
    Int32::max(maximum, clip.start_tick + clip.duration_ticks)
  })
}

///|
fn ticks_per_second(model : Model) -> Int32 {
  timeline(model).map(value => value.timebase.ticks_per_second).unwrap_or(1000)
}

///|
fn frame_ticks(model : Model) -> Int32 {
  Int32::max(1, ticks_per_second(model) / 24)
}

///|
fn selected_revision(model : Model) -> Int32 {
  model.workspace.map(value => value.revision).unwrap_or(0)
}

///|
fn fresh_key(model : Model, prefix : String) -> String {
  "rabbita-\{prefix}-\{model.request_sequence + 1}"
}
