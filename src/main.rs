use std::println;

use axum::{
    extract::State,
    routing::get,
    Router,
};
use sqlx::{
    postgres::PgPoolOptions,
    PgPool,
};
use tokio::net::TcpListener;

#[derive(Clone)]
struct AppState {
    db: PgPool,
}
#[tokio::main]
async  fn main() -> Result<(), Box<dyn std::error::Error>> {
    dotenvy::dotenv().ok();

    let database_url= std::env::var("DATABASE_URL")?;

    let db=PgPoolOptions::new()
        .max_connections(10)
        .connect(&database_url)
        .await?;

    let state= AppState{db};
    let app=Router::new()
        .route("/health",get(health))
        .with_state(state);

    let listener= TcpListener::bind("127.0.0.1:3000").await?;

    println!("Server running on http://127.0.0.1:3000");

    axum::serve(listener, app).await?;

    Ok(())

}
async fn health(State(_state): State<AppState>) -> &'static str {
    "Server is healthy!"
}

