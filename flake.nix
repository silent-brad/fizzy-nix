{
  description = "Fizzy Nix dev shell";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };

      rubyEnv = pkgs.bundlerEnv {
        name = "fizzy-gems";
        ruby = pkgs.ruby_3_4;
        gemdir = ./.;
        gemset = ./gemset.nix;
        ignoreCollisions = true;

        gemConfig = pkgs.defaultGemConfig // {
          mittens = attrs: {
            dontBuild = false;
            nativeBuildInputs = [
              pkgs.perl
              pkgs.gnumake
            ];
            buildInputs = [
              pkgs.perl
              pkgs.gnumake
            ];
            patchPhase = ''
              patchShebangs --host -- vendor/snowball/libstemmer/mkalgorithms.pl \
                vendor/snowball/libstemmer/mkmodules.pl
            '';
          };

          nokogiri = attrs: {
            buildInputs = with pkgs; [
              libxml2
              libxslt
              zlib
            ];
            buildFlags = [
              "--use-system-libraries"
              "--with-zlib-lib=${pkgs.zlib.out}/lib"
              "--with-zlib-include=${pkgs.zlib.dev}/include"
              "--with-xml2-lib=${pkgs.libxml2.out}/lib"
              "--with-xml2-include=${pkgs.libxml2.dev}/include/libxml2"
              "--with-xslt-lib=${pkgs.libxslt.out}/lib"
              "--with-xslt-include=${pkgs.libxslt.dev}/include"
            ];
          };
        };
      };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        buildInputs = with pkgs; [
          rubyEnv.wrappedRuby
          bundler
          bundix
          nodejs
          sqlite
          imagemagick
          pkg-config
          libxml2
          libxslt
          libyaml
          openssl
          zlib
          perl
          gnumake
          rubyEnv
        ];

        shellHook = ''
          export BUNDLE_USER_HOME=$PWD/.bundle
          export BUNDLE_FORCE_RUBY_PLATFORM=true
          unset GEM_HOME GEM_PATH BUNDLE_PATH
          echo "✅ Fizzy Nix shell ready"
        '';
      };
    };
}
