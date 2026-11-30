<h1 id="classify-by-nativelang">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark-mode.png">
    <img src="assets/logo-light-mode.png" width="201" height="76" alt="Classify by NativeLang">
  </picture>
</h1>

Classify helps your code understand text by sorting it into categories you define. It’s free and runs on your computer, so your text stays there.

<a id="examples"></a>
<a id="try-it-in-your-language"></a>

## Try Classify in Python

```sh
pip install nativelang-classify
```

```python
from nativelang_classify import classify

categories = ["positive", "negative", "neutral"]
print(classify("This is a terrible movie", categories))
# prints "negative"
```

[Python](https://nativelang.ai/docs/?lang=py) · [JavaScript](https://nativelang.ai/docs/?lang=js) · [TypeScript](https://nativelang.ai/docs/?lang=ts) · [Java](https://nativelang.ai/docs/?lang=java) · [C#](https://nativelang.ai/docs/?lang=cs) · [Go](https://nativelang.ai/docs/?lang=go) · [Rust](https://nativelang.ai/docs/?lang=rs) · [C](https://nativelang.ai/docs/?lang=c)

<a id="use-classify-in-your-app"></a>

## Developer guides

- [Define your categories](docs/API.md) with examples, read the score for each category, and set a minimum score for a match.
- On your first call, the package downloads the 1.5B Q8_0 model (Compact). You can [try the 4B Q4_K_M model (Standard)](docs/service.md#try-the-larger-model) with the same code.
- Loading a model can take several seconds each time your script starts. [Keep the model in memory between runs](docs/service.md#keep-the-model-ready-between-runs) for faster startup.
- [Compare request latency](docs/performance/README.md) by processor, operating system and language.
- [Check the requirements for your operating system, processor, and language](docs/platforms.md).
