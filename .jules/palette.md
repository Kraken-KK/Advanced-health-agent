
## 2024-11-20 - Adding Subtle Micro-Interactions to Icons

**Learning:** Static icons, even when colorful, can feel inactive and disconnected from live data or dynamic content. Modern iOS capabilities allow for easily enhancing these with tiny micro-animations using `.symbolEffect`, giving the app a more lively "living" feel without significant overhead or altering the core layout.

**Action:** Leveraged `.symbolEffect(.pulse, options: .repeating)` on the `heart.fill` icon representing heart rate to give it a lifelike heartbeat effect, and `.symbolEffect(.variableColor.iterative, options: .repeating)` on the `sparkles` icon for Cobby Insights to convey the dynamic, processing nature of AI context generation.
