[CmdletBinding()]
Param(
    [Parameter(ValueFromPipeline)][String]$FILE_NAME
)


begin {
    function file_parser(
        [String]$FILE_NAME
    ) {
        [string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME
        [array]$RANGEs = @()
        foreach ($string in [System.IO.File]::ReadAllLines($ABSOLUTE_PATH)) {
            if ($string -eq '') {
                break
            }

            [int64]$MIN, [int64]$MAX = $string -split "-"
            $RANGEs += , @($MIN, $MAX)
        }

        $RANGEs
    }


    function merger([array]$RANGEs) {
        [array]$MERGED = @()
        [int]$RANGEs_count = $RANGEs.count
        :main for ($a = 0; $a -lt $RANGEs_count; $a++) {
            [array]$RANGEs_a = $RANGEs[$a]
            [int64]$RANGEs_a_0 = $RANGEs_a[0]
            [int64]$RANGEs_a_1 = $RANGEs_a[1]
            foreach ($ITEM in $MERGED) {
                [int64]$ITEM_0 = $ITEM[0]
                [int64]$ITEM_1 = $ITEM[1]
                if ($RANGEs_a_0 -ge $ITEM_0) {
                    if ($RANGEs_a_1 -le $ITEM_1) {
                        continue main
                    }

                    if ($RANGEs_a_0 -le $ITEM_1) {
                        $ITEM[1] = $RANGEs_a_1
                        continue main
                    }
                }
            }

            $MERGED += , $RANGEs_a
        }

        $MERGED
    }
}


process {
    [array]$RANGEs = file_parser -FILE_NAME $FILE_NAME
    $RANGES = $RANGEs | Sort-Object -Property { $_[0][0] }
    [array]$MERGED = merger -RANGES $RANGES
    [int64]$SUM = 0
    foreach ($item in $MERGED) {
        [int64]$item_0 = $item[0]
        [int64]$item_1 = $item[1]
        $SUM += $item_1 - $item_0 + 1
    }

    Write-Host "There are $SUM available fresh ingredients" -ForegroundColor Green
}
