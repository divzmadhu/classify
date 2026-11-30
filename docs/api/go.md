# Go API

`classify.Classify(text string, categories []string) (*string, error)`

Pass the text and a slice of category names. Check the error first. If it is nil, the returned pointer holds the selected name, or is nil when there’s no match.

## Category descriptions and scores

`classify.ClassifyDetailed(text, categories, minScore)` accepts a `[]classify.Category` with `ID`, `Description` and `Examples`. Pass a pointer to a threshold, or `nil` for the default.

Check the error first. On success, `Category` and `Score` are pointers, both nil when no category fits. Use `Category` for the decision and `Score` for the winning score. When `Status` is `unknown`, there is no winner. You can still read every category’s score from `Probabilities[id]` and the score for “none of these” from `UnknownProbability`. See the delivery example in [Go](../API.md#example-go).

[Install and try the Go example](../../examples/go/) · [Upgrade the package](../upgrade.md#upgrade-go)
