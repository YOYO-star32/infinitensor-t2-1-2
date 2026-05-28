#!/bin/bash
# 适配大赛测试要求的脚本
unset http_proxy https_proxy all_proxy ALL_PROXY  

# 先跑1组基础参数，验证流程
batch_size_list=(1 4)
random_input_len_list=(32 256)
random_output_len_list=(256 1024)

for batch_size in "${batch_size_list[@]}"; do
    for random_input_len in "${random_input_len_list[@]}"; do
        for random_output_len in "${random_output_len_list[@]}"; do
            sleep 2
            seed=$(date +%s)

            num_prompts=$(($batch_size * 10))
            request_rate=inf

            output_file="results/batch=${batch_size}_input=${random_input_len}_output=${random_output_len}.json"
            mkdir -p results

            echo "=== Running: batch=${batch_size}, input=${random_input_len}, output=${random_output_len} ===" | tee -a "$output_file"

            vllm bench serve \
                --backend openai-chat \
                --model Meta-Llama-3-8B-Instruct-AWQ \
                --tokenizer /data/models/Meta-Llama-3-8B-Instruct-AWQ \
                --endpoint /v1/chat/completions \
                --request-rate "$request_rate" \
                --port 8102 \
                --seed "$seed" \
                --num-prompts "$num_prompts" \
                --max-concurrency "$batch_size" \
                --random-input-len "$random_input_len" \
                --extra-body "{\"max_tokens\": ${random_output_len}}" >> "$output_file" 2>&1
            
            echo "Done. Result saved to $output_file"
            echo "----------------------------------------"
        done
    done
done
