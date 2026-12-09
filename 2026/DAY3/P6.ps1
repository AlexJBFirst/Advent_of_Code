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
        [hashtable]$MAP = @{}
        [hashtable]$MAP_L90 = @{}
        [int]$a = 0
        for ($a = 0; $a -lt $ELEMENT_COUNT; $a++) {
            [hashtable]$MAP_L90[$a] = @{}
            [array]$MAP[$a] = @()
        }

        [int]$IDr = 0
        [int]$IDc = 0
        [string]$string = $null
        [int]$MAP_L90_IDr = 0
        foreach ($string in $FILE_CONTENT) {
            for ($a = 0; $a -lt $ELEMENT_COUNT; $a++) {
                $MAP_L90_IDr = $ELEMENT_COUNT - $a - 1
                if ($string[$a] -eq '.') {
                    $MAP[$IDr] += 0
                    $MAP_L90[$MAP_L90_IDr][$IDr] = 0
                    $IDc++
                    continue
                }

                $MAP[$IDr] += 1
                $MAP_L90[$MAP_L90_IDr][$IDr] = 1
                $IDc++
                continue
            }

            $IDr++
            $IDc = 0
        }

        $MAP_L90, $MAP, $ELEMENT_COUNT
    }


    function squares_calculator(
        [hashtable]$MAP,
        [hashtable]$MAP_L90,
        [int]$ELEMENT_COUNT
    ) {
        [int]$a = 0
        [int]$irow = 0
        [int]$icol = 0
        [int]$side = 0
        [int]$GOAL = 0
        [int]$first_goal = 0
        [int]$second_goal1 = 0
        [int]$second_goal2 = 0
        [int]$SUM = 0
        [hashtable]$sqare_sides = @{}
        for ($side = 1; $side -lt $ELEMENT_COUNT; $side++) {
            $GOAL = $ELEMENT_COUNT - $side
            for ($irow = 0; $irow -lt $GOAL; $irow++) {
                for ($icol = 0; $icol -lt $GOAL; $icol++) {
                    $first_goal = $icol + $side
                    $sqare_sides[0] = $MAP[$irow][$icol..($first_goal - 1)]
                    if (1 -notin $sqare_sides[0]) {
                        continue
                    }

                    $second_goal1 = $ELEMENT_COUNT - $icol - 1
                    $second_goal2 = $irow + $side
                    $sqare_sides[1] = $MAP_L90[$second_goal1 - $side][$irow..($second_goal2 - 1)]
                    if (1 -notin $sqare_sides[1]) {
                        continue
                    }

                    $sqare_sides[2] = $MAP[$second_goal2][$first_goal..($icol + 1)]
                    if (1 -notin $sqare_sides[2]) {
                        continue
                    }

                    $sqare_sides[3] = $MAP_L90[$second_goal1][$second_goal2..($irow + 1)]
                    if (1 -notin $sqare_sides[3]) {
                        continue
                    }

                    for ($a = 0; $a -lt $side; $a++) {
                        if ($sqare_sides[0][$a] -eq 0) {
                            continue
                        }

                        if ($sqare_sides[1][$a] -eq 0) {
                            continue
                        }

                        if ($sqare_sides[2][$a] -eq 0) {
                            continue
                        }

                        if ($sqare_sides[3][$a] -eq 0) {
                            continue
                        }

                        $SUM++
                    }
                }
            }
        }

        $SUM
    }
}


process {
    [hashtable]$MAP_L90, [hashtable]$MAP, [int]$ELEMENT_COUNT = file_parser -FILE_NAME $FILE_NAME
    [int]$SUM = squares_calculator -MAP $MAP -MAP_L90 $MAP_L90 -ELEMENT_COUNT $ELEMENT_COUNT
    Write-Host "There are $SUM squares in the map" -ForegroundColor Green
}
