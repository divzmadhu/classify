# Classify a review in C

[Build and run the example](BUILD.md) to classify a review on your computer. Once the model is open, pass it the review and the categories your app recognizes.

```c
const char *categories[] = {"positive", "negative", "neutral"};
const char *label = classify_label(model, "This is a terrible movie", categories, 3, &error);
// returns "negative"
```

The label points to the matching string in your array. The [complete C program](sentiment.c) also shows how to supply example reviews and read a score for each category.
