[CmdletBinding()]
Param(
    [Parameter(ValueFromPipeline)][String]$FILE_NAME
)


begin {
    function file_parser(
        [String]$FILE_NAME
    ) {
        [array]$RANGEs = @()
        [array]$IDs = @()
        [string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME
        foreach ($string in [System.IO.File]::ReadAllLines($ABSOLUTE_PATH)) {
            if ($string -match '^\d+-\d+') {
                [int64]$MIN, [int64]$MAX = $string -split "-"
                $RANGEs += , @($MIN, $MAX)
                continue
            }
            elseif ($string -eq '') {
                continue
            }

            $IDs += [int64]$string
        }

        $RANGEs, $IDs
    }


    function fresh_checker(
        [array]$RANGEs,
        [Int64]$ID
    ) {
        foreach ($RANGE in $RANGEs) {
            [int64]$RANGE_0 = $RANGE[0]
            [int64]$RANGE_1 = $RANGE[1]
            if ($ID -le $RANGE_1 -and $ID -ge $RANGE_0) {
                $true
            }
        }
    }
}


process {
    [int64]$SUM = 0
    [array]$RANGEs, [array]$IDs = file_parser -FILE_NAME $FILE_NAME
    foreach ($ID in $IDs) {
        [bool]$TEST = fresh_checker -ID $ID -RANGEs $RANGEs
        if ($TEST -eq $true) {
            $SUM++
        }
    }

    Write-Host "There are $SUM available fresh ingredients" -ForegroundColor Green
}
