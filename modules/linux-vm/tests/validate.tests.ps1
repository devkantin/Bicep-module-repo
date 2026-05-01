param(
    [Parameter(Mandatory)] [string] $ResourceGroupName,
    [Parameter(Mandatory)] [string] $SubscriptionId
)
BeforeAll {
    Set-AzContext -SubscriptionId $SubscriptionId | Out-Null
    $script:vm  = Get-AzVM -ResourceGroupName $ResourceGroupName -Name 'vm-linux-btest' -ErrorAction SilentlyContinue
    $script:nic = Get-AzNetworkInterface -ResourceGroupName $ResourceGroupName |
                  Where-Object { $_.VirtualMachine.Id -eq $script:vm.Id }
}

Describe 'linux-vm module' {
    It 'VM should be deployed' {
        $script:vm | Should -Not -BeNullOrEmpty
    }
    It 'should run Ubuntu 22.04 LTS Gen2' {
        $script:vm.StorageProfile.ImageReference.Offer | Should -BeLike '*ubuntu*'
        $script:vm.StorageProfile.ImageReference.Sku   | Should -BeLike '22_04*'
    }
    It 'password authentication should be disabled' {
        $script:vm.OSProfile.LinuxConfiguration.DisablePasswordAuthentication | Should -Be $true
    }
    It 'SSH public key should be configured' {
        $script:vm.OSProfile.LinuxConfiguration.Ssh.PublicKeys.Count | Should -BeGreaterThan 0
    }
    It 'should have system-assigned managed identity' {
        $script:vm.Identity.Type        | Should -Be 'SystemAssigned'
        $script:vm.Identity.PrincipalId | Should -Not -BeNullOrEmpty
    }
    It 'should be in running state' {
        $status = (Get-AzVM -ResourceGroupName $ResourceGroupName -Name 'vm-linux-btest' -Status).Statuses |
                  Where-Object { $_.Code -like 'PowerState/*' }
        $status.Code | Should -Be 'PowerState/running'
    }
    It 'boot diagnostics should be enabled' {
        $script:vm.DiagnosticsProfile.BootDiagnostics.Enabled | Should -Be $true
    }
    It 'NIC should have a private IP' {
        $script:nic.IpConfigurations[0].PrivateIpAddress | Should -Match '^\d+\.\d+\.\d+\.\d+$'
    }
    It 'OS disk should use Standard_LRS (test SKU)' {
        $script:vm.StorageProfile.OsDisk.ManagedDisk.StorageAccountType | Should -Be 'Standard_LRS'
    }
    It 'should have correct tags' {
        $script:vm.Tags['module'] | Should -Be 'linux-vm'
    }
}
