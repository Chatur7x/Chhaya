$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'android_acceptance_preflight.ps1')

# No adb, Flutter, device, or account storage is accessed by this test.
$package = 'com.chaaya.app.chaaya.acceptance_fixture'
function Invoke-FakeAdb {
    $call = $args -join ' '
    $script:calls += $call
    if ($script:responses.Count -eq 0) { throw "Unexpected command: $call" }
    $response = $script:responses.Dequeue()
    Set-Variable -Name LASTEXITCODE -Value $response.code -Scope 1
    $response.output
}

function Test-Preflight {
    param([string]$Name, [object[]]$Responses, [string]$ExpectedError = '', [int]$ExpectedCalls)
    $script:calls = @()
    $script:responses = [Collections.Generic.Queue[object]]::new()
    foreach ($response in $Responses) { $script:responses.Enqueue($response) }
    $errorMessage = ''
    try {
        Assert-AndroidAcceptancePackageAbsent -Adb Invoke-FakeAdb -Device fixture -Package $package
    } catch { $errorMessage = $_.Exception.Message }
    if ($ExpectedError -eq '') {
        if ($errorMessage -ne '') { throw "${Name}: unexpected failure: $errorMessage" }
    } elseif ($errorMessage -notlike "*$ExpectedError*") {
        throw "${Name}: expected '$ExpectedError', got '$errorMessage'"
    }
    if ($script:calls.Count -ne $ExpectedCalls) { throw "${Name}: wrong command count" }
    foreach ($call in $script:calls) {
        if ($call -notmatch '^-s fixture shell pm list (users|packages --user [0-9]+ -u com\.chaaya\.app\.chaaya\.acceptance_fixture)$') {
            throw "${Name}: command is not an expected read-only inspection: $call"
        }
    }
    Write-Output "PASS $Name"
}

$users = @{ code = 0; output = @('Users:', '    UserInfo{0:Owner:c13} running', '    UserInfo{11:Private space:1090}') }
$empty = @{ code = 0; output = @() }
$present = @{ code = 0; output = @("package:$package") }
Test-Preflight 'all users absent' @($users, $empty, $empty) -ExpectedCalls 3
Test-Preflight 'owner existing package' @($users, $present) 'existing package' -ExpectedCalls 2
Test-Preflight 'private-space existing package' @($users, $empty, $present) 'Android user 11' -ExpectedCalls 3
Test-Preflight 'enumeration fails' @(@{code = 1; output = @('permission denied')}) 'enumerate Android users' -ExpectedCalls 1
Test-Preflight 'empty user listing' @($empty) 'No Android users' -ExpectedCalls 1
Test-Preflight 'unrecognized user listing' @(@{code = 0; output = @('Error: permission denied')}) 'Unrecognized Android user' -ExpectedCalls 1
Test-Preflight 'duplicate user listing' @(@{code = 0; output = @('UserInfo{0:Owner:c13}', 'UserInfo{0:Owner:c13}')}) 'Invalid Android user' -ExpectedCalls 1
Test-Preflight 'overflow user id' @(@{code = 0; output = @('UserInfo{99999999999999:Owner:c13}')}) 'Invalid Android user' -ExpectedCalls 1
Test-Preflight 'profile package inspection fails' @($users, $empty, @{code = 1; output = @('denied')}) 'inspect packages for Android user 11' -ExpectedCalls 3
Test-Preflight 'success exit with error text' @($users, $empty, @{code = 0; output = @('Error: user is locked')}) 'Unrecognized package listing' -ExpectedCalls 3
Test-Preflight 'prefix match is not exact package' @($users, @{code = 0; output = @("package:${package}_other")}, $empty) -ExpectedCalls 3
