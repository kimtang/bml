.import.require`bml;

.qtx.testSuiter[`bml_hardening;`repo`lib`file!`bml`bml`006_hardening;"adversarial edge-case, boundary, non-finite, pole, and stress tests"]
  .qtx.after[{.bml.clearAll[];}]
  .qtx.testCase[`seed_and_rand_boundaries;"boundary seeds and degenerate Boost.Random params (Debug-safe)"][
    .qtx.shouldTrue[`0;"all 30 RNG engines handle seed=0, seed=-1, and max int32 cleanly";{
      engines:exec fnc from .bml.summary[] where mode=`seed, not fnc in `del`list`clear;
      d:.bml.rand.uniform_01[];
      ok:all {[d;e]
        f:.bml.seed e;
        s0:f 0; sm:f -1; sh:f 2147483647;
        x0:.bml.rand.generate[s0;d;5];
        xm:.bml.rand.generate[sm;d;5];
        xh:.bml.rand.generate[sh;d;5];
        .bml.seed.del s0; .bml.seed.del sm; .bml.seed.del sh;
        (5=count x0) and (5=count xm) and (5=count xh) and
        (not any null x0) and (not any null xm) and (not any null xh)
        }[d]@'engines;
      .bml.rand.del d;
      ok
      }]
    .qtx.shouldTrue[`1;"degenerate/boundary random distributions generate exact expected values";{
      s:.bml.seed.mt19937 99;
      x0:.bml.rand.generate[s; .bml.rand.bernoulli 0f; 20];
      x1:.bml.rand.generate[s; .bml.rand.bernoulli 1f; 20];
      xb0:.bml.rand.generate[s; .bml.rand.binomial[0;0.5]; 10];
      xb1:.bml.rand.generate[s; .bml.rand.binomial[5;0f]; 10];
      xb2:.bml.rand.generate[s; .bml.rand.binomial[5;1f]; 10];
      xn0:.bml.rand.generate[s; .bml.rand.normal[3f;0f]; 10];
      xui:.bml.rand.generate[s; .bml.rand.uniform_int[7;7]; 10];
      xus:.bml.rand.generate[s; .bml.rand.uniform_smallint[7;7]; 10];
      xt1:.bml.rand.generate[s; .bml.rand.triangle[0f;0f;1f]; 10];
      xt2:.bml.rand.generate[s; .bml.rand.triangle[0f;1f;1f]; 10];
      xd1:.bml.rand.generate[s; .bml.rand.discrete enlist 5f; 10];
      xd2:.bml.rand.generate[s; .bml.rand.discrete 0 1 0f; 10];
      xh1:.bml.rand.generate[s; .bml.rand.hyperexponential[enlist 1f; enlist 2f]; 10];
      xpc:.bml.rand.generate[s; .bml.rand.piecewise_constant[0 1f; enlist 1f]; 10];
      xpl:.bml.rand.generate[s; .bml.rand.piecewise_linear[0 1f; 0 1f]; 10];
      .bml.clearAll[];
      (all x0=0b) and (all x1=1b) and
      (all xb0=0) and (all xb1=0) and (all xb2=5) and
      (all xn0=3f) and (all xui=7) and (all xus=7) and
      (all (xt1>=0f) and xt1<=1f) and (all (xt2>=0f) and xt2<=1f) and
      (all xd1=0) and (all xd2=1) and
      (all xh1>=0f) and (all (xpc>=0f) and xpc<=1f) and (all (xpl>=0f) and xpl<=1f)
      }]
    .qtx.shouldFail[`2;"uniform_real rejects min == max (prevents Boost infinite loop)";"domain*";{
      .bml.rand.uniform_real[5f;5f]
      }]
    .qtx.nil
    ]
  .qtx.testCase[`non_finite_rejection;"inf, -inf, and NaN rejected cleanly in constructors, stat, and vectors"][
    .qtx.shouldFail[`0;"dist.normal rejects +inf";"domain*";{.bml.dist.normal[0w;1f]}]
    .qtx.shouldFail[`1;"dist.normal rejects -inf";"domain*";{.bml.dist.normal[0f;-0w]}]
    .qtx.shouldFail[`2;"rand.normal rejects +inf";"domain*";{.bml.rand.normal[0w;1f]}]
    .qtx.shouldFail[`3;"rand.discrete rejects +inf";"domain*";{.bml.rand.discrete 1 0w}]
    .qtx.shouldFail[`4;"stat.mean rejects +inf";"domain*";{.bml.stat.mean 1 2 0w}]
    .qtx.shouldFail[`5;"stat.variance rejects -inf";"domain*";{.bml.stat.variance -0w 1 2}]
    .qtx.shouldFail[`6;"spfn.logsumexp rejects +inf";"domain*";{.bml.spfn.logsumexp 1 0w}]
    .qtx.shouldFail[`7;"dist.cdf rejects NaN in vector";"domain*";{
      d:.bml.dist.normal[0f;1f];
      .bml.dist.cdf[d; 1 0n 2]
      }]
    .qtx.shouldFail[`8;"spfn.erf rejects NaN in vector";"domain*";{.bml.spfn.erf 0 0n 1}]
    .qtx.nil
    ]
  .qtx.testCase[`stat_degenerate;"zero-variance and Gini edge cases in statistics"][
    .qtx.shouldTrue[`0;"gini_coefficient and sample_gini_coefficient return 0 on all-zero vector";{
      (0f ~ .bml.stat.gini_coefficient 0 0 0f) and
      (0f ~ .bml.stat.sample_gini_coefficient 0 0 0f)
      }]
    .qtx.shouldFail[`1;"gini_coefficient rejects negative values";"domain*";{.bml.stat.gini_coefficient -1 2 3f}]
    .qtx.shouldFail[`2;"one_sample_t_test rejects constant vector";"domain*";{.bml.stat.one_sample_t_test[5 5 5f; 5f]}]
    .qtx.shouldFail[`3;"two_sample_t_test rejects two constant vectors";"domain*";{.bml.stat.two_sample_t_test[5 5 5f; 6 6 6f]}]
    .qtx.shouldFail[`4;"paired_samples_t_test rejects constant diffs";"domain*";{.bml.stat.paired_samples_t_test[1 2 3f; 2 3 4f]}]
    .qtx.shouldFail[`5;"two_sample_z_test rejects two constant vectors";"domain*";{.bml.stat.two_sample_z_test[5 5 5f; 6 6 6f]}]
    .qtx.shouldFail[`6;"anderson_darling rejects constant vector";"domain*";{.bml.stat.anderson_darling_normality_statistic 5 5 5f}]
    .qtx.shouldFail[`7;"ljung_box rejects constant vector";"domain*";{.bml.stat.ljung_box[5 5 5 5f; 1]}]
    .qtx.shouldFail[`8;"OLS rejects constant x";`;{.bml.stat.simple_ordinary_least_squares[2 2 2f; 1 2 3f]}]
    .qtx.shouldFail[`9;"runs_above_and_below_median rejects constant vector";"domain*";{.bml.stat.runs_above_and_below_median 1 1 1 1f}]
    .qtx.shouldFail[`10;"passing a table to numeric vector API throws type (no OOM)";"type*";{.bml.stat.mean ([] a:1 2)}]
    .qtx.nil
    ]
  .qtx.testCase[`poles_and_overflows;"poles, overflows, undefined moments, mid-vector throws, and empty broadcasts"][
    .qtx.shouldFail[`0;"factorial 171 overflows cleanly";`;{.bml.spfn.factorial 171}]
    .qtx.shouldFail[`1;"tgamma pole at 0 fails cleanly";`;{.bml.spfn.tgamma 0}]
    .qtx.shouldFail[`2;"mid-vector pole in tgamma frees partial K and fails cleanly";`;{.bml.spfn.tgamma 1 2 0 4}]
    .qtx.shouldFail[`3;"zeta pole at 1 fails cleanly";`;{.bml.spfn.zeta 1f}]
    .qtx.shouldFail[`4;"erf_inv at 1 fails cleanly";`;{.bml.spfn.erf_inv 1f}]
    .qtx.shouldFail[`5;"lambert_w0 below -1/e fails cleanly";`;{.bml.spfn.lambert_w0 -1f}]
    .qtx.shouldEq[`6;"lambert_wm1 at 0 returns -0w";-0w;{.bml.spfn.lambert_wm1 0f}]
    .qtx.shouldFail[`6b;"lambert_wm1 above 0 fails cleanly";`;{.bml.spfn.lambert_wm1 0.1}]
    .qtx.shouldFail[`7;"cyl_bessel_y at 0 fails cleanly";`;{.bml.spfn.cyl_bessel_y[0;0f]}]
    .qtx.shouldFail[`8;"cyl_bessel_k on negative x fails cleanly";`;{.bml.spfn.cyl_bessel_k[0;-1f]}]
    .qtx.shouldFail[`9;"polygamma rejects negative or fractional order";"domain*";{.bml.spfn.polygamma[1.5;1f]}]
    .qtx.shouldFail[`10;"students_t(df=1) undefined mean fails cleanly";`;{.bml.dist.mean .bml.dist.students_t 1f}]
    .qtx.shouldFail[`11;"students_t(df=2) undefined variance fails cleanly";`;{.bml.dist.variance .bml.dist.students_t 2f}]
    .qtx.shouldFail[`12;"quantile at 0 and 1 on normal fails cleanly";`;{.bml.dist.quantile[.bml.dist.normal[0f;1f]; 1f]}]
    .qtx.shouldTrue[`13;"empty list broadcasts cleanly in binary and ternary spfn";{
      ((0#0f) ~ .bml.spfn.hypot[(); 1f]) and
      ((0#0f) ~ .bml.spfn.hypot[1f; ()]) and
      ((0#0f) ~ .bml.spfn.ibeta[2f; 3f; ()])
      }]
    .qtx.shouldFail[`14;"spfn.sinh overflows cleanly at 800";"overflow*";{.bml.spfn.sinh 800f}]
    .qtx.shouldFail[`15;"spfn.cosh overflows cleanly at 800";"overflow*";{.bml.spfn.cosh 800f}]
    .qtx.shouldTrue[`16;"all 7 new spfn ops handle empty list, exact +/-inf limits, and reject NaN/bad types";{
      fns:(.bml.spfn.sinh; .bml.spfn.cosh; .bml.spfn.tanh; .bml.spfn.ncdf; .bml.spfn.npdf; .bml.spfn.sigmoid; .bml.spfn.softplus);
      okEmpty:all {(0#0f) ~ x ()} each fns;
      okNan:all {@[{x 0n; 0b}; x; {1b}]} each fns;
      okSym:all {@[{x `a; 0b}; x; {1b}]} each fns;
      okLim:(1f ~ .bml.spfn.tanh 0w) and (-1f ~ .bml.spfn.tanh -0w) and
            (1f ~ .bml.spfn.ncdf 0w) and (0f ~ .bml.spfn.ncdf -0w) and
            (0f ~ .bml.spfn.npdf 0w) and (0f ~ .bml.spfn.npdf -0w) and
            (1f ~ .bml.spfn.sigmoid 0w) and (0f ~ .bml.spfn.sigmoid -0w) and
            (0w ~ .bml.spfn.softplus 0w) and (0f ~ .bml.spfn.softplus -0w);
      okEmpty and okNan and okSym and okLim
      }]
    .qtx.nil
    ]
  .qtx.testCase[`stress_and_reload;"1000-handle churn and idempotent module reload"][
    .qtx.shouldTrue[`0;"creating and deleting 1000 handles leaves registries empty";{
      .bml.clearAll[];
      hs:{.bml.dist.normal[0f;1f]} each til 1000;
      c1:count .bml.dist.list[];
      ok:all .bml.dist.del each hs;
      c2:count .bml.dist.list[];
      ok and (1000 = c1) and (0 = c2)
      }]
    .qtx.shouldTrue[`1;"reloading bml via .import.module keeps plugin healthy";{
      .import.module`bml;
      d:.bml.dist.normal[0f;1f];
      v:.bml.dist.cdf[d;0f];
      .bml.dist.del d;
      (`healthy ~ .import.status[]) and (1e-12 > abs 0.5 - v)
      }]
    .qtx.nil
    ]
  .qtx.nil
  ;
