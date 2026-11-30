# Classify a review in Java

Add Classify under `<dependencies>` in your Maven `pom.xml`.

```xml
<dependency>
  <groupId>io.github.nativelang</groupId>
  <artifactId>classify</artifactId>
  <version>0.6.2</version>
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

[Give each category two example reviews and read its score](src/main/java/Sentiment.java)

If your script runs often, [keep the model ready between runs](../../docs/service.md#keep-the-model-ready-between-runs).
