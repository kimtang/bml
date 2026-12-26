.import.require`bml;

.qtx.testSuiter[`bml_spfn;`repo`lib`file!`bml`bml`004_spfn;"test all 48 Boost.Math special functions, identities, and broadcasting"]
  .qtx.testCase[`error_funcs;"erf, erfc, erf_inv, erfc_inv"][
    .qtx.shouldTrue[`0;"atom/vector evaluation and exact inverse identities";{
      xs:-1 -0.5 0 0.5 1f;
      e:.bml.spfn.erf xs;
      ec:.bml.spfn.erfc xs;
      (-9h=type .bml.spfn.erf 0) and (1e-12 > abs .bml.spfn.erf 0) and
      (all 1e-12 > abs 1f - e + ec) and
      (all 1e-10 > abs xs - .bml.spfn.erf_inv e) and
      (all 1e-10 > abs xs - .bml.spfn.erfc_inv ec)
      }]
    .qtx.nil
    ]
  .qtx.testCase[`gamma_polygamma;"tgamma, lgamma, digamma, trigamma, polygamma, incomplete gamma"][
    .qtx.shouldTrue[`0;"tgamma, lgamma, digamma, trigamma, polygamma, tgamma_ratio";{
      pi:acos -1f;
      (1e-12 > abs 24f - .bml.spfn.tgamma 5) and
      (1e-12 > abs (sqrt pi) - .bml.spfn.tgamma 0.5) and
      (1e-12 > abs (log 24f) - .bml.spfn.lgamma 5) and
      (1e-12 > abs (pi*pi%6f) - .bml.spfn.trigamma 1f) and
      (1e-12 > abs .bml.spfn.digamma[2f] - .bml.spfn.polygamma[0;2f]) and
      (1e-12 > abs .bml.spfn.trigamma[2f] - .bml.spfn.polygamma[1;2f]) and
      (1e-12 > abs 12f - .bml.spfn.tgamma_ratio[5;3])
      }]
    .qtx.shouldTrue[`1;"incomplete gamma lower/upper, regularized P/Q and inverses";{
      a:2.5; zs:0.5 1.5 3.0;
      lo:.bml.spfn.tgamma_lower[a;zs];
      up:.bml.spfn.tgamma_upper[a;zs];
      gp:.bml.spfn.gamma_p[a;zs];
      gq:.bml.spfn.gamma_q[a;zs];
      (all 1e-10 > abs (.bml.spfn.tgamma a) - lo + up) and
      (all 1e-12 > abs 1f - gp + gq) and
      (all 1e-10 > abs zs - .bml.spfn.gamma_p_inv[a;gp]) and
      (all 1e-10 > abs zs - .bml.spfn.gamma_q_inv[a;gq])
      }]
    .qtx.nil
    ]
  .qtx.testCase[`beta_funcs;"beta, ibeta, ibetac, ibeta_inv, ibetac_inv"][
    .qtx.shouldTrue[`0;"beta value and incomplete beta identities with ternary broadcasting";{
      xs:0.1 0.5 0.9;
      ib:.bml.spfn.ibeta[2f;3f;xs];
      ic:.bml.spfn.ibetac[2f;3f;xs];
      / B(2,3) = 1!*2!/4! = 2/24 = 1/12
      (1e-12 > abs (1f%12f) - .bml.spfn.beta[2;3]) and
      (all 1e-12 > abs 1f - ib + ic) and
      (all 1e-10 > abs xs - .bml.spfn.ibeta_inv[2f;3f;ib]) and
      (all 1e-10 > abs xs - .bml.spfn.ibetac_inv[2f;3f;ic])
      }]
    .qtx.nil
    ]
  .qtx.testCase[`bessel_zeta_lambert;"Bessel J/Y/I/K, zeta, Lambert W, Owens T, expint"][
    .qtx.shouldTrue[`0;"Bessel J, Y, I, K match known reference values";{
      (1e-12 > abs 1f - .bml.spfn.cyl_bessel_j[0;0f]) and
      (1e-6  > abs 0.7651976865 - .bml.spfn.cyl_bessel_j[0;1f]) and
      (1e-6  > abs 0.0882569642 - .bml.spfn.cyl_bessel_y[0;1f]) and
      (1e-12 > abs 1f - .bml.spfn.cyl_bessel_i[0;0f]) and
      (1e-6  > abs 1.2660658777 - .bml.spfn.cyl_bessel_i[0;1f]) and
      (1e-6  > abs 0.4210244382 - .bml.spfn.cyl_bessel_k[0;1f])
      }]
    .qtx.shouldTrue[`1;"zeta, lambert_w0, lambert_wm1, owens_t, expint";{
      pi:acos -1f;
      w0:.bml.spfn.lambert_w0 1 2 3f;
      wm:.bml.spfn.lambert_wm1 -0.2 -0.1;
      (1e-12 > abs (pi*pi%6f) - .bml.spfn.zeta 2f) and
      (all 1e-12 > abs (1 2 3f) - w0 * exp w0) and
      (all 1e-12 > abs (-0.2 -0.1) - wm * exp wm) and
      (1e-12 > abs 0.125 - .bml.spfn.owens_t[0f;1f]) and
      (1e-6  > abs 1.8951178163 - .bml.spfn.expint 1f)
      }]
    .qtx.nil
    ]
  .qtx.testCase[`comb_elem;"combinatorics and elementary numerical functions"][
    .qtx.shouldTrue[`0;"factorial, binomial_coefficient, rising/falling factorial";{
      (1e-12 > abs 120f - .bml.spfn.factorial 5) and
      (1e-12 > abs 120f - .bml.spfn.binomial_coefficient[10;3]) and
      (1e-12 > abs 60f  - .bml.spfn.rising_factorial[3f;3]) and
      (1e-12 > abs 60f  - .bml.spfn.falling_factorial[5f;3])
      }]
    .qtx.shouldTrue[`1;"expm1, log1p, cbrt, hypot, sinc_pi, logaddexp, logsumexp";{
      (1e-12 > abs .bml.spfn.expm1 0f) and
      (1e-12 > abs .bml.spfn.log1p 0f) and
      (1e-12 > abs 3f - .bml.spfn.cbrt 27f) and
      (all 1e-12 > abs (5 13f) - .bml.spfn.hypot[3 5; 4 12]) and
      (1e-12 > abs 1f - .bml.spfn.sinc_pi 0f) and
      (1e-12 > abs (log 2f) - .bml.spfn.logaddexp[0f;0f]) and
      (1e-12 > abs (1000f + log 3f) - .bml.spfn.logsumexp 1000 1000 1000f)
      }]
    .qtx.shouldTrue[`2;"sinh, cosh, tanh, ncdf, npdf, sigmoid, softplus identities and overflow safety";{
      xs:-2 -0.5 0 0.5 2f;
      sh:.bml.spfn.sinh xs;
      ch:.bml.spfn.cosh xs;
      th:.bml.spfn.tanh xs;
      d:.bml.dist.normal[0f;1f];
      cRef:.bml.dist.cdf[d; xs];
      pRef:.bml.dist.pdf[d; xs];
      .bml.dist.del d;
      sg:.bml.spfn.sigmoid xs;
      sp:.bml.spfn.softplus xs;
      (-9h = type .bml.spfn.ncdf 0) and
      (all 1e-12 > abs 1f - (ch * ch) - sh * sh) and
      (all 1e-12 > abs th - sh % ch) and
      (all 1e-12 > abs cRef - .bml.spfn.ncdf xs) and
      (all 1e-12 > abs pRef - .bml.spfn.npdf xs) and
      (1e-12 > abs 0.5 - .bml.spfn.ncdf 0f) and
      (all 1e-12 > abs 1f - sg + .bml.spfn.sigmoid neg xs) and
      (1e-12 > abs (log 2f) - .bml.spfn.softplus 0f) and
      (1e-12 > abs 1f - .bml.spfn.sigmoid 100f) and
      (1e-12 > abs .bml.spfn.sigmoid -100f) and
      (1e-12 > abs 100f - .bml.spfn.softplus 100f) and
      (1e-12 > abs .bml.spfn.softplus -100f)
      }]
    .qtx.nil
    ]
  .qtx.nil
  ;
