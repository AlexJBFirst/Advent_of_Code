[CmdletBinding()]
param (
    [Parameter(ValueFromPipeline)][String]$FILE_NAME
)


begin {
    function file_parser(
        [string]$FILE_NAME
    ) {
        [string]$ABSOLUTE_PATH_TO_FILE = Resolve-Path $FILE_NAME
        [array]$FILE_CONTENT = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH_TO_FILE)
        [int]$ELEMENT_COUNT = $FILE_CONTENT.count

        $FILE_CONTENT, $ELEMENT_COUNT
    }


    function squares_calculator(
        [array]$MAP,
        [int]$ELEMENT_COUNT
    ) {
        [string]$ROW = $null
        [char]$COLUMN = $null
        [int]$LAST_ELEMENT = $ELEMENT_COUNT - 2
        [int]$SUM = 0
        for ([int]$irow = 0; $irow -le $LAST_ELEMENT; $irow++) {
            $ROW = $MAP[$irow]
            for ([int]$icolumn = 0; $icolumn -le $LAST_ELEMENT; $icolumn++) {
                $COLUMN = $ROW[$icolumn]
                if ($COLUMN -eq '.') {
                    continue
                }

                if ($icolumn -gt $irow) {
                    [int]$MAX_Index = $ELEMENT_COUNT - $icolumn
                }
                else {
                    [int]$MAX_Index = $ELEMENT_COUNT - $irow
                }

                for ([int]$pos = 1; $pos -lt $MAX_Index; $pos++) {
                    [char]$S1 = $ROW[$icolumn + $pos]
                    if ($S1 -eq '.') {
                        continue
                    }

                    [char]$S2 = $MAP[$irow + $pos][$icolumn]
                    if ($S2 -eq '.') {
                        continue
                    }

                    [char]$S3 = $MAP[$irow + $pos][$icolumn + $pos]
                    if ($S3 -eq '.') {
                        continue
                    }

                    $SUM++
                }
            }
        }

        $SUM
    }
}


process {
    [array]$MAP, [int]$ELEMENT_COUNT = file_parser -FILE_NAME $FILE_NAME
    [int]$SUM = squares_calculator -MAP $MAP -ELEMENT_COUNT $ELEMENT_COUNT
    Write-Host "There are $SUM squares in the map" -ForegroundColor Green
}
