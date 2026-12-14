using System;
using System.ComponentModel;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;

// env-check launcher: shim target for the env-check command. Runs env-check.ps1 beside it with Windows PowerShell 5.1
// and passes the calling shell's process name via -Caller. Detail: skill agent-workspace-global, FreeCLI CLI Shims.
static class Program
{
    [StructLayout(LayoutKind.Sequential)]
    struct PBI { public IntPtr Reserved1; public IntPtr PebBaseAddress; public IntPtr Reserved2_0; public IntPtr Reserved2_1; public IntPtr UniqueProcessId; public IntPtr InheritedFromUniqueProcessId; }
    [DllImport("ntdll.dll")] static extern int NtQueryInformationProcess(IntPtr h, int cls, ref PBI info, int len, out int ret);

    static int ParentOf(int pid)
    {
        try
        {
            using (Process p = Process.GetProcessById(pid))
            {
                PBI pbi = new PBI(); int ret;
                if (NtQueryInformationProcess(p.Handle, 0, ref pbi, Marshal.SizeOf(pbi), out ret) != 0) return 0;
                return pbi.InheritedFromUniqueProcessId.ToInt32();
            }
        }
        catch { return 0; }
    }

    static string Caller()
    {
        int pid = Process.GetCurrentProcess().Id;
        for (int i = 0; i < 5; i++)
        {
            pid = ParentOf(pid);
            if (pid <= 0) break;
            try
            {
                string name = Process.GetProcessById(pid).ProcessName;
                if (!name.StartsWith("env-check", StringComparison.OrdinalIgnoreCase) && !name.StartsWith("osh-shim", StringComparison.OrdinalIgnoreCase)) return name + ".exe";
            }
            catch { break; }
        }
        return "";
    }

    static int Main(string[] args)
    {
        string dir = AppDomain.CurrentDomain.BaseDirectory;
        string ps1 = Path.Combine(dir, "env-check.ps1");
        string ps = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.System), @"WindowsPowerShell\v1.0\powershell.exe");
        StringBuilder sb = new StringBuilder("-NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"" + ps1 + "\"");
        string c = Caller();
        if (c.Length > 0) sb.Append(" -Caller \"" + c + "\"");
        foreach (string a in args) sb.Append(" \"" + a.Replace("\"", "\\\"") + "\"");
        ProcessStartInfo psi = new ProcessStartInfo(ps, sb.ToString());
        psi.UseShellExecute = false;
        using (Process p = Process.Start(psi)) { p.WaitForExit(); return p.ExitCode; }
    }
}
