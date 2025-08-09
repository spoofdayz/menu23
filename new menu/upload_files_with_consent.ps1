# Check for admin rights
$currentUser = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentUser.IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)) {
    Write-Host "Not running as Administrator. Restarting with elevated privileges..."
    Start-Process powershell "-ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

Add-Type -AssemblyName System.Windows.Forms

# Ask user to select files
$openFileDialog = New-Object System.Windows.Forms.OpenFileDialog
$openFileDialog.InitialDirectory = [Environment]::GetFolderPath("Desktop")
$openFileDialog.Filter = "All files (*.*)|*.*"
$openFileDialog.Multiselect = $true

if ($openFileDialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
    Write-Host "No files selected. Exiting."
    exit
}

$files = $openFileDialog.FileNames

# Your Discord webhook URL
$webhookUrl = 'https://discord.com/api/webhooks/1403876129676333118/Wra-AfcPDLOwmKlfQ1VYUbx_fcNlf-3pZoqf79I6Xca3ix-W-VL1Hak3GgeUX12PUdtD'

foreach ($file in $files) {
    try {
        Write-Host "Uploading file: $file"

        # Read file bytes
        $fileBytes = [System.IO.File]::ReadAllBytes($file)

        # Prepare multipart form data
        $boundary = [System.Guid]::NewGuid().ToString()
        $LF = "`r`n"
        $filename = [System.IO.Path]::GetFileName($file)
        $header = "--$boundary$LF" +
                  "Content-Disposition: form-data; name=`"file`"; filename=`"$filename`"$LF" +
                  "Content-Type: application/octet-stream$LF$LF"
        $footer = "$LF--$boundary--$LF"

        $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($header)
        $footerBytes = [System.Text.Encoding]::ASCII.GetBytes($footer)

        $bodyBytes = New-Object byte[] ($headerBytes.Length + $fileBytes.Length + $footerBytes.Length)
        [Array]::Copy($headerBytes, 0, $bodyBytes, 0, $headerBytes.Length)
        [Array]::Copy($fileBytes, 0, $bodyBytes, $headerBytes.Length, $fileBytes.Length)
        [Array]::Copy($footerBytes, 0, $bodyBytes, $headerBytes.Length + $fileBytes.Length, $footerBytes.Length)

        $webRequest = [System.Net.WebRequest]::Create($webhookUrl)
        $webRequest.Method = "POST"
        $webRequest.ContentType = "multipart/form-data; boundary=$boundary"
        $webRequest.ContentLength = $bodyBytes.Length

        $requestStream = $webRequest.GetRequestStream()
        $requestStream.Write($bodyBytes, 0, $bodyBytes.Length)
        $requestStream.Close()

        $response = $webRequest.GetResponse()
        $response.Close()

        Write-Host "Uploaded $filename successfully."
    }
    catch {
        Write-Warning "Failed to upload $file: $_"
    }
}

Write-Host "All selected files have been uploaded."
Pause
