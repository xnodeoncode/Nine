/****************************************************************************
 * @abstract
 * Fix to address the errors related to vaInitialize and Vulkan compatibility on Wayland
 * This script disables Vulkan features when running on Wayland to prevent compatibility issues.
 * 
 * [480160:1227/210705.445634:ERROR:media/gpu/vaapi/vaapi_wrapper.cc:1796]
 *                  vaInitialize failed: unknown libva error
 * [480160:1227/210705.450934:ERROR:ui/ozone/platform/wayland/gpu/wayland_surface_factory.cc:249]
 *                  '--ozone-platform=wayland' is not compatible with Vulkan. Consider switching to '--ozone-platform=x11' or disabling Vulkan
 * 
 * Copy it to the bin/.electron directory to apply the custom startup behavior.
 * <ItemGroup>
    <None Update="electron\custom_main.js">
      <CopyToOutputDirectory>PreserveNewest</CopyToOutputDirectory>
      <TargetPath>.electron\custom_main.js</TargetPath>
    </None>
   </ItemGroup>
 */
// electron/custom_main.js
module.exports.onStartup = function (host) {
  const { app } = require("electron");

  if (process.platform === "linux") {
    const isWayland =
      process.env.XDG_SESSION_TYPE === "wayland" ||
      Boolean(process.env.WAYLAND_DISPLAY);

    const hasOzoneOverride = app.commandLine.hasSwitch("ozone-platform");
    const hasFeatureOverride = app.commandLine.hasSwitch("enable-features");

    if (isWayland && !hasOzoneOverride && !hasFeatureOverride) {
      app.commandLine.appendSwitch(
        "disable-features",
        "Vulkan,DefaultANGLEVulkan,VulkanFromANGLE",
      );
    }
  }

  return true;
};
