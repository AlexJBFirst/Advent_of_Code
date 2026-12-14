[CmdletBinding()]
param (
    [Parameter(ValueFromPipeline, Position = 0)][String]$FILE_NAME
)
#Run with -Debug option to enable verbose output


begin {
    function file_parser(
        [string]$FILE_NAME
    ) {
        [string]$ABSOLUTE_PATH_FO_FILE = Resolve-Path $FILE_NAME
        [string]$string = $null
        [hashtable]$TMP_LIGHTS = @{}
        [hashtable]$LIGHTS = @{}
        foreach ($string in [System.IO.File]::ReadAllLines($ABSOLUTE_PATH_FO_FILE)) {
            [int]$LIGHT, [string]$CONNECTIONS = $string -split '-'
            [array]$CONNECTIONS_ARR = $CONNECTIONS -split ','
            $TMP_LIGHTS[$LIGHT] = $CONNECTIONS_ARR
        }

        [int]$NUM = 1
        [int]$element = 0
        [array]$FIRST_IDs = @()
        [int]$LAST_ID = 0
        while ($NUM -ne 0) {
            [bool]$CHECK = $false
            if ($TMP_LIGHTS[$NUM]) {
                $LIGHTS[$NUM] = $TMP_LIGHTS[$NUM]
                $CHECK = $true
            }

            foreach ($element in $TMP_LIGHTS.Keys) {
                [array]$arr = $TMP_LIGHTS[$element]
                if ($num -in $arr) {
                    if ($element -in $LIGHTS[$NUM]) {
                        continue
                    }
                    $LIGHTS[$NUM] += , $element
                    $CHECK = $true
                    continue
                }
            }

            if ($CHECK -eq $false) {
                $LAST_ID = $NUM - 1
                $NUM = 0
                continue
            }

            if ($LIGHTS[$NUM].count -eq 2) {
                $FIRST_IDs += , $NUM
            }
            $NUM++
        }

        $LIGHTS, $FIRST_IDs, $LAST_ID
    }


    function middle_light_solver(
        [hashtable]$LIGHTS,
        [int]$FIRST_ID,
        [int]$LAST_ID
    ) {
        [int]$GRID_LENGHT = [System.Math]::Ceiling([System.Math]::Sqrt($LAST_ID))
        [array]$MATRIX_LIGHTS = [int[, ]]::new($GRID_LENGHT, $GRID_LENGHT)
        [int]$TMP_LIGHT1 = $LIGHTS[$FIRST_ID][0]
        [int]$TMP_LIGHT2 = $LIGHTS[$FIRST_ID][1]
        $MATRIX_LIGHTS[0, 0] = $FIRST_ID
        $MATRIX_LIGHTS[0, 1] = $TMP_LIGHT1
        $MATRIX_LIGHTS[1, 0] = $TMP_LIGHT2
        [System.Object]$IDs_to_check = [System.Collections.Generic.List[array]]::new()
        [void]$IDs_to_check.add(
            @($FIRST_ID, $TMP_LIGHT1, $TMP_LIGHT2)
        )

        [hashtable]$IDs_on_grid = @{
            $FIRST_ID   = @(0, 0)
            $TMP_LIGHT1 = @(0, 1)
            $TMP_LIGHT2 = @(1, 0)
        }

        while ($IDs_on_grid_count -ne $LAST_ID) {
            [int]$CONNECTED_ID2 = $IDs_to_check[0][2]
            if ($CONNECTED_ID2 -eq 0) {
                $IDs_to_check.RemoveAt(0)
                continue
            }

            [int]$ROOT_ID = $IDs_to_check[0][0]
            [int]$CONNECTED_ID1 = $IDs_to_check[0][1]
            $IDs_to_check.RemoveAt(0)
            [hashtable]$grid_filler_args = @{
                MATRIX_LIGHTS = $MATRIX_LIGHTS
                IDs_to_check  = $IDs_to_check
                IDs_on_grid   = $IDs_on_grid
                ROOT_ID       = $ROOT_ID
                CONNECTED_ID1 = $CONNECTED_ID1
                CONNECTED_ID2 = $CONNECTED_ID2
                GRID_LENGHT   = $GRID_LENGHT
                LIGHTS        = $LIGHTS
            }

            grid_filler @grid_filler_args
            [int]$IDs_on_grid_count = $IDs_on_grid.count
        }

        $MATRIX_LIGHTS, $IDs_on_grid
    }


    function grid_filler(
        [array]$MATRIX_LIGHTS,
        [System.Object]$IDs_to_check,
        [hashtable]$IDs_on_grid,
        [int]$ROOT_ID,
        [int]$CONNECTED_ID1,
        [int]$CONNECTED_ID2,
        [int]$GRID_LENGHT,
        [hashtable]$LIGHTS
    ) {
        [int]$row0, [int]$col0 = $IDs_on_grid[$ROOT_ID]
        [int]$row1, [int]$col1 = $IDs_on_grid[$CONNECTED_ID1]
        [int]$row2, [int]$col2 = $IDs_on_grid[$CONNECTED_ID2]
        [array]$IDs1 = $LIGHTS[$CONNECTED_ID1]
        [array]$IDs2 = $LIGHTS[$CONNECTED_ID2]
        [int]$ID = 0
        [array]$ID_to_check = @(, $CONNECTED_ID1)
        foreach ($ID in $IDs1) {
            if ($ID -eq $ROOT_ID) {
                continue
            }

            if ($ID -in $IDs2) {
                [int]$coli = $col0 + 1
                [int]$rowi = $row0 + 1
                if ($coli -ge $GRID_LENGHT -or $rowi -ge $GRID_LENGHT) {
                    continue
                }

                [array]$ind_arr = @($rowi, $coli)
                $MATRIX_LIGHTS[$ind_arr] = $ID
                $ID_to_check += , $ID
                $IDs_on_grid[$ID] = $ind_arr
                continue
            }

            if ($IDs_on_grid[$ID]) {
                continue
            }

            if ($row0 -eq $row1) {
                [int]$coli = $col1 + 1
                [array]$ind_arr = @($row1, $coli)
            }
            else {
                [int]$rowi = $row1 + 1
                [array]$ind_arr = @($rowi, $col1)
            }

            $MATRIX_LIGHTS[$ind_arr] = $ID
            $ID_to_check += , $ID
            $IDs_on_grid[$ID] = $ind_arr
        }

        [void]$IDs_to_check.add($ID_to_check)
        $ID_to_check = @(, $CONNECTED_ID2)
        foreach ($ID in $IDs2) {
            if ($ID -eq $ROOT_ID) {
                continue
            }

            if ($ID -in $IDs1) {
                $ID_to_check += , $ID
                continue
            }

            if ($IDs_on_grid[$ID]) {
                continue
            }

            if ($row0 -eq $row2) {
                [int]$coli = $col2 + 1
                [array]$ind_arr = @($row2, $coli)
            }
            else {
                [int]$rowi = $row2 + 1
                [array]$ind_arr = @($rowi, $col2)
            }

            $ID_to_check += , $ID
            $MATRIX_LIGHTS[$ind_arr] = $ID
            $IDs_on_grid[$ID] = $ind_arr
        }

        [void]$IDs_to_check.add($ID_to_check)
    }

    function id_checker(
        [array]$INIT_COORDINATE_ID1,
        [array]$INIT_COORDINATE_ID2,
        [array]$INIT_COORDINATE_ID3,
        [hashtable]$LIGHTS,
        [array]$FIRST_IDs,
        [int]$LAST_ID,
        [int]$ID_COORDINATES_TO_FIND
    ) {
        [int]$FIRST_ID = 0
        [int]$INITIAL_CHECK1 = $INIT_COORDINATE_ID3[1] - $INIT_COORDINATE_ID1[1]
        [int]$INITIAL_CHECK2 = $INIT_COORDINATE_ID2[1] - $INIT_COORDINATE_ID1[1]
        [int]$INITIAL_CHECK3 = $INIT_COORDINATE_ID2[1] - $INIT_COORDINATE_ID3[1]
        [int]$INITIAL_CHECK4 = $INIT_COORDINATE_ID3[0] - $INIT_COORDINATE_ID1[0]
        [int]$INITIAL_CHECK5 = $INIT_COORDINATE_ID3[0] - $INIT_COORDINATE_ID2[0]
        [int]$INITIAL_CHECK6 = $INIT_COORDINATE_ID1[0] - $INIT_COORDINATE_ID2[0]
        Write-Debug (
            "`nInitial ID - 1 coordinates - $INIT_COORDINATE_ID1;`n" +
            "Initial ID - 2 coordinates - $INIT_COORDINATE_ID2;`n" +
            "Initial ID - 3 coordinates - $INIT_COORDINATE_ID3`n"
        )
        foreach ($FIRST_ID in $FIRST_IDs) {
            Write-Host "--->>> Checking corner... ID - $FIRST_ID <<<---" -ForegroundColor Yellow
            [hashtable]$middle_light_solver_args = @{
                LIGHTS   = $LIGHTS
                FIRST_ID = $FIRST_ID
                LAST_ID  = $LAST_ID
            }

            [array]$MATRIX_LIGHTS,
            [hashtable]$IDs_on_grid = middle_light_solver @middle_light_solver_args
            [array]$GUESSID1 = $IDs_on_grid[1]
            [array]$GUESSID2 = $IDs_on_grid[2]
            [array]$GUESSID3 = $IDs_on_grid[3]
            [array]$SWAPGUESID1 = @($GUESSID1[1], $GUESSID1[0])
            [array]$SWAPGUESID2 = @($GUESSID2[1], $GUESSID2[0])
            [array]$SWAPGUESID3 = @($GUESSID3[1], $GUESSID3[0])
            [int]$CHECK1 = $GUESSID3[1] - $GUESSID1[1]
            [int]$SWAP_CHECK1 = $SWAPGUESID3[1] - $SWAPGUESID1[1]
            Write-Debug ("Guesed  ID - 1 coordinates - $GUESSID1")
            Write-Debug ("Swapped ID - 1 coordinates - $SWAPGUESID1")
            if ($CHECK1 -ne $INITIAL_CHECK1) {
                Write-Debug "CHECK 1 - Failed, maybe we have swapped coordinates"
                if ($SWAP_CHECK1 -ne $INITIAL_CHECK1) {
                    Write-Debug 'No we don`t, CHECK 1 - FAILED'
                    continue
                }

                [bool]$INVERTED = $true
                $ID1 = $SWAPGUESID1
                [int]$CHECK2 = $SWAPGUESID2[1] - $SWAPGUESID1[1]
                [int]$CHECK3 = $SWAPGUESID2[1] - $SWAPGUESID3[1]
                [int]$CHECK4 = $SWAPGUESID3[0] - $SWAPGUESID1[0]
                [int]$CHECK5 = $SWAPGUESID3[0] - $SWAPGUESID2[0]
                [int]$CHECK6 = $SWAPGUESID1[0] - $SWAPGUESID2[0]
            }
            else {
                [bool]$INVERTED = $false
                $ID1 = $GUESSID1
                [int]$CHECK2 = $GUESSID2[1] - $GUESSID1[1]
                [int]$CHECK3 = $GUESSID2[1] - $GUESSID3[1]
                [int]$CHECK4 = $GUESSID3[0] - $GUESSID1[0]
                [int]$CHECK5 = $GUESSID3[0] - $GUESSID2[0]
                [int]$CHECK6 = $GUESSID1[0] - $GUESSID2[0]
            }

            if ($CHECK2 -ne $INITIAL_CHECK2) {
                Write-Debug "CHECK 2 - FAILED"
                continue
            }

            if ($CHECK3 -ne $INITIAL_CHECK3) {
                Write-Debug "CHECK 3 - FAILED"
                continue
            }

            if ($CHECK4 -ne $INITIAL_CHECK4) {
                Write-Debug "CHECK 4 - FAILED"
                continue
            }

            if ($CHECK5 -ne $INITIAL_CHECK5) {
                Write-Debug "CHECK 5 - FAILED"
                continue
            }

            if ($CHECK6 -ne $INITIAL_CHECK6) {
                Write-Debug "CHECK 6 - FAILED"
                continue
            }

            if ($INVERTED -eq $true) {
                [int]$Y, [int]$X = $IDs_on_grid[$ID_COORDINATES_TO_FIND]
            }
            else {
                [int]$X, [int]$Y = $IDs_on_grid[$ID_COORDINATES_TO_FIND]
            }

            $X = $X + ($INIT_COORDINATE_ID1[0] - $ID1[0])
            $Y = $Y + ($INIT_COORDINATE_ID1[1] - $ID1[1])
            break
        }

        $X, $Y
    }
}


process {
    [hashtable]$LIGHTS, [array]$FIRST_IDs, [int]$LAST_ID = file_parse -FILE_NAME $FILE_NAME
    [hashtable]$id_checker_args = @{
        INIT_COORDINATE_ID1    = @(47, 30)
        INIT_COORDINATE_ID2    = @(29, 59)
        INIT_COORDINATE_ID3    = @(56, 35)
        LIGHTS                 = $LIGHTS
        FIRST_IDs              = $FIRST_IDs
        LAST_ID                = $LAST_ID
        ID_COORDINATES_TO_FIND = 2026
    }

    [int]$X, [int]$Y = id_checker @id_checker_args

    Write-Host (
        "Coordinates of the light with ID 2026 is - $X,$Y"
    ) -ForegroundColor Green
}
