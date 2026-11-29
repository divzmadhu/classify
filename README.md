<h1 id="classify-by-nativelang">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark-mode.png">
    <img src="assets/logo-light-mode.png" width="201" height="76" alt="Classify by NativeLang">
  </picture>
</h1>

Classify helps your code understand text by sorting it into categories you define. It’s free and runs on your computer, so your text stays there.

<a id="examples"></a>

## Try it in your language

<details name="quickstart" open>
<summary>Python</summary>

```sh
pip install nativelang-classify
```

```python
from nativelang_classify import classify

categories = ["positive", "negative", "neutral"]
print(classify("This is a terrible movie", categories))
# prints "negative"
```

[More examples](examples/python/) · [API reference](docs/api/python.md)

</details>

<details name="quickstart">
<summary>JavaScript</summary>

```sh
npm install @nativelang/classify
```

```javascript
import { classify } from "@nativelang/classify";

const categories = ["positive", "negative", "neutral"];
console.log(await classify("This is a terrible movie", categories));
// prints "negative"
```

[More examples](examples/node/#javascript) · [API reference](docs/api/node.md)

</details>

<details name="quickstart">
<summary>TypeScript</summary>

```sh
npm install @nativelang/classify
```

```typescript
import { classify } from "@nativelang/classify";

const categories: string[] = ["positive", "negative", "neutral"];
console.log(await classify("This is a terrible movie", categories));
// prints "negative"
```

[More examples](examples/node/#typescript) · [API reference](docs/api/node.md)

</details>

<details name="quickstart">
<summary>Java</summary>

Add the dependency to your Maven `pom.xml`.

```xml
<dependency>
  <groupId>io.github.nativelang</groupId>
  <artifactId>classify</artifactId>
  <version>0.5.1</version>
</dependency>
```

```java
import io.nativelang.classify.Classifier;

public class Sentiment {
    public static void main(String[] args) throws Exception {
        try (var model = new Classifier()) {
            String category = model.classify(
                "This is a terrible movie", "positive", "negative", "neutral");
            // returns "negative"
            System.out.println(category);
        }
    }
}
```

[More examples](examples/java/) · [API reference](docs/api/java.md)

</details>

<details name="quickstart">
<summary>C#</summary>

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

[More examples](examples/csharp/) · [API reference](docs/api/csharp.md)

</details>

<details name="quickstart">
<summary>Go</summary>

```sh
go get github.com/nativelang/classify/bindings/go
```

```go
package main

import (
	"fmt"
	"log"

	"github.com/nativelang/classify/bindings/go"
)

func main() {
	categories := []string{"positive", "negative", "neutral"}
	label, err := classify.Classify("This is a terrible movie", categories)
	// returns "negative"
	if err != nil {
		log.Fatal(err)
	}
	if label != nil {
		fmt.Println(*label)
	}
}
```

[More examples](examples/go/) · [API reference](docs/api/go.md)

</details>

<details name="quickstart">
<summary>Rust</summary>

```sh
cargo add nativelang-classify
```

```rust
use classify::classify;

fn main() -> std::io::Result<()> {
    let categories = ["positive", "negative", "neutral"];
    let label = classify("This is a terrible movie", &categories)?;
    // returns "negative"
    if let Some(label) = label {
        println!("{label}");
    }
    Ok(())
}
```

[More examples](examples/rust/) · [API reference](docs/api/rust.md)

</details>

<details name="quickstart">
<summary>C</summary>

[Download the C SDK and model for your computer](examples/c/BUILD.md). Pass the path to the extracted `profile.json` when running the program.

```c
#include <stdio.h>
#include "classify.h"

int main(int argc, char **argv) {
    if (argc != 2) {
        fprintf(stderr, "Usage: %s PATH/TO/profile.json\n", argv[0]);
        return 1;
    }
    char *error = NULL;
    classify_handle *model = classify_open(argv[1], &error);
    if (!model) {
        fprintf(stderr, "%s\n", error ? error : "Could not open model");
        classify_free(error);
        return 1;
    }
    const char *categories[] = {"positive", "negative", "neutral"};
    const char *label = classify_label(model, "This is a terrible movie", categories, 3, &error);
    // returns "negative"
    int failed = error != NULL;
    if (failed) fprintf(stderr, "%s\n", error);
    else puts(label ? label : "no match");
    classify_free(error);
    classify_close(model);
    return failed;
}
```

[More examples](examples/c/) · [API reference](docs/api/c.md)

</details>

On your first call, the language package downloads a small language model called **Compact**. The package sets it up for you and uses your categories to ask the model for a match. You can try a larger language model called **Standard** with the same code. [How to switch models](docs/service.md#try-the-larger-model).

[Check supported platforms](docs/platforms.md).

## Use Classify in your app

- Guide Classify with examples, compare scores across categories, and set a minimum score for a match. [Explore the API](docs/API.md).
- Loading a model can take several seconds each time your script starts. [Keep the model in memory for the next run](docs/service.md#keep-the-model-ready-between-runs).
