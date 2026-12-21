.import.require`bml;

.qtx.testSuiter[`bml_errors_lifecycle;`repo`lib`file!`bml`bml`005_errors_lifecycle;"test handle lifecycle, domain errors, type errors, and crash safety"]
  .qtx.after[{.bml.clearAll[];}]
  .qtx.testCase[`lifecycle;"RAII registries list, del, clear, clearAll, and monotonic handles"][
    .qtx.before[{.bml.clearAll[];}]
    .qtx.shouldTrue[`0;"seed, rand, dist handles are strictly monotonic and tracked in list[]";{
      s1:.bml.seed.mt19937 1; s2:.bml.seed.mt19937 2;
      r1:.bml.rand.normal[0f;1f]; r2:.bml.rand.exponential 1f;
      d1:.bml.dist.normal[0f;1f]; d2:.bml.dist.beta[2f;3f];
      ok:(s2 > s1) and (r2 > r1) and (d2 > d1) and
         ((s1,s2) ~ .bml.seed.list[]) and
         ((r1,r2) ~ .bml.rand.list[]) and
         ((d1,d2) ~ .bml.dist.list[]);
      ds1:.bml.seed.del s1;
      dr1:.bml.rand.del r1;
      dd1:.bml.dist.del d1;
      ok:ok and ds1 and ((enlist s2) ~ .bml.seed.list[]);
      ok:ok and dr1 and ((enlist r2) ~ .bml.rand.list[]);
      ok:ok and dd1 and ((enlist d2) ~ .bml.dist.list[]);
      clr:.bml.clearAll[];
      ok and (clr ~ `seed`rand`dist!1 1 1) and
      (0=count .bml.seed.list[]) and (0=count .bml.rand.list[]) and (0=count .bml.dist.list[])
      }]
    .qtx.shouldFail[`1;"double-delete of seed handle signals error";"invalid*";{
      s:.bml.seed.mt19937 1;
      .bml.seed.del s;
      .bml.seed.del s
      }]
    .qtx.shouldFail[`2;"double-delete of rand handle signals error";"invalid*";{
      r:.bml.rand.normal[0f;1f];
      .bml.rand.del r;
      .bml.rand.del r
      }]
    .qtx.shouldFail[`3;"double-delete of dist handle signals error";"invalid*";{
      d:.bml.dist.normal[0f;1f];
      .bml.dist.del d;
      .bml.dist.del d
      }]
    .qtx.shouldFail[`4;"invalid dist handle in cdf signals error";"invalid*";{
      .bml.dist.cdf[9999999; 0f]
      }]
    .qtx.shouldFail[`5;"invalid seed handle in generate signals error";"invalid*";{
      r:.bml.rand.normal[0f;1f];
      .bml.rand.generate[9999999; r; 5]
      }]
    .qtx.nil
    ]
  .qtx.testCase[`domain_errors;"Boost domain errors return clean q errors instead of crashing"][
    .qtx.shouldFail[`0;"normal dist with negative sd fails cleanly";`;{.bml.dist.normal[0f;-1f]}]
    .qtx.shouldFail[`1;"quantile outside [0,1] fails cleanly";`;{
      d:.bml.dist.normal[0f;1f];
      .bml.dist.quantile[d; 1.5]
      }]
    .qtx.shouldFail[`2;"undefined mean of Cauchy fails cleanly";`;{
      d:.bml.dist.cauchy[0f;1f];
      .bml.dist.mean d
      }]
    .qtx.shouldFail[`3;"rand.triangle with invalid order fails cleanly";"domain*";{.bml.rand.triangle[5f;1f;3f]}]
    .qtx.shouldFail[`4;"rand.discrete with negative weight fails cleanly";"domain*";{.bml.rand.discrete 1 -2 3f}]
    .qtx.shouldFail[`5;"rand.generate with negative count fails cleanly";"domain*";{
      s:.bml.seed.mt19937 1; r:.bml.rand.normal[0f;1f];
      .bml.rand.generate[s;r;-5]
      }]
    .qtx.shouldFail[`6;"spfn.binomial_coefficient with k > n fails cleanly";"domain*";{
      .bml.spfn.binomial_coefficient[3;5]
      }]
    .qtx.shouldFail[`7;"spfn.logsumexp on empty list fails cleanly";"domain*";{
      .bml.spfn.logsumexp ()
      }]
    .qtx.nil
    ]
  .qtx.testCase[`type_and_length_errors;"bad kdb+ types, nulls, empty vectors, and length mismatches fail cleanly"][
    .qtx.shouldFail[`0;"symbol passed to spfn.erf fails cleanly";"type*";{.bml.spfn.erf `abc}]
    .qtx.shouldFail[`1;"string passed to stat.mean fails cleanly";"type*";{.bml.stat.mean "abc"}]
    .qtx.shouldFail[`2;"dict passed to dist.normal fails cleanly";"type*";{.bml.dist.normal[`a`b!1 2; 1f]}]
    .qtx.shouldFail[`3;"null float in scalar param fails cleanly";"domain*";{.bml.dist.normal[0n; 1f]}]
    .qtx.shouldFail[`4;"null long in seed fails cleanly";"domain*";{.bml.seed.mt19937 0N}]
    .qtx.shouldFail[`5;"empty list in stat.mean fails cleanly";"domain*";{.bml.stat.mean ()}]
    .qtx.shouldFail[`6;"single element in stat.sample_variance fails cleanly";"domain*";{.bml.stat.sample_variance enlist 1f}]
    .qtx.shouldFail[`7;"mismatched lengths in stat.covariance fails cleanly";"length*";{.bml.stat.covariance[1 2 3f; 1 2f]}]
    .qtx.shouldFail[`8;"mismatched lengths in spfn.hypot fails cleanly";"length*";{.bml.spfn.hypot[1 2 3f; 1 2f]}]
    .qtx.shouldFail[`9;"atom passed to stat.mean fails cleanly";"type*";{.bml.stat.mean 1f}]
    .qtx.nil
    ]
  .qtx.nil
  ;
