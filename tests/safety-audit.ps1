$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$readmePath = Join-Path $root 'README.md'
if (-not (Test-Path $readmePath)) { throw 'README.md is missing' }
$text = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath

$requiredHeadings = [ordered]@{
  'Research' = '(?m)^### Research[ \t]*\r?$'
  'Demo generation' = '(?m)^### Demo generation[ \t]*\r?$'
  'Human review' = '(?m)^### Human review[ \t]*\r?$'
  'Outreach' = '(?m)^### Outreach[ \t]*\r?$'
  'Privacy and safety' = '(?m)^## Privacy and safety[ \t]*\r?$'
}

$previousHeadingIndex = -1
foreach ($heading in $requiredHeadings.GetEnumerator()) {
  $match = [regex]::Match($text, $heading.Value)
  if (-not $match.Success) { throw "Missing Markdown heading: $($heading.Key)" }
  if ($match.Index -le $previousHeadingIndex) { throw "Case-study heading is out of order: $($heading.Key)" }
  $previousHeadingIndex = $match.Index
}

$sensitivePatterns = [ordered]@{
  'email address' = '(?i)\b[A-Z0-9._%+-]+@[A-Z0-9-]+(?:\.[A-Z0-9-]+)+\b'
  'international phone number' = '(?<!\w)\+(?:[\s().-]*\d){7,15}(?![\s().-]*\d)'
  'cookie, session, or token assignment' = '(?im)\b(?:[A-Z0-9_-]*(?:cookie|session|token)[A-Z0-9_-]*|client[_-]?secret)\s*[:=]\s*\S+'
  'GitHub token' = '(?i)\b(?:gh[pousr]_[A-Z0-9]{20,}|github_pat_[A-Z0-9_]{20,})\b'
  'Slack token' = '\bxox[baprs]-[0-9A-Za-z-]{10,}\b'
  'AWS access key' = '\b(?:AKIA|ASIA)[A-Z0-9]{16}\b'
  'AWS credential assignment' = '(?im)\bAWS_(?:ACCESS_KEY_ID|SECRET_ACCESS_KEY|SESSION_TOKEN)\s*[:=]\s*\S+'
  'Google API key' = '\bAIza[0-9A-Za-z_-]{20,}\b'
  'OpenAI-style key' = '\bsk-[0-9A-Za-z_-]{16,}\b'
  'API-key assignment' = '(?im)\b[A-Z0-9_-]*API[_-]?KEY[A-Z0-9_-]*\s*[:=]\s*\S+'
  'bearer token' = '(?i)\bBearer\s+\S+'
  'private-key header' = '(?i)-----BEGIN(?: [A-Z0-9]+)* PRIVATE KEY-----'
}

foreach ($sensitivePattern in $sensitivePatterns.GetEnumerator()) {
  if ($text -match $sensitivePattern.Value) {
    throw "Sensitive content detected: $($sensitivePattern.Key)"
  }
}

$rootFullPath = [System.IO.Path]::GetFullPath($root).TrimEnd('\', '/')
$rootPrefix = $rootFullPath + [System.IO.Path]::DirectorySeparatorChar
$allowedPaths = @('README.md', 'tests/safety-audit.ps1')
$unexpected = foreach ($file in Get-ChildItem -LiteralPath $rootFullPath -Recurse -File -Force) {
  $fullPath = [System.IO.Path]::GetFullPath($file.FullName)
  if (-not $fullPath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "File resolved outside repository root: $fullPath"
  }

  $relativePath = $fullPath.Substring($rootPrefix.Length).Replace('\', '/')
  if ($relativePath.StartsWith('.git/', [System.StringComparison]::OrdinalIgnoreCase)) { continue }
  if ($allowedPaths -cnotcontains $relativePath) { $relativePath }
}
if ($unexpected) { throw "Unexpected public files: $($unexpected -join ', ')" }

Write-Output 'Case-study safety audit passed.'
