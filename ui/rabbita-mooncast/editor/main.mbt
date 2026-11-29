///|
priv struct AppModel(Model)

///|
impl Eq for AppModel with fn equal(_, _) {
  false
}

///|
fn main {
  let base = initial_model()
  let model = if standalone_player_route() {
    { ..base, workspace_lens: PlayerLens, }
  } else {
    base
  }
  @rabbita.new(() => {
    let (state, emit) = @rabbita.create_state_with_init(
      init=emit => (AppModel(model), emit(Bootstrap)),
      update=(state, message, emit) => {
        let (command, next) = update(emit, message, state.0)
        (AppModel(next), command)
      },
      subscriptions=(state, emit) => editor_subscriptions(emit, state.0),
    )
    state.map(state => view(emit, state.0))
  }).mount("app")
}
