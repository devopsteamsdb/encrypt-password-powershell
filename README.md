# PowerShell Local Encryption

Methods to encrypt strings (like passwords) using a local self-signed certificate. This allows you to store encrypted secrets in scripts or configuration files that can only be decrypted on the specific machine where they were encrypted.

## Prerequisities

*   **Administrator Privileges**: You must run PowerShell as Administrator to create the certificate and access the `LocalMachine` store.
*   **Machine-Bound Security**: The encryption is tied to the machine's specific certificate. Copying the script or encrypted data to another machine **will not work** unless you export/import the private key (which defeats the purpose of local-only security).

## Usage

### Import the Module

```powershell
Import-Module .\LocalEncryption.psm1
```

### Encrypt a String

Generates a single-line Base64 encoded string.

```powershell
$secret = "MySuperSecretPassword"
$encrypted = Protect-LocalString -Content $secret
$encrypted | Out-File "secret.txt"
```

### Decrypt a String

Reads the Base64 string and decrypts it.

```powershell
$content = Get-Content "secret.txt" -Raw
$decrypted = Unprotect-LocalString -Content $content
Write-Host "Decrypted: $decrypted"
```

## Functions

*   `New-LocalEncryptionCert`: (Internal) Creates/Retrieves the self-signed certificate in `Cert:\LocalMachine\My`. Validity: 30 years.
*   `Protect-LocalString`: Encrypts text -> Base64.
*   `Unprotect-LocalString`: Decrypts Base64 -> text.

## Files

*   `LocalEncryption.psm1`: The main module file.
*   `Test-Encryption.ps1`: A script to verify functionality (Run as Admin).
