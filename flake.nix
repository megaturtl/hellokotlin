{
  description = "Minimal Kotlin dev environment with Gradle and IntelliJ IDEA";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
    # gradle, kotlin, and the IDE all build against this JDK version
      javaVersion = 25;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          let
            pkgs = import nixpkgs {
              inherit system;          
              config.allowUnfree = true;
            };
            jdk = pkgs."jdk${toString javaVersion}";
            gradle = pkgs.gradle.override { java = jdk; };
            kotlin = pkgs.kotlin.override { jre = jdk; };
          in
          f { inherit system pkgs jdk gradle kotlin; }
        );
    in
    {
      devShells = forAllSystems (
        { pkgs, jdk, gradle, kotlin, ... }:
        {
          default = pkgs.mkShell {
            packages = [
              jdk
              gradle
              kotlin
              pkgs.jetbrains.idea
            ];

            # Point command line tools at the pinned JDK.
            JAVA_HOME = "${jdk.home}";

            # Expose the JDK at a stable path so IntelliJ can point at it
            # without breaking on every store rebuild.
            shellHook = ''
              mkdir -p .idea-env
              ln -sfn "${jdk.home}" .idea-env/jdk
            '';
          };
        }
      );

      # `nix run` runs the project's Gradle wrapper. This is the flake native
      # equivalent of a build alias. Inside the dev shell you can also just
      # run `gradle build` or `./gradlew build` directly.
      apps = forAllSystems (
        { pkgs, jdk, ... }:
        let
          build = pkgs.writeShellScript "build" ''
            export JAVA_HOME="${jdk.home}"
            exec ./gradlew build "$@"
          '';
        in
        {
          default = {
            type = "app";
            program = "${build}";
          };
        }
      );

      formatter = forAllSystems ({ pkgs, ... }: pkgs.nixfmt);
    };
}
