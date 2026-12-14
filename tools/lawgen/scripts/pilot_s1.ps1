$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$exe = Join-Path $repo 'target\debug\lawgen.exe'
if (!(Test-Path -LiteralPath $exe)) { throw 'Build lawgen first (cargo build)' }
$out = Join-Path $repo 'out_s1'
$null = New-Item -ItemType Directory -Force -Path $out
$summary = [System.Collections.Generic.List[string]]::new()
$tab = [char]9
$summary.Add((@('mst','ef_yd','kind','law_name','law_id','articles','nodes','diagnostics','deterministic','exit') -join $tab))
$failed = $false
$kinds = @{}
foreach ($line in (Get-Content -Encoding UTF8 -LiteralPath (Join-Path $repo 'fixtures\pilot20.tsv'))) {
    $f = $line.Split($tab)
    $mst,$ef,$kind,$lawName = $f
    $stem = "${mst}_${ef}"
    $kinds[$stem] = $kind
    $html = Join-Path $repo "fixtures\web\$stem.html"
    $a = Join-Path $repo "target\pilot_s1\$stem\a"
    $b = Join-Path $repo "target\pilot_s1\$stem\b"
    & $exe parse --html $html --kind $kind --mst $mst --ef-yd $ef --out $a
    $code = $LASTEXITCODE
    if ($code -ne 0) {
        $summary.Add((@($mst,$ef,$kind,$lawName,'','','','','false',$code) -join $tab))
        $failed = $true
        continue
    }
    & $exe parse --html $html --kind $kind --mst $mst --ef-yd $ef --out $b
    $code = $LASTEXITCODE
    $same = $code -eq 0
    if ($same) {
        foreach ($name in @('nodes.jsonl','addenda.jsonl','headings.jsonl','diagnostics.jsonl','meta.json')) {
            $same = $same -and ((Get-FileHash -LiteralPath (Join-Path $a $name)).Hash -eq (Get-FileHash -LiteralPath (Join-Path $b $name)).Hash)
        }
    }
    $meta = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $a 'meta.json') | ConvertFrom-Json
    $summary.Add((@($mst,$ef,$kind,$lawName,$meta.law_id,$meta.articles,$meta.nodes,$meta.diagnostics,$same.ToString().ToLowerInvariant(),$code) -join $tab))
    if (!$same) { $failed = $true }
}
[IO.File]::WriteAllLines((Join-Path $out 'parse_pilot.tsv'), $summary, [Text.UTF8Encoding]::new($false))
$summary
foreach ($row in @('010513 289411 20261209','010817 292487 20261209','010820 291415 20261020')) {
    $id,$mst,$ef = $row.Split(' ')
    $stem = "${mst}_${ef}"
    $html = Join-Path $repo "fixtures\web\$stem.html"
    $mcp = Join-Path $repo "fixtures\mcp\$id\$stem"
    $graph = Join-Path $repo "fixtures\graph\$id\$stem\nodes.jsonl"
    & $exe compare-mcp --html $html --kind $kinds[$stem] --mst $mst --ef-yd $ef --mcp-dir $mcp --graph $graph --out (Join-Path $out "compare_$id")
    if ($LASTEXITCODE -ne 0) { $failed = $true }
}
if ($failed) { exit 1 }
exit 0
