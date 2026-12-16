{
  description = "Local LLM sandbox: llama.cpp (Vulkan/RADV) for AMD RDNA4 16GB";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      llama = pkgs.llama-cpp.override { vulkanSupport = true; };
    in {
      packages.${system} = { inherit llama; opencode = pkgs.opencode; };
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          llama
          pkgs.vulkan-tools
          pkgs.python3Packages.huggingface-hub
          pkgs.curl
          pkgs.jq
          pkgs.opencode
        ];
        shellHook = ''
          if [ -x ./run.sh ] && [ -f ./flake.nix ]; then
            export HF_HOME="$PWD/.hf"
            export MODELS="$PWD/models"
            mkdir -p "$MODELS"
          fi
          echo "llama.cpp (Vulkan) ready: llama-cli / llama-server / llama-bench. Models in \$MODELS"
        '';
      };
    };
}
