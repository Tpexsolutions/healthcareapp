param(
  [Parameter(Mandatory = $false)]
  [string]$Root = (Resolve-Path ".").Path,

  [Parameter(Mandatory = $false)]
  [switch]$DryRun,

  [Parameter(Mandatory = $false)]
  [switch]$ListChanges,

  [Parameter(Mandatory = $false)]
  [switch]$IncludeVendor
)

$ErrorActionPreference = "Stop"

function Normalize-Path([string]$p) {
  return ($p -replace "\\", "/").ToLowerInvariant()
}

$rootPath = (Resolve-Path $Root).Path
$rootNorm = Normalize-Path $rootPath

$extensions = @(".js", ".mjs", ".cjs", ".ts", ".tsx", ".dart")

$excludeSubstrings = @(
  "/node_modules/",
  "/build/",
  "/.dart_tool/",
  "/.kotlin/",
  "/ios/",
  "/android/",
  "/windows/",
  "/macos/",
  "/linux/",
  "/pods/",
  "/runner.xcodeproj/",
  "/runner.xcworkspace/",
  "/.git/"
)

function Should-ProcessFile([string]$fullPath) {
  $p = Normalize-Path $fullPath
  if (-not $p.StartsWith($rootNorm)) { return $false }

  $ext = [System.IO.Path]::GetExtension($fullPath).ToLowerInvariant()
  if (-not ($extensions -contains $ext)) { return $false }

  if (-not $IncludeVendor) {
    foreach ($needle in $excludeSubstrings) {
      if ($p.Contains($needle)) { return $false }
    }
  }

  return $true
}

function Get-FileStyle([string]$fullPath) {
  $ext = [System.IO.Path]::GetExtension($fullPath).ToLowerInvariant()
  if ($ext -eq ".dart") { return "dart" }
  return "js"
}

function Has-HeaderComment([string]$text, [string]$style) {
  $lines = $text -split "`r?`n"
  $i = 0
  while ($i -lt $lines.Length -and [string]::IsNullOrWhiteSpace($lines[$i])) { $i++ }
  if ($i -ge $lines.Length) { return $true }

  $first = $lines[$i].TrimStart()
  if ($style -eq "dart") {
    return ($first.StartsWith("///") -or $first.StartsWith("//") -or $first.StartsWith("/*"))
  }

  return ($first.StartsWith("/**") -or $first.StartsWith("//") -or $first.StartsWith("/*"))
}

function Insert-Header([string]$text, [string]$style, [string]$relativePath) {
  if (Has-HeaderComment $text $style) { return $text }

  if ($style -eq "dart") {
    $header = @(
      "// $relativePath",
      "//",
      "// Auto-generated documentation comments.",
      ""
    ) -join "`n"
    return $header + $text
  }

  $header = @(
    "/**",
    " * $relativePath",
    " *",
    " * Auto-generated documentation comments.",
    " */",
    ""
  ) -join "`n"
  return $header + $text
}

function Normalize-DartAutoHeader([string]$text) {
  $lines = $text -split "`r?`n"
  if ($lines.Length -lt 3) { return $text }

  $l0 = $lines[0].TrimStart()
  $l1 = $lines[1].TrimStart()
  $l2 = $lines[2].TrimStart()

  $isOldHeader = $l0.StartsWith("/// ") -and $l1 -eq "///" -and $l2 -eq "/// Auto-generated documentation comments."
  if (-not $isOldHeader) { return $text }

  $lines[0] = $lines[0] -replace '^\s*///\s*', '// '
  $lines[1] = $lines[1] -replace '^\s*///\s*$', '//'
  $lines[2] = $lines[2] -replace '^\s*///\s*', '// '

  return ($lines -join "`n")
}

function Remove-MisplacedDartAutoDocComments([string]$text) {
  $lines = $text -split "`r?`n"
  if ($lines.Length -lt 2) { return $text }

  $out = New-Object System.Collections.Generic.List[string]

  for ($i = 0; $i -lt $lines.Length; $i++) {
    $line = $lines[$i]
    $trim = $line.TrimStart()

    # Removes auto comments that were incorrectly inserted before return statements,
    # e.g. `/// MediaType.` before `return MediaType(...)`.
    if ($trim -match '^///\s+([A-Za-z0-9_]+)\.$') {
      $name = $Matches[1]
      $j = $i + 1
      while ($j -lt $lines.Length -and [string]::IsNullOrWhiteSpace($lines[$j])) { $j++ }

      if ($j -lt $lines.Length) {
        $nextTrim = $lines[$j].TrimStart()
        if ($nextTrim -match ('^return\s+' + [regex]::Escape($name) + '\s*\(')) {
          continue
        }
      }
    }

    $out.Add($line)
  }

  return ($out -join "`n")
}

function Preceded-ByDocComment([string[]]$lines, [int]$index) {
  $j = $index - 1
  while ($j -ge 0 -and [string]::IsNullOrWhiteSpace($lines[$j])) { $j-- }
  if ($j -lt 0) { return $false }
  $t = $lines[$j].TrimStart()
  return ($t.StartsWith("/**") -or $t.StartsWith("///") -or $t.StartsWith("//"))
}

function Add-JsDoc([string]$text) {
  $lines = $text -split "`r?`n"
  $out = New-Object System.Collections.Generic.List[string]

  for ($i = 0; $i -lt $lines.Length; $i++) {
    $line = $lines[$i]

    $func = $null
    if ($line -match '^\s*export\s+(?:default\s+)?(?:async\s+)?function\s+([A-Za-z0-9_$]+)\s*\(') { $func = $Matches[1] }
    elseif ($line -match '^\s*(?:async\s+)?function\s+([A-Za-z0-9_$]+)\s*\(') { $func = $Matches[1] }

    $cls = $null
    if (-not $func -and $line -match '^\s*export\s+(?:default\s+)?class\s+([A-Za-z0-9_$]+)\b') { $cls = $Matches[1] }
    elseif (-not $func -and $line -match '^\s*class\s+([A-Za-z0-9_$]+)\b') { $cls = $Matches[1] }

    if (($func -or $cls) -and -not (Preceded-ByDocComment $lines $i)) {
      $name = $(if ($func) { $func } else { $cls })
      $indent = ($line -replace '^(\s*).*$', '$1')
      $out.Add("$indent/**")
      $out.Add("$indent * $name.")
      $out.Add("$indent */")
    }

    $out.Add($line)
  }

  return ($out -join "`n")
}

function Add-DartDoc([string]$text) {
  $lines = $text -split "`r?`n"
  $out = New-Object System.Collections.Generic.List[string]

  for ($i = 0; $i -lt $lines.Length; $i++) {
    $line = $lines[$i]

    $trim = $line.TrimStart()
    if ($trim.StartsWith("return ")) {
      $out.Add($line)
      continue
    }

    $name = $null
    if ($line -match '^\s*class\s+([A-Za-z0-9_]+)\b') {
      $name = $Matches[1]
    }
    elseif ($line -match '^\s*(?:@override\s*)?(?:static\s+)?(?:const\s+)?(?:factory\s+)?(?:Future<.*?>|Future|Stream<.*?>|Stream|void|int|double|num|String|bool|Widget|dynamic|[A-Z][A-Za-z0-9_<>?,\s]*)\s+([A-Za-z0-9_]+)\s*\([^;]*\)\s*(?:\{|=>)') {
      $name = $Matches[1]
      if (@("if", "for", "while", "switch", "catch").Contains($name)) { $name = $null }
    }

    if ($name -and -not (Preceded-ByDocComment $lines $i)) {
      $indent = ($line -replace '^(\s*).*$', '$1')
      $out.Add("$indent/// $name.")
    }

    $out.Add($line)
  }

  return ($out -join "`n")
}

$files = Get-ChildItem -Path $rootPath -Recurse -File

$changed = 0
$considered = 0

foreach ($f in $files) {
  if (-not (Should-ProcessFile $f.FullName)) { continue }

  $considered++
  $rel = Resolve-Path -LiteralPath $f.FullName | ForEach-Object {
    $_.Path.Substring($rootPath.Length).TrimStart('\', '/')
  }

  $originalRaw = Get-Content -LiteralPath $f.FullName -Raw
  $raw = $originalRaw
  $style = Get-FileStyle $f.FullName

  if ($style -eq "dart") {
    $raw = Normalize-DartAutoHeader $raw
    $raw = Remove-MisplacedDartAutoDocComments $raw
  }

  $updated = Insert-Header $raw $style $rel
  if ($style -eq "dart") {
    $updated = Add-DartDoc $updated
  } else {
    $updated = Add-JsDoc $updated
  }

  if ($updated -ne $originalRaw) {
    $changed++
    if ($DryRun) {
      if ($ListChanges) {
        Write-Host "[DRY-RUN] Would update: $rel"
      }
    } else {
      Set-Content -LiteralPath $f.FullName -Value $updated -NoNewline
      if ($ListChanges) {
        Write-Host "Updated: $rel"
      }
    }
  }
}

Write-Host "Done. Considered: $considered; Changed: $changed; DryRun: $DryRun; IncludeVendor: $IncludeVendor"
