param(
    [Parameter(Mandatory)] [string] $ResourceGroupName,
    [Parameter(Mandatory)] [string] $SubscriptionId
)
BeforeAll {
    Set-AzContext -SubscriptionId $SubscriptionId | Out-Null
    $script:kv = Get-AzKeyVault -ResourceGroupName $ResourceGroupName |
                 Where-Object { $_.VaultName -like 'kv-btest-*' } |
                 Select-Object -First 1
}

Describe 'key-vault module' {
    It 'Key Vault should be deployed' {
        $script:kv | Should -Not -BeNullOrEmpty
    }
    It 'SKU should be standard' {
        $script:kv.Sku | Should -Be 'Standard'
    }
    It 'should use RBAC authorization' {
        $script:kv.EnableRbacAuthorization | Should -Be $true
    }
    It 'should have soft delete enabled' {
        $script:kv.EnableSoftDelete | Should -Be $true
    }
    It 'soft delete retention should be 7 days' {
        $script:kv.SoftDeleteRetentionInDays | Should -Be 7
    }
    It 'purge protection should be disabled (test environment)' {
        $script:kv.EnablePurgeProtection | Should -Not -Be $true
    }
    It 'vault URI should be accessible' {
        $script:kv.VaultUri | Should -Match '^https://'
    }
    It 'should have correct tags' {
        $script:kv.Tags['module'] | Should -Be 'key-vault'
    }
    It 'tenant ID should match current subscription' {
        $tenantId = (Get-AzContext).Tenant.Id
        $script:kv.TenantId.ToString() | Should -Be $tenantId
    }
}
