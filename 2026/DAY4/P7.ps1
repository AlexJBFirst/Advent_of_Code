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
        [int]$ELEMENT_COUNT = $FILE_CONTENT.Count

        $FILE_CONTENT, $ELEMENT_COUNT
    }


    function instruction_counter(
        [array]$FILE_CONTENT,
        [int]$ELEMENT_COUNT
    ) {
        [int]$COUNT = 0
        for ([int]$rowi = 0; $rowi -lt $ELEMENT_COUNT; $rowi++) {
            [string]$string = $FILE_CONTENT[$rowi]
            [int]$string_length = $string.Length
            for ([int]$slice = 1; $slice -lt $string_length; $slice++) {
                [string]$substr1 = $string.Substring(0, $slice)
                [array]$substr_arr = $substr1
                [bool]$CHECK = $false
                for ([int]$slicen = $slice; $slicen -lt $string_length; $slicen += $slice) {
                    [int]$left = $string_length - $slicen
                    if ($slice -gt $left) {
                        [int]$mult = $slice - $left
                        [string]$substr2 = "$($string.Substring($slicen,$left))$('?'*$mult)"
                    }
                    else {
                        [string]$substr2 = $string.Substring($slicen, $slice)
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
                $COUNT += $string_length
            }
        }

        $COUNT
    }
}


process {
    [array]$FILE_CONTENT, [int]$ELEMENT_COUNT = file_parser -FILE_NAME $FILE_NAME
    [int]$COUNT = instruction_counter -FILE_CONTENT $FILE_CONTENT -ELEMENT_COUNT $ELEMENT_COUNT
    Write-Host "There are $COUNT required instructions" -ForegroundColor Green
}
