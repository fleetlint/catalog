# Credo (see https://fleetlint.org/stacks/#elixir). Written by fleetlint fix; adjust freely.
# Checks not named here run with Credo's defaults.
%{
  configs: [
    %{
      name: "default",
      strict: true,
      files: %{
        included: ["lib/", "test/", "config/", "apps/*/lib/", "apps/*/test/"],
        excluded: [~r"/_build/", ~r"/deps/"]
      },
      checks: %{
        extra: [
          {Credo.Check.Refactor.CyclomaticComplexity, max_complexity: 15},
          {Credo.Check.Warning.IoInspect, []}
        ]
      }
    }
  ]
}
