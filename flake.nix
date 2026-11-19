{
  description = "Find movie posters and embed them as cover art in MKV and MP4 files";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      lib = nixpkgs.lib;
      # poster-embed relies on GNU coreutils behaviour and Linux paths
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      version = builtins.head (builtins.match ''.*VERSION="([^"]+)".*''
        (builtins.readFile ./poster-embed));

      runtimeDeps = pkgs: with pkgs; [
        bash
        coreutils
        curl
        ffmpeg-headless
        findutils
        gawk
        gnugrep
        gnused
        jq
        mkvtoolnix-cli
        util-linux # column
      ];
    in
    {
      packages = forAllSystems (pkgs: rec {
        poster-embed = pkgs.stdenvNoCC.mkDerivation {
          pname = "poster-embed";
          inherit version;
          src = self;

          nativeBuildInputs = [ pkgs.makeWrapper ];
          buildInputs = [ pkgs.bash ]; # for patchShebangs

          dontBuild = true;
          makeFlags = [ "PREFIX=$(out)" ];

          doCheck = true;
          nativeCheckInputs = runtimeDeps pkgs;
          checkPhase = ''
            runHook preCheck
            patchShebangs tests/run.sh poster-embed
            HOME=$TMPDIR bash tests/run.sh ./poster-embed
            runHook postCheck
          '';

          postInstall = ''
            wrapProgram $out/bin/poster-embed \
              --prefix PATH : ${lib.makeBinPath (runtimeDeps pkgs)}
          '';

          meta = {
            description = "Find movie posters and embed them as cover art in MKV and MP4 files";
            homepage = "https://github.com/code-IM-perfect/poster-embed";
            changelog = "https://github.com/code-IM-perfect/poster-embed/blob/v${version}/CHANGELOG.md";
            license = lib.licenses.mit;
            mainProgram = "poster-embed";
            platforms = lib.platforms.linux;
          };
        };
        default = poster-embed;
      });

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = lib.getExe self.packages.${pkgs.stdenv.hostPlatform.system}.poster-embed;
          meta.description = "Find movie posters and embed them as cover art";
        };
      });

      overlays.default = final: prev: {
        poster-embed = self.packages.${prev.stdenv.hostPlatform.system}.poster-embed;
      };

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = (runtimeDeps pkgs) ++ [ pkgs.shellcheck pkgs.gnumake ];
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
