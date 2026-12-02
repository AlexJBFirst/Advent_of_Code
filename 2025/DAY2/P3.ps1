[CmdletBinding()]
Param(
    [Parameter(ValueFromPipeline)][String]$FILE_NAME
)


process {
    [int64]$ID_COUNT = 0
    [string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME
    [array]$FILE_CONTENT = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH)
    foreach ($item in $($FILE_CONTENT -split "[`r`n,]+" | Where-Object { $_.Length -gt 0 })) {
        [int64]$FLOOR, [int64]$CEILING = $item -split '-'
        if ($FLOOR -gt $CEILING) {
            continue
        }

        for ($LENGTH = 1; $LENGTH -le 14; $LENGTH++) {
            [int]$multiplier = [Math]::Pow(10, $LENGTH) + 1
            [int]$minX = [Math]::Pow(10, $LENGTH - 1)
            [int]$maxX = [Math]::Pow(10, $LENGTH) - 1
            [int64]$minVal = $minX * $multiplier
            [int64]$maxVal = $maxX * $multiplier
            if ($minVal -gt $CEILING) {
                break
            }

            if ($maxVal -lt $FLOOR) {
                continue
            }

            [int]$startK = [Math]::Max($minX, [Math]::Ceiling($FLOOR / $multiplier))
            [int]$endK = [Math]::Min($maxX, [Math]::Floor($CEILING / $multiplier))
            if ($startK -le $endK) {
                [int]$count = ($endK - $startK) + 1
                [int]$sumX = $count * ($startK + $endK) / 2
                $ID_COUNT += ($sumX * $multiplier)
            }
        }
    }

    Write-Host "Invalid IDS SUM: $ID_COUNT" -ForegroundColor Green
}
