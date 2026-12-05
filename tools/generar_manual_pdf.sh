#!/usr/bin/env bash
# Genera el PDF del manual técnico e inserta automáticamente todo el código fuente.
# Requiere: pandoc y una distribución LaTeX (xelatex).
set -e
OUT=docs/03_manual_tecnico/manual_tecnico_completo.md
cp docs/03_manual_tecnico/manual_tecnico.md "$OUT"
echo -e "\n\n# Anexo: código fuente completo\n" >> "$OUT"
for f in $(find lib -name '*.dart' | sort); do
  echo -e "\n## \`$f\`\n\n\`\`\`dart" >> "$OUT"
  cat "$f" >> "$OUT"
  echo -e "\n\`\`\`" >> "$OUT"
done
pandoc "$OUT" -o docs/03_manual_tecnico/manual_tecnico.pdf --pdf-engine=xelatex --toc -V geometry:margin=2.5cm
echo "Listo: docs/03_manual_tecnico/manual_tecnico.pdf"
