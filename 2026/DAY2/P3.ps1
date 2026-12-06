[CmdletBinding(DefaultParameterSetName = 'FILE')]
param (
    [Parameter(Mandatory, Position = 0, ParameterSetName = 'FILE')]
    [Parameter(Mandatory, Position = 0, ParameterSetName = 'PIPE')]
    [String]$WAYPOINTS_FILE_NAME,

    [Parameter(Position = 1, ParameterSetName = 'FILE')]
    [String]$PROGRAM_FILE_NAME,

    [Parameter(ValueFromPipeline, Position = 1, ParameterSetName = 'PIPE')]
    [String]$PROGRAM,

    [Parameter(Position = 2, ParameterSetName = 'FILE')]
    [Parameter(Position = 2, ParameterSetName = 'PIPE')]
    [bool]$CHECK_SECOND_METHOD = $false
)
#$WAYPOINTS_FILE_NAME - file with saved waypoints roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv..
#$PROGRAM - Programs 'roygbv', 'vbgyor', 'vvvvvv', 'obbvb'


begin {
    if ($CHECK_SECOND_METHOD -eq $false) {
        function distance_solver(
            [string]$WAYPOINTS_FILE_NAME,
            [string]$PROGRAM
        ) {
            [string]$ABSOLUTE_PATH_TO_WAYPOINTS = Resolve-Path $WAYPOINTS_FILE_NAME
            [string]$WAYPOINTS = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH_TO_WAYPOINTS)
            [char]$Current_program_waypoint = $null
            [char]$Current_waypoint = $null
            [int]$COUNTER = 0
            [int]$DISTANCE_TRAVELED = 0
            [int]$Index = 1
            [int]$WAYPOINTS_Length = $WAYPOINTS.Length - 1
            [int]$PROGRAM_Length = $PROGRAM.Length
            for ([int]$a = 0; $a -lt $PROGRAM_Length; $a++) {
                $Current_program_waypoint = $PROGRAM[$a]
                :main while ($true) {
                    for ([int]$b = $Index; $b -le $WAYPOINTS_Length; $b++) {
                        $Current_waypoint = $WAYPOINTS[$b]
                        $COUNTER++
                        $Index++
                        if ($b -eq $WAYPOINTS_Length) {
                            $Index = 0
                        }

                        if ($Current_waypoint -eq $Current_program_waypoint) {
                            $DISTANCE_TRAVELED += $COUNTER
                            $COUNTER = 0
                            break main
                        }
                    }
                }
            }

            $DISTANCE_TRAVELED
        }
    }
    else {
        function distance_solver(
            [string]$WAYPOINTS_FILE_NAME,
            [string]$PROGRAM
        ) {
            [string]$ABSOLUTE_PATH_TO_WAYPOINTS = Resolve-Path $WAYPOINTS_FILE_NAME
            [string]$WAYPOINTS = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH_TO_WAYPOINTS)
            [char]$Current_program_waypoint = $null
            [char]$Current_waypoint = $null
            [hashtable]$WAYPOINTS_Steps = @{}
            [int]$WAYPOINTS_Length = $WAYPOINTS.Length
            [int]$PROGRAM_Length = $PROGRAM.Length
            [int]$STEP = 1
            for ([int]$a = 0; $a -lt $WAYPOINTS_Length; $a++) {
                $Current_waypoint = $WAYPOINTS[$a]
                if (-not $WAYPOINTS_Steps[$Current_waypoint]) {
                    $WAYPOINTS_Steps[$Current_waypoint] = $STEP
                    $STEP++
                }
            }

            [int]$LAST_WAYPOINT = 1
            [int]$DISTANCE_TRAVELED = 0
            [int]$Current_waypoint = 0
            for ([int]$a = 0; $a -lt $PROGRAM_Length; $a++) {
                $Current_program_waypoint = $PROGRAM[$a]
                $Current_waypoint = $WAYPOINTS_Steps[$Current_program_waypoint]
                if ($Current_waypoint -gt $LAST_WAYPOINT) {
                    $DISTANCE_TRAVELED += $Current_waypoint - $LAST_WAYPOINT
                }
                else {
                    $DISTANCE_TRAVELED += $STEP + $Current_waypoint - $LAST_WAYPOINT - 1
                }

                $LAST_WAYPOINT = $Current_waypoint
            }

            $DISTANCE_TRAVELED
        }
    }

    if ($PROGRAM_FILE_NAME) {
        [string]$ABSOLUTE_PATH_TO_PROGRAM = Resolve-Path $PROGRAM_FILE_NAME
        [string]$PROGRAM = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH_TO_PROGRAM)
    }
}


process {
    [hashtable]$distance_solver_args = @{
        WAYPOINTS_FILE_NAME = $WAYPOINTS_FILE_NAME
        PROGRAM             = $PROGRAM
    }

    [int]$DISTANCE_TRAVELED = distance_solver @distance_solver_args
    Write-Host "Total distance traveled - $DISTANCE_TRAVELED" -ForegroundColor Green
}

