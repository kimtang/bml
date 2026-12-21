/ Tutorial 03: Special Functions & Broadcasting in bml (.bml.spfn)

\l qlib.q
.import.require`bml

/ --- 1. Error functions & inverses (atom and vector) ---
xs:-1 -0.5 0 0.5 1f;
e:.bml.spfn.erf xs;
show `erf`roundtrip_err!(e; max abs xs - .bml.spfn.erf_inv e);

/ --- 2. Gamma, Polygamma & Incomplete Gamma ---
show `tgamma_5`lgamma_5`digamma_2`trigamma_1!(
 .bml.spfn.tgamma 5;
 .bml.spfn.lgamma 5;
 .bml.spfn.digamma 2f;
 .bml.spfn.trigamma 1f
 );
show `gamma_p`gamma_q!(.bml.spfn.gamma_p[2.5; 1 2 3f]; .bml.spfn.gamma_q[2.5; 1 2 3f]);

/ --- 3. Beta & Regularized Incomplete Beta (ternary broadcasting) ---
show `beta_2_3`ibeta_vec!(
 .bml.spfn.beta[2; 3];
 .bml.spfn.ibeta[2f; 3f; 0.1 0.5 0.9]
 );

/ --- 4. Bessel J/Y/I/K, Zeta, Lambert W, Owens T ---
show `bessel_j0`bessel_k0`zeta_2`lambert_w0_1`owens_t!(
 .bml.spfn.cyl_bessel_j[0; 0 1 2f];
 .bml.spfn.cyl_bessel_k[0; 1 2 3f];
 .bml.spfn.zeta 2f;
 .bml.spfn.lambert_w0 1f;
 .bml.spfn.owens_t[0f; 1f]
 );

/ --- 5. Combinatorics & Numerically Stable Elementary Functions ---
show `fact_5`binom_10_3`hypot_3_4`logsumexp_big!(
 .bml.spfn.factorial 5;
 .bml.spfn.binomial_coefficient[10; 3];
 .bml.spfn.hypot[3; 4];
 .bml.spfn.logsumexp 1000 1000 1000f
 );
