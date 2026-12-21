/ Standalone tutorial showcasing bml (Boost Math & Random Library in q)

\l qlib.q
.import.require`bml

linspace:{[a;b;n] a + ((b - a) % n - 1) * til n }

/ Version and summary
show .bml.version[];
show select cnt:count i by mode from .bml.summary[];

/ --- 1. Analytical Distributions (.bml.dist) ---
xi:linspace[-4f;4f;9];
nrm:.bml.dist.normal[0f;2f];
show `x`pdf`cdf!(xi; .bml.dist.pdf[nrm;xi]; .bml.dist.cdf[nrm;xi]);
show `mean`sd`support`range!(.bml.dist.mean nrm; .bml.dist.standard_deviation nrm; .bml.dist.support nrm; .bml.dist.range nrm);
show enlist[`q975]!enlist .bml.dist.quantile[nrm;0.975];

/ --- 2. Random Number Generation (.bml.seed & .bml.rand) ---
s:.bml.seed.mt19937 1234;
rn:.bml.rand.normal[0f;1f];
r:.bml.rand.generate[s;rn;1000];
u:.bml.rand.generate[s;rn;1000];

disc:.bml.rand.discrete 0.1 0.3 0.6;
show enlist[`discrete_sample]!enlist .bml.rand.generate[s;disc;10];

/ --- 3. Statistics & Hypothesis Tests (.bml.stat) ---
show `mean`var`svar`skew`kurt`med`iqr`mad`gini!(
 .bml.stat.mean r;
 .bml.stat.variance r;
 .bml.stat.sample_variance r;
 .bml.stat.skewness r;
 .bml.stat.kurtosis r;
 .bml.stat.median r;
 .bml.stat.interquartile_range r;
 .bml.stat.median_absolute_deviation r;
 .bml.stat.gini_coefficient abs r
 );
show .bml.stat.first_four_moments r;
show .bml.stat.means_and_covariance[r;u];
show .bml.stat.simple_ordinary_least_squares_with_R_squared[1 2 3 4 5f; 3 5 7 9 11f];
show .bml.stat.one_sample_t_test[r;0f];
show .bml.stat.one_sample_z_test[r;0f;1f];

/ --- 4. Special Functions (.bml.spfn) ---
show `erf`gamma`bessel_j0`zeta2`lambert_w0`logsumexp!(
 .bml.spfn.erf 0 0.5 1f;
 .bml.spfn.tgamma 1 2 3 4 5;
 .bml.spfn.cyl_bessel_j[0; 0 1 2f];
 .bml.spfn.zeta 2f;
 .bml.spfn.lambert_w0 1f;
 .bml.spfn.logsumexp 1 2 3f
 );

/ --- 5. Clean up handles ---
show .bml.clearAll[];
