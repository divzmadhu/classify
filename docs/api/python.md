# Python API

`classify(text, categories) -> Optional[str]`

Pass a string and a list of categories. Each category can be a name or a [description with an ID](../API.md#choose-categories). The function returns the selected name or ID, or `None` if there’s no match.

An invalid classification request raises `ValueError`. A failure while classifying raises `RuntimeError`. Python releases its Classify process when your program exits. To release it sooner, call `nativelang_classify.close()`.

## Category descriptions and scores

`classify_detailed(text, categories, *, min_score=None)` returns a `Classification`. Pass `min_score` to set the lowest score your app will accept.

Use `result.category` for the decision and `result.score` for the winning score. When `result.status` is `unknown`, there is no winner. You can still read every category’s score from `result.probabilities[id]` and the score for “none of these” from `result.unknown_probability`. See the delivery example in [Python](../API.md#example-python).

[Install and try the Python example](../../examples/python/) · [Upgrade the package](../upgrade.md#upgrade-py)
