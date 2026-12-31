{
  homeManager = { pkgs, ... }: {
    home.packages = [
      pkgs.go
      pkgs.gofumpt
      pkgs.golangci-lint
    ];

    programs.git.settings = {
      http."https://gopkg.in".followRedirects = true;
    };
  };
}
