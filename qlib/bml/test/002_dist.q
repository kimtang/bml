.import.require`bml;

.qtx.testSuiter[`bml_dist;`repo`lib`file!`bml`bml`002_dist;"test all 37 Boost.Math distributions, evaluators, and properties"]
  .qtx.after[{.bml.dist.clear[];}]
  .qtx.testCase[`normal_exact;"Normal distribution analytical checks and atom/vector coercion"][
    .qtx.before[{enlist[`d]!enlist .bml.dist.normal[0f;1f]}]
    .qtx.after[{[d] .bml.dist.del d;}]
    .qtx.shouldTrue[`0;"moments match N(0,1) exactly";{[d]
      (1e-12 > abs .bml.dist.mean d) and
      (1e-12 > abs .bml.dist.median d) and
      (1e-12 > abs .bml.dist.mode d) and
      (1e-12 > abs 1f - .bml.dist.standard_deviation d) and
      (1e-12 > abs 1f - .bml.dist.variance d) and
      (1e-12 > abs .bml.dist.skewness d) and
      (1e-12 > abs 3f - .bml.dist.kurtosis d) and
      (1e-12 > abs .bml.dist.kurtosis_excess d)
      }]
    .qtx.shouldTrue[`1;"atom in -> float atom out, numeric vector -> float list, empty () -> 0#0f";{[d]
      c0:.bml.dist.cdf[d;0];
      c1:.bml.dist.cdf[d;-1 0 1];
      ce:.bml.dist.cdf[d;()];
      (-9h=type c0) and (1e-12 > abs 0.5 - c0) and
      (9h=type c1) and (3=count c1) and (1e-12 > abs 0.5 - c1 1) and
      (ce ~ 0#0f)
      }]
    .qtx.shouldTrue[`2;"cdf + cdf_comp = 1 and quantile(cdf(x)) = x";{[d]
      xs:-2 -1 0 1 2f;
      ps:.bml.dist.cdf[d;xs];
      qs:.bml.dist.cdf_comp[d;xs];
      back:.bml.dist.quantile[d;ps];
      backc:.bml.dist.quantile_comp[d;qs];
      (all 1e-12 > abs 1f - ps + qs) and
      (all 1e-10 > abs xs - back) and
      (all 1e-10 > abs xs - backc)
      }]
    .qtx.shouldTrue[`3;"pdf, hazard, chf, support, and range match analytical formulas";{[d]
      p0:.bml.dist.pdf[d;0f];
      h0:.bml.dist.hazard[d;0f];
      ch0:.bml.dist.chf[d;0f];
      sup:.bml.dist.support d;
      rng:.bml.dist.range d;
      (1e-12 > abs p0 - 1f % sqrt 2f * acos -1f) and
      (1e-12 > abs h0 - 2f * p0) and
      (1e-12 > abs ch0 - log 2f) and
      (2=count sup) and (sup[0] < -1e100) and (sup[1] > 1e100) and
      (2=count rng) and (rng[0] < -1e100) and (rng[1] > 1e100)
      }]
    .qtx.nil
    ]
  .qtx.testCase[`fixed_arities;"distributions whose .def arity was previously broken"][
    .qtx.shouldTrue[`0;"gamma(shape=2, scale=3) has mean=6, variance=18";{
      d:.bml.dist.gamma[2f;3f];
      ok:(1e-12 > abs 6f - .bml.dist.mean d) and (1e-12 > abs 18f - .bml.dist.variance d);
      .bml.dist.del d;
      ok
      }]
    .qtx.shouldTrue[`1;"geometric(p=0.25) has mean=(1-p)/p=3";{
      d:.bml.dist.geometric 0.25;
      ok:(1e-12 > abs 3f - .bml.dist.mean d) and (1e-12 > abs 0.25 - .bml.dist.pdf[d;0]);
      .bml.dist.del d;
      ok
      }]
    .qtx.shouldTrue[`2;"kolmogorov_smirnov(n=10) evaluates cdf cleanly";{
      d:.bml.dist.kolmogorov_smirnov 10;
      c:.bml.dist.cdf[d;0.3];
      ok:(-9h=type c) and (c > 0f) and (c < 1f);
      .bml.dist.del d;
      ok
      }]
    .qtx.shouldTrue[`3;"non_central_chi_squared(df=4, nc=2) has mean=6, variance=16";{
      d:.bml.dist.non_central_chi_squared[4f;2f];
      ok:(1e-12 > abs 6f - .bml.dist.mean d) and (1e-12 > abs 16f - .bml.dist.variance d);
      .bml.dist.del d;
      ok
      }]
    .qtx.shouldTrue[`4;"non_central_f(df1=5, df2=10, nc=2) evaluates mean and cdf";{
      d:.bml.dist.non_central_f[5f;10f;2f];
      m:.bml.dist.mean d;
      c:.bml.dist.cdf[d;2f];
      / E[F] = df2 * (df1 + nc) / (df1 * (df2 - 2)) = 10*7/(5*8) = 1.75
      ok:(1e-10 > abs 1.75 - m) and (c > 0f) and (c < 1f);
      .bml.dist.del d;
      ok
      }]
    .qtx.nil
    ]
  .qtx.testCase[`all_37_dists;"all 37 Boost.Math distributions construct and evaluate pdf/cdf/support/range"][
    .qtx.shouldTrue[`0;"instantiate and evaluate all 37 distributions";{
      cases:(
        (`.bml.dist.arcsine; (0f;1f); 0.5);
        (`.bml.dist.bernoulli; enlist 0.4; 1f);
        (`.bml.dist.beta; (2f;5f); 0.3);
        (`.bml.dist.binomial; (10f;0.5); 5f);
        (`.bml.dist.cauchy; (0f;1f); 0f);
        (`.bml.dist.chi_squared; enlist 5f; 3f);
        (`.bml.dist.exponential; enlist 2f; 0.5);
        (`.bml.dist.extreme_value; (0f;1f); 0.5);
        (`.bml.dist.fisher_f; (5f;10f); 1f);
        (`.bml.dist.gamma; (2f;3f); 4f);
        (`.bml.dist.geometric; enlist 0.3; 2f);
        (`.bml.dist.holtsmark; (0f;1f); 0.5);
        (`.bml.dist.hypergeometric; (10;5;30); 2f);
        (`.bml.dist.inverse_chi_squared; (5f;1f); 1f);
        (`.bml.dist.inverse_gamma; (3f;2f); 1f);
        (`.bml.dist.inverse_gaussian; (2f;3f); 1.5);
        (`.bml.dist.kolmogorov_smirnov; enlist 10f; 0.3);
        (`.bml.dist.landau; (0f;1f); 0f);
        (`.bml.dist.laplace; (0f;1f); 0.5);
        (`.bml.dist.logistic; (0f;1f); 0.5);
        (`.bml.dist.lognormal; (0f;1f); 1f);
        (`.bml.dist.mapairy; (0f;1f); 0f);
        (`.bml.dist.negative_binomial; (5f;0.5); 3f);
        (`.bml.dist.non_central_beta; (2f;3f;1f); 0.5);
        (`.bml.dist.non_central_chi_squared; (4f;2f); 4f);
        (`.bml.dist.non_central_f; (5f;10f;2f); 1.5);
        (`.bml.dist.non_central_t; (5f;1f); 1f);
        (`.bml.dist.normal; (0f;1f); 0f);
        (`.bml.dist.pareto; (1f;3f); 2f);
        (`.bml.dist.poisson; enlist 4f; 3f);
        (`.bml.dist.rayleigh; enlist 2f; 2f);
        (`.bml.dist.saspoint5; (0f;1f); 0f);
        (`.bml.dist.skew_normal; (0f;1f;2f); 0.5);
        (`.bml.dist.students_t; enlist 5f; 0.5);
        (`.bml.dist.triangular; (0f;1f;3f); 1f);
        (`.bml.dist.uniform; (0f;10f); 4f);
        (`.bml.dist.weibull; (2f;3f); 2f)
        );
      if[not 37 = count cases; :0b];
      all {[c]
        d:.[get c 0; c 1];
        x:c 2;
        p:.bml.dist.pdf[d;x];
        cd:.bml.dist.cdf[d;x];
        sup:.bml.dist.support d;
        rng:.bml.dist.range d;
        .bml.dist.del d;
        (not null p) and (p >= 0f) and (not null cd) and (cd >= 0f) and (cd <= 1f) and
        (2=count sup) and (sup[0] <= sup[1]) and (2=count rng) and (rng[0] <= rng[1])
        }@'cases
      }]
    .qtx.nil
    ]
  .qtx.nil
  ;
