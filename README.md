# MeuBot

Bot de Discord desenvolvido em Elixir (OTP) usando **Nostrum**, **HTTPoison**, **Jason** e **GenServer** para persistência local.

## Arquitetura

- `MeuBot.Application`: ponto de entrada da aplicação e árvore de supervisão (`Supervisor`).
- `MeuBot.Consumer`: consumidor de eventos do Discord e roteamento de comandos via _pattern matching_ em cláusulas de função.
- `MeuBot.Commands`: implementação dos cinco comandos do bot.
- `MeuBot.Store`: processo `GenServer` responsável por manter os lembretes em memória e sincronizar com o arquivo `lembretes.json`.

## Configuração do Token

O token **não** fica salvo no código-fonte. Ele é lido da variável de ambiente `DISCORD_TOKEN` em `config/runtime.exs`.

1. Crie um bot no [Discord Developer Portal](https://discord.com/developers/applications).
2. Na aba **Bot**, ative a opção **Message Content Intent**.
3. Copie o token do bot e defina a variável de ambiente antes de executar:

**Windows (PowerShell):**

```powershell
$env:DISCORD_TOKEN = "SEU_TOKEN_AQUI"
```

**Linux / macOS (Bash/Zsh):**

```bash
export DISCORD_TOKEN="SEU_TOKEN_AQUI"
```

## Como Executar

1. Instale as dependências:

```powershell
mix deps.get
```

2. Inicie o bot:

```powershell
mix run --no-halt
```

_(Opcionalmente, para abrir em modo interativo: `iex -S mix`.)_

## Comandos e APIs Utilizadas

| Tipo                    | Comando                           | Descrição                                                                      | API(s) utilizada(s)                                                                                                                                                  |
| :---------------------- | :-------------------------------- | :----------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Sem parâmetro           | `!conselho`                       | Retorna um conselho aleatório                                                  | **Advice Slip API** (`https://api.adviceslip.com/advice`)                                                                                                            |
| Um parâmetro            | `!clima <cidade>`                 | Consulta clima atual, temperatura e umidade                                    | **wttr.in** (`https://wttr.in/<cidade>?format=j1&lang=pt`)                                                                                                           |
| Dois ou mais parâmetros | `!conv <valor> <de> <para>`       | Converte valores entre moedas (ex.: `!conv 100 USD BRL`)                       | **Frankfurter API** (`https://api.frankfurter.dev/v1/latest`)                                                                                                        |
| Combinando duas APIs    | `!curiosidade <cidade>`           | Busca a cidade/país na API 1 e usa o nome oficial para obter o resumo na API 2 | **Nominatim / OpenStreetMap** (`https://nominatim.openstreetmap.org/search`) + **Wikipedia REST API** (`https://pt.wikipedia.org/api/rest_v1/page/summary/<titulo>`) |
| Persistência local      | `!lembrar <texto>` / `!lembretes` | Salva e lista anotações associadas ao ID do usuário em `lembretes.json`        | _(Local — `MeuBot.Store` + JSON)_                                                                                                                                    |
