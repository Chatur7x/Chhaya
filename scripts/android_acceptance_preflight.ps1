function Assert-AndroidAcceptancePackageAbsent {
    param(
        [Parameter(Mandatory = $true)][string]$Adb,
        [Parameter(Mandatory = $true)][string]$Device,
        [Parameter(Mandatory = $true)][string]$Package
    )

    # Private-space/work-profile installs must be protected just like owner installs.
    $users = @(& $Adb -s $Device shell pm list users 2>&1)
    if ($LASTEXITCODE -ne 0) { throw 'Could not enumerate Android users.' }
    $userIds = @()
    foreach ($line in $users) {
        $text = ([string]$line).Trim()
        if ($text -eq '' -or $text -eq 'Users:') { continue }
        if ($text -notmatch '^UserInfo\{(?<id>[0-9]+):[^{}]*\}\s*(?:running)?$') {
            throw 'Unrecognized Android user listing; refusing acceptance installation.'
        }
        $userId = 0
        if (-not [int]::TryParse($Matches.id, [ref]$userId) -or $userId -in $userIds) {
            throw 'Invalid Android user listing; refusing acceptance installation.'
        }
        $userIds += $userId
    }
    if ($userIds.Count -eq 0) { throw 'No Android users could be verified.' }

    foreach ($userId in $userIds) {
        $packages = @(& $Adb -s $Device shell pm list packages --user $userId -u $Package 2>&1)
        if ($LASTEXITCODE -ne 0) { throw "Could not inspect packages for Android user $userId." }
        foreach ($line in $packages) {
            $text = ([string]$line).Trim()
            if ($text -eq '') { continue }
            if ($text -notmatch '^package:[A-Za-z0-9_]+(?:\.[A-Za-z0-9_]+)+$') {
                throw "Unrecognized package listing for Android user $userId; refusing acceptance installation."
            }
            if ($text -eq "package:$Package") {
                throw "Refusing to use existing package $Package in Android user $userId; select a fresh instance."
            }
        }
    }
}
