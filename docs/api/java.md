# Java API

`Classifier.classify(String text, String... categories)`

Pass the text followed by the category names. The method returns the selected name, or `null` if there’s no match. Reuse the same `Classifier` for multiple calls. A try-with-resources block closes it when you’re done. A classification failure throws `IOException`.

## Category descriptions and scores

`model.classifyDetailed(text, categories, minScore)` accepts a `List<Classifier.Category>`. Construct a category with its ID, description and a list of sample strings. Omit the threshold argument to use the model default.

The result record exposes the scores by category ID. Use `category()` for the decision and `score()` for the winning score. When `status()` is `unknown`, there is no winner. You can still read every category’s score from `probabilities().get(id)` and the score for “none of these” from `unknownProbability()`. See the delivery example in [Java](../API.md#example-java).

[Install and try the Java example](../../examples/java/) · [Upgrade the package](../upgrade.md#upgrade-java)
