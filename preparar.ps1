# Convierte la coleccion exportada de OBS en la plantilla del instalador
$base = $PSScriptRoot -replace '\\','/'
$json = Get-Content "$PSScriptRoot\Mangolewis.json" -Raw -Encoding UTF8
$plantilla = $json.Replace($base, '{{RUTA}}')

[IO.File]::WriteAllText("$PSScriptRoot\Mangolewis.template.json", $plantilla)

Write-Host "`nRevisa que estas URL no tengan tokens privados:" -ForegroundColor Yellow
[regex]::Matches($plantilla, 'https?://[^"\\ ]+') | ForEach-Object Value | Sort-Object -Unique

if ($plantilla -match '[A-Z]:/') {
    Write-Warning "Aun hay rutas absolutas: mueve esos archivos dentro de la carpeta."
}
