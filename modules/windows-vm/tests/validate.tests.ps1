param(
    [Parameter(Mandatory)] [string] $ResourceGroupName,
    [Parameter(Mandatory)] [string] $SubscriptionId
)
BeforeAll {
    Set-AzContext -SubscriptionId $SubscriptionId | Out-Null
    $script:vm  = Get-AzVM -ResourceGroupName $ResourceGroupName -Name 'vm-win-btest' -ErrorAction SilentlyContinue
    $script:nic = Get-AzNetworkInterface -ResourceGroupName $ResourceGroupName |
                  Where-Object { $_.VirtualMachine.Id -eq $script:vm.Id }
}

Describe 'windows-vm module' {
    It 'VM should be deployed' {
        $script:vm | Should -Not -BeNullOrEmpty
    }
    It 'should run Windows Server 2022 Gen2' {
        $script:vm.StorageProfile.ImageReference.Offer | Should -Be 'WindowsServer'
        $script:vm.StorageProfile.ImageReference.Sku   | Should -Be '2022-datacenter-g2'
    }
    It 'should have system-assigned managed identity' {
        $script:vm.Identity.Type        | Should -Be 'SystemAssigned'
        $script:vm.Identity.PrincipalId | Should -Not -BeNullOrEmpty
    }
    It 'should be in running state' {
        $status = (Get-AzVM -ResourceGroupName $ResourceGroupName -Name 'vm-win-btest' -Status).Statuses |
                  Where-Object { $_.Code -like 'PowerState/*' }
        $status.Code | Should -Be 'PowerState/running'
    }
    It 'automatic updates should be enabled' {
        $script:vm.OSProfile.WindowsConfiguration.EnableAutomaticUpdates | Should -Be $true
    }
    It 'boot diagnostics should be enabled' {
        $script:vm.DiagnosticsProfile.BootDiagnostics.Enabled | Should -Be $true
    }
    It 'NIC should have a private IP' {
        $script:nic.IpConfigurations[0].PrivateIpAddress | Should -Match '^\d+\.\d+\.\d+\.\d+$'
    }
    It 'computer name should not exceed 15 characters' {
        $script:vm.OSProfile.ComputerName.Length | Should -BeLessOrEqual 15
    }
    It 'should have correct tags' {
        $script:vm.Tags['module'] | Should -Be 'windows-vm'
    }
}
