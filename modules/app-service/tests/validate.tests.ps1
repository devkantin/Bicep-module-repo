param(
    [Parameter(Mandatory)] [string] $ResourceGroupName,
    [Parameter(Mandatory)] [string] $SubscriptionId
)
BeforeAll {
    Set-AzContext -SubscriptionId $SubscriptionId | Out-Null
    $script:plan = Get-AzAppServicePlan -ResourceGroupName $ResourceGroupName -Name 'asp-bicep-module-test' -ErrorAction SilentlyContinue
    $script:app  = Get-AzWebApp -ResourceGroupName $ResourceGroupName |
                   Where-Object { $_.Name -like 'app-btest-*' } | Select-Object -First 1
}

Describe 'app-service module' {
    It 'App Service Plan should be deployed' {
        $script:plan | Should -Not -BeNullOrEmpty
    }
    It 'plan SKU should be B1' {
        $script:plan.Sku.Name | Should -Be 'B1'
    }
    It 'plan should be Linux (reserved)' {
        $script:plan.Reserved | Should -Be $true
    }
    It 'Web App should be deployed' {
        $script:app | Should -Not -BeNullOrEmpty
    }
    It 'HTTPS only should be enforced' {
        $script:app.HttpsOnly | Should -Be $true
    }
    It 'should have system-assigned managed identity' {
        $script:app.Identity.Type        | Should -Be 'SystemAssigned'
        $script:app.Identity.PrincipalId | Should -Not -BeNullOrEmpty
    }
    It 'should have a default hostname' {
        $script:app.DefaultHostName | Should -Not -BeNullOrEmpty
        $script:app.DefaultHostName | Should -Match '\.azurewebsites\.net$'
    }
    It 'TLS version should be 1.2' {
        $config = Get-AzWebAppConfiguration -ResourceGroupName $ResourceGroupName -Name $script:app.Name
        $config.MinTlsVersion | Should -Be '1.2'
    }
    It 'HTTP/2 should be enabled' {
        $config = Get-AzWebAppConfiguration -ResourceGroupName $ResourceGroupName -Name $script:app.Name
        $config.Http20Enabled | Should -Be $true
    }
    It 'ENVIRONMENT app setting should be set' {
        $config = Get-AzWebAppConfiguration -ResourceGroupName $ResourceGroupName -Name $script:app.Name
        $setting = $config.AppSettings | Where-Object { $_.Name -eq 'ENVIRONMENT' }
        $setting.Value | Should -Be 'test'
    }
    It 'should have correct tags' {
        $script:app.Tags['module'] | Should -Be 'app-service'
    }
}
