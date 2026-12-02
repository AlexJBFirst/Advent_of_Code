[CmdletBinding()]
Param(
    [Parameter(ValueFromPipeline)][String]$FILE_NAME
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


    function out_finder(
        [hashtable]$SERVERS_CONNECTIONS,
        [array]$START_POSITION
    ) {
        foreach ($CONNECTION in $START_POSITION) {
            if ($CONNECTION -eq 'out') {
                [int]1
                continue
            }

            if ($SERVERS_CONNECTIONS["$CONNECTION"]) {
                [hashtable]$out_finder_args = @{
                    SERVERS_CONNECTIONS = $SERVERS_CONNECTIONS
                    START_POSITION      = $SERVERS_CONNECTIONS["$CONNECTION"]
                }

                out_finder @out_finder_args
            }
        }
    }
}


process {
    [hashtable]$SERVERS_CONNECTIONS = file_parser -FILE_NAME $FILE_NAME

    [hashtable]$out_finder_args = @{
        SERVERS_CONNECTIONS = $SERVERS_CONNECTIONS
        START_POSITION      = $SERVERS_CONNECTIONS['you']
    }

    [array]$OUT = out_finder @out_finder_args

    [int]$SUM = $OUT.Count
    Write-Host (
        "In total, there are $SUM different" +
        " paths leading from you to out."
    ) -ForegroundColor Green
}
