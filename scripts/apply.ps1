# DopeHub demo tweak: show file name extensions in Windows Explorer (HKCU only).
# ASCII-only source for Windows PowerShell 5.1.
$ErrorActionPreference = 'Stop'
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
$dataDir = $env:DOPE_HUB_DATA_DIR
if ([string]::IsNullOrWhiteSpace($dataDir)) { throw 'DOPE_HUB_DATA_DIR is not set' }
New-Item -ItemType Directory -Force -Path $dataDir | Out-Null
$stateFile = Join-Path $dataDir 'state.json'

if (-not (Test-Path $stateFile)) {
    $current = (Get-ItemProperty -Path $key -Name HideFileExt -ErrorAction SilentlyContinue).HideFileExt
    if ($null -eq $current) { $current = 1 }
    @{ original_hide_file_ext = [int]$current } | ConvertTo-Json | Set-Content -Path $stateFile -Encoding UTF8
}

Set-ItemProperty -Path $key -Name HideFileExt -Value 0 -Type DWord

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

Write-Output 'File name extensions are now shown in Explorer.'
