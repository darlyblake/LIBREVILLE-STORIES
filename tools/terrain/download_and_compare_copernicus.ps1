# Download the public Copernicus GLO-30 tile for Libreville and compare it
# with the SRTM grid already stored in this repository.
# Run from the repository root in Windows PowerShell.
$ErrorActionPreference = "Stop"

$url = "https://copernicus-dem-30m.s3.amazonaws.com/Copernicus_DSM_COG_10_N00_00_E009_00_DEM/Copernicus_DSM_COG_10_N00_00_E009_00_DEM.tif"
$outDir = Join-Path (Get-Location) "data\terrain\sources"
$outFile = Join-Path $outDir "Copernicus_Libreville_GLO30.tif"

New-Item -ItemType Directory -Force -Path $outDir | Out-Null
Write-Host "Téléchargement Copernicus GLO-30..."
curl.exe -L --fail --retry 3 $url -o $outFile
if ($LASTEXITCODE -ne 0) { throw "Échec du téléchargement Copernicus (curl exit $LASTEXITCODE)." }

Write-Host "Installation des dépendances Python..."
python -m pip install --upgrade numpy rasterio
if ($LASTEXITCODE -ne 0) { throw "Installation de numpy/rasterio échouée." }

Write-Host "Comparaison avec le SRTM existant..."
python tools/terrain/compare_dem_sources.py --copernicus $outFile
if ($LASTEXITCODE -ne 0) { throw "La comparaison des MNS a échoué." }

Write-Host "Terminé. Résultats dans build\terrain-comparison."
