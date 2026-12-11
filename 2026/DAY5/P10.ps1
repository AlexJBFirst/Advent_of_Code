[CmdletBinding()]
param (
    [Parameter(ValueFromPipeline, Position = 0)][String]$FILE_NAME
)


begin {
    function file_parser(
        $FILE_NAME = $FILE_NAME
    ) {
        [string]$ABSOLUTE_PATH_TO_FILE = Resolve-Path $FILE_NAME
        [array]$FILE_CONTENT = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH_TO_FILE)
        [string]$line = $null
        foreach ($line in $FILE_CONTENT) {
            [array]$BUTTONS = , $line -split ' ' -replace '[\[\]]', ''
        }

        $BUTTONS, $BUTTONS.Count
    }


    function microwave_screen_pc(
        [int]$NUM,
        [string]$BUTTON
    ) {
        switch -Regex ($BUTTON) {
            '^\d$' {
                if ($NUM -eq 0) {
                    [int]$TMP_NUM = [int]$_
                    break
                }

                [int]$TMP_NUM = [int]"${NUM}$_"
                break
            }

            '^[*]\d$' {
                [int]$MULTIPLICATOR = [int]"$($_[1])"
                [int]$TMP_NUM = $NUM * $MULTIPLICATOR
                break
            }

            '^[/]\d$' {
                [int]$DIVISOR = [int]"$($_[1])"
                [int]$TMP_NUM = [System.Math]::Floor($NUM / $DIVISOR)
                break
            }

            '^\d[-][>]\d$' {
                [int]$FIRST_NUM = [int]"$($_[0])"
                [int]$SECOND_NUM = [int]"$($_[-1])"
                [int]$TMP_NUM = [int]"$($NUM -replace $FIRST_NUM,$SECOND_NUM)"
                break
            }

            'oct' {
                if ($NUM -eq 0) {
                    break
                }

                [int]$TMP_NUM = [int]"$([System.Convert]::ToString($NUM, 8))"
                break
            }

            'bksp' {
                if ($NUM -eq 0) {
                    break
                }

                $NUM_Length = "$NUM".Length
                if ($NUM_Length -eq 1) {
                    [int]$TMP_NUM = 0
                    break
                }

                [int]$TMP_NUM = [int]"$NUM".Substring(0, $NUM_Length - 1)
                break
            }
        }

        [int]$TMP_NUM_Length = "$TMP_NUM".Length
        if ($TMP_NUM_Length -gt 4) {
            $NUM
            return
        }

        $NUM = $TMP_NUM

        $NUM
    }


    function basic_loop(
        [int]$BUTTONS_COUNT,
        [array]$BUTTONS,
        [int]$START_NUM,
        [hashtable]$CACHE,
        [hashtable]$NUMs
    ) {
        for ([int]$BUTTONidx = 0; $BUTTONidx -lt $BUTTONS_COUNT; $BUTTONidx++) {
            [string]$BUTTON = $BUTTONS[$BUTTONidx]
            [int]$NUM = microwave_screen_pc -NUM $START_NUM -BUTTON $BUTTON
            if (-not $CACHE[$NUM]) {
                $CACHE[$NUM] = 1
                $NUMs[$NUM] = 1
            }
        }
    }
}


process {
    [array]$BUTTONS, [int]$BUTTONS_COUNT = file_parser -FILE_NAME $FILE_NAME
    [hashtable]$CACHE = @{}
    [hashtable]$NUMs = @{0 = 0 }
    [int]$NUM = 0
    [int]$NUMs_Keys_Count = $NUMs.Keys.Count
    while ($NUMs_Keys_Count -gt 0) {
        foreach ($NUM in $NUMs.Keys) {
            break
        }

        $NUMs.Remove($NUM)
        basic_loop -BUTTONS $BUTTONS -BUTTONS_COUNT $BUTTONS_COUNT -CACHE $CACHE -START_NUM $NUM -NUMs $NUMs
        $NUMs_Keys_Count = $NUMs.Keys.Count
    }

    [int]$SUM = 0
    foreach ($NUM in $CACHE.Keys) {
        $SUM += $NUM
    }

    Write-Host ( "The sum of every number reachable" +
        "in at most three button presses is $SUM" ) -ForegroundColor Green
}
