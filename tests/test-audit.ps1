. (Join-Path $PSScriptRoot "../checks.ps1")

$script:passed = 0

function Assert-Equal {
    param($Name, $Actual, $Expected)

    if ($Actual -ne $Expected) {
        throw "$Name : expected $Expected, got $Actual"
    }

    Write-Host "[PASS] $Name" -ForegroundColor Green
    $script:passed++
}

$container = [PSCustomObject]@{
    Name = "/test-container"

    Config = [PSCustomObject]@{
        User = "10001"
    }

    HostConfig = [PSCustomObject]@{
        Privileged = $false
        Memory = 128MB
        ReadonlyRootfs = $true
        NetworkMode = "bridge"
    }

    NetworkSettings = [PSCustomObject]@{
        Ports = [PSCustomObject]@{
            "80/tcp" = @(
                [PSCustomObject]@{
                    HostIp = "127.0.0.1"
                }
            )
        }
    }

    Mounts = @()
}

$result = Get-ContainerAudit $container

Assert-Equal "Non-root user" $result.User "10001"
Assert-Equal "Non-privileged container" $result.Privileged "OK"
Assert-Equal "Memory limit" $result.Memory "128 MB"
Assert-Equal "Local port" $result.Ports "LOCAL ONLY"
Assert-Equal "No Docker socket" $result.Socket "OK"
Assert-Equal "Read-only filesystem" $result.Filesystem "READ ONLY"

$container.Config.User = ""
$container.HostConfig.Privileged = $true
$container.HostConfig.Memory = 0
$container.HostConfig.ReadonlyRootfs = $false
$container.NetworkSettings.Ports."80/tcp"[0].HostIp = "0.0.0.0"

$container.Mounts = @(
    [PSCustomObject]@{
        Source = "/var/run/docker.sock"
        Destination = "/var/run/docker.sock"
    }
)

$result = Get-ContainerAudit $container

Assert-Equal "Root detection" $result.User "ROOT"
Assert-Equal "Privileged detection" $result.Privileged "WARNING"
Assert-Equal "Missing memory limit" $result.Memory "NO LIMIT"
Assert-Equal "Exposed port detection" $result.Ports "REVIEW"
Assert-Equal "Docker socket detection" $result.Socket "WARNING"
Assert-Equal "Writable filesystem" $result.Filesystem "WRITABLE"

Write-Host "$script:passed tests passed."
