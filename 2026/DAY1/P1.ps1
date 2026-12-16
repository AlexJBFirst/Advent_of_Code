[CmdletBinding()]
Param(
    [Parameter(ValueFromPipeline)][String]$FILE_NAME
)

[string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME
[hashtable]$IDs = @{}
[array]$Wanted_IDs = @()
[int]$line = 0
[Int64]$COUNT = 1

foreach ($line in [System.IO.File]::ReadAllLines($ABSOLUTE_PATH)){
    [int]$IDs[$line] += 1
}

[array]$Wanted_IDs = ($IDs.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 3).Key

foreach ($line in $Wanted_IDs){
    $COUNT *= $line
}

Write-Host "Sum of IDs multiplication is: $COUNT" -ForegroundColor Green
