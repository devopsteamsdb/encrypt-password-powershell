
function New-LocalEncryptionCert {
    <#
    .SYNOPSIS
        Creates a self-signed certificate for local encryption if it doesn't exist.
    .DESCRIPTION
        Checks for a certificate with Subject "CN=LocalEncryptionCert" in Cert:\LocalMachine\My.
        If not found, creates a new one with DocumentEncryption usage.
    #>
    [CmdletBinding()]
    param()

    $certSubject = "CN=LocalEncryptionCert"
    $certPath = "Cert:\LocalMachine\My"
    
    $cert = Get-ChildItem -Path $certPath | Where-Object { $_.Subject -eq $certSubject } -ErrorAction SilentlyContinue

    if (-not $cert) {
        Write-Verbose "Certificate not found. Creating new self-signed certificate..."
        # Create a new self-signed certificate with DocumentEncryption usage (Data Encipherment, Key Encipherment)
        $cert = New-SelfSignedCertificate -Subject "LocalEncryptionCert" `
            -CertStoreLocation $certPath `
            -KeyUsage KeyEncipherment, DataEncipherment `
            -Type DocumentEncryptionCert `
            -KeyAlgorithm RSA `
            -KeyLength 2048 `
            -NotAfter (Get-Date).AddYears(30)
        Write-Verbose "Certificate created: $($cert.Thumbprint)"
    }
    else {
        Write-Verbose "Certificate already exists: $($cert.Thumbprint)"
    }

    return $cert
}

function Protect-LocalString {
    <#
    .SYNOPSIS
        Encrypts a string using the local encryption certificate.
    .DESCRIPTION
        Encrypts a plaintext string using the "LocalEncryptionCert" certificate found in Cert:\LocalMachine\My.
        Returns the encrypted content as a single-line Base64 string.
    .PARAMETER Content
        The plaintext string to encrypt.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Content
    )

    $cert = New-LocalEncryptionCert
    if (-not $cert) {
        throw "Could not find or create encryption certificate."
    }

    # Protect-CmsMessage encrypts content using the public key of the certificate
    $encryptedContent = Protect-CmsMessage -Content $Content -To $cert
    
    # Convert CMS message (which has multiple lines) to a single Base64 string
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($encryptedContent)
    $base64 = [Convert]::ToBase64String($bytes)

    return $base64
}

function Unprotect-LocalString {
    <#
    .SYNOPSIS
        Decrypts a string using the local encryption certificate.
    .DESCRIPTION
        Decrypts a CMS message string. This requires the private key of the certificate to be available
        in the current user or local machine store (Protect-CmsMessage usually searches both).
    .PARAMETER Content
        The encrypted CMS message as a Base64 string.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Content
    )

    # Unprotect-CmsMessage automatically finds the certificate with the private key
    try {
        # Decode Base64 string back to CMS message format
        $bytes = [Convert]::FromBase64String($Content)
        $cmsMessage = [System.Text.Encoding]::UTF8.GetString($bytes)

        $decryptedContent = Unprotect-CmsMessage -Content $cmsMessage -ErrorAction Stop
        return $decryptedContent
    }
    catch {
        # Catch specific errors if needed, or re-throw
        throw "Failed to decrypt content: $_"
    }
}

Export-ModuleMember -Function New-LocalEncryptionCert, Protect-LocalString, Unprotect-LocalString
