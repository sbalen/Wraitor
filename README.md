# Wraitor

A minimal macOS text editor with inline AI-powered tab completion, powered by a local LLM via [Ollama](https://ollama.com).

As you write, Wraitor suggests the next few sentences in a dimmed ghost text. Accept suggestions one word at a time with Tab, or dismiss with Escape.

## Requirements

- macOS 14+
- [Ollama](https://ollama.com) running locally

## Setup

1. Install Ollama and pull a model:

```bash
ollama pull qwen2.5:1.5b
```

2. Start Ollama:

```bash
ollama serve
```

3. Open the project in Xcode and run (⌘R), or build from the terminal:

```bash
xcrun swift build
```

## Usage

| Key | Action |
|-----|--------|
| Tab | Accept next word of suggestion |
| Tab (repeat) | Accept additional words one at a time |
| Escape | Dismiss suggestion |
| ⌘S | Save |
| ⌘O | Open |
| ⌘N | New |
| ⌘⇧S | Save As |

Standard macOS text editing shortcuts work as expected: ⌘Z for undo, Option+Delete to delete by word, Option+Shift+→ to extend selection by word, etc.

Suggestions appear after you stop typing for ~450ms.

## Model

The default model is `qwen2.5:1.5b`, which runs fast on M1 and later. It is small enough to respond in under a second while producing coherent text continuations.

To use a different model, change the `model` property in `LLMClient.swift`.

## Roadmap
- More text editor features: such as bold and italic
- Bundle llama.cpp + model inside the app (no Ollama dependency)
- Spell checking
- Ollama model picker in preferences




