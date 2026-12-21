/ Tutorial 02: Random Generation, Statistics, OLS Regression & Hypothesis Tests in bml

\l qlib.q
.import.require`bml

/ --- 1. Deterministic Monte Carlo Simulation ---
s:.bml.seed.mt19937 202501;
rn:.bml.rand.normal[5f; 2f];
x:.bml.rand.generate[s; rn; 2000];
y:3f + (1.5 * x) + .bml.rand.generate[s; .bml.rand.normal[0f; 0.5]; 2000];

/ Discrete & Piecewise-Linear sampling
disc:.bml.rand.discrete 1 2 7f;
pwl:.bml.rand.piecewise_linear[0 1 2f; 0 1 0f];
show `discrete_counts`pwl_mean!(count each group .bml.rand.generate[s; disc; 1000]; .bml.stat.mean .bml.rand.generate[s; pwl; 2000]);

/ --- 2. Univariate & Order Statistics (input vectors are never mutated) ---
show .bml.stat.mean_and_sample_variance x;
show .bml.stat.first_four_moments x;
show `median`iqr`mad`gini!(
 .bml.stat.median x;
 .bml.stat.interquartile_range x;
 .bml.stat.median_absolute_deviation x;
 .bml.stat.gini_coefficient abs x
 );

/ --- 3. Bivariate Statistics & OLS Regression ---
show .bml.stat.means_and_covariance[x; y];
show `pearson`chatterjee!(
 .bml.stat.correlation_coefficient[x; y];
 .bml.stat.chatterjee_correlation[x; y]
 );
show .bml.stat.simple_ordinary_least_squares_with_R_squared[x; y];

/ --- 4. Hypothesis Tests ---
show `t_test`z_test`ad_stat`ljung_box`runs_test!(
 .bml.stat.one_sample_t_test[x; 5f];
 .bml.stat.one_sample_z_test[x; 5f; 2f];
 .bml.stat.anderson_darling_normality_statistic x;
 .bml.stat.ljung_box[x; 10];
 .bml.stat.runs_above_and_below_median x
 );

show .bml.clearAll[];
