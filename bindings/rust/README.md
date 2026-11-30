# Classify a review in Rust

Add Classify to your Cargo project.

```sh
cargo add nativelang-classify
```

```rust
use classify::classify;

fn main() -> std::io::Result<()> {
    let categories = ["positive", "negative", "neutral"];
    let label = classify("This is a terrible movie", &categories)?;
    // returns "negative"
    if let Some(label) = label {
        println!("{label}");
    }
    Ok(())
}
```

[Give each category two example reviews and read its score in Rust](https://github.com/nativelang/classify/blob/main/examples/rust/src/main.rs)

If your script runs often, [keep the model ready between runs](https://github.com/nativelang/classify/blob/main/docs/service.md#keep-the-model-ready-between-runs).
