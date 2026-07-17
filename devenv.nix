{ pkgs, lib, config, inputs, ... }: {
  packages = [
		pkgs.git
	];

	languages = {
		zig.enable = true;
	};

  scripts.welcome.exec = ''
    echo ENV: Zig / Raylib
    echo GIT: $(git --version)
		echo ZIG: $(zig version)
  '';

  enterShell = ''
    welcome
  '';

  enterTest = ''
    echo "Running tests"
    git --version | grep --color=auto "${pkgs.git.version}"
  '';
}
