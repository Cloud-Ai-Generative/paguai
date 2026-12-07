#!/usr/bin/env bash
# Verifica se a sua máquina está pronta para os laboratórios da PagUai.
ok=0
check() {
  if command -v "$1" >/dev/null 2>&1; then
    printf '  [OK]    %-16s %s\n' "$1" "$($2 2>/dev/null | head -n 1)"
  else
    printf '  [FALTA] %-16s %s\n' "$1" "$3"; ok=1
  fi
}
echo "PagUai: verificação do ambiente"
check git    "git --version"    "instale em https://git-scm.com"
check docker "docker --version" "instale o Docker Desktop ou o Docker Engine"
if docker compose version >/dev/null 2>&1; then
  printf '  [OK]    %-16s %s\n' "docker compose" "$(docker compose version)"
else
  printf '  [FALTA] %-16s %s\n' "docker compose" "atualize o Docker"; ok=1
fi
if command -v docker >/dev/null 2>&1; then
  if docker info >/dev/null 2>&1; then
    echo "  [OK]    Docker está em execução"
  else
    echo "  [FALTA] O Docker está instalado mas não está em execução (abra o Docker Desktop ou rode: sudo systemctl start docker)"; ok=1
  fi
fi
# .NET: obrigatório; só conta o SDK 10.0.400 ou mais novo (o global.json pede essa versão e o C# Dev Kit exige o SDK); só o runtime não basta
sdk_ok() { echo "$1" | awk -F'[.-]' '{ if ($1+0>10 || ($1+0==10 && ($2+0>0 || $3+0>=400))) exit 0; exit 1 }'; }
if command -v dotnet >/dev/null 2>&1; then
  dn=$(dotnet --version 2>/dev/null | head -n 1)
  if [ -n "$dn" ] && sdk_ok "$dn"; then
    printf '  [OK]    %-16s %s\n' "dotnet" "$dn"
  else
    echo "  [FALTA] dotnet: encontrado, mas sem o SDK 10.0.400 ou mais novo; instale o .NET 10 SDK (Ambiente, passo 6)"; ok=1
  fi
else
  echo "  [FALTA] dotnet: instale o .NET 10 SDK, versão 10.0.400 ou mais nova (Ambiente, passo 6)"; ok=1
fi
mem=""
if [ -r /proc/meminfo ]; then
  mem=$(awk '/MemTotal/ {printf "%.0f", $2/1024/1024}' /proc/meminfo)
elif command -v sysctl >/dev/null 2>&1 && sysctl -n hw.memsize >/dev/null 2>&1; then
  mem=$(( $(sysctl -n hw.memsize) / 1024 / 1024 / 1024 ))
fi
if [ -n "$mem" ]; then
  [ "$mem" -lt 8 ] && echo "  [ATENÇÃO] ${mem} GB de RAM: considere usar o GitHub Codespaces" || echo "  [OK]    ${mem} GB de RAM"
fi
[ $ok -eq 0 ] && echo "Tudo pronto! Rode: docker compose up -d --build" || echo "Corrija os itens marcados com [FALTA]."
exit $ok
