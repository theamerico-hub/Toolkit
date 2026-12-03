# Toolkit do Danilo

Menu único para rodar os programas de assistência técnica:

- **Diagnóstico de PC** — [Diagpc](https://github.com/theamerico-hub/Diagpc)
- **Backup Padrão Automático** — [Backup-PC](https://github.com/theamerico-hub/Backup-PC)
- **Instalação Pós-Formatação** — [SetupPC](https://github.com/theamerico-hub/SetupPC)

Cada programa continua independente; o Toolkit só abre cada um em uma janela própria, sempre na versão mais recente do GitHub.

## Como usar

Abra o PowerShell e rode:

```powershell
irm https://raw.githubusercontent.com/theamerico-hub/Toolkit/main/toolkit.ps1 | iex
```

Se não estiver como administrador, o Toolkit se reabre sozinho com elevação.

## Adicionar um programa novo

Copie um bloco da lista `$Ferramentas` no início do `toolkit.ps1` e troque `Nome`, `Desc` e `Url`.

---
Feito por Danilo Américo
