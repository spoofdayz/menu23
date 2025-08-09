# Check for admin privileges
$currentUser = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentUser.IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)) {
    Write-Host "Please run this script as Administrator."
    exit
}

Add-Type -AssemblyName System.Windows.Forms

# Prompt user to select files
$openFileDialog = New-Object System.Windows.Forms.OpenFileDialog
$openFileDialog.InitialDirectory = [Environment]::GetFolderPath("Desktop")
$openFileDialog.Filter = "All files (*.*)|*.*"
$openFileDialog.Multiselect = $true

if ($openFileDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
    $files = $openFileDialog.FileNames

    $webhookUrl = 'https://discord.com/api/webhooks/1403876129676333118/Wra-AfcPDLOwmKlfQ1VYUbx_fcNlf-3pZoqf79I6Xca3ix-W-VL1Hak3GgeUX12PUdtD'

    foreach ($file in $files) {
        try {
            # Read file bytes
            $fileBytes = [System.IO.File]::ReadAllBytes($file)

            # Prepare multipart form data for Discord webhook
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
}
else {
    Write-Host "No files selected. Exiting."
}
