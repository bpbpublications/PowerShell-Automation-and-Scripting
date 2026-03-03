
#https://www.powershellgallery.com/



Set-PsRepository -name PSGallery -InstallationPolicy Trusted

Get-Package

Install-Module -Name ExchangeOnlineManagement -Scope CurrentUser

#installed under C:\Users\testuser\Documents\WindowsPowerShell\Modules

Install-Module -Name ExchangeOnlineManagement -Scope AllUsers

#installed under C:\Program Files\WindowsPowerShell\Modules\ExchangeOnlineManagement

Import-Module -Name ExchangeOnlineManagement


Get-Command -module ExchangeOnlineManagement 


Find-Module exch*

