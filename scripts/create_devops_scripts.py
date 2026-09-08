import subprocess
import json
import os
import sys

# Agregar path para python-docx
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from generate_ddp import create_ddp

# Ruta portable: raiz del toolkit = carpeta padre de /scripts.
TOOLKIT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Leer credenciales
cred_path = os.path.join(TOOLKIT_ROOT, "credenciales-jira.json")
with open(cred_path, 'r') as f:
    cred = json.load(f)

base_url = cred['jira_base_url']
email = cred['jira_email']
token = cred['jira_api_token']

# Paths (ejemplo: ajustar el numero de epica segun corresponda)
output_dir = os.path.join(TOOLKIT_ROOT, "erd-documents", "DMSDELIVER-1651")
png_path = os.path.join(output_dir, "recepcion-de-vehiculos.png")
sql_path = os.path.join(output_dir, "recepcion-vehiculos.sql")
sql_tecnica_path = os.path.join(output_dir, "recepcion-vehiculos-datos-tablas-tecnicas.sql")

constructive_key = "DEV-4275"

def run_ps_attach(issue_key, file_path):
    """Adjuntar archivo a un issue de Jira via PowerShell"""
    filename = os.path.basename(file_path)
    ps_script = f'''
$pair = "{email}:{token}"
$base64 = [System.Convert]::ToBase64String([System.Text.Encoding]::ASCII.GetBytes($pair))
$fileBytes = [System.IO.File]::ReadAllBytes("{file_path}")
$fileName = "{filename}"
$boundary = [System.Guid]::NewGuid().ToString()
$LF = "`r`n"
$bodyLines = @(
    "--$boundary",
    "Content-Disposition: form-data; name=`"file`"; filename=`"$fileName`"",
    "Content-Type: application/octet-stream",
    "",
    [System.Text.Encoding]::UTF8.GetString($fileBytes),
    "--$boundary--"
)
$body = $bodyLines -join $LF
$headers = @{{
    Authorization = "Basic $base64"
    "X-Atlassian-Token" = "no-check"
}}
try {{
    $response = Invoke-RestMethod -Uri "{base_url}/rest/api/3/issue/{issue_key}/attachments" -Headers $headers -Method Post -Body $body -ContentType "multipart/form-data; boundary=$boundary"
    Write-Output "OK: $fileName adjuntado a {issue_key}"
}} catch {{
    Write-Output "ERROR: $($_.Exception.Message)"
}}
'''
    result = subprocess.run(["powershell", "-Command", ps_script], capture_output=True, text=True)
    print(result.stdout.strip())
    return result.returncode == 0

def run_ps_create_issue(issue_json):
    """Crear issue en Jira via PowerShell"""
    # Escapar JSON para PowerShell
    json_str = json.dumps(issue_json).replace('"', '\\"')
    ps_script = f'''
$pair = "{email}:{token}"
$base64 = [System.Convert]::ToBase64String([System.Text.Encoding]::ASCII.GetBytes($pair))
$headers = @{{
    Authorization = "Basic $base64"
    "Content-Type" = "application/json"
}}
$body = "{json_str}"
try {{
    $response = Invoke-RestMethod -Uri "{base_url}/rest/api/3/issue" -Headers $headers -Method Post -Body $body
    Write-Output $response.key
}} catch {{
    Write-Output "ERROR: $($_.Exception.Message)"
}}
'''
    result = subprocess.run(["powershell", "-Command", ps_script], capture_output=True, text=True)
    return result.stdout.strip()

def run_ps_link(inward_key, outward_key, link_type="Blocks"):
    """Crear link entre issues"""
    ps_script = f'''
$pair = "{email}:{token}"
$base64 = [System.Convert]::ToBase64String([System.Text.Encoding]::ASCII.GetBytes($pair))
$headers = @{{
    Authorization = "Basic $base64"
    "Content-Type" = "application/json"
}}
$body = '{{"type":{{"name":"{link_type}"}},"inwardIssue":{{"key":"{inward_key}"}},"outwardIssue":{{"key":"{outward_key}"}}}}'
try {{
    Invoke-RestMethod -Uri "{base_url}/rest/api/3/issueLink" -Headers $headers -Method Post -Body $body
    Write-Output "LINK OK: {inward_key} blocks {outward_key}"
}} catch {{
    Write-Output "ERROR LINK: $($_.Exception.Message)"
}}
'''
    result = subprocess.run(["powershell", "-Command", ps_script], capture_output=True, text=True)
    print(result.stdout.strip())


print("=" * 60)
print("PASO 1: Adjuntar .png y .sql al ticket constructivo DEV-4275")
print("=" * 60)

run_ps_attach(constructive_key, png_path)
run_ps_attach(constructive_key, sql_path)

print("\n" + "=" * 60)
print("PASO 2: Crear ticket DevOps de ejecucion de scripts")
print("=" * 60)

# Crear DevOps Task
devops_issue = {
    "fields": {
        "project": {"key": "DEV"},
        "issuetype": {"name": "Devops Task"},
        "summary": "Solicitud de ejecucion de scripts en STAGE y PROD",
        "assignee": {"accountId": "712020:3ad9d631-5ff4-4a71-8d9c-2077331377f7"},
        "description": {
            "type": "doc",
            "version": 1,
            "content": [
                {
                    "type": "paragraph",
                    "content": [
                        {"type": "text", "text": "Se solicita por intermedio de este tkt la ejecucion en STAGE y PROD de la query indicada en el ddp adjunto"}
                    ]
                }
            ]
        }
    }
}

devops_key = run_ps_create_issue(devops_issue)
print(f"DevOps creado: {devops_key}")
print(f"URL: {base_url}/browse/{devops_key}")

if devops_key and not devops_key.startswith("ERROR"):
    # Extraer numero del ticket
    ticket_number = devops_key.replace("DEV-", "")
    
    print("\n" + "=" * 60)
    print(f"PASO 3: Generar DDP_STAGE_PROD_{ticket_number}.docx")
    print("=" * 60)
    
    scripts = [
        ("recepcion-vehiculos.sql", "Creacion de tablas para recepcion de vehiculos en el taller"),
        ("recepcion-vehiculos-datos-tablas-tecnicas.sql", "INSERT de estados de recepcion (pending_reception, admitted)")
    ]
    
    ddp_path = create_ddp(ticket_number, scripts, output_dir)
    print(f"DDP generado: {ddp_path}")
    
    print("\n" + "=" * 60)
    print(f"PASO 4: Adjuntar DDP y SQLs al ticket DevOps {devops_key}")
    print("=" * 60)
    
    run_ps_attach(devops_key, ddp_path)
    run_ps_attach(devops_key, sql_path)
    run_ps_attach(devops_key, sql_tecnica_path)
    
    print("\n" + "=" * 60)
    print(f"PASO 5: Linkear {devops_key} -> {constructive_key}")
    print("=" * 60)
    
    run_ps_link(devops_key, constructive_key)
    
    print("\n" + "=" * 60)
    print("RESUMEN")
    print("=" * 60)
    print(f"Constructivo: {base_url}/browse/{constructive_key}")
    print(f"  - Adjuntos: recepcion-de-vehiculos.png, recepcion-vehiculos.sql")
    print(f"DevOps Scripts: {base_url}/browse/{devops_key}")
    print(f"  - Adjuntos: DDP_STAGE_PROD_{ticket_number}.docx, recepcion-vehiculos.sql, recepcion-vehiculos-datos-tablas-tecnicas.sql")
    print(f"  - Link: {devops_key} blocks {constructive_key}")
else:
    print("ERROR: No se pudo crear el ticket DevOps")
