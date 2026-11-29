# Sentiment analysis in Python

```sh
pip install nativelang-classify
```

```python
from nativelang_classify import classify

categories = ["positive", "negative", "neutral"]
classify("This is a terrible movie", categories)
# returns "negative"
```

[Use example reviews and get a score for every category](sentiment.py)

[Choose Compact or Standard and speed up startup](../../docs/service.md).
