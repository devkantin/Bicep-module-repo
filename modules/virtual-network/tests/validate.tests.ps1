param(
    [Parameter(Mandatory)] [string] $ResourceGroupName,
    [Parameter(Mandatory)] [string] $SubscriptionId
)
BeforeAll {
    Set-AzContext -SubscriptionId $SubscriptionId | Out-Null
    $script:vnet = Get-AzVirtualNetwork -ResourceGroupName $ResourceGroupName -Name 'vnet-bicep-module-test' -ErrorAction SilentlyContinue
}

Describe 'virtual-network module' {
    It 'VNet should be deployed' {
        $script:vnet | Should -Not -BeNullOrEmpty
    }
    It 'should have correct address space' {
        $script:vnet.AddressSpace.AddressPrefixes | Should -Contain '10.99.0.0/16'
    }
    It 'should have 2 subnets' {
        $script:vnet.Subnets.Count | Should -Be 2
    }
    It 'subnet-app should exist with correct prefix' {
        $s = $script:vnet.Subnets | Where-Object { $_.Name -eq 'subnet-app' }
        $s | Should -Not -BeNullOrEmpty
        $s.AddressPrefix | Should -Be '10.99.1.0/24'
    }
    It 'subnet-data should exist with correct prefix' {
        $s = $script:vnet.Subnets | Where-Object { $_.Name -eq 'subnet-data' }
        $s | Should -Not -BeNullOrEmpty
        $s.AddressPrefix | Should -Be '10.99.2.0/24'
    }
    It 'should have correct tags' {
        $script:vnet.Tag['environment'] | Should -Be 'test'
        $script:vnet.Tag['module']      | Should -Be 'virtual-network'
    }
    It 'DDoS protection should be disabled' {
        $script:vnet.EnableDdosProtection | Should -Be $false
    }
    It 'private endpoint network policies should be Disabled on subnets' {
        $script:vnet.Subnets | ForEach-Object {
            $_.PrivateEndpointNetworkPolicies | Should -Be 'Disabled'
        }
    }
}
