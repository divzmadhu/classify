# Classify API

Each call answers one question about a string. Pass the text and 1–16 possible answers, called **categories**. The categories express the question. Suppose someone writes, “I was charged twice for my order.” The choices `billing`, `delivery`, and `technical support` ask where to route the message. The choices `complaint`, `compliment`, and `question` ask what kind of message it is.

The simple call returns the matching category, or an empty result if none fits. Use the detailed call to see how each answer scored or to set the minimum score your app will accept.

## Choose categories

Start with names that explain themselves, such as `positive`, `negative` and `neutral`. A name alone can be ambiguous when two categories use similar language. For example, “my package isn’t here” could mean a shipment is late, or it could mean the carrier marked it delivered and the doorstep is empty. A support team would investigate those cases differently.

Use a **description** to tell Classify where to draw that distinction. Use **examples** to show what a customer might actually say on either side of it. Give each category a stable **ID** so your app can route the result even if you change the wording later.

The example classifies “Tracking says delivered this morning, but my doorstep is empty.” and shows how to read a score for each category.

<details name="delivery-example" open>
<summary>Python</summary>

<a id="example-python"></a>

```python
from nativelang_classify import classify_detailed

categories = [
    {
        "id": "late",
        "description": "The parcel has not arrived by its promised delivery date.",
        "examples": [
            "Delivery was due on Friday. I am still waiting.",
            "The promised date passed and tracking still says in transit.",
        ],
    },
    {
        "id": "marked_delivered",
        "description": "Tracking says the parcel was delivered, but the customer cannot find it.",
        "examples": [
            "The tracking page says delivered. There is nothing at my door.",
            "I got a delivery confirmation, but the parcel is missing.",
        ],
    },
]
text = "Tracking says delivered this morning, but my doorstep is empty."
result = classify_detailed(text, categories, min_score=0.5)

print(result.category or "no match")
# prints "marked_delivered"
for name, score in result.probabilities.items():
    print(name, score)
print("no match", result.unknown_probability)
```

[Python API](api/python.md)

</details>

<details name="delivery-example">
<summary>JavaScript</summary>

<a id="example-javascript"></a>

```javascript
import { classifyDetailed } from "@nativelang/classify";

const categories = [
  {
    id: "late",
    description: "The parcel has not arrived by its promised delivery date.",
    examples: [
      "Delivery was due on Friday. I am still waiting.",
      "The promised date passed and tracking still says in transit.",
    ],
  },
  {
    id: "marked_delivered",
    description: "Tracking says the parcel was delivered, but the customer cannot find it.",
    examples: [
      "The tracking page says delivered. There is nothing at my door.",
      "I got a delivery confirmation, but the parcel is missing.",
    ],
  },
];
const text = "Tracking says delivered this morning, but my doorstep is empty.";
const result = await classifyDetailed(text, categories, { minScore: 0.5 });

console.log(result.category ?? "no match");
// prints "marked_delivered"
for (const [id, score] of Object.entries(result.probabilities)) {
  console.log(id, score);
}
console.log("no match", result.unknownProbability);
```

[JavaScript API](api/node.md)

</details>

<details name="delivery-example">
<summary>TypeScript</summary>

<a id="example-typescript"></a>

```typescript
import { classifyDetailed } from "@nativelang/classify";
import type { Category } from "@nativelang/classify";

const categories: Category[] = [
  {
    id: "late",
    description: "The parcel has not arrived by its promised delivery date.",
    examples: [
      "Delivery was due on Friday. I am still waiting.",
      "The promised date passed and tracking still says in transit.",
    ],
  },
  {
    id: "marked_delivered",
    description: "Tracking says the parcel was delivered, but the customer cannot find it.",
    examples: [
      "The tracking page says delivered. There is nothing at my door.",
      "I got a delivery confirmation, but the parcel is missing.",
    ],
  },
];
const text = "Tracking says delivered this morning, but my doorstep is empty.";
const result = await classifyDetailed(text, categories, { minScore: 0.5 });

console.log(result.category ?? "no match");
// prints "marked_delivered"
for (const [id, score] of Object.entries(result.probabilities)) {
  console.log(id, score);
}
console.log("no match", result.unknownProbability);
```

[TypeScript API](api/node.md)

</details>

<details name="delivery-example">
<summary>Java</summary>

<a id="example-java"></a>

```java
import io.nativelang.classify.Classifier;
import io.nativelang.classify.Classifier.Category;
import java.util.List;

public class Delivery {
    public static void main(String[] args) throws Exception {
        var categories = List.of(
            new Category("late", "The parcel has not arrived by its promised delivery date.",
                List.of("Delivery was due on Friday. I am still waiting.",
                    "The promised date passed and tracking still says in transit.")),
            new Category("marked_delivered", "Tracking says the parcel was delivered, but the customer cannot find it.",
                List.of("The tracking page says delivered. There is nothing at my door.",
                    "I got a delivery confirmation, but the parcel is missing."))
        );
        String text = "Tracking says delivered this morning, but my doorstep is empty.";
        try (var model = new Classifier()) {
            var result = model.classifyDetailed(text, categories, 0.5);
            System.out.println(result.category() == null ? "no match" : result.category());
            // prints "marked_delivered"
            result.probabilities().forEach((id, score) -> System.out.println(id + " " + score));
            System.out.println("no match " + result.unknownProbability());
        }
    }
}
```

[Java API](api/java.md)

</details>

<details name="delivery-example">
<summary>C#</summary>

<a id="example-csharp"></a>

```csharp
using System;
using NativeLang.Classify;

Category[] categories = [
    new("late", "The parcel has not arrived by its promised delivery date.",
        "Delivery was due on Friday. I am still waiting.",
        "The promised date passed and tracking still says in transit."),
    new("marked_delivered", "Tracking says the parcel was delivered, but the customer cannot find it.",
        "The tracking page says delivered. There is nothing at my door.",
        "I got a delivery confirmation, but the parcel is missing."),
];
string text = "Tracking says delivered this morning, but my doorstep is empty.";
using var model = new Classifier();
var result = model.ClassifyDetailed(text, categories, minScore: 0.5);

Console.WriteLine(result.Category ?? "no match");
// prints "marked_delivered"
foreach (var (id, score) in result.Probabilities)
    Console.WriteLine($"{id} {score}");
Console.WriteLine($"no match {result.UnknownProbability}");
```

[C# API](api/csharp.md)

</details>

<details name="delivery-example">
<summary>Go</summary>

<a id="example-go"></a>

```go
package main

import (
	"fmt"
	"log"

	"github.com/nativelang/classify/bindings/go"
)

func main() {
	categories := []classify.Category{
		{ID: "late", Description: "The parcel has not arrived by its promised delivery date.",
			Examples: []string{"Delivery was due on Friday. I am still waiting.",
				"The promised date passed and tracking still says in transit."}},
		{ID: "marked_delivered", Description: "Tracking says the parcel was delivered, but the customer cannot find it.",
			Examples: []string{"The tracking page says delivered. There is nothing at my door.",
				"I got a delivery confirmation, but the parcel is missing."}},
	}
	text := "Tracking says delivered this morning, but my doorstep is empty."
	minScore := 0.5
	result, err := classify.ClassifyDetailed(text, categories, &minScore)
	if err != nil {
		log.Fatal(err)
	}

	if result.Category != nil {
		fmt.Println(*result.Category)
		// prints "marked_delivered"
	} else {
		fmt.Println("no match")
	}
	for id, score := range result.Probabilities {
		fmt.Println(id, score)
	}
	fmt.Println("no match", result.UnknownProbability)
}
```

[Go API](api/go.md)

</details>

<details name="delivery-example">
<summary>Rust</summary>

<a id="example-rust"></a>

```rust
use classify::{classify_detailed, Category};

fn main() -> std::io::Result<()> {
    let categories = [
        Category {
            id: "late",
            description: "The parcel has not arrived by its promised delivery date.",
            examples: &[
                "Delivery was due on Friday. I am still waiting.",
                "The promised date passed and tracking still says in transit.",
            ],
        },
        Category {
            id: "marked_delivered",
            description: "Tracking says the parcel was delivered, but the customer cannot find it.",
            examples: &[
                "The tracking page says delivered. There is nothing at my door.",
                "I got a delivery confirmation, but the parcel is missing.",
            ],
        },
    ];
    let text = "Tracking says delivered this morning, but my doorstep is empty.";
    let result = classify_detailed(text, &categories, Some(0.5))?;

    println!("{}", result.category.as_deref().unwrap_or("no match"));
    // prints "marked_delivered"
    for (id, score) in &result.probabilities {
        println!("{id} {score}");
    }
    println!("no match {}", result.unknown_probability);
    Ok(())
}
```

[Rust API](api/rust.md)

</details>

<details name="delivery-example">
<summary>C</summary>

<a id="example-c"></a>

[Download the C SDK and model for your computer](../examples/c/BUILD.md). Pass the path to the extracted `profile.json` when running the program.

```c
#include <stdio.h>
#include "classify.h"

int main(int argc, char **argv) {
    if (argc != 2) {
        fprintf(stderr, "Usage: %s PATH/TO/profile.json\n", argv[0]);
        return 1;
    }

    const char *late_examples[] = {
        "Delivery was due on Friday. I am still waiting.",
        "The promised date passed and tracking still says in transit.",
    };
    const char *delivered_examples[] = {
        "The tracking page says delivered. There is nothing at my door.",
        "I got a delivery confirmation, but the parcel is missing.",
    };
    const classify_category categories[] = {
        {"late", "The parcel has not arrived by its promised delivery date.", late_examples, 2},
        {"marked_delivered", "Tracking says the parcel was delivered, but the customer cannot find it.", delivered_examples, 2},
    };

    char *error = NULL;
    classify_handle *model = classify_open(argv[1], &error);
    const double min_score = 0.5;
    classify_result result;
    const size_t count = sizeof categories / sizeof categories[0];
    const char *text = "Tracking says delivered this morning, but my doorstep is empty.";
    int ok = model && classify_detailed(model, text, categories, count,
                                        &min_score, &result, &error);
    if (ok) {
        puts(result.category ? result.category : "no match");
        // prints "marked_delivered"
        for (size_t i = 0; i < count; ++i) {
            printf("%s: %.6f\n", categories[i].id, result.probabilities[i]);
        }
        printf("no match: %.6f\n", result.unknown_probability);
    } else {
        fprintf(stderr, "%s\n", error ? error : "Classification failed");
    }
    classify_free(error);
    classify_close(model);
    return ok ? 0 : 1;
}
```

[C API](api/c.md)

</details>

<details name="delivery-example">
<summary>HTTP</summary>

<a id="example-http"></a>

Send this JSON to `POST /v1/classify`. [Start the server](../examples/api/).

```json
{
  "text": "Tracking says delivered this morning, but my doorstep is empty.",
  "categories": [
    {
      "id": "late",
      "description": "The parcel has not arrived by its promised delivery date.",
      "examples": [
        "Delivery was due on Friday. I am still waiting.",
        "The promised date passed and tracking still says in transit."
      ]
    },
    {
      "id": "marked_delivered",
      "description": "Tracking says the parcel was delivered, but the customer cannot find it.",
      "examples": [
        "The tracking page says delivered. There is nothing at my door.",
        "I got a delivery confirmation, but the parcel is missing."
      ]
    }
  ],
  "settings": {
    "minScore": 0.5,
    "maxAlternatives": 2
  }
}
```

The response contains `"category": "marked_delivered"`. [HTTP API](api/http.md)

</details>

## Get a score for every category

Use scores when your app needs to show possible choices, for example when a support ticket needs a person to pick the right queue. The [delivery example](#choose-categories) shows how to read each score in your language.

A score runs from 0 to 1. A higher score means the model favors that category more strongly for this text. Look up each score by category ID. The detailed call also gives a score for “none of these.” If Classify declines to pick a category, you can still read all the scores.

In C, use [the detailed call](api/c.md#get-scores-and-use-examples) to read scores directly from the result. For a JSON request, set `settings.maxAlternatives` to the **number of categories you sent**. On a match, the winner’s score is in `score` and every other score is in `alternatives`. On an unknown result, all the category scores are in `alternatives`.

<details>
<summary>JSON request and response for HTTP or C</summary>

Send this request to the [HTTP endpoint](api/http.md) or the [C JSON function](api/c.md).

```json
{
  "text": "This is a terrible movie",
  "categories": ["positive", "negative", "neutral"],
  "settings": {"maxAlternatives": 3}
}
```

Example HTTP response (scores rounded):

```json
{
  "status": "matched",
  "category": "negative",
  "score": 0.983959,
  "alternatives": [
    {"category": "neutral", "score": 0.000565},
    {"category": "positive", "score": 0.000129}
  ],
  "source": "self_hosted"
}
```

</details>

## Request fields

| Field | What to pass |
| --- | --- |
| `text` | A nonblank string containing the text you want to classify. |
| `categories` | A list of 1–16 categories with unique, case-sensitive IDs. A string supplies both the ID and the description. |
| `categories[].id` | For a category object, the nonblank string your app receives on a match. |
| `categories[].description` | For a category object, a required nonblank string explaining what belongs here. |
| `categories[].examples` | Optional list of nonblank strings. Each is an example of text **belonging to this category**. |
| `settings` | Optional object for HTTP and C requests. See [how to request scores](#get-a-score-for-every-category). |

For HTTP or the C JSON function, an unrecognized field or an invalid value produces an error. [HTTP response codes](api/http.md#response-codes)

## Read a JSON result

| Field | Meaning |
| --- | --- |
| `status` | `matched` if Classify chose a category, or `unknown` if it couldn’t choose one confidently. Both are successful requests. |
| `category` | The selected ID, or `null` for an unknown result. |
| `score` | The selected category’s score from 0 to 1, or `null` for an unknown result. |
| `alternatives` | Present when `maxAlternatives` is positive. Each entry has a `category` ID and a `score`. Entries are sorted from highest score to lowest. |
| `source` | `self_hosted` for the HTTP server or `local` for the C library. |

The model also scores the possibility that none of the supplied categories fits. That’s why the scores for your categories can add up to less than 1. For example, a score of 0.9 means the model strongly favors that category. To find out how often that choice is correct on your tickets, check its answers against tickets your team has already labeled.

## Control when Classify returns a match

Use `settings.minScore` to set the minimum acceptable score, between 0 and 1 inclusive. If you omit it, Classify uses the model’s threshold. To win, a category must meet the threshold and score strictly higher than every other category and the model’s no-match option. A tie for first place produces `unknown`. Reordering the categories preserves the decision.

`settings.maxAlternatives` accepts a nonnegative integer and defaults to 0. Asking for more suggestions changes only the information returned. If you ask for more than are available, you get all of them.
