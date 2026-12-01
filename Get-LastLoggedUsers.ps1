function Get-LastLoggedUsers {
	<#
.SYNOPSIS
	Get last logged users remotely from the targeted computer
.DESCRIPTION
	Search log events 7001 and 7002 to find the last logged users on the remote device.
	ComputerName : Targeted device with IP/Hostname
	Days : Get the logs from the last n days

.EXAMPLE
	Get-LastLoggedUsers -ComputerName PC01 [-Days 2]
#>
	[CmdletBinding()]
	param
	(
		[Parameter(Mandatory = $true, Position = 0)]$ComputerName,
		[Parameter(Position = 1)][int]$days = -1,
		[Parameter(Mandatory = $false)][pscredential][alias("Credential")]$Creds
	)

	begin {
		if ($days -gt 0) {
			$days = - $days
		}
	}

	process {
		return Invoke-Command -ComputerName $ComputerName -ScriptBlock {
			$days = $using:days
			$logs = Get-EventLog system -Source Microsoft-Windows-Winlogon -After (Get-Date).AddDays($days)
			$res = @()
			foreach ($log in $logs) {
				if ($log.instanceid -eq 7001) {
					$type = "Logon"
				}
				elseif ($log.instanceid -eq 7002) {
					$type = "Logoff"
				}
				else {
					continue
				}
				$res += New-Object PSObject -Property @{ComputerName = $ComputerName; Time = $log.TimeWritten; Event = $type; User = (New-Object System.Security.Principal.SecurityIdentifier $Log.ReplacementStrings[1]).Translate([System.Security.Principal.NTAccount]) }
			}
			return $res
		}
	}
}