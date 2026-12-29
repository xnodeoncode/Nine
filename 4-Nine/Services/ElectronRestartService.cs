using ElectronNET.API;
using ElectronNET.API.Entities;

namespace Nine.Services;

public static class ElectronRestartService
{
    public static void Relaunch()
    {
        string? portableExecutable = Environment.GetEnvironmentVariable("PORTABLE_EXECUTABLE_FILE");
        if (!string.IsNullOrWhiteSpace(portableExecutable) && File.Exists(portableExecutable))
        {
            Electron.App.Relaunch(new RelaunchOptions
            {
                ExecPath = portableExecutable
            });
        }
        else
        {
            Electron.App.Relaunch();
        }
    }
}
