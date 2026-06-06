param(
  [int]$Port = 4173
)

$ErrorActionPreference = "Stop"
$Root = (Resolve-Path (Split-Path -Parent $MyInvocation.MyCommand.Path)).Path
$Listener = [System.Net.Sockets.TcpListener]::new([Net.IPAddress]::Parse("127.0.0.1"), $Port)
$Listener.Start()
Write-Host "Serving $Root at http://127.0.0.1:$Port/"

$Types = @{
  ".html" = "text/html; charset=utf-8"
  ".css" = "text/css; charset=utf-8"
  ".js" = "application/javascript; charset=utf-8"
  ".xml" = "application/xml; charset=utf-8"
  ".txt" = "text/plain; charset=utf-8"
}

function Send-Response($Client, [int]$Status, [string]$Type, [byte[]]$Body) {
  $Reason = if ($Status -eq 200) { "OK" } elseif ($Status -eq 403) { "Forbidden" } else { "Not Found" }
  $Header = "HTTP/1.1 $Status $Reason`r`nContent-Type: $Type`r`nContent-Length: $($Body.Length)`r`nConnection: close`r`n`r`n"
  $Stream = $Client.GetStream()
  $HeaderBytes = [Text.Encoding]::ASCII.GetBytes($Header)
  $Stream.Write($HeaderBytes, 0, $HeaderBytes.Length)
  $Stream.Write($Body, 0, $Body.Length)
  $Stream.Flush()
}

try {
  while ($true) {
    $Client = $Listener.AcceptTcpClient()
    try {
      $Stream = $Client.GetStream()
      $Buffer = New-Object byte[] 8192
      $Read = $Stream.Read($Buffer, 0, $Buffer.Length)
      $Request = [Text.Encoding]::ASCII.GetString($Buffer, 0, $Read)
      $FirstLine = ($Request -split "`r?`n")[0]
      if ($FirstLine -notmatch "^GET\s+(\S+)") {
        Send-Response $Client 404 "text/plain; charset=utf-8" ([Text.Encoding]::UTF8.GetBytes("Not found"))
        continue
      }
      $PathPart = ($Matches[1] -split "\?")[0]
      $RequestPath = [Uri]::UnescapeDataString($PathPart.TrimStart("/"))
      if ([string]::IsNullOrWhiteSpace($RequestPath)) { $RequestPath = "index.html" }
      $LocalPath = Join-Path $Root $RequestPath
      if ((Test-Path $LocalPath -PathType Container)) { $LocalPath = Join-Path $LocalPath "index.html" }
      if (!(Test-Path $LocalPath -PathType Leaf)) {
        Send-Response $Client 404 "text/plain; charset=utf-8" ([Text.Encoding]::UTF8.GetBytes("Not found"))
        continue
      }
      $Resolved = (Resolve-Path $LocalPath).Path
      if (!$Resolved.StartsWith($Root)) {
        Send-Response $Client 403 "text/plain; charset=utf-8" ([Text.Encoding]::UTF8.GetBytes("Forbidden"))
        continue
      }
      $Ext = [IO.Path]::GetExtension($Resolved)
      $Type = if ($Types.ContainsKey($Ext)) { $Types[$Ext] } else { "application/octet-stream" }
      Send-Response $Client 200 $Type ([IO.File]::ReadAllBytes($Resolved))
    }
    finally {
      $Client.Close()
    }
  }
}
finally {
  $Listener.Stop()
}
