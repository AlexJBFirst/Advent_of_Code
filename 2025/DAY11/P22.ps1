[CmdletBinding()]
Param(
    [Parameter(ValueFromPipeline, Position = 0)][String]$FILE_NAME,
    [Parameter(Position = 1)][String]$START = 'svr',
    [Parameter(Position = 2)][array]$MIDDLE_STOPS = @('fft', 'dac'),
    [Parameter(Position = 3)][String]$END = 'out'
)


begin {
    function file_parser(
        [String]$FILE_NAME
    ) {
        [string]$ABSOLUTE_PATH = Resolve-Path $FILE_NAME
        [hashtable]$SERVERS_CONNECTIONS = @{}
        foreach ($string in [System.IO.File]::ReadAllLines($ABSOLUTE_PATH)) {
            [array]$string_array = $string -split ':'
            [string]$server_name = $string_array[0]
            [array]$connections_array = $string_array[1] -split ' '
            [int]$connections_count = $connections_array.count - 1
            [array]$CONNECTIONS = [string[]]::new($connections_count)
            for ($a = 0; $a -lt $connections_count; $a++) {
                [string]$CONNECTION = $connections_array[($a + 1)]
                $CONNECTIONS[$a] = $CONNECTION
            }

            $SERVERS_CONNECTIONS[$server_name] = $CONNECTIONS
        }

        $SERVERS_CONNECTIONS
    }


    function stops_creator(
        [string]$START,
        [array]$MIDDLE_STOPS,
        [string]$END
    ) {
        [array]$STOPS = @()
        foreach ($item in $START, $MIDDLE_STOPS, $END) {
            $STOPS += $item
        }

        $STOPS
    }


    function segment_finder(
        [hashtable]$SERVERS_CONNECTIONS,
        [array]$CONNECTIONS,
        [string]$END_POINT,
        [array]$PATH_COVERED,
        [hashtable]$BAN_LIST,
        [hashtable]$MATCH_LIST
    ) {
        :main foreach ($CONNECTION in $CONNECTIONS) {
            if ($BAN_LIST[$CONNECTION] -eq 1) {
                continue
            }
            elseif ($MATCH_LIST[$CONNECTION] -ge 1) {
                continue
            }

            [array]$TMP_PATH_COVERED = $PATH_COVERED.Clone()
            $TMP_PATH_COVERED += $CONNECTION
            if ($CONNECTION -eq $END_POINT) {
                [string]$GOAL_CONNECTION = $TMP_PATH_COVERED[-2]
                $MATCH_LIST[$GOAL_CONNECTION] = 1
                continue
            }

            [array]$CURRENT_SERVER_CONNECTIONS = $SERVERS_CONNECTIONS[$CONNECTION]
            if ($null -eq $CURRENT_SERVER_CONNECTIONS) {
                [string]$BANED_ELEMENT = $TMP_PATH_COVERED[-2]
                $BAN_LIST[$BANED_ELEMENT] = 1
                continue
            }

            [hashtable]$segment_finder_args = @{
                SERVERS_CONNECTIONS = $SERVERS_CONNECTIONS
                CONNECTIONS         = $CURRENT_SERVER_CONNECTIONS
                END_POINT           = $END_POINT
                PATH_COVERED        = $TMP_PATH_COVERED
                BAN_LIST            = $BAN_LIST
                MATCH_LIST          = $MATCH_LIST
            }

            segment_finder @segment_finder_args

            [int]$CONNECTIONS_of_CONNECTION_count = $CURRENT_SERVER_CONNECTIONS.count
            [int]$TMP_COUNT = 0
            for ($a = 0; $a -lt $CONNECTIONS_of_CONNECTION_count; $a++) {
                [string]$LINK = $CURRENT_SERVER_CONNECTIONS[$a]
                [int]$MATCH_LINK = $MATCH_LIST[$LINK]
                [int]$BAN_LINK = $BAN_LIST[$LINK]
                if ($BAN_LINK -ne 1 -and $MATCH_LINK -lt 1) {
                    continue main
                }

                $TMP_COUNT += $MATCH_LIST[$LINK]
            }

            if ($TMP_COUNT -eq 0) {
                $BAN_LIST[$CONNECTION] = 1
                continue main
            }

            $MATCH_LIST[$CONNECTION] = $TMP_COUNT
        }
    }


    function out_finder(
        [hashtable]$SERVERS_CONNECTIONS,
        [array]$STOPS
    ) {
        [int]$STOPS_count_goal = $STOPS.count - 1
        [int64]$FINAL_SUM = 1
        for ($a = 0; $a -lt $STOPS_count_goal; $a++) {
            [string]$START = $STOPS[$a]
            [string]$END_POINT = $STOPS[($a + 1)]
            [array]$START_CONNECTIONS = $SERVERS_CONNECTIONS[$START]
            [hashtable]$BAN_LIST = @{}
            [hashtable]$MATCH_LIST = @{}

            [hashtable]$segment_finder_args = @{
                SERVERS_CONNECTIONS = $SERVERS_CONNECTIONS
                CONNECTIONS         = $START_CONNECTIONS
                END_POINT           = $END_POINT
                PATH_COVERED        = $START
                BAN_LIST            = $BAN_LIST
                MATCH_LIST          = $MATCH_LIST
            }

            segment_finder @segment_finder_args

            [int]$SEGMENT_SUM = 0
            foreach ($CONNECTION in $START_CONNECTIONS) {
                $SEGMENT_SUM += $MATCH_LIST[$CONNECTION]
            }

            $FINAL_SUM *= $SEGMENT_SUM
        }

        $FINAL_SUM
    }
}


process{
    [hashtable]$SERVERS_CONNECTIONS = file_parser -FILE_NAME $FILE_NAME

    [array]$STOPS = stops_creator -START $START -MIDDLE_STOPS $MIDDLE_STOPS -END $END

    [hashtable]$out_finder_args = @{
        SERVERS_CONNECTIONS = $SERVERS_CONNECTIONS
        STOPS               = $STOPS
    }

    [int64]$FINAL_SUM = out_finder @out_finder_args

    Write-Host (
        "In total, there are $FINAL_SUM different" +
        " paths leading from svr to out that visit both dac and fft"
    ) -ForegroundColor Green
}