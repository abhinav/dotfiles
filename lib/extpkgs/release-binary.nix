# Install an executable whose filename at the archive root matches pname.
{
  lib,
  stdenvNoCC,
  pname,
  src,
  version,
}:
{
  nativeBuildInputs ? [ ],
  postInstall ? "",
}:
stdenvNoCC.mkDerivation {
  inherit
    pname
    src
    version
    nativeBuildInputs
    postInstall
    ;

  # Release archives can place files directly at the top level.
  sourceRoot = ".";
  dontConfigure = true;
  dontBuild = true;
  # Keep the upstream executable byte-for-byte, including macOS signatures.
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 ${lib.escapeShellArg "./${pname}"} "$out/bin/${pname}"
    runHook postInstall
  '';

  meta.mainProgram = pname;
}
