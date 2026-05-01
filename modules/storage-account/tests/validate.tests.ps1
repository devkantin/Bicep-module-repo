param(
    [Parameter(Mandatory)] [string] $ResourceGroupName,
    [Parameter(Mandatory)] [string] $SubscriptionId
)
BeforeAll {
    Set-AzContext -SubscriptionId $SubscriptionId | Out-Null
    $script:sa = Get-AzStorageAccount -ResourceGroupName $ResourceGroupName |
                 Where-Object { $_.StorageAccountName -like 'stbiceptest*' } |
                 Select-Object -First 1
}

Describe 'storage-account module' {
    It 'Storage account should be deployed' {
        $script:sa | Should -Not -BeNullOrEmpty
    }
    It 'SKU should be Standard_LRS' {
        $script:sa.Sku.Name | Should -Be 'Standard_LRS'
    }
    It 'kind should be StorageV2' {
        $script:sa.Kind | Should -Be 'StorageV2'
    }
    It 'should enforce HTTPS only' {
        $script:sa.EnableHttpsTrafficOnly | Should -Be $true
    }
    It 'should enforce minimum TLS 1.2' {
        $script:sa.MinimumTlsVersion | Should -Be 'TLS1_2'
    }
    It 'should not allow blob public access' {
        $script:sa.AllowBlobPublicAccess | Should -Be $false
    }
    It 'access tier should be Hot' {
        $script:sa.AccessTier | Should -Be 'Hot'
    }
    It 'should have primary blob endpoint' {
        $script:sa.PrimaryEndpoints.Blob | Should -Not -BeNullOrEmpty
    }
    It 'should have correct tags' {
        $script:sa.Tags['environment'] | Should -Be 'test'
        $script:sa.Tags['module']      | Should -Be 'storage-account'
    }
}
