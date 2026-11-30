# JavaScript and TypeScript API

`await classify(text, categories)`

Pass a string and an array of categories. Each category can be a name or a [description with an ID](../API.md#choose-categories). The promise resolves to the selected name or ID, or `null` if there’s no match.

If classification fails, the promise rejects. For errors reported by Classify, `error.code` identifies the problem and `error.message` explains it.

## Category descriptions and scores

`await classifyDetailed(text, categories, {minScore})` returns a `Classification`. Omit the settings argument to use the default minimum score.

Use `category` for the decision and `score` for the winning score. When `status` is `unknown`, there is no winner. You can still read every category’s score from `probabilities[id]` and the score for “none of these” from `unknownProbability`. See the delivery example in [JavaScript](../API.md#example-javascript) or [TypeScript](../API.md#example-typescript).

[Install and try the Node.js example](../../examples/node/) · [Upgrade the package](../upgrade.md#upgrade-js)
