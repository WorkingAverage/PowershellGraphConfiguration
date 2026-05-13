<#
.SYNOPSIS
	Retrieve Sign-ins for a particular computer using their name.
.DESCRIPTION
	Retrieves multiple informations from the Entra ID device audit logs allowing to get a list of people who used this particular devices.
	A starting date and a end date can be used to pinpoint the search.
	The argument "top" can be used to retrieve the X last results
.EXAMPLE
	Get-DeviceSignIns -ComputerName "PC01"
	Explanation of the function or its result. You can include multiple examples with additional .EXAMPLE lines
.EXAMPLE
	Get-DeviceSignIns -ComputerName "PC02" -Top 5
	Explanation of the function or its result. You can include multiple examples with additional .EXAMPLE lines
.EXAMPLE
	Get-DeviceSignIns -ComputerName "PC02" -StartDate "01/02/2026" -EndDate "04/02/2026"
	Explanation of the function or its result. You can include multiple examples with additional .EXAMPLE lines

#>

function Get-DeviceSignIns {
	param (
		[Parameter(Mandatory = $true)]$ComputerName,
		[Parameter()]$StartDate,
		[Parameter()]$EndState,
		[Parameter()]$Top
	)
	begin {
		Connect-MgGraph -Scopes "AuditLog.Read.All" -NoWelcome -ContextScope Process
		$ComputerName = $ComputerName.ToUpper()
	}

	process {
		$fullUrl = "https://graph.microsoft.com/v1.0/auditLogs/signIns?`$select=createdDateTime,AppDisplayName,UserDisplayName,UserPrincipalName,Status,DeviceDetail&`$filter=(contains(devicedetail/displayname,`'$computername`') and appDisplayName eq `'Windows Sign In')"

		if ($PSBoundParameters.ContainsKey('Top') -and $Top -is [int]) {
			$fullUrl += "&`$Top=$Top"
		}
		else {
			$fullUrl += "&`$Top=5"
		}

		$response = Invoke-MgGraphRequest -Uri $fullUrl
		if ($null -eq $response['value']) {
			Write-Host "No results found." -ForegroundColor Yellow

		}
		$report = foreach ($entry in $response.value) {
			[pscustomobject]@{
				createdDateTime   = $entry.createdDateTime.ToLocalTime()
				userDisplayName   = $entry.userDisplayName
				UserPrincipalName = $entry.userPrincipalName
				deviceDisplayName = $entry.devicedetail.displayName
				status            = if ($entry.status.errorcode -eq 0) {
					"Success"
				}
				else {
					"Failure"
				}
			}
		}
		Write-Host $report
	}
}