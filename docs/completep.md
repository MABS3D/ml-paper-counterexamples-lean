# CompleteP

[Dey et al., arXiv v4](https://arxiv.org/abs/2505.01618v4) · [Lean proofs](../PaperCounterexamples/CompleteP.lean) · [Prior work](prior-work.md#completep)

## Equation (10), counting completed updates

[Page 18](https://arxiv.org/pdf/2505.01618v4#page=18) gives $H^{\ell+1}=(1+a)H^\ell$ for $a=\sigma_W^2 L^{-2\alpha}/2$. From $H^0$, completing $\ell+1$ updates yields $(1+a)^{\ell+1}H^0$. At $\ell=0$ the displayed closed form gives $H^0$, while one update gives $(1+a)H^0$. The two already differ for positive $a,H^0$. In `firstUpdateChangesEnergy`, those quantities are `residualGain` and `initialEnergy`. `energyAfterUpdates` gives the closed form using `updateCount`.

## Equation (13), cancellation of signed layer weights

[Page 19](https://arxiv.org/pdf/2505.01618v4#page=19) constrains adjacent increments of a sequence of layer weights. Take $C^j=(2j-1-L)/L$ for $j=1,\ldots,L$. The increments equal $2/L$. Each weight has an opposite partner at index $L+1-j$, so their average against a constant state vanishes at every positive depth. A strictly negative state stays constant in a bias-free residual ReLU block when the activation is zero.

`regularWeightsCanCancel` proves both the increment and the cancellation for `layerCount` and `constantState`. This rules out a uniform positive lower magnitude over all such signed sequences. It does not estimate how likely cancellation is at random initialization or change the reported scaling experiments.
