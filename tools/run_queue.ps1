# Roda a fila de prompts sozinha: um prompt por sessão nova do Claude Code.
# Uso (PowerShell, na raiz do projeto):  .\tools\run_queue.ps1 -PorPrompt 6 -Total 60
# Para parar com segurança: crie um arquivo chamado STOP na raiz do projeto.
param([double]$PorPrompt = 6, [double]$Total = 60)
Set-Location (Join-Path $PSScriptRoot "..")
New-Item -ItemType Directory -Force -Path logs | Out-Null
$gasto = 0.0
$travadas = 0

function Pendentes { (Select-String -Path docs/STATUS.md -Pattern '^- \[ \] P' -ErrorAction SilentlyContinue | Measure-Object).Count }

while ($true) {
  if (Test-Path STOP) { Write-Host "STOP encontrado. Parando."; break }
  $antes = Pendentes
  if ($antes -eq 0) { Write-Host "FILA CONCLUÍDA."; break }
  if ($gasto -ge $Total) { Write-Host "Orçamento total de US$ $Total atingido (gasto estimado US$ $gasto)."; break }
  $ts = Get-Date -Format "yyyyMMdd_HHmmss"
  Write-Host "[$ts] Executando próximo prompt ($antes pendentes, gasto estimado US$ $gasto)..."
  claude -p "/executar-fila 1" --model sonnet --permission-mode acceptEdits --permission-prompts none `
    --max-budget-usd $PorPrompt --output-format json > "logs/run_$ts.json" 2> "logs/run_$ts.err"
  $codigo = $LASTEXITCODE
  $custo = 0.0
  try { $custo = [double]((Get-Content "logs/run_$ts.json" -Raw | ConvertFrom-Json).total_cost_usd) } catch {}
  $gasto += $custo
  $depois = Pendentes
  Write-Host ("  código={0} custo=US$ {1:N2} pendentes: {2} -> {3}" -f $codigo, $custo, $antes, $depois)
  if ($depois -ge $antes) {
    $travadas++
    Write-Host "  Nenhum prompt saiu da fila ($travadas seguida(s))."
    if ($travadas -ge 2) { Write-Host "Travou 2 vezes seguidas. Veja logs/ e docs/BLOQUEIOS.md."; break }
  } else { $travadas = 0 }
}
Write-Host ("Fim. Gasto estimado: US$ {0:N2}. Relatórios: logs/, docs/STATUS.md, docs/BLOQUEIOS.md" -f $gasto)
