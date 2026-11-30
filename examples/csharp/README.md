# Classify a review in C#

Add Classify to your .NET project.

```sh
dotnet add package NativeLang.Classify
```

```csharp
using System;
using NativeLang.Classify;

using var model = new Classifier();
string? category = model.Classify(
    "This is a terrible movie", "positive", "negative", "neutral");
// returns "negative"
Console.WriteLine(category);
```

[Give each category two example reviews and read its score](Program.cs)

If your script runs often, [keep the model ready between runs](../../docs/service.md#keep-the-model-ready-between-runs).
