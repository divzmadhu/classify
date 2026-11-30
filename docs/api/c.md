# C API

First [get the C library and model for your computer](../../examples/c/BUILD.md). Include `classify.h` and call `classify_open(path_to_profile_json, &error)` with the downloaded model’s `profile.json`. Reuse that handle to classify more text.

## Get a label

`classify_label(model, text, labels, count, &error)` takes an array of 1–16 unique category names. A match returns a pointer to the winning string in your array. Its lifetime is the lifetime of that string. A null label with no error means no category matched.

## Get scores and use examples

`classify_detailed(model, text, categories, count, min_score, &result, &error)` accepts an array of `classify_category` values. Each contains an ID, description, array of example strings and example count. To omit examples, pass `NULL` and zero. Pass a pointer to a minimum score between 0 and 1, or `NULL` for the model’s default.

When the function returns 1, read the result from the `classify_result` you supplied. It includes scores even if no category matched. [See the complete C example](../API.md#example-c).

| Field | What you can read |
| --- | --- |
| `category` | A pointer to the winning input ID, or `NULL` when no category matched. |
| `probabilities[i]` | The score for `categories[i]`, in the same order you supplied. Read the first `count` entries. |
| `unknown_probability` | The model’s score for none of the supplied categories. |

On failure, the detailed call returns 0. Initialize `char *error = NULL` before calling. When an error string is returned, release it with `classify_free(error)`. Call `classify_close(model)` when you finish using the model.

[Upgrade the C SDK](../upgrade.md#upgrade-c) · [Run the sentiment example](../../examples/c/) · [How Classify decides](../API.md#control-when-classify-returns-a-match)

## Pass a JSON request

`classify_infer(model, request_json, &error)` accepts a UTF-8 JSON request and returns an owned JSON string, or `NULL` on failure. Release the returned string with `classify_free`. [Request and result fields](../API.md)
