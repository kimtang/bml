# bml

**Boost Math & Random Library plugin for kdb+/q (`btick2` module).**

`bml` wraps Boost.Math and Boost.Random in a C++20 Windows `w64` shared library (`bml.dll`) with RAII handle management, atom/vector coercion, and exception-safe `krr` error reporting.

## Prerequisites (Windows `w64`)

- Visual Studio 2022 (MSVC x64 toolset) + CMake 3.25+ + Ninja
- Boost headers (`Boost 1.87` at `C:\boost`, or set `Boost_ROOT` / `BOOST_ROOT`)
- kdb+ (`w64\q.exe` in `QHOME` or `PATH`)
- [`btick2`](https://github.com/kimtang/btick2) (`btick2` env var pointing to `btick2/src`)
- [`kpi`](https://github.com/kimtang/kpi) (auto-detected if checked out as a sibling repo, otherwise fetched by CMake)

## Build

```powershell
# Release build (default) -> installs qlib/bml/cpp/bin/w64/Release/bml.dll
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1

# Debug build -> installs qlib/bml/cpp/bin/w64/Debug/bml.dll
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1 -Config Debug

# Clean rebuild
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1 -Clean
```

## Register with `btick2`

Add `bml` under `dependsOn.repository` in your `btick2` config JSON (e.g. `~/.config/btick2/default.json`):

```json
{
  "dependsOn": {
    "repository": {
      "bml": { "path": "C:/edev/private_projects/bml/src" }
    }
  }
}
```

## Usage

```q
\l qlib.q
.import.require`bml

.bml.version[]
.bml.summary[]

n:.bml.dist.normal[0f;1f]
.bml.dist.cdf[n;-1 0 1]
.bml.dist.quantile[n;0.975]
.bml.dist.del n

s:.bml.seed.mt19937 1234
r:.bml.rand.normal[0f;1f]
x:.bml.rand.generate[s;r;1000]
.bml.stat.mean_and_sample_variance x
.bml.spfn.erf 0 1f
.bml.clearAll[]
```

See [qlib/bml/bml.md](qlib/bml/bml.md) for the complete API reference and [qlib/bml/tutorial/99.q](qlib/bml/tutorial/99.q) for a runnable walkthrough.

## Testing

Run the full modular `qtx` test suite via `btick2`:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\test.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\test.ps1 -BuildType Debug
powershell -ExecutionPolicy Bypass -File .\scripts\test.ps1 -File 002_dist
```


## Interactive Excel Showcase

An interactive, macro-free `mxl` + `mxr` (`ggplot2`) workbook calling `.bml.*` APIs directly lives in [excel_demo/README.md](excel_demo/README.md) (`excel_demo/bml_demo.xlsx`, default port `9101`).
