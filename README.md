<h1 id="classify-by-nativelang">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark-mode.png">
    <img src="assets/logo-light-mode.png" width="201" height="76" alt="Classify by NativeLang">
  </picture>
</h1>

Classify helps your code understand text by sorting it into categories you define. It’s free and runs on your computer, so your text stays there.

```python
from nativelang_classify import classify

categories = ["positive", "negative", "neutral"]
classify("This is a terrible movie", categories)
# returns "negative"
```

On your first call, Classify downloads a small language model called **Compact**. The package sets it up for you and uses your categories to ask the model for a match. You can try a larger language model called **Standard** with the same code. [How to switch models](docs/service.md#try-the-larger-model).

<a id="examples"></a>

## Try it in your language

[Python](examples/python/) · [JavaScript / TypeScript](examples/node/) · [Java](examples/java/) · [C](examples/c/) · [C#](examples/csharp/) · [Go](examples/go/) · [Rust](examples/rust/)

[Check supported platforms](docs/platforms.md).

## Use Classify in your app

- Guide Classify with examples, compare scores across categories, and set a minimum score for a match. [Explore the API](docs/API.md).
- Loading a model can take several seconds each time your script starts. [Keep the model in memory for the next run](docs/service.md#keep-the-model-ready-between-runs).
