# a simple reproductible and comparable benchmarking 
-> Fine-tuned smaller models consistently outperformed larger RAM-spilled models

- this uses Ollama and a simple prompt.md and pass it to different models, locally
- it's the same prompt, the same conditions, and produced comparable output across models.
- for completeness sake, i added some manual prompt
- Hardware, local inferences: Ryzen 9 5900X + RTX 3090 24GB + 96GB RAM
- Models to note/study further: devstral-2:123b (the 123B Mistral coding model), qwen3-coder, gpt-oss:120b (even though structural error)
- `cat ./results/* | wl-copy` and pass it to a model (any) to summarize/extract data; I used Claude Sonnet 4.6 fast. Summarize results yourself! :) 
