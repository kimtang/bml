/ Tutorial 01: Analytical Probability Distributions in bml (.bml.dist)

\l qlib.q
.import.require`bml

linspace:{[a;b;n] a + ((b - a) % n - 1) * til n }

show .bml.version[];

/ --- 1. Normal Distribution N(0, 1) ---
nrm:.bml.dist.normal[0f; 1f];
xs:linspace[-3f; 3f; 7];
show ([] x:xs; pdf:.bml.dist.pdf[nrm;xs]; cdf:.bml.dist.cdf[nrm;xs]; surv:.bml.dist.cdf_comp[nrm;xs]);
show `mean`sd`skew`kurt`ex_kurt`support!(
 .bml.dist.mean nrm;
 .bml.dist.standard_deviation nrm;
 .bml.dist.skewness nrm;
 .bml.dist.kurtosis nrm;
 .bml.dist.kurtosis_excess nrm;
 .bml.dist.support nrm
 );
show `z95`z975`z99!.bml.dist.quantile[nrm; 0.95 0.975 0.99];

/ --- 2. Beta, Gamma, Student-t, and Discrete Binomial / Poisson ---
bt:.bml.dist.beta[2f; 5f];
gm:.bml.dist.gamma[2f; 3f];
st:.bml.dist.students_t 10f;
bn:.bml.dist.binomial[20; 0.3];
ps:.bml.dist.poisson 4.5;

show `beta_mean`gamma_mean`t10_q975`binom_p6`pois_p4!(
 .bml.dist.mean bt;
 .bml.dist.mean gm;
 .bml.dist.quantile[st; 0.975];
 .bml.dist.pdf[bn; 6];
 .bml.dist.pdf[ps; 4]
 );

/ --- 3. Handle lifecycle cleanup ---
show `active_before`cleared!(count .bml.dist.list[]; .bml.dist.clear[]);
