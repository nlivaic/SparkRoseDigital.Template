Write-Output "This script will set up the git init (if not done already) and initialize githooks."
Write-Output "Please enter following information to configure SparkRoseDigital_Template application for local use."
Write-Output "Values you provide here will be bound to .env file."
Write-Output "Default values are provided for usernames and passwords, but you can enter a different value if you like."
Write-Output "Some inputs do not have default values, you will probably have to get these yourself from external systems (Azure)."
Write-Output "You can rerun the script but no new values will be applied to the .env file."
Write-Output "If you want to edit a previously provided value, it is best to edit .env file manually."

# If none, create a ".env" file
if (!(Test-Path ".env"))
{
   New-Item -name ".env" -type "file" -value @"
APPLICATIONINSIGHTS_CONNECTION_STRING=<applicationinsights_connection_string>
SparkRoseDigital_TemplateDbConnection=Data Source=sparkrosedigital_template.sql;Initial Catalog=SparkRoseDigital_TemplateDb;Encrypt=False
SparkRoseDigital_TemplateDb_Migrations_Connection=Data Source=host.docker.internal,1433;Initial Catalog=SparkRoseDigital_TemplateDb;Encrypt=False
MessageBroker=<msg_broker_connection_string>
MessageBrokerAdministration=<msg_broker_administration_connection_string>
DbUser=<db_user>
DbPassword=<db_pw>
DbAdminPassword=<db_admin_pw>
AuthAuthority=https://login.microsoftonline.com/<auth_tenant_id>/v2.0
AuthAudience=<auth_audience>
AuthValidIssuer=https://sts.windows.net/<auth_tenant_id>/
KeyVault__Uri=<keyvault_uri>
"@
    Write-Host "Created new '.env' file."
}

# Database administrator password
$db_admin_pw_default = "Pa55w0rd_1337"
if (!($db_admin_pw = Read-Host "Database admin password [$db_admin_pw_default]")) { $db_admin_pw = $db_admin_pw_default }
# Database username
$db_user_default = "SparkRoseDigital_TemplateDb_Login"
if (!($db_user = Read-Host "Database user name [$db_user_default]")) { $db_user = $db_user_default }
# Database password
$db_pw_default = 'Pa55w0rd_1337'
if (!($db_pw = Read-Host "Database user password [$db_pw_default]")) { $db_pw = $db_pw_default }
# Message broker connection string
# Defaults to the local Service Bus emulator from docker-compose. The emulator serves the administration API
# on a separate port (5300), so it needs a second connection string. Leave it empty for a real Azure Service Bus.
$msg_broker_administration_connection_string = ""
if (!($msg_broker_connection_string = Read-Host "Message broker connection string (Azure Service Bus) [if empty then default to local emulator]"))
{
    $msg_broker_connection_string = "Endpoint=sb://sparkrosedigital_template.servicebus;SharedAccessKeyName=RootManageSharedAccessKey;SharedAccessKey=SAS_KEY_VALUE;UseDevelopmentEmulator=true;"
    $msg_broker_administration_connection_string = "Endpoint=sb://sparkrosedigital_template.servicebus:5300;SharedAccessKeyName=RootManageSharedAccessKey;SharedAccessKey=SAS_KEY_VALUE;UseDevelopmentEmulator=true;"
}
# Azure Application Insights Connection String
$applicationinsights_connection_string = Read-Host -Prompt 'Application Insights connection string (Azure)'
# Azure AD Tenant Id
$auth_tenant_id = Read-Host -Prompt 'Azure AD Tenant Id'
# Claim identifying this API
$auth_audience = Read-Host -Prompt 'This APIs audience identifier'
# Development environment Key Vault URI
$keyvault_uri = Read-Host -Prompt 'Development environment Key Vault URI'

(Get-Content ".env").replace("<db_admin_pw>", $db_admin_pw) | Set-Content ".env"
(Get-Content ".env").replace("<db_user>", $db_user) | Set-Content ".env"
(Get-Content ".env").replace("<db_pw>", $db_pw) | Set-Content ".env"
(Get-Content ".env").replace("<msg_broker_connection_string>", $msg_broker_connection_string) | Set-Content ".env"
(Get-Content ".env").replace("<msg_broker_administration_connection_string>", $msg_broker_administration_connection_string) | Set-Content ".env"
(Get-Content ".env").replace("<applicationinsights_connection_string>", $applicationinsights_connection_string) | Set-Content ".env"
(Get-Content ".env").replace("<auth_tenant_id>", $auth_tenant_id) | Set-Content ".env"
(Get-Content ".env").replace("<auth_audience>", $auth_audience) | Set-Content ".env"
(Get-Content ".env").replace("<keyvault_uri>", $keyvault_uri) | Set-Content ".env"

# git init only on a new repo
git rev-parse --is-inside-work-tree | Out-Null
if ( $LASTEXITCODE -ne 0)
{
    git init
    git add .gitignore
    git commit -m "gitignore"
}

git config core.hooksPath "./githooks"
