<h1 id="classify-by-nativelang">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark-mode.png">
    <img src="assets/logo-light-mode.png" width="201" height="76" alt="Classify by NativeLang">
  </picture>
</h1>

Classify lets your app act on what someone wrote. Give it a string and the categories you care about, such as positive, negative and neutral. It returns the category that fits. Classify is free and runs on your computer, so your text stays there.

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

- [Show Classify what belongs in each category](docs/API.md#choose-categories) with a few examples. You can also read each category’s score and decide when your app should accept a match.
- The first call downloads Compact, the small language model that reads your text. To see how a larger model handles your categories, [try Standard](docs/service.md#try-the-larger-model) with the same code.
- If your script runs often, [keep the model in memory between runs](docs/service.md#keep-the-model-ready-between-runs) to save several seconds on startup.
- [Check whether Classify runs on your computer](docs/platforms.md) or [see how long a request takes](docs/performance/README.md).
