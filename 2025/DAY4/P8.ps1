[CmdletBinding()]
Param(
    [Parameter(ValueFromPipeline, Position = 0)][String]$FILE_NAME,
    [Parameter()][bool]$DRAW_TO_TERMINAL = $false
)


begin {
    function file_parser(
        [String]$ABSOLUTE_PATH
    ) {
        [array]$FILE_CONTENT = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH)
        [array]$LARGE_GRID = @()
        [int]$FILE_CONTENT_count = $FILE_CONTENT.count
        for ($a = 0; $a -lt $FILE_CONTENT_count; $a++) {
            [array]$Symbol_array = @()
            [string]$FILE_CONTENT_a = $FILE_CONTENT[$a]
            [int]$FILE_CONTENT_a_Lenght = $FILE_CONTENT_a.Length
            for ($b = 0; $b -lt $FILE_CONTENT_a_Lenght; $b++) {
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
        [array]$ROLLS_INDEXES = @()
        [int]$LARGE_GRID_count = $LARGE_GRID.count
        [int]$LARGE_GRID_count_1 = $LARGE_GRID.count - 1
        for ($a = 0; $a -lt $LARGE_GRID_count; $a++) {
            [array]$LARGE_GRID_a = $LARGE_GRID[$a]
            [int]$LARGE_GRID_a_count = $LARGE_GRID_a.Count
            [int]$LARGE_GRID_a_count_1 = $LARGE_GRID_a.Count - 1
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
                    $ROLLS_INDEXES += , @($a, $b)
                }
            }
        }

        foreach ($INDEX in $ROLLS_INDEXES) {
            $INDEX0 = $INDEX[0]
            $INDEX1 = $INDEX[1]
            $LARGE_GRID[$INDEX0][$INDEX1] = 0
        }

        $COUNTER
    }


    function draw(
        [array]$LARGE_GRID
    ) {
        [char]$esc = 27
        [string]$GREEN = '[32m'
        [string]$RED = '[31m'
        [string]$RESET = '[0m'
        foreach ($row in $LARGE_GRID) {
            [System.Text.StringBuilder]$sb = [System.Text.StringBuilder]::new()
            foreach ($element in $row) {
                if ($element -eq '') {
                    [string]$DOT = "$esc$RED.$esc$RESET"
                    [void]$sb.Append($dot)
                    continue
                }

                [string]$AT = "$esc$GREEN@$esc$RESET"
                [void]$sb.Append($AT)
            }

            Write-Host "$sb"
        }

        Write-Host ""
    }
}


process {
    [string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME
    [array]$LARGE_GRID = file_parser -ABSOLUTE_PATH $ABSOLUTE_PATH
    [int]$SUM = 0
    [int]$TMP_SUM = [int]::MaxValue
    while ($TMP_SUM -ne 0) {
        if ($DRAW_TO_TERMINAL -eq $true) {
            draw -LARGE_GRID $LARGE_GRID
        }

        [int]$TMP_SUM = roll_finder -LARGE_GRID $LARGE_GRID
        $SUM += $TMP_SUM
    }

    if ($DRAW_TO_TERMINAL -eq $true) {
        draw -LARGE_GRID $LARGE_GRID
    }

    Write-Host "There are $SUM rolls of paper can be accessed by a forklift" -ForegroundColor Green
}
