# Sentiment analysis in Java

Add Classify under `<dependencies>` in your Maven `pom.xml`.

```xml
<dependency>
  <groupId>io.github.nativelang</groupId>
  <artifactId>classify</artifactId>
  <version>0.6.1</version>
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

[Use example reviews and get a score for every category](src/main/java/Sentiment.java)

[Try a larger language model or speed up startup between runs](../../docs/service.md).
