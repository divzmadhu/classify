# Rust API

`classify(text: &str, categories: &[&str]) -> std::io::Result<Option<String>>`

Pass the text and a slice of category names. A match returns `Ok(Some(name))`. If no category fits, the call succeeds with `Ok(None)`. A failure returns `Err`.

## Category descriptions and scores

`classify_detailed(text, &categories, min_score)` accepts a slice of `Category` with `id`, `description` and `examples`. Pass `Some(threshold)` or `None` for the default.

On success, the function returns `Ok(Classification)`. Its `category` and `score` fields are optional. Use `category` for the decision and `score` for the winning score. When `status` is `unknown`, there is no winner. You can still read every category’s score from `probabilities` and the score for “none of these” from `unknown_probability`. See the delivery example in [Rust](../API.md#example-rust).

[Install and try the Rust example](../../examples/rust/) · [Upgrade the package](../upgrade.md#upgrade-rs)
