[CmdletBinding()]
param (
    [Parameter(ValueFromPipeline, Position = 0)][String]$FILE_NAME
)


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
        [int]$FIRST_ID = 0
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

            if ($FIRST_ID -eq 0) {
                if ($LIGHTS[$NUM].count -eq 2) {
                    $FIRST_ID = $NUM
                }
            }
            $NUM++
        }

        $LIGHTS, $FIRST_ID, $LAST_ID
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

        [int]$GOAL_index = ($GRID_LENGHT - 1) * 0.5
        [array]$GOAL = @($GOAL_index, $GOAL_index)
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
            [int]$MATRIX_LIGHTS_GOAL = $MATRIX_LIGHTS[$GOAL]
            if ($MATRIX_LIGHTS_GOAL -ne 0) {
                break
            }

            [int]$IDs_on_grid_count = $IDs_on_grid.count
        }

        $MATRIX_LIGHTS_GOAL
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
}


process {
    [hashtable]$LIGHTS, [int]$FIRST_ID, [int]$LAST_ID = file_parse -FILE_NAME $FILE_NAME
    [hashtable]$middle_light_solver_args = @{
        LIGHTS   = $LIGHTS
        FIRST_ID = $FIRST_ID
        LAST_ID  = $LAST_ID
    }

    [int]$MATRIX_LIGHTS_GOAL = middle_light_solver @middle_light_solver_args
    Write-Host (
        "Light in the middle of the grid has an ID - $MATRIX_LIGHTS_GOAL"
    ) -ForegroundColor Green
}
