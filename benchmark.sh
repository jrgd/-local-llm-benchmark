#!/bin/bash

MODELS=(
  "qwen2.5-coder:32b-instruct-q4_K_M"
  "qwen2.5-coder:32b-instruct-q6_K"
  "qwen2.5-coder:32b-instruct-q8_0"
  "devstral-small-2:24b-instruct-2512-q4_K_M"
  "devstral-small-2:24b-instruct-2512-q8_0"
  "devstral-2:123b-instruct-2512-q4_K_M"
  "gemma3:27b-it-qat"
  "gpt-oss:20b"
  "gpt-oss:120b"
  "glm-4.7-flash:q4_K_M"
  "nemotron-3-nano:30b"
  "mistral-small:24b"
  "qwen3:32b"
  "qwen3-coder:30b"
)

PROMPT_FILE="prompt.md"

if [ ! -f "$PROMPT_FILE" ]; then
  echo "Error: $PROMPT_FILE not found. Aborting."
  exit 1
fi

PROMPT=$(cat "$PROMPT_FILE")

mkdir -p results

unload_model() {
  local model=$1
  echo "  → Unloading $model..." | tee -a results/summary.log
  ollama stop "$model" 2>/dev/null
  curl -s http://localhost:11434/api/generate \
    -d "{\"model\": \"$model\", \"keep_alive\": 0}" \
    -o /dev/null
  sleep 5
  echo "  → VRAM after unload:" | tee -a results/summary.log
  nvidia-smi --query-gpu=memory.used,memory.free --format=csv,noheader \
    | tee -a results/summary.log
  echo "" | tee -a results/summary.log
}

for MODEL in "${MODELS[@]}"; do
  SLUG="${MODEL//:/-}"
  SLUG="${SLUG//\//-}"

  echo "========================================" | tee -a results/summary.log
  echo "MODEL: $MODEL"                            | tee -a results/summary.log
  echo "START: $(date)"                           | tee -a results/summary.log
  echo "VRAM before load:"                        | tee -a results/summary.log
  nvidia-smi --query-gpu=memory.used,memory.free --format=csv,noheader \
    | tee -a results/summary.log
  echo "========================================" | tee -a results/summary.log

  { ollama run "$MODEL" --verbose "$PROMPT" \
      > "results/${SLUG}.md"; } \
      2>"results/${SLUG}.stats"

  echo "END: $(date)" | tee -a results/summary.log >> "results/${SLUG}.stats"

  unload_model "$MODEL"

done

echo "========================================"   | tee -a results/summary.log
echo "All done: $(date)"                          | tee -a results/summary.log
