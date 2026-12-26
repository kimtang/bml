# `bml` — Boost Math & Random Library for kdb+/q

`bml` is a `btick2`-compatible C++ plugin exposing Boost.Math and Boost.Random to kdb+/q via a `.def`-driven shared library (`bml.dll`).

## Quick Start

```q
\l qlib.q
.import.require`bml

.bml.version[]
.bml.summary[]

/ Normal distribution
d:.bml.dist.normal[0f;1f]
.bml.dist.cdf[d;0f]             / atom -> atom (0.5)
.bml.dist.pdf[d;-1 0 1]         / numeric vector -> float vector
.bml.dist.del d

/ Random generation
s:.bml.seed.mt19937 42
r:.bml.rand.normal[0f;1f]
x:.bml.rand.generate[s;r;1000]
.bml.stat.mean_and_sample_variance x

/ Special functions (atoms, vectors, or mixed broadcasting)
.bml.spfn.erf 0 1f
.bml.spfn.cyl_bessel_j[0; 0 1 2f]

/ Clean up all active handles
.bml.clearAll[]
```

## Architecture & Conventions

- **Namespaces:** All exported symbols in `qlib/bml/cpp/bml.def` (`bml_<nsp>_<name> ; <arity>`) are bound automatically into `.bml.<nsp>.<name>`:
  - `.bml.seed` — 30 Boost.Random PRNG engines + `del`, `list`, `clear`
  - `.bml.rand` — 27 Boost.Random distributions + `generate`, `del`, `list`, `clear`
  - `.bml.dist` — 37 Boost.Math analytical distributions + 17 evaluators/properties + `del`, `list`, `clear`
  - `.bml.stat` — 29 univariate, bivariate, OLS regression, and hypothesis test functions
  - `.bml.spfn` — 48 special, hyperbolic, normal, ML activation, combinatorial, and elementary numerical functions
- **RAII Handles:** `.bml.seed.*`, `.bml.rand.*`, and `.bml.dist.*` constructors return opaque 64-bit monotonic `long` handles backed by RAII registries (no raw pointer truncation or leaks). Release handles with `<ns>.del h`, `<ns>.clear[]`, or `.bml.clearAll[]`, and inspect active handles with `<ns>.list[]`.
- **Input Coercion & Broadcasting:**
  - Scalar parameters accept `boolean`, `short`, `int`, `long`, `real`, and `float` atoms where numeric floats are expected, and integer atoms (`boolean`/`short`/`int`/`long`) where integer counts/handles are expected.
  - Elementwise evaluators (`.bml.dist.cdf`/`pdf`/etc. and `.bml.spfn.*`) accept numeric atoms or vectors (`atom -> atom`, `list -> float list`, `() -> 0#0f`). Multi-argument `.bml.spfn.*` functions broadcast atoms against equal-length vectors.
  - Statistics functions copy inputs before calling mutating Boost algorithms (`median`, `interquartile_range`, `median_absolute_deviation`, `gini_coefficient`, `mode`, `anderson_darling_normality_statistic`, `chatterjee_correlation`), so q vectors are never mutated in-place.
- **Error Handling:** All C++ exceptions (domain, pole, overflow, invalid handle, type, length) are caught and returned cleanly as q errors via `krr`.
- **Debug vs Release:** Set `.bml.lib.type:`Debug` before `.import.require`bml` to load `bin/w64/Debug/bml.dll` (default is `` `Release ``).

## Namespace Reference

### `.bml.seed` (30 Engines + Lifecycle)

All engines take an integer seed (`h:.bml.seed.<engine> seed`):

`minstd_rand0`, `minstd_rand`, `rand48`, `ecuyer1988`, `knuth_b`, `kreutzer1986`, `taus88`, `hellekalek1995`, `mt11213b`, `mt19937`, `mt19937_64`, `lagged_fibonacci607`, `lagged_fibonacci1279`, `lagged_fibonacci2281`, `lagged_fibonacci3217`, `lagged_fibonacci4423`, `lagged_fibonacci9689`, `lagged_fibonacci19937`, `lagged_fibonacci23209`, `lagged_fibonacci44497`, `ranlux3`, `ranlux4`, `ranlux64_3`, `ranlux64_4`, `ranlux3_01`, `ranlux4_01`, `ranlux64_3_01`, `ranlux64_4_01`, `ranlux24`, `ranlux48`.

Lifecycle: `.bml.seed.del[h]`, `.bml.seed.list[]`, `.bml.seed.clear[]`.

### `.bml.rand` (27 Distributions + Generate + Lifecycle)

| Function | Signature | Draw Type |
|---|---|---|
| `bernoulli` | `[p]` (`0 <= p <= 1`) | `boolean` (`1h`) |
| `beta` | `[alpha; beta]` | `float` (`9h`) |
| `binomial` | `[t; p]` | `long` (`7h`) |
| `cauchy` | `[median; sigma]` | `float` (`9h`) |
| `chi_squared` | `[n]` | `float` (`9h`) |
| `discrete` | `[weights]` | `long` (`7h`) |
| `exponential` | `[lambda]` | `float` (`9h`) |
| `extreme_value` | `[a; b]` | `float` (`9h`) |
| `fisher_f` | `[m; n]` | `float` (`9h`) |
| `gamma` | `[alpha; beta]` | `float` (`9h`) |
| `geometric` | `[p]` (`0 < p < 1`, Boost failure prob) | `long` (`7h`) |
| `hyperexponential` | `[probs; rates]` | `float` (`9h`) |
| `laplace` | `[mean; beta]` | `float` (`9h`) |
| `lognormal` | `[m; s]` | `float` (`9h`) |
| `negative_binomial` | `[k; p]` | `long` (`7h`) |
| `non_central_chi_squared` | `[k; lambda]` | `float` (`9h`) |
| `normal` | `[mean; sigma]` | `float` (`9h`) |
| `piecewise_constant` | `[intervals; weights]` | `float` (`9h`) |
| `piecewise_linear` | `[intervals; densities]` | `float` (`9h`) |
| `poisson` | `[mean]` | `long` (`7h`) |
| `student_t` | `[n]` | `float` (`9h`) |
| `triangle` | `[a; b; c]` (`a <= b <= c`, `a < c`) | `float` (`9h`) |
| `uniform_01` | `[]` | `float` (`9h`) |
| `uniform_int` | `[min; max]` | `long` (`7h`) |
| `uniform_real` | `[min; max]` | `float` (`9h`) |
| `uniform_smallint` | `[min; max]` | `long` (`7h`) |
| `weibull` | `[a; b]` | `float` (`9h`) |

Sampling & lifecycle: `.bml.rand.generate[seedH; distH; n]`, `.bml.rand.del[h]`, `.bml.rand.list[]`, `.bml.rand.clear[]`.

### `.bml.dist` (37 Distributions + 17 Evaluators + Lifecycle)

**Constructors:** `arcsine[a;b]`, `bernoulli[p]`, `beta[a;b]`, `binomial[n;p]`, `cauchy[loc;scale]`, `chi_squared[df]`, `exponential[lambda]`, `extreme_value[loc;scale]`, `fisher_f[df1;df2]`, `gamma[shape;scale]`, `geometric[p]`, `holtsmark[loc;scale]`, `hypergeometric[r;n;N]`, `inverse_chi_squared[df;scale]`, `inverse_gamma[shape;scale]`, `inverse_gaussian[mean;scale]`, `kolmogorov_smirnov[n]`, `landau[loc;scale]`, `laplace[loc;scale]`, `logistic[loc;scale]`, `lognormal[loc;scale]`, `mapairy[loc;scale]`, `negative_binomial[r;p]`, `non_central_beta[a;b;nc]`, `non_central_chi_squared[df;nc]`, `non_central_f[df1;df2;nc]`, `non_central_t[df;nc]`, `normal[mean;sd]`, `pareto[scale;shape]`, `poisson[mean]`, `rayleigh[sigma]`, `saspoint5[loc;scale]`, `skew_normal[loc;scale;shape]`, `students_t[df]`, `triangular[lo;mode;hi]`, `uniform[lo;hi]`, `weibull[shape;scale]`.

**Evaluators:**
- Elementwise (`[d; x]`): `cdf`, `cdf_comp`, `pdf`, `quantile`, `quantile_comp`, `hazard`, `chf`.
- Scalar moments (`[d]`): `mean`, `median`, `mode`, `standard_deviation`, `variance`, `skewness`, `kurtosis`, `kurtosis_excess`.
- Domain bounds (`[d]` → 2-element float list): `support`, `range`.
- Lifecycle: `del[d]`, `list[]`, `clear[]`.

### `.bml.stat` (29 Functions)

- **Univariate (`[x]`):** `mean`, `variance`, `sample_variance`, `mean_and_sample_variance` (`` `mean`variance ``), `skewness`, `kurtosis`, `excess_kurtosis`, `first_four_moments` (`` `m1`m2`m3`m4 ``), `median`, `interquartile_range`, `median_absolute_deviation`, `gini_coefficient`, `sample_gini_coefficient`, `absolute_gini_coefficient`, `mode` (float list).
- **Bivariate & OLS (`[x; y]`):** `covariance`, `means_and_covariance` (`` `m1`m2`cov ``), `correlation_coefficient`, `chatterjee_correlation`, `simple_ordinary_least_squares` (`` `intercept`slope ``), `simple_ordinary_least_squares_with_R_squared` (`` `intercept`slope`r_squared ``).
- **Hypothesis Tests:** `one_sample_t_test[x; mu0]` (`` `t`p ``), `two_sample_t_test[x; y]` (`` `t`p ``), `paired_samples_t_test[x; y]` (`` `t`p ``), `one_sample_z_test[x; mu0; sd0]` (`` `z`p ``), `two_sample_z_test[x; y]` (`` `z`p ``), `anderson_darling_normality_statistic[x]`, `ljung_box[x; lags]` (`` `q`p ``), `runs_above_and_below_median[x]` (`` `z`p ``).

### `.bml.spfn` (48 Functions)

- **Error:** `erf[x]`, `erfc[x]`, `erf_inv[x]`, `erfc_inv[x]`.
- **Hyperbolic, Normal, & Activations:** `sinh[x]`, `cosh[x]`, `tanh[x]`, `ncdf[x]`, `npdf[x]`, `sigmoid[x]`, `softplus[x]`.
- **Gamma / Polygamma:** `tgamma[x]`, `lgamma[x]`, `digamma[x]`, `trigamma[x]`, `polygamma[n;x]`, `tgamma_ratio[a;b]`, `tgamma_lower[a;z]`, `tgamma_upper[a;z]`, `gamma_p[a;z]`, `gamma_q[a;z]`, `gamma_p_inv[a;p]`, `gamma_q_inv[a;q]`.
- **Beta:** `beta[a;b]`, `ibeta[a;b;x]`, `ibetac[a;b;x]`, `ibeta_inv[a;b;p]`, `ibetac_inv[a;b;q]`.
- **Bessel:** `cyl_bessel_j[v;x]`, `cyl_bessel_y[v;x]`, `cyl_bessel_i[v;x]`, `cyl_bessel_k[v;x]`.
- **Other:** `zeta[z]`, `lambert_w0[z]`, `lambert_wm1[z]`, `owens_t[h;a]`, `expint[z]`.
- **Combinatorics & Elementary:** `factorial[n]`, `binomial_coefficient[n;k]`, `rising_factorial[x;n]`, `falling_factorial[x;n]`, `expm1[x]`, `log1p[x]`, `cbrt[x]`, `hypot[x;y]`, `sinc_pi[x]`, `logaddexp[x;y]`, `logsumexp[v]`.
