#!/usr/bin/env bash
# scripts/cost-estimate.sh
# Genera estimación de costos para uno o todos los environments.
# Requiere: infracost instalado y INFRACOST_API_KEY en el entorno.
#
# Uso:
#   ./scripts/cost-estimate.sh           # Todos los environments
#   ./scripts/cost-estimate.sh dev       # Solo dev
#   ./scripts/cost-estimate.sh prod --breakdown  # Con desglose por recurso

set -euo pipefail

# --- Configuración ---
ENV=${1:-all}
MODE=${2:-}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
OUTPUT_DIR="${ROOT_DIR}/.cost-reports"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)

# --- Validaciones ---
if ! command -v infracost &>/dev/null; then
  echo "ERROR: infracost no está instalado."
  echo "Instala con: brew install infracost  o  https://infracost.io/docs/"
  exit 1
fi

if [[ -z "${INFRACOST_API_KEY:-}" ]]; then
  echo "ERROR: La variable INFRACOST_API_KEY no está definida."
  echo "Obtén tu key gratis en: https://dashboard.infracost.io"
  exit 1
fi

mkdir -p "$OUTPUT_DIR"

# --- Función principal de estimación ---
estimate_env() {
  local env="$1"
  local env_path="${ROOT_DIR}/live/${env}"

  if [[ ! -d "$env_path" ]]; then
    echo "WARN: El environment '${env}' no existe en live/. Saltando."
    return
  fi

  echo ""
  echo "================================================"
  echo "  Estimando costos: ${env}"
  echo "================================================"

  local output_file="${OUTPUT_DIR}/${env}-${TIMESTAMP}.json"

  # Genera el breakdown en JSON para poder procesarlo
  infracost breakdown \
    --path "$env_path" \
    --terraform-var-file "${env_path}/env.hcl" \
    --format json \
    --out-file "$output_file" \
    --log-level warn

  # Muestra resumen en consola
  infracost output \
    --path "$output_file" \
    --format table \
    --show-skipped

  # Si se pidió breakdown detallado, muestra por recurso
  if [[ "$MODE" == "--breakdown" ]]; then
    echo ""
    echo "--- Desglose por recurso ---"
    infracost output \
      --path "$output_file" \
      --format table \
      --fields monthlyQuantity,unit,monthlyCost
  fi

  # Extrae el costo mensual total del JSON y lo muestra destacado
  local monthly_cost
  monthly_cost=$(jq -r '.totalMonthlyCost' "$output_file" 2>/dev/null || echo "N/A")
  echo ""
  echo ">>> Costo mensual estimado [${env}]: \$${monthly_cost} USD"
  echo "    Reporte guardado en: ${output_file}"
}

# --- Comparación entre environments ---
compare_all() {
  echo ""
  echo "================================================"
  echo "  Comparativa de costos por environment"
  echo "================================================"

  # Recolecta todos los JSON generados en esta ejecución
  local json_files=()
  for env in dev staging prod; do
    local latest="${OUTPUT_DIR}/${env}-${TIMESTAMP}.json"
    if [[ -f "$latest" ]]; then
      json_files+=("$latest")
    fi
  done

  if [[ ${#json_files[@]} -gt 1 ]]; then
    infracost output \
      --path "${json_files[*]}" \
      --format table \
      --show-skipped
  fi
}

# --- Ejecución ---
if [[ "$ENV" == "all" ]]; then
  for environment in dev staging prod; do
    estimate_env "$environment"
  done
  compare_all
else
  estimate_env "$ENV"
fi

echo ""
echo "Reportes guardados en: ${OUTPUT_DIR}/"
echo "Para ver la diferencia entre dos runs:"
echo "  infracost diff --path ${OUTPUT_DIR}/<old>.json --compare-to ${OUTPUT_DIR}/<new>.json"