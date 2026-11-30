# Classify a review in JavaScript or TypeScript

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

See how to guide Classify with example reviews and read each category’s score in [JavaScript](https://github.com/nativelang/classify/blob/main/examples/node/sentiment.mjs) or [TypeScript](https://github.com/nativelang/classify/blob/main/examples/node/sentiment.mts).

If your script runs often, [keep the model ready between runs](../../docs/service.md#keep-the-model-ready-between-runs).
