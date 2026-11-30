# C# API

`Classifier.Classify(string text, params string[] categories)`

Pass the text followed by the category names. The method returns the selected name, or `null` if there’s no match. Reuse the same `Classifier` for multiple calls. Declare it with `using` to release it when you’re done. An error reported by Classify throws `IOException`.

## Category descriptions and scores

`model.ClassifyDetailed(text, categories, minScore)` accepts an `IReadOnlyList<Category>`. Construct each category with its ID, description and sample strings. Omit the minimum score to use the model’s default.

Use `Category` for the decision and `Score` for the winning score. When `Status` is `unknown`, there is no winner. You can still read every category’s score from `Probabilities[id]` and the score for “none of these” from `UnknownProbability`. See the delivery example in [C#](../API.md#example-csharp).

[Install and try the C# example](../../examples/csharp/) · [Upgrade the package](../upgrade.md#upgrade-cs)
