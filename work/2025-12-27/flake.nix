{
  description = "Python project";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/c8996fc1e6ef04c4049136c0363a8a4243f37c32";

  outputs = { nixpkgs, ... }: let
    system = "x86_64-linux";
    pkgs = import nixpkgs { inherit system; };
    
  in {
    devShells.${system}.default = pkgs.mkShell {
      
      nativeBuildInputs = [
        pkgs.uv

        # Python
        pkgs.python311
        pkgs.python311Packages.numpy # Consistence with ParaView 6
        pkgs.xorg.libX11
      ];
      
      shellHook = ''

        # glibc for VTK
        export LD_LIBRARY_PATH="${pkgs.stdenv.cc.cc.lib}/lib:$LD_LIBRARY_PATH"
        # X11 for VTK
        export LD_LIBRARY_PATH="${pkgs.xorg.libXrender}/lib:${pkgs.xorg.libXext}/lib:${pkgs.xorg.libX11}/lib:$LD_LIBRARY_PATH"
        # Pass informtation to VSCode. This will be picked up by Jupyter Notebooks opened in VSCode.
        echo "LD_LIBRARY_PATH=$LD_LIBRARY_PATH" > .env

        # Set up uv
        export UV_PYTHON="${pkgs.python311}/bin/python3"
        
        echo "Even with 'uv venv', this will create a venv with numpy. It is available in PYTHONPATH since nix exposes packages that way." 

        echo "To use Python venv, you can do"
        echo "uv sync && .venv/bin/python"
        echo
        echo "`source .venv/bin/activate` seems not to work due to trickiness with the Nix package manager."
      '';
    };
  };
}