#!/bin/bash
# 启动vLLM推理服务（OpenAI兼容接口）
python3 -m vllm.entrypoints.openai.api_server \
  --model /data/models/Meta-Llama-3-8B-Instruct-AWQ \
  --port 8102 \
  --tensor-parallel-size 1 \
  --quantization awq \
  --enable-paged-attention \
  --max-model-len 8192
