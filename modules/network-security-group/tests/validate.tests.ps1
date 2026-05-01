param(
    [Parameter(Mandatory)] [string] $ResourceGroupName,
    [Parameter(Mandatory)] [string] $SubscriptionId
)
BeforeAll {
    Set-AzContext -SubscriptionId $SubscriptionId | Out-Null
    $script:nsg = Get-AzNetworkSecurityGroup -ResourceGroupName $ResourceGroupName -Name 'nsg-bicep-module-test' -ErrorAction SilentlyContinue
}

Describe 'network-security-group module' {
    It 'NSG should be deployed' {
        $script:nsg | Should -Not -BeNullOrEmpty
    }
    It 'should have 3 security rules' {
        $script:nsg.SecurityRules.Count | Should -Be 3
    }
    It 'allow-https rule should exist and allow port 443 inbound' {
        $r = $script:nsg.SecurityRules | Where-Object { $_.Name -eq 'allow-https' }
        $r                         | Should -Not -BeNullOrEmpty
        $r.Access                  | Should -Be 'Allow'
        $r.Direction               | Should -Be 'Inbound'
        $r.DestinationPortRange    | Should -Be '443'
        $r.Protocol                | Should -Be 'Tcp'
        $r.Priority                | Should -Be 100
    }
    It 'allow-ssh-vnet rule should restrict SSH to VirtualNetwork only' {
        $r = $script:nsg.SecurityRules | Where-Object { $_.Name -eq 'allow-ssh-vnet' }
        $r                         | Should -Not -BeNullOrEmpty
        $r.SourceAddressPrefix     | Should -Be 'VirtualNetwork'
        $r.DestinationPortRange    | Should -Be '22'
        $r.Access                  | Should -Be 'Allow'
    }
    It 'deny-all-inbound rule should deny all remaining inbound at priority 4000' {
        $r = $script:nsg.SecurityRules | Where-Object { $_.Name -eq 'deny-all-inbound' }
        $r           | Should -Not -BeNullOrEmpty
        $r.Access    | Should -Be 'Deny'
        $r.Priority  | Should -Be 4000
    }
    It 'should have correct tags' {
        $script:nsg.Tag['module'] | Should -Be 'network-security-group'
    }
    It 'rules should have unique priorities' {
        $priorities = $script:nsg.SecurityRules | Select-Object -ExpandProperty Priority
        ($priorities | Sort-Object -Unique).Count | Should -Be $priorities.Count
    }
}
