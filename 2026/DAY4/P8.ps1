[CmdletBinding()]
param (
    [Parameter(ValueFromPipeline, Position = 0)][String]$FILE_NAME,
    [Parameter(Position = 1)][bool]$NEW_SOLVER = $true
)


begin {
    function file_parser(
        [string]$FILE_NAME
    ) {
        [string]$ABSOLUTE_PATH_TO_FILE = Resolve-Path $FILE_NAME
        [array]$FILE_CONTENT = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH_TO_FILE)
        [int]$ELEMENT_COUNT = $FILE_CONTENT.Count
        [string]$BIG_STRING = $FILE_CONTENT[0]
        for ([int]$index = 1; $index -lt $ELEMENT_COUNT; $index++) {
            $BIG_STRING = "${BIG_STRING}$($FILE_CONTENT[$index])"
        }

        [int]$BIG_STRING_LENGTH = $BIG_STRING.Length

        $BIG_STRING, $BIG_STRING_LENGTH
    }


    if ($NEW_SOLVER -eq $true) {
        function instruction_counter(
            [string]$BIG_STRING,
            [int]$BIG_STRING_LENGTH
        ) {
            [int]$COUNT = 0
            for ([int]$slice = 1; $slice -lt $BIG_STRING_LENGTH; $slice++) {
                for ([int]$chi = 0; $chi -lt $slice; $chi++) {
                    [bool]$CHECK = $true
                    [char]$char = $null
                    for ([int]$step = $chi; $step -lt $BIG_STRING_LENGTH; $step += $slice) {
                        if ('' -eq $char -or $char -eq '?') {
                            [char]$char = $BIG_STRING[$step]
                            continue
                        }

                        [char]$char1 = $BIG_STRING[$step]
                        if ($char1 -eq '?') {
                            continue
                        }
                        elseif ($char1 -eq $char) {
                            continue
                        }

                        [bool]$CHECK = $false
                        break
                    }

                    if ($CHECK -eq $false) {
                        break
                    }
                }

                if ($CHECK -eq $true) {
                    $COUNT += $slice
                    break
                }
            }

            $COUNT
        }

        return
    }

    function instruction_counter(
        [string]$BIG_STRING,
        [int]$BIG_STRING_LENGTH
    ) {
        [int]$COUNT = 0
        for ([int]$slice = 1; $slice -lt $BIG_STRING_LENGTH; $slice++) {
            [string]$substr1 = $BIG_STRING.Substring(0, $slice)
            [array]$substr_arr = $substr1
            [bool]$CHECK = $false
            for ([int]$slicen = $slice; $slicen -lt $BIG_STRING_LENGTH; $slicen += $slice) {
                [int]$left = $BIG_STRING_LENGTH - $slicen
                if ($slice -gt $left) {
                    [int]$mult = $slice - $left
                    [string]$substr2 = "$($BIG_STRING.Substring($slicen,$left))$('?'*$mult)"
                }
                else {
                    [string]$substr2 = $BIG_STRING.Substring($slicen, $slice)
                }

                $substr_arr += $substr2
            }

            [int]$substr_arr_count = $substr_arr.count
            [int]$substr_arr_el_length = $substr_arr[0].Length
            [hashtable]$hash = @{}
            for ([int]$elem_idx = 0; $elem_idx -lt $substr_arr_el_length; $elem_idx++) {
                for ([int]$substr_idx = 0; $substr_idx -lt $substr_arr_count; $substr_idx++) {
                    $hash[$elem_idx] += , $substr_arr[$substr_idx][$elem_idx]
                }
            }

            for ([int]$hash_elem = 0; $hash_elem -lt $hash.Count; $hash_elem++) {
                [array]$test_arr = $hash[$hash_elem] | Sort-Object -Unique
                [int]$test_arr_count = $test_arr.Count
                if ( $test_arr_count -le 2) {
                    if ('?' -in $test_arr -or $test_arr_count -eq 1) {
                        $CHECK = $true
                        continue
                    }
                }

                $CHECK = $false
                break
            }

            if ($CHECK -eq $true) {
                $COUNT += $slice
                break
            }
        }

        if ($CHECK -ne $true) {
            $COUNT += $BIG_STRING_LENGTH
        }

        $COUNT
    }
}


process {
    [string]$BIG_STRING, [int]$BIG_STRING_LENGTH = file_parser -FILE_NAME $FILE_NAME
    [int]$COUNT = instruction_counter -BIG_STRING $BIG_STRING -BIG_STRING_LENGTH $BIG_STRING_LENGTH
    Write-Host "There are $COUNT required instructions" -ForegroundColor Green
}
