function Get-ContainerAudit {
    param($Container)

    $user = $Container.Config.User

    if (-not $user -or ($user -split ":")[0] -in @("root", "0")) {
        $user = "ROOT"
    }

    $privileged = if ($Container.HostConfig.Privileged) {
        "WARNING"
    } else {
        "OK"
    }

    $memory = if ($Container.HostConfig.Memory -eq 0) {
        "NO LIMIT"
    } else {
        "$([math]::Round($Container.HostConfig.Memory / 1MB)) MB"
    }

    $ports = "NOT PUBLISHED"

    foreach ($port in $Container.NetworkSettings.Ports.PSObject.Properties) {
        foreach ($binding in $port.Value) {
            if ($null -eq $binding) {
                continue
            }

            if ($binding.HostIp -notin @("127.0.0.1", "::1")) {
                $ports = "REVIEW"
            }
            elseif ($ports -ne "REVIEW") {
                $ports = "LOCAL ONLY"
            }
        }
    }

    if ($Container.HostConfig.NetworkMode -eq "host") {
        $ports = "HOST NETWORK"
    }

    $socket = "OK"

    foreach ($mount in $Container.Mounts) {
        if ($mount.Source -match 'docker\.sock|docker_engine|dockerDesktopLinuxEngine' -or
            $mount.Destination -match 'docker\.sock|docker_engine|dockerDesktopLinuxEngine') {
            $socket = "WARNING"
        }
    }

    $filesystem = if ($Container.HostConfig.ReadonlyRootfs) {
        "READ ONLY"
    } else {
        "WRITABLE"
    }

    [PSCustomObject]@{
        Container  = $Container.Name.TrimStart("/")
        User       = $user
        Privileged = $privileged
        Memory     = $memory
        Ports      = $ports
        Socket     = $socket
        Filesystem = $filesystem
    }
}
