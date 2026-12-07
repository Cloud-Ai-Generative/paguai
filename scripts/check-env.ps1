# Verifica se a sua máquina (Windows) está pronta para os laboratórios da PagUai.
$falhou = $false
function Testar($nome, $comando, $dica) {
    if (Get-Command $nome -ErrorAction SilentlyContinue) {
        $versao = (& $nome $comando 2>$null | Select-Object -First 1)
        Write-Host ("  [OK]    {0,-16} {1}" -f $nome, $versao)
    } else {
        Write-Host ("  [FALTA] {0,-16} {1}" -f $nome, $dica) -ForegroundColor Yellow
        $script:falhou = $true
    }
}
Write-Host "PagUai: verificação do ambiente"
Testar "git" "--version" "instale em https://git-scm.com"
Testar "docker" "--version" "instale o Docker Desktop"
if (Get-Command docker -ErrorAction SilentlyContinue) {
    $dc = & docker compose version 2>$null
    $dcOk = ($LASTEXITCODE -eq 0)
    $dc = $dc | Select-Object -First 1
    if ($dcOk) { Write-Host ("  [OK]    {0,-16} {1}" -f "docker compose", $dc) } else { Write-Host "  [FALTA] docker compose: atualize o Docker Desktop" -ForegroundColor Yellow; $falhou = $true }
    docker info *> $null
    if ($LASTEXITCODE -eq 0) { Write-Host "  [OK]    Docker está em execução" } else { Write-Host "  [FALTA] O Docker está instalado mas não está em execução: abra o Docker Desktop" -ForegroundColor Yellow; $falhou = $true }
}
# .NET: obrigatório; só conta o SDK 10.0.400 ou mais novo (o global.json pede essa versão e o C# Dev Kit exige o SDK); só o runtime não basta
$temDotnet = [bool](Get-Command dotnet -ErrorAction SilentlyContinue)
$dn = $null
if ($temDotnet) { $dn = (& dotnet --version 2>$null | Select-Object -First 1) }
$sdkOk = $false
if ($dn -match '^(\d+)\.(\d+)\.(\d+)') {
    $vMaior = [int]$Matches[1]; $vMenor = [int]$Matches[2]; $vPatch = [int]$Matches[3]
    $sdkOk = ($vMaior -gt 10) -or ($vMaior -eq 10 -and ($vMenor -gt 0 -or $vPatch -ge 400))
}
if ($sdkOk) {
    Write-Host ("  [OK]    {0,-16} {1}" -f "dotnet", $dn)
} elseif ($temDotnet) {
    Write-Host "  [FALTA] dotnet: encontrado, mas sem o SDK 10.0.400 ou mais novo; instale o .NET 10 SDK (Ambiente, passo 6)" -ForegroundColor Yellow; $falhou = $true
} else {
    Write-Host "  [FALTA] dotnet: instale o .NET 10 SDK, versão 10.0.400 ou mais nova (Ambiente, passo 6)" -ForegroundColor Yellow; $falhou = $true
}
$mem = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
if ($mem -lt 8) { Write-Host "  [ATENÇÃO] $mem GB de RAM: considere usar o GitHub Codespaces" } else { Write-Host "  [OK]    $mem GB de RAM" }
if ($falhou) { Write-Host "Corrija os itens marcados com [FALTA]."; exit 1 } else { Write-Host "Tudo pronto! Rode: docker compose up -d --build" }
