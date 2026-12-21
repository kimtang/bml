.import.require`bml;

.qtx.testSuiter[`bml_stat;`repo`lib`file!`bml`bml`003_stat;"test univariate, bivariate, regression, and hypothesis test statistics"]
  .qtx.testCase[`univariate;"univariate statistics and non-mutation guarantee"][
    .qtx.shouldTrue[`0;"basic moments match exact analytical values";{
      x:1 2 3 4 5f;
      m4:.bml.stat.first_four_moments x;
      msv:.bml.stat.mean_and_sample_variance x;
      (1e-12 > abs 3f - .bml.stat.mean x) and
      (1e-12 > abs 2f - .bml.stat.variance x) and
      (1e-12 > abs 2.5 - .bml.stat.sample_variance x) and
      ((`mean`variance) ~ key msv) and
      (1e-12 > abs 3f - msv`mean) and (1e-12 > abs 2.5 - msv`variance) and
      (1e-12 > abs .bml.stat.skewness x) and
      (1e-12 > abs 1.7 - .bml.stat.kurtosis x) and
      (1e-12 > abs -1.3 - .bml.stat.excess_kurtosis x) and
      ((`m1`m2`m3`m4) ~ key m4) and
      (1e-12 > abs 3f - m4`m1) and (1e-12 > abs 2f - m4`m2)
      }]
    .qtx.shouldTrue[`1;"order statistics do NOT mutate q input vector in-place";{
      orig:9 1 5 3 7 3 2 8f;
      x:0f + orig;
      m0:.bml.stat.median x;
      iqr:.bml.stat.interquartile_range x;
      mad:.bml.stat.median_absolute_deviation x;
      gini:.bml.stat.gini_coefficient x;
      sgini:.bml.stat.sample_gini_coefficient x;
      agini:.bml.stat.absolute_gini_coefficient x;
      md:.bml.stat.mode x;
      (x ~ orig) and
      (1e-12 > abs 4f - m0) and
      (iqr > 0f) and
      (1e-12 > abs 2.5 - mad) and
      (gini > 0f) and (sgini > gini) and (agini > 0f) and
      (md ~ enlist 3f)
      }]
    .qtx.shouldTrue[`2;"long integer vectors auto-coerce to float";{
      (1e-12 > abs 3f - .bml.stat.mean 1 2 3 4 5) and
      (1e-12 > abs 2.5 - .bml.stat.sample_variance 1 2 3 4 5)
      }]
    .qtx.nil
    ]
  .qtx.testCase[`bivariate_ols;"covariance, correlation, chatterjee, and OLS"][
    .qtx.shouldTrue[`0;"covariance, means_and_covariance (symbol keys!), correlation";{
      x:1 2 3 4 5f;
      y:2 4 6 8 10f;
      mc:.bml.stat.means_and_covariance[x;y];
      (1e-12 > abs 4f - .bml.stat.covariance[x;y]) and
      ((`m1`m2`cov) ~ key mc) and
      (1e-12 > abs 3f - mc`m1) and (1e-12 > abs 6f - mc`m2) and (1e-12 > abs 4f - mc`cov) and
      (1e-12 > abs 1f - .bml.stat.correlation_coefficient[x;y])
      }]
    .qtx.shouldTrue[`1;"chatterjee_correlation works on unsorted x without mutating inputs";{
      origX:5 1 4 2 3 8 6 7 10 9f;
      origY:origX * origX;
      x:0f + origX; y:0f + origY;
      c:.bml.stat.chatterjee_correlation[x;y];
      (x ~ origX) and (y ~ origY) and (c > 0.5) and (c <= 1f)
      }]
    .qtx.shouldTrue[`2;"OLS and OLS with R^2 recover exact line y = 3 + 2x";{
      x:1 2 3 4 5f;
      y:5 7 9 11 13f;
      r1:.bml.stat.simple_ordinary_least_squares[x;y];
      r2:.bml.stat.simple_ordinary_least_squares_with_R_squared[x;y];
      ((`intercept`slope) ~ key r1) and
      (1e-12 > abs 3f - r1`intercept) and (1e-12 > abs 2f - r1`slope) and
      ((`intercept`slope`r_squared) ~ key r2) and
      (1e-12 > abs 3f - r2`intercept) and (1e-12 > abs 2f - r2`slope) and (1e-12 > abs 1f - r2`r_squared)
      }]
    .qtx.nil
    ]
  .qtx.testCase[`hypothesis_tests;"t-tests, z-tests, Anderson-Darling, Ljung-Box, runs test"][
    .qtx.shouldTrue[`0;"one_sample_t_test, two_sample_t_test, paired_samples_t_test";{
      x:1 2 3 4 5f;
      y:11 12 13 14 15f;
      t1:.bml.stat.one_sample_t_test[x;3f];
      t2:.bml.stat.two_sample_t_test[x;y];
      tp:.bml.stat.paired_samples_t_test[x; x + 0.1 0.2 0.15 0.25 0.3];
      ((`t`p) ~ key t1) and (1e-12 > abs t1`t) and (1e-12 > abs 1f - t1`p) and
      ((`t`p) ~ key t2) and (t2[`t] < -5f) and (t2[`p] < 0.001) and
      ((`t`p) ~ key tp) and (tp[`t] < 0f) and (tp[`p] < 0.05)
      }]
    .qtx.shouldTrue[`1;"one_sample_z_test and two_sample_z_test produce exact z and p";{
      / mean=12, mu0=10, sd0=2, n=4 => z = (12-10)/(2/2) = 2.0
      x:10 11 13 14f;
      z1:.bml.stat.one_sample_z_test[x;10f;2f];
      z2:.bml.stat.two_sample_z_test[1 2 3 4 5f; 11 12 13 14 15f];
      ((`z`p) ~ key z1) and (1e-12 > abs 2f - z1`z) and (1e-4 > abs 0.04550026 - z1`p) and
      ((`z`p) ~ key z2) and (z2[`z] < -5f) and (z2[`p] < 1e-6)
      }]
    .qtx.shouldTrue[`2;"anderson_darling (unsorted input), ljung_box, runs_above_and_below_median";{
      s:.bml.seed.mt19937 777;
      d:.bml.rand.normal[0f;1f];
      x:.bml.rand.generate[s;d;200];
      .bml.seed.del s; .bml.rand.del d;
      orig:0f + x;
      ad:.bml.stat.anderson_darling_normality_statistic x;
      lb:.bml.stat.ljung_box[x;5];
      rn:.bml.stat.runs_above_and_below_median x;
      (x ~ orig) and
      (ad >= 0f) and (not null ad) and
      ((`q`p) ~ key lb) and (lb[`q] >= 0f) and (lb[`p] >= 0f) and (lb[`p] <= 1f) and
      ((`z`p) ~ key rn) and (rn[`p] >= 0f) and (rn[`p] <= 1f)
      }]
    .qtx.nil
    ]
  .qtx.nil
  ;
