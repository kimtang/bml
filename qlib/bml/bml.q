
d)lib %bml%/qlib/bml/bml.q
 Boost Math and Random Library C++ plugin for kdb+/q.
 Exposes five namespaces: .bml.seed, .bml.rand, .bml.dist, .bml.stat, and .bml.spfn.
 q).import.require`bml
 q).bml.version[]
 q).bml.summary[]

if[not `.bml.lib.type ~ key `.bml.lib.type;
 .bml.lib.type:$[not ""~e:getenv`BML_LIB_TYPE;`$e;`Release]];
if[not .bml.lib.type in `Release`Debug;
 '`$.bt.print["bml_invalid_build_type:%0 (expected Release or Debug)"] enlist string .bml.lib.type];

.bml.lib.defPath:`$.bt.print[":%bml%/qlib/bml/cpp/bml.def"] .import.repository.con;
.bml.lib.def:
 update fname:`${"." sv string x}'[flip (repo;nsp;name)] from
 update
  repo:`${".",1_first "_" vs x}@'name,
  nsp:`${first 1_"_" vs x}@'name,
  name:`${"_" sv 2_"_" vs x}@'name,
  orig:`$name
 from {select from x where not null num}
 flip `name`num!("*j";";") 0: trim each ssr[;"\r";""] each read0 .bml.lib.defPath;

.bml.lib.dll:`$.bt.print[":%bml%/qlib/bml/cpp/bin/%os%/%type%/bml"] .import.repository.con,.bml.lib,.bt.md[`os] .z.o;
.bml.lib.dllFile:`$(string .bml.lib.dll),$["w"=first string .z.o;".dll";".so"];
if[() ~ key .bml.lib.dllFile;
 '`$.bt.print["bml_dll_not_found:%0"] enlist 1_string .bml.lib.dllFile];
.bml.lib.boostVersion:.bml.lib.dll 2: (`bml_boost_version;1);

{@[x`repo;x`nsp;:;](1#`)!(1#{})}@'key select by repo,nsp from .bml.lib.def;
{.[x`repo;x`nsp`name;:;].bml.lib.dll 2: x`orig`num}@'.bml.lib.def;

.bml.summary:{ select mode:nsp, fnc:name, arity:num, fname from .bml.lib.def }

d).bml.summary
 Return a table of all exported bml functions across seed, rand, dist, stat, and spfn.
 q) .bml.summary[]
 q) select from .bml.summary[] where mode=`stat

.bml.version:{ `boost`build`os!(.bml.lib.boostVersion[]; .bml.lib.type; .z.o) }

d).bml.version
 Return Boost library version, build configuration (`Release or `Debug), and OS tag.
 q) .bml.version[]

.bml.clearAll:{ `seed`rand`dist!(.bml.seed.clear[]; .bml.rand.clear[]; .bml.dist.clear[]) }

d).bml.clearAll
 Destroy all active seed, rand, and dist handles and return counts cleared per registry.
 q) .bml.clearAll[]

d).bml.seed.mt19937
 Create a Mersenne Twister 19937 RNG engine handle with the given integer seed.
 Release with .bml.seed.del[h] or .bml.seed.clear[].
 q) s:.bml.seed.mt19937 1234

d).bml.rand.generate
 Generate n random draws from seed handle s and random distribution handle d.
 q) s:.bml.seed.mt19937 42; d:.bml.rand.normal[0f;1f]; .bml.rand.generate[s;d;10]

d).bml.dist.cdf
 Evaluate cumulative distribution function of distribution handle d at atom or numeric vector x.
 q) d:.bml.dist.normal[0f;1f]; .bml.dist.cdf[d;0f]
 q) d:.bml.dist.normal[0f;1f]; .bml.dist.cdf[d;-1 0 1]

d).bml.stat.mean
 Compute arithmetic mean of a non-empty numeric vector without mutating input.
 q) .bml.stat.mean 1 2 3 4 5

d).bml.spfn.erf
 Evaluate the Gauss error function on a numeric atom or vector.
 q) .bml.spfn.erf 0 1f
