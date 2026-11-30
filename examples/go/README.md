# Classify a review in Go

Add Classify to your Go module.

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

[Give each category two example reviews and read its score](main.go)

If your script runs often, [keep the model ready between runs](../../docs/service.md#keep-the-model-ready-between-runs).
