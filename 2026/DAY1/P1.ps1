[CmdletBinding()]
Param(
    [Parameter(ValueFromPipeline)][String]$FILE_NAME
)

[string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME
[hashtable]$IDs = @{}
[array]$Most_Common_IDs = @()
[int]$line = 0
[Int64]$COUNT = 1

foreach ($line in [System.IO.File]::ReadAllLines($ABSOLUTE_PATH)){
    if ( -not $IDs[$line]){
        $IDs[$Line] = 1
        continue
    }

    $IDs[$line] += 1
}

$Most_Common_IDs = (
    $IDs.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 3
).Key

foreach ($line in $Most_Common_IDs){
    $COUNT *= $line
}

Write-Host "Sum of IDs multiplication is: $COUNT" -ForegroundColor Green
