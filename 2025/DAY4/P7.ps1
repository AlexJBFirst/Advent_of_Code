[CmdletBinding()]
Param(
    [Parameter(ValueFromPipeline)][String]$FILE_NAME
)


begin {
    function file_parser(
        [String]$FILE_NAME
    ) {
        [string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME
        [array]$FILE_CONTENT = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH)
        [array]$LARGE_GRID = @()
        [int]$FILE_CONTENT_count = $FILE_CONTENT.count
        for ($a = 0; $a -lt $FILE_CONTENT_count; $a++) {
            [array]$Symbol_array = @()
            [string]$FILE_CONTENT_a = $FILE_CONTENT[$a]
            [int]$FILE_CONTENT_a_Length = $FILE_CONTENT_a.Length
            for ($b = 0; $b -lt $FILE_CONTENT_a_Length; $b++) {
                [char]$FILE_CONTENT_a_b = $FILE_CONTENT_a[$b]
                if ($FILE_CONTENT_a_b -eq '@') {
                    $Symbol_array += [int]1
                    continue
                }

                $Symbol_array += [int]0
            }

            $LARGE_GRID += , $Symbol_array
        }

        $LARGE_GRID
    }


    function roll_finder(
        [array]$LARGE_GRID
    ) {
        [int]$COUNTER = 0
        [int]$LARGE_GRID_count = $LARGE_GRID.count
        [int]$LARGE_GRID_count_1 = $LARGE_GRID_count - 1
        for ($a = 0; $a -lt $LARGE_GRID_count; $a++) {
            [array]$LARGE_GRID_a = $LARGE_GRID[$a]
            [int]$LARGE_GRID_a_count = $LARGE_GRID_a.Count
            [int]$LARGE_GRID_a_count_1 = $LARGE_GRID_a_count - 1
            [int]$a_up_row_index = $a - 1
            [int]$a_bottom_row_index = $a + 1
            for ($b = 0; $b -lt $LARGE_GRID_a_count; $b++) {
                [int]$LARGE_GRID_a_b = $LARGE_GRID_a[$b]
                if ($LARGE_GRID_a_b -eq 0) {
                    continue
                }

                [int]$ROLL_COUNT = 0
                [int]$b_left_index = $b - 1
                [int]$b_right_index = $b + 1
                for ($c = $a_up_row_index; $c -le $a_bottom_row_index; $c++) {
                    if ($c -lt 0 -or $c -gt $LARGE_GRID_count_1) {
                        continue
                    }

                    for ($d = $b_left_index; $d -le $b_right_index; $d++) {
                        [bool]$TEST1 = $d -lt 0
                        [bool]$TEST2 = $c -eq $a -and $b -eq $d
                        [bool]$TEST3 = $d -gt $LARGE_GRID_a_count_1
                        if ($TEST1 -or $TEST2 -or $TEST3) {
                            continue
                        }

                        [int]$LARGE_GRID_c_d = $LARGE_GRID[$c][$d]
                        if ($LARGE_GRID_c_d -eq 1) {
                            $ROLL_COUNT++
                        }
                    }
                }

                if ($ROLL_COUNT -lt 4) {
                    $COUNTER++
                }
            }
        }

        $COUNTER
    }
}


process {
    [array]$LARGE_GRID = file_parser -FILE_NAME $FILE_NAME
    [int]$SUM = roll_finder -LARGE_GRID $LARGE_GRID
    Write-Host "There are $SUM rolls of paper can be accessed by a forklift" -ForegroundColor Green
}
