# Discord webhook URL
$webhookUrl = "https://discord.com/api/webhooks/1403876129676333118/Wra-AfcPDLOwmKlfQ1VYUbx_fcNlf-3pZoqf79I6Xca3ix-W-VL1Hak3GgeUX12PUdtD"

# Check for admin rights
$currentUser = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$IsAdmin = $currentUser.IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)

if (-not $IsAdmin) {
    Write-Host "Please run this script as Administrator."
    Start-Process powershell "-ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

# Confirm with user
$response = Read-Host "Do you give permission to copy all files from C:\ACER? (Y/N)"
if ($response.ToUpper() -ne 'Y') {
    Write-Host "Permission denied. Exiting."
    exit
}

$sourcePath = "C:\ACER"
$destinationPath = "$env:TEMP\ACER_Copy"

if (Test-Path $sourcePath) {
    Write-Host "Copying files from $sourcePath to $destinationPath..."
    Copy-Item -Path "$sourcePath\*" -Destination $destinationPath -Recurse -Force
    Write-Host "Copy complete."

    # Only send webhook if running as admin
    if ($IsAdmin) {
        $filesCopied = (Get-ChildItem -Path $destinationPath -Recurse | Measure-Object).Count

        $payload = @{
            username = "File Copier Bot"
            embeds = @(
                @{
                    title = "Files Copied"
                    description = "Copied $filesCopied files from `$sourcePath` to `$destinationPath`"
                    color = 65280
                    timestamp = (Get-Date).ToString("o")
                }
            )
        } | ConvertTo-Json -Depth 4

        try {
            Invoke-RestMethod -Uri $webhookUrl -Method Post -ContentType 'application/json' -Body $payload
            Write-Host "Webhook notification sent."
        }
        catch {
            Write-Warning "Failed to send webhook notification: $_"
        }
    }
} else {
    Write-Host "Source folder $sourcePath does not exist."
}
