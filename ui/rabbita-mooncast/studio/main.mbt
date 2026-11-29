///|
priv struct AppModel(Model)

///|
impl Eq for AppModel with fn equal(_, _) {
  false
}

///|
fn main {
  @rabbita.new(() => {
    let (model, emit) = @rabbita.create_state_with_init(
      init=emit => (AppModel(initial_model()), emit(Bootstrap)),
      update=(model, message, emit) => {
        let (command, next) = update(emit, message, model.0)
        (AppModel(next), command)
      },
      subscriptions=(model, emit) => {
        @sub.batch([
          cut_player_subscriptions(emit, model.0),
          delivery_player_subscriptions(emit, model.0),
        ])
      },
    )
    model.map(model => render_app(emit, model.0))
  }).mount("app")
}
