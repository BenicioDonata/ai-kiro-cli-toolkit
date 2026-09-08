# =============================================================================
# jira-utils.ps1 - Funciones utilitarias para interactuar con Jira API
# Usar: . "path\to\jira-utils.ps1" para importar las funciones
# =============================================================================

# Ruta portable: la raiz del toolkit es la carpeta padre de /scripts (donde vive este .ps1).
# Asi funciona sin importar el nombre de la carpeta ni donde este clonado el repo.
$script:toolkitRoot = Split-Path -Parent $PSScriptRoot
$script:credPath = Join-Path $script:toolkitRoot 'credenciales-jira.json'
$script:cred = Get-Content $script:credPath | ConvertFrom-Json
$script:encoded = [System.Convert]::ToBase64String([System.Text.Encoding]::ASCII.GetBytes("$($script:cred.jira_email):$($script:cred.jira_api_token)"))
$script:baseUrl = $script:cred.jira_base_url
$script:assignee = "712020:3ad9d631-5ff4-4a71-8d9c-2077331377f7"

Add-Type -AssemblyName System.Net.Http

# =============================================================================
# Upload de archivos (método binario correcto con HttpClient .NET)
# =============================================================================
function Upload-FileToJira {
    param(
        [string]$IssueKey,
        [string]$FilePath
    )
    
    $uri = "$script:baseUrl/rest/api/3/issue/$IssueKey/attachments"
    $fileName = [System.IO.Path]::GetFileName($FilePath)
    
    $httpClient = New-Object System.Net.Http.HttpClient
    $httpClient.DefaultRequestHeaders.Add("Authorization", "Basic $script:encoded")
    $httpClient.DefaultRequestHeaders.Add("X-Atlassian-Token", "no-check")
    
    $fileStream = [System.IO.File]::OpenRead($FilePath)
    $fileContent = New-Object System.Net.Http.StreamContent($fileStream)
    $fileContent.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::Parse("application/octet-stream")
    
    $multipart = New-Object System.Net.Http.MultipartFormDataContent
    $multipart.Add($fileContent, "file", $fileName)
    
    $response = $httpClient.PostAsync($uri, $multipart).Result
    
    $fileStream.Close()
    $httpClient.Dispose()
    
    if ($response.StatusCode -eq "OK") {
        Write-Output "ADJUNTO OK: $fileName -> $IssueKey"
        return $true
    } else {
        $body = $response.Content.ReadAsStringAsync().Result
        Write-Output "ERROR ADJUNTO: $fileName -> $($response.StatusCode)"
        return $false
    }
}

# =============================================================================
# Crear issue
# =============================================================================
function New-JiraIssue {
    param(
        [hashtable]$Fields
    )
    
    $headers = @{
        Authorization = "Basic $script:encoded"
        "Content-Type" = "application/json"
    }
    
    $body = @{ fields = $Fields } | ConvertTo-Json -Depth 20
    
    try {
        $response = Invoke-RestMethod -Uri "$script:baseUrl/rest/api/3/issue" -Headers $headers -Method Post -Body $body
        return $response.key
    } catch {
        Write-Output "ERROR creando issue: $($_.Exception.Message)"
        return $null
    }
}

# =============================================================================
# Actualizar issue
# =============================================================================
function Update-JiraIssue {
    param(
        [string]$IssueKey,
        [hashtable]$Fields
    )
    
    $headers = @{
        Authorization = "Basic $script:encoded"
        "Content-Type" = "application/json"
    }
    
    $body = @{ fields = $Fields } | ConvertTo-Json -Depth 20
    
    try {
        Invoke-RestMethod -Uri "$script:baseUrl/rest/api/3/issue/$IssueKey" -Headers $headers -Method Put -Body $body
        return $true
    } catch {
        Write-Output "ERROR actualizando $IssueKey : $($_.Exception.Message)"
        return $false
    }
}

# =============================================================================
# Crear link entre issues
# =============================================================================
function New-JiraLink {
    param(
        [string]$InwardKey,
        [string]$OutwardKey,
        [string]$LinkType = "Blocks"
    )
    
    $headers = @{
        Authorization = "Basic $script:encoded"
        "Content-Type" = "application/json"
    }
    
    $body = @{
        type = @{ name = $LinkType }
        inwardIssue = @{ key = $InwardKey }
        outwardIssue = @{ key = $OutwardKey }
    } | ConvertTo-Json -Depth 5
    
    try {
        Invoke-RestMethod -Uri "$script:baseUrl/rest/api/3/issueLink" -Headers $headers -Method Post -Body $body | Out-Null
        Write-Output "LINK OK: $InwardKey $LinkType $OutwardKey"
        return $true
    } catch {
        Write-Output "ERROR link: $($_.Exception.Message)"
        return $false
    }
}

# =============================================================================
# Descargar attachment de un issue
# =============================================================================
function Get-JiraAttachment {
    param(
        [string]$IssueKey,
        [string]$FileNamePattern,
        [string]$OutputPath
    )
    
    $headers = @{ Authorization = "Basic $script:encoded" }
    
    $issue = Invoke-RestMethod -Uri "$script:baseUrl/rest/api/3/issue/$IssueKey`?fields=attachment" -Headers $headers
    $attachment = $issue.fields.attachment | Where-Object { $_.filename -like $FileNamePattern } | Select-Object -First 1
    
    if ($attachment) {
        $wc = New-Object System.Net.WebClient
        $wc.Headers.Add("Authorization", "Basic $script:encoded")
        $wc.DownloadFile($attachment.content, $OutputPath)
        Write-Output "DESCARGADO: $($attachment.filename) -> $OutputPath"
        return $OutputPath
    } else {
        Write-Output "ERROR: No se encontro archivo con patron '$FileNamePattern' en $IssueKey"
        return $null
    }
}

# =============================================================================
# Calcular duedate según día de la semana
# =============================================================================
function Get-DueDate {
    $today = Get-Date
    $dayOfWeek = [int]$today.DayOfWeek  # 0=Dom, 1=Lun, 2=Mar, 3=Mie, 4=Jue, 5=Vie, 6=Sab
    $daysToAdd = switch ($dayOfWeek) {
        1 { 4 }  # Lun -> Vie
        2 { 3 }  # Mar -> Vie
        3 { 2 }  # Mie -> Vie
        4 { 4 }  # Jue -> Lun
        5 { 4 }  # Vie -> Mar
        6 { 3 }  # Sab -> Mar
        0 { 2 }  # Dom -> Mar
    }
    return $today.AddDays($daysToAdd).ToString("yyyy-MM-dd")
}

# =============================================================================
# Adjuntar múltiples archivos a un issue
# =============================================================================
function Upload-FilesToJira {
    param(
        [string]$IssueKey,
        [string[]]$FilePaths
    )
    
    foreach ($filePath in $FilePaths) {
        if (Test-Path $filePath) {
            Upload-FileToJira -IssueKey $IssueKey -FilePath $filePath
        } else {
            Write-Output "WARN: Archivo no encontrado: $filePath"
        }
    }
}

Write-Output "jira-utils.ps1 cargado OK"
Write-Output "  Base URL: $script:baseUrl"
Write-Output "  Funciones: Upload-FileToJira, New-JiraIssue, Update-JiraIssue, New-JiraLink, Get-JiraAttachment, Get-DueDate, Upload-FilesToJira"
