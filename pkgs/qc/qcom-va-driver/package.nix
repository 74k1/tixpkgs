{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  meson,
  ninja,
  pkg-config,
  glslang,
  addDriverRunpath,
  libva,
  libdrm,
  libglvnd,
  libgbm,
  vulkan-headers,
  vulkan-loader,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "qcom-va-driver";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "radxa-pkg";
    repo = "qcom-va-driver";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wIDy3Jd/9KNZWit1QMeVOqt0cGK+0uizjT+O3P+XUEU=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    glslang
    addDriverRunpath
  ];

  buildInputs = [
    libva
    libdrm
    libglvnd
    libgbm
    vulkan-headers
    vulkan-loader
  ];

  mesonFlags = [
    (lib.mesonEnable "gpu_copy" true)
    (lib.mesonEnable "cdsp_vpp" false)
    (lib.mesonEnable "vulkan_vpp" true)
  ];

  doCheck = true;

  postFixup = ''
    addDriverRunpath "$out/lib/dri/qcom_drv_video.so"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "VA-API backend for Qualcomm Iris via Linux V4L2 stateful M2M";
    homepage = "https://github.com/radxa-pkg/qcom-va-driver";
    changelog = "https://github.com/radxa-pkg/qcom-va-driver/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ _74k1 ];
    platforms = lib.platforms.linux;
  };
})
