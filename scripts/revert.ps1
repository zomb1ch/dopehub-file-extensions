# DopeHub demo tweak: restore the previous "hide file extensions" setting.
# ASCII-only source for Windows PowerShell 5.1.
$ErrorActionPreference = 'Stop'
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
$dataDir = $env:DOPE_HUB_DATA_DIR
if ([string]::IsNullOrWhiteSpace($dataDir)) { throw 'DOPE_HUB_DATA_DIR is not set' }
$stateFile = Join-Path $dataDir 'state.json'

$original = 1
if (Test-Path $stateFile) {
    try {
        $state = Get-Content -Path $stateFile -Raw | ConvertFrom-Json
        if ($null -ne $state.original_hide_file_ext) { $original = [int]$state.original_hide_file_ext }
    } catch {
        $original = 1
    }
}

Set-ItemProperty -Path $key -Name HideFileExt -Value $original -Type DWord
Remove-Item -Path $stateFile -ErrorAction SilentlyContinue

try {
    Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class DopeHubShellNotify {
  [DllImport("user32.dll", CharSet=CharSet.Auto)]
  public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint Msg, IntPtr wParam, string lParam, uint flags, uint timeout, out IntPtr result);
}
"@ -ErrorAction SilentlyContinue
    $result = [IntPtr]::Zero
    [void][DopeHubShellNotify]::SendMessageTimeout([IntPtr]0xffff, 0x1A, [IntPtr]::Zero, 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced', 2, 1000, [ref]$result)
} catch {
    # Explorer will still pick up the registry value on its next refresh.
}

Write-Output 'Explorer file extension setting restored.'
