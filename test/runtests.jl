using StanPathfinder
using Statistics, Test
using StanIO

if haskey(ENV, "JULIA_CMDSTAN_HOME") || haskey(ENV, "CMDSTAN")

  bernoulli_model = "
  data {
    int<lower=1> N;
    array[N] int<lower=0,upper=1> y;
  }
  parameters {
    real<lower=0,upper=1> theta;
  }
  model {
    theta ~ beta(1,1);
    y ~ bernoulli(theta);
  }
  ";

  bernoulli_data = Dict("N" => 10, "y" => [0, 1, 0, 1, 0, 0, 0, 0, 0, 1])

  # Exact posterior is Beta(1 + 3, 1 + 7) = Beta(4, 8)
  post_mean = 4 / 12
  post_sd = sqrt(4 * 8 / (12^2 * 13))

  @testset "StanPathfinder" begin

    @testset "Bernoulli, 1 chain" begin
      sm = PathfinderModel("bernoulli", bernoulli_model)
      @test sm.num_chains == 1

      rc = stan_pathfinder(sm; data=bernoulli_data, seed=[123])
      @test length(rc) == 1
      @test all(success.(rc))

      if all(success.(rc))
        a3d, cnames = read_pathfinder(sm)
        @test cnames == ["lp_approx__", "lp__", "path__", "theta"]
        @test size(a3d) == (sm.num_draws, length(cnames), 1)

        theta = a3d[:, findfirst(==("theta"), cnames), 1]
        @test all(0 .< theta .< 1)
        @test mean(theta) ≈ post_mean atol=0.03
        @test std(theta) ≈ post_sd atol=0.03

        profile_df = create_pathfinder_profile_df(sm)
        @test length(profile_df) == 1
        df = profile_df[1]
        @test size(df) == (sm.num_paths, 13)
        @test "Best_ELBO" in names(df)
        @test all(df.best_iter .>= 1)
        @test all(isfinite, df.elbo)
        @test all(df.evaluations .> 0)
      end
    end

    @testset "Bernoulli, 2 chains" begin
      sm = PathfinderModel("bernoulli2", bernoulli_model)
      rc = stan_pathfinder(sm; data=bernoulli_data, num_chains=2, seed=[123, 456])
      @test sm.num_chains == 2
      @test length(rc) == 2
      @test all(success.(rc))

      if all(success.(rc))
        a3d, cnames = read_pathfinder(sm)
        @test size(a3d) == (sm.num_draws, length(cnames), 2)
        theta = a3d[:, findfirst(==("theta"), cnames), :]
        @test mean(theta) ≈ post_mean atol=0.03
        @test length(create_pathfinder_profile_df(sm)) == 2
      end
    end

  end

else
    println("\nCMDSTAN or JULIA_CMDSTAN_HOME not set. Skipping tests")
end
