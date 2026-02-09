
Import-Module ./LocalEncryption.psm1 -Force

Write-Host "1. Testing Certification Creation or Retrieval..."
$cert = New-LocalEncryptionCert
if ($cert) {
    Write-Host "Certificate found/created: $($cert.Thumbprint)" -ForegroundColor Green
}
else {
    Write-Error "Failed to create/find certificate."
}

Write-Host "`n2. Testing Encryption..."
$plainText = "SuperSecretPassword!@#"
try {
    $encrypted = Protect-LocalString -Content $plainText
    Write-Host "Encryption successful." -ForegroundColor Green
    if ($encrypted -match "[\r\n]") {
        Write-Error "Encrypted content contains newlines! It should be a single line."
    }
    else {
        Write-Host "Encrypted content is a single line (Base64)." -ForegroundColor Green
    }
    Write-Host "Encrypted Content: $($encrypted)"
}
catch {
    Write-Error "Encryption failed: $_"
}

Write-Host "`n3. Testing Decryption..."
try {
    $decrypted = Unprotect-LocalString -Content $encrypted
    if ($decrypted -eq $plainText) {
        Write-Host "Decryption successful. Content matches original." -ForegroundColor Green
    }
    else {
        Write-Error "Decryption failed. Content does not match original."
    }
}
catch {
    Write-Error "Decryption failed with error: $_"
}
