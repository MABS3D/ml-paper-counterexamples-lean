# Which distribution goes with a token after the extension threshold?

[Lu, Chen and Wang, LoopMax v1, page 5](https://arxiv.org/pdf/2612.11533v1#page=5)
describe a shallow check followed by full verification. The paragraph on
sampling says that a draft token is checked against $q_i$ and a shallow
anchor against $s_i$. One possible reading classifies a token by which
sampler originally drew it. That reading changes the output law. The
[released sampler](https://github.com/haiquanlu/LoopMax/blob/0f9b5489c563179fa0377033804121858e9ea014/loopmax/inference/sampling.py#L91-L120)
already handles this case correctly.

Consider the first suffix position after the threshold. Give the preceding
positions identical draft, shallow and target distributions with no EOS.
The gate then always passes. Use independent random draws for the two
checks and a block long enough to reach this position. For tokens A and B
let the draft be $q=(3/4,1/4)$ and the shallow and target laws both be
$s=p=(1/2,1/2)$. Apply [equation 2 on page 3](https://arxiv.org/pdf/2612.11533v1#page=3).

| Route to final verification | Mass of A | Mass of B |
| --- | ---: | ---: |
| Retained by shallow acceptance | 1/2 | 1/4 |
| Shallow correction | 0 | 1/4 |
| Combined | 1/2 | 1/2 |

If the final check uses $q$ for retained draws, it accepts A with
probability $2/3$. Its rejection residual contains only B. The correction
branch also contains only B. The output probability of A is therefore
$(1/2)(2/3)=1/3$, a gap of $1/6$.

The implementation keeps $q$ for the initial gate prefix. After that
threshold it passes $s$ for **both** retained and corrected positions.
The final check now accepts A with probability one in this example.
The [Lean calculation](../PaperCounterexamples/LoopMax.lean) gives both
results with exact rational arithmetic. It also proves additivity of
the verification step for incoming masses with the same verification law.

This example disambiguates the prose about sampling. It makes no claim
about a failure of the released program, greedy decoding, speed measurements
or priority. It establishes a single marginal under the stated assumptions.
