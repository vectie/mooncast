///|
/// Mooncast's client-facing Rabbita surface. It is mounted independently from
/// the production studio and editor, and receives only the client-safe portal
/// projection exposed by the pack server.
priv struct AppModel(Model)

///|
impl Eq for AppModel with fn equal(_, _) {
  false
}

///|
fn main {
  let url = Some(@url.parse(@dom.window().current_url())) catch { _ => None }
  let model = initial_model(url)
  @rabbita.new(() => {
    let (state, emit) = @rabbita.create_state_with_init(
      init=emit => {
        (
          AppModel(model),
          if token_from_url(model.url) == "" {
            @rabbita.none
          } else {
            emit(Reload)
          },
        )
      },
      update=(state, message, emit) => {
        let (command, next) = update(emit, message, state.0)
        (AppModel(next), command)
      },
      subscriptions=(state, emit) => subscriptions(emit, state.0),
    )
    state.map(state => view(emit, state.0))
  }).mount("app")
}
