param(
    [Parameter(Mandatory)] [string] $ResourceGroupName,
    [Parameter(Mandatory)] [string] $SubscriptionId
)
BeforeAll {
    Set-AzContext -SubscriptionId $SubscriptionId | Out-Null
    $script:law = Get-AzOperationalInsightsWorkspace -ResourceGroupName $ResourceGroupName -Name 'law-bicep-module-test' -ErrorAction SilentlyContinue
}

Describe 'log-analytics module' {
    It 'workspace should be deployed' {
        $script:law | Should -Not -BeNullOrEmpty
    }
    It 'SKU should be PerGB2018' {
        $script:law.Sku | Should -Be 'PerGB2018'
    }
    It 'retention should be 30 days' {
        $script:law.RetentionInDays | Should -Be 30
    }
    It 'should have a workspace ID (customerId)' {
        $script:law.CustomerId | Should -Not -BeNullOrEmpty
    }
    It 'public network ingestion should be Enabled' {
        $script:law.PublicNetworkAccessForIngestion | Should -Be 'Enabled'
    }
    It 'public network query should be Enabled' {
        $script:law.PublicNetworkAccessForQuery | Should -Be 'Enabled'
    }
    It 'should have correct tags' {
        $script:law.Tags['module'] | Should -Be 'log-analytics'
    }
    It 'workspace should be in Succeeded provisioning state' {
        $script:law.ProvisioningState | Should -Be 'Succeeded'
    }
}
