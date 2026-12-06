[CmdletBinding(DefaultParameterSetName = 'FILE')]
param (
    [Parameter(Mandatory, Position = 0, ParameterSetName = 'FILE')]
    [Parameter(Mandatory, Position = 0, ParameterSetName = 'PIPE')]
    [String]$WAYPOINTS_FILE_NAME,

    [Parameter(Position = 1, ParameterSetName = 'FILE')]
    [String]$PROGRAM_FILE_NAME,

    [Parameter(ValueFromPipeline, Position = 1, ParameterSetName = 'PIPE')]
    [String]$PROGRAM
)
#$WAYPOINTS_FILE_NAME - file with saved waypoints roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv..
#$PROGRAM - Programs 'rybryb', 'vrvbvg', 'groovyyoyo', 'roygbvroygbvroygbv'


begin {
    function distance_solver(
        [string]$WAYPOINTS_FILE_NAME,
        [string]$PROGRAM
    ) {
        [string]$ABSOLUTE_PATH_TO_WAYPOINTS = Resolve-Path $WAYPOINTS_FILE_NAME
        [string]$WAYPOINTS = [System.IO.File]::ReadAllLines($ABSOLUTE_PATH_TO_WAYPOINTS)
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

        [hashtable]$PROGRAM_Table = @{}
        for ([int]$a = 0; $a -lt $PROGRAM_Length; $a++) {
            $PROGRAM_Table[$PROGRAM[$a]]++
        }

        [char]$key = $null
        [char]$STORED_KEY = $null
        [int]$MAX_DISTANCE = 0
        [int]$Current_waypoint = 0
        [int]$DISTANCE = 0
        [int]$Exit_goal = 0
        [int]$DISTANCE_TRAVELED = 0
        [int]$Waypoint_position = 1
        [array]$PROGRAM_Table_keys = $PROGRAM_Table.Keys
        [int]$PROGRAM_Table_keys_count = $PROGRAM_Table_keys.Count
        :main while ($true) {
            $STORED_KEY = $null
            $MAX_DISTANCE = 0
            foreach ($key in $PROGRAM_Table_keys) {
                if ($PROGRAM_Table[$key] -le 0) {
                    $Exit_goal++
                    if ($Exit_goal -eq $PROGRAM_Table_keys_count) {
                        break main
                    }

                    continue
                }

                $Exit_goal = 0
                $Current_waypoint = $WAYPOINTS_Steps[$key]
                if ($Current_waypoint -gt $Waypoint_position) {
                    $DISTANCE = $Current_waypoint - $Waypoint_position
                }
                else {
                    $DISTANCE = $STEP - 1 + $Current_waypoint - $Waypoint_position
                }

                if ($DISTANCE -gt $MAX_DISTANCE) {
                    $MAX_DISTANCE = $DISTANCE
                    $STORED_KEY = $key
                }
            }

            $Waypoint_position = $WAYPOINTS_Steps[$STORED_KEY]
            $PROGRAM_Table[$STORED_KEY]--
            $DISTANCE_TRAVELED += $MAX_DISTANCE
        }

        $DISTANCE_TRAVELED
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
