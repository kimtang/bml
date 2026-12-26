.import.require`bml;

.qtx.testSuiter[`bml_seed_rand;`repo`lib`file!`bml`bml`001_seed_rand;"test bml metadata, RNG engines, and random distributions"]
  .qtx.after[{.bml.clearAll[];}]
  .qtx.testCase[`metadata;"version and summary cover all 5 namespaces"][
    .qtx.shouldTrue[`0;"version returns boost, build, and os keys";{
      v:.bml.version[];
      (99h=type v) and (all `boost`build`os in key v) and (10h=type v`boost) and (0<count v`boost)
      }]
    .qtx.shouldTrue[`1;"summary covers seed, rand, dist, stat, spfn";{
      s:.bml.summary[];
      modes:asc distinct exec mode from s;
      (modes ~ asc `seed`rand`dist`stat`spfn) and (198 = count s)
      }]
    .qtx.nil
    ]
  .qtx.testCase[`engines;"all 30 RNG engines are deterministic and functional"][
    .qtx.shouldTrue[`0;"all 30 RNG engines create handles and produce deterministic draws";{
      engines:exec fnc from .bml.summary[] where mode=`seed, not fnc in `del`list`clear;
      if[not 30 = count engines; :0b];
      d:.bml.rand.uniform_01[];
      ok:all {[d;e]
        f:.bml.seed e;
        s1:f 12345;
        s2:f 12345;
        x1:.bml.rand.generate[s1;d;25];
        x2:.bml.rand.generate[s2;d;25];
        .bml.seed.del s1;
        .bml.seed.del s2;
        (9h=type x1) and (25=count x1) and (x1~x2) and (all (x1>=0f) and x1<=1f)
        }[d]@'engines;
      .bml.rand.del d;
      ok
      }]
    .qtx.shouldTrue[`1;"different seeds produce distinct sequences";{
      s1:.bml.seed.mt19937 111;
      s2:.bml.seed.mt19937 222;
      d:.bml.rand.normal[0f;1f];
      x1:.bml.rand.generate[s1;d;50];
      x2:.bml.rand.generate[s2;d;50];
      .bml.seed.del s1; .bml.seed.del s2; .bml.rand.del d;
      not x1 ~ x2
      }]
    .qtx.nil
    ]
  .qtx.testCase[`distributions;"all 27 Boost.Random distributions generate valid typed samples"][
    .qtx.before[{`s`n!(.bml.seed.mt19937 202501; 2000)}]
    .qtx.after[{[s] .bml.seed.del s; .bml.rand.clear[];}]
    .qtx.shouldTrue[`0;"bernoulli produces boolean draws near p=0.3";{[s;n]
      d:.bml.rand.bernoulli 0.3;
      x:.bml.rand.generate[s;d;n];
      (1h=type x) and (n=count x) and 0.05 > abs 0.3 - avg x
      }]
    .qtx.shouldTrue[`1;"beta and laplace (previously broken 2-arg macros) work accurately";{[s;n]
      db:.bml.rand.beta[2f;5f];
      xb:.bml.rand.generate[s;db;n];
      dl:.bml.rand.laplace[3f;1.5];
      xl:.bml.rand.generate[s;dl;n];
      (9h=type xb) and (all (xb>=0f) and xb<=1f) and (0.05 > abs (2%7) - avg xb) and
      (9h=type xl) and (0.2 > abs 3f - avg xl)
      }]
    .qtx.shouldTrue[`2;"triangle takes 3 parameters (a, b, c) and stays within [a, c]";{[s;n]
      d:.bml.rand.triangle[1f;4f;10f];
      x:.bml.rand.generate[s;d;n];
      (9h=type x) and (all (x>=1f) and x<=10f) and (0.25 > abs 5f - avg x)
      }]
    .qtx.shouldTrue[`3;"discrete, hyperexponential, piecewise_constant, piecewise_linear, uniform_01";{[s;n]
      d1:.bml.rand.discrete 1 2 7f;
      x1:.bml.rand.generate[s;d1;n];
      d2:.bml.rand.hyperexponential[0.4 0.6; 1 2f];
      x2:.bml.rand.generate[s;d2;n];
      d3:.bml.rand.piecewise_constant[0 1 2f; 1 3f];
      x3:.bml.rand.generate[s;d3;n];
      d4:.bml.rand.piecewise_linear[0 1 2f; 0 1 0f];
      x4:.bml.rand.generate[s;d4;n];
      d5:.bml.rand.uniform_01[];
      x5:.bml.rand.generate[s;d5;n];
      (7h=type x1) and (all x1 in 0 1 2) and (0.05 > abs 0.7 - avg x1=2) and
      (9h=type x2) and (all x2 >= 0f) and
      (9h=type x3) and (all (x3>=0f) and x3<=2f) and
      (9h=type x4) and (all (x4>=0f) and x4<=2f) and (0.1 > abs 1f - avg x4) and
      (9h=type x5) and (all (x5>=0f) and x5<=1f)
      }]
    .qtx.shouldTrue[`4;"remaining integer distributions return long (7h) in expected range";{[s;n]
      xbin:.bml.rand.generate[s;.bml.rand.binomial[10;0.5];n];
      xgeo:.bml.rand.generate[s;.bml.rand.geometric 0.4;n];
      xnb:.bml.rand.generate[s;.bml.rand.negative_binomial[5;0.5];n];
      xpoi:.bml.rand.generate[s;.bml.rand.poisson 4f;n];
      xui:.bml.rand.generate[s;.bml.rand.uniform_int[-5;5];n];
      xus:.bml.rand.generate[s;.bml.rand.uniform_smallint[1;6];n];
      (7h=type xbin) and (all (xbin>=0) and xbin<=10) and
      (7h=type xgeo) and (all xgeo>=0) and
      (7h=type xnb)  and (all xnb>=0) and
      (7h=type xpoi) and (all xpoi>=0) and (0.25 > abs 4f - avg xpoi) and
      (7h=type xui)  and (all (xui>=-5) and xui<=5) and
      (7h=type xus)  and (all (xus>=1) and xus<=6)
      }]
    .qtx.shouldTrue[`5;"remaining continuous distributions return finite float (9h) draws";{[s]
      m:200;
      dists:(
        .bml.rand.cauchy[0f;1f];
        .bml.rand.chi_squared 5f;
        .bml.rand.exponential 2f;
        .bml.rand.extreme_value[0f;1f];
        .bml.rand.fisher_f[5f;10f];
        .bml.rand.gamma[2f;3f];
        .bml.rand.lognormal[0f;0.5];
        .bml.rand.non_central_chi_squared[4f;2f];
        .bml.rand.normal[10f;2f];
        .bml.rand.student_t 5f;
        .bml.rand.uniform_real[-2f;3f];
        .bml.rand.weibull[2f;1f]
        );
      all {[s;m;d] x:.bml.rand.generate[s;d;m]; (9h=type x) and (m=count x) and not any null x}[s;m]@'dists
      }]
    .qtx.shouldTrue[`6;"n=0 returns empty typed vector";{[s]
      db:.bml.rand.bernoulli 0.5;
      di:.bml.rand.poisson 3f;
      df:.bml.rand.normal[0f;1f];
      ((0#0b) ~ .bml.rand.generate[s;db;0]) and
      ((0#0j) ~ .bml.rand.generate[s;di;0]) and
      ((0#0f) ~ .bml.rand.generate[s;df;0])
      }]
    .qtx.nil
    ]
  .qtx.nil
  ;
