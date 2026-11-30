# Classify a review in Python

```sh
pip install nativelang-classify
```

```python
from nativelang_classify import classify

categories = ["positive", "negative", "neutral"]
print(classify("This is a terrible movie", categories))
# prints "negative"
```

[Give each category two example reviews and read its score](sentiment.py)

If your script runs often, [keep the model ready between runs](../../docs/service.md#keep-the-model-ready-between-runs).
