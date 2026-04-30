[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$enabled = Confirm-SecureBootUEFI
$enabledText = if ($enabled) { 'Enabled' } else { 'Disabled' }

$xml = ""
$xml += "<BOOTINFO>"
$xml += "<SECUREBOOT>" + $enabledText + "</SECUREBOOT>"
$xml += "</BOOTINFO>"

[Console]::WriteLine($xml)
