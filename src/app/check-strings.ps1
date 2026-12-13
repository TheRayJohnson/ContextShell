<#
.SYNOPSIS
  Lists UI strings that have no translation, and translations whose {0} placeholders don't match.
.DESCRIPTION
  Looks at text written in XAML and at L.T("...") / L.F("...") calls. Strings that reach L.T through a
  variable (theme options, menu sections) aren't found; check those on screen.
#>
$ErrorActionPreference = 'Stop'
$problems = 0

$used = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
$files = Get-ChildItem $PSScriptRoot -Recurse -Include *.cs, *.xaml | Where-Object FullName -notmatch '[\\/]obj[\\/]'
foreach($file in $files) {
	$text = Get-Content $file -Raw
	if($file.Extension -eq '.xaml') {
		foreach($m in [regex]::Matches($text, '\s(?:Text|Content|ToolTip|Title|AutomationProperties\.Name)="([^"{]*)"')) {
			$value = [Net.WebUtility]::HtmlDecode($m.Groups[1].Value)
			# Skip icon glyphs, separators and names that stay as they are.
			if($value -match '[A-Za-z]{2}' -and $value -cnotin 'ContextShell', 'GitHub') { [void]$used.Add($value) }
		}
	}
	else {
		foreach($m in [regex]::Matches($text, '\bL\.[TF]\(\s*"((?:[^"\\]|\\.)*)"')) {
			[void]$used.Add([regex]::Unescape($m.Groups[1].Value))
		}
	}
}

foreach($lang in Get-ChildItem (Join-Path $PSScriptRoot 'Common\Lang') -Filter *.txt) {
	$table = [Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
	foreach($line in Get-Content $lang -Encoding UTF8) {
		if($line.StartsWith('#') -or -not $line.Contains("`t")) { continue }
		$english, $translation = $line -split "`t", 2
		$table[$english] = $translation
		$want = [regex]::Matches($english, '\{\d+\}').Value | Sort-Object
		$have = [regex]::Matches($translation, '\{\d+\}').Value | Sort-Object
		if("$want" -ne "$have") { Write-Host "$($lang.Name): placeholders differ: $english"; $problems++ }
	}
	foreach($s in $used) {
		if(-not $table.ContainsKey($s)) { Write-Host "$($lang.Name): no translation: $s"; $problems++ }
	}
}

Write-Host "$($used.Count) strings checked, $problems problem(s)."
exit [int]($problems -gt 0)
