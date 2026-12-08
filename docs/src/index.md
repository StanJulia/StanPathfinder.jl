# StanPathfinder

StanPathfinder.jl wraps `cmdstan`'s `pathfinder` method (Zhang, Carpenter,
Gelman and Vehtari, 2022, "Pathfinder: Parallel Quasi-Newton Variational
Inference"), a fast variational approximation to the posterior of a Stan
Language Program.

`CMDSTAN_HOME` is taken from the environment variable `CMDSTAN` (or
`JULIA_CMDSTAN_HOME`); use `set_cmdstan_home!` to set it otherwise.
StanPathfinder re-exports StanBase.

## API

```@autodocs
Modules = [StanPathfinder]
```
