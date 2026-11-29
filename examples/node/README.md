# Sentiment analysis in JavaScript or TypeScript

```sh
npm install @nativelang/classify
```

<details name="node-language" open>
<summary>JavaScript</summary>

<a id="javascript"></a>

```javascript
import { classify } from "@nativelang/classify";

const categories = ["positive", "negative", "neutral"];
console.log(await classify("This is a terrible movie", categories));
// prints "negative"
```

</details>

<details name="node-language">
<summary>TypeScript</summary>

<a id="typescript"></a>

```typescript
import { classify } from "@nativelang/classify";

const categories: string[] = ["positive", "negative", "neutral"];
console.log(await classify("This is a terrible movie", categories));
// prints "negative"
```

</details>

Use example reviews and get a score for every category in [JavaScript](https://github.com/nativelang/classify/blob/main/examples/node/sentiment.mjs) or [TypeScript](https://github.com/nativelang/classify/blob/main/examples/node/sentiment.mts).

[Try a larger language model or speed up startup between runs](../../docs/service.md).
