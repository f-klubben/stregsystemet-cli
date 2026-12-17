{
  lib,
  stdenvNoCC,
  makeWrapper,
  python314,
  version ? "unstable",
}:

let
  pythonEnv = python314.withPackages (ps: [
    ps.requests
  ]);
in
stdenvNoCC.mkDerivation {
  pname = "stregsystemet-cli";
  inherit version;

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./main.py
      ./community_plugins
      ./LICENSE
    ];
  };

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;
  dontPatchShebangs = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 main.py "$out/libexec/stregsystemet-cli/main.py"
    install -Dm644 LICENSE "$out/share/licenses/stregsystemet-cli/LICENSE"
    install -d "$out/share/stregsystemet-cli/community_plugins"
    cp community_plugins/*.py "$out/share/stregsystemet-cli/community_plugins/"

    makeWrapper "${pythonEnv}/bin/python" "$out/bin/sts" \
      --add-flags "$out/libexec/stregsystemet-cli/main.py"

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    test -x "$out/bin/sts"
    cmp -s main.py "$out/libexec/stregsystemet-cli/main.py"
    "${pythonEnv}/bin/python" -W error -c '
    import pathlib, requests
    for f in [pathlib.Path("main.py"), *sorted(pathlib.Path("community_plugins").glob("*.py"))]:
        compile(f.read_text(encoding="utf-8"), str(f), "exec")
    '

    runHook postInstallCheck
  '';

  passthru = {
    python = pythonEnv;
  };

  meta = {
    description = "CLI for buying items in F-klubben's Stregsystemet at AAU";
    homepage = "https://github.com/f-klubben/stregsystemet-cli";
    license = lib.licenses.free;
    mainProgram = "sts";
    platforms = lib.platforms.unix;
  };
}
