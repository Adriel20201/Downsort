# Downsort 🗂️

**Organizador automático de Downloads.**  
Monitora sua pasta de Downloads em tempo real e move cada arquivo para a pasta correta baseado no tipo de extensão.

```
Downloads/
├── 📄 Documentos/   ← .pdf .doc .xls .txt .csv .odt ...
├── 🖼️ Imagens/      ← .jpg .png .gif .bmp .svg .webp ...
├── 🎬 Videos/       ← .mp4 .avi .mkv .mov .wmv .webm ...
├── 💻 Codigos/      ← .py .js .html .css .json .xml .sql .go .rs .java .cpp .c .php .rb .sh .bat .ps1 .yaml .toml .ini .cfg ...
├── 🎵 Musicas/      ← .mp3 .wav .flac .aac .ogg .wma .m4a .opus ...
├── 📦 Compactados/  ← .zip .rar .7z .tar .gz .bz2 .xz .zst .iso ...
└── 📁 Outros/       ← qualquer extensão não listada acima
```

---

## ✨ Funcionalidades

| Funcionalidade | Descrição |
|---|---|
| **Modo Monitor** | Fica vigiando a pasta em tempo real. Arquivo novo = movido na hora |
| **Modo Único** | Organiza tudo que já existe na pasta e encerra |
| **Menu Interativo** | Tela colorida com status e opções numéricas |
| **Auto-instalação** | Se não tiver Python, baixa e instala sozinho |
| **Auto-dependências** | Se não tiver `watchdog`, instala via pip automaticamente |
| **Iniciar com Windows** | Opção no menu para rodar em segundo plano ao ligar o PC |
| **Ver Categorias** | Mostra todas as extensões mapeadas atualmente |
| **Reparar** | Reinstala Python e dependências se algo quebrar |

---

## 📥 Instalação

### Opção 1: Menu interativo (mais fácil)

1. **Baixe o Downsort** (ZIP ou `git clone`)
2. **Dê dois cliques no `Downsort.bat`**
3. Pronto — se não tiver Python, ele baixa e instala automaticamente

O menu já aparece na sua frente.

### Opção 2: Manual

```cmd
git clone https://github.com/Adriel20201/Downsort.git
cd Downsort
pip install watchdog
```

---

## 🚀 Como usar

### 👤 Menu interativo (recomendado para todos)

Dê dois cliques no **`Downsort.bat`**. Uma tela colorida vai aparecer:

```
  ================================================
  ||       DOWNSORT - Organizador de Downloads       ||
  ||           v1.0 - github.com/Adriel20201          ||
  ================================================

  +------------------------------------------------------+
  |  [ Python ]   Python 3.13.14                        |
  |  [ Watchdog ] 6.0.0                                 |
  |  [ Status ]   🟢 Monitorando (PID: 12345)           |
  +------------------------------------------------------+

  ESCOLHA UMA OPCAO:

    [1]  Monitorar Downloads  (tempo real)
    [2]  Organizar uma vez     (executa e para)
    [3]  Iniciar com Windows   (startup)
    [4]  Ver categorias
    [5]  Reparar instalacao

    [0]  Sair
```

| Opção | O que faz |
|---|---|
| `[1]` | Inicia o monitor em segundo plano (sem janela) |
| `[2]` | Varre os Downloads agora, organiza tudo e mostra o que fez |
| `[3]` | Se estiver rodando → para. Se estiver parado → adiciona ao startup do Windows |
| `[4]` | Mostra todas as categorias e extensões definidas |
| `[5]` | Reinstala/atualiza Python e dependências |
| `[0]` | Sai do menu (o monitor continua rodando se estiver ativo) |

### ⚡ Linha de comando (usuários avançados)

```cmd
python downsort.py                            # monitora em tempo real
python downsort.py --once                     # organiza uma vez e sai
python downsort.py "C:\Users\Voce\Downloads"  # monitora pasta personalizada
```

---

## 🔄 Rodar em segundo plano (sempre ativo)

Dentro do menu interativo, escolha `[3] Iniciar com Windows`.  
Isso cria um atalho na pasta de inicialização do Windows que executa o `Downsort.vbs`, que por sua vez roda o Python escondido (sem janela).

A partir do próximo login, o Downsort vai:

1. Iniciar automaticamente
2. Ficar vigiando os Downloads
3. Organizar tudo em tempo real

📌 **No Gerenciador de Tarefas**, procure por `pythonw.exe` para confirmar que está rodando.

Para **parar o monitor**: abra o menu `Downsort.bat` e selecione `[3]` (agora aparece "Parar Downsort").

---

## ⚙️ Personalizar categorias

Edite o dicionário `EXTENSIONS` no começo do arquivo `downsort.py`:

```python
EXTENSIONS = {
    "Documentos": {".pdf", ".doc", ".docx", ".xls", ".xlsx", ".txt", ".rtf", ".odt", ".csv"},
    "Imagens":    {".jpg", ".jpeg", ".png", ".gif", ".bmp", ".svg", ".webp", ".ico", ".tiff", ".raw"},
    "Videos":     {".mp4", ".avi", ".mkv", ".mov", ".wmv", ".flv", ".webm", ".m4v", ".mpg", ".mpeg"},
    "Codigos":    {".py", ".js", ".ts", ".html", ".htm", ".css", ".scss", ".java", ".cpp", ".c", ".h",
                   ".go", ".rs", ".rb", ".php", ".sh", ".bat", ".ps1", ".sql", ".json", ".xml",
                   ".yaml", ".yml", ".toml", ".ini", ".cfg"},
    "Musicas":    {".mp3", ".wav", ".flac", ".aac", ".ogg", ".wma", ".m4a", ".opus"},
    "Compactados":{".zip", ".rar", ".7z", ".tar", ".gz", ".bz2", ".xz", ".zst", ".iso"},
}
```

Para ver as categorias atuais sem abrir o código: opção `[4] Ver categorias` no menu.

---

## 🧠 Como funciona por dentro

```
Arquivo baixado → Downsort detecta → Identifica extensão
                                      ↓
                  ┌─────────────┬─────┴─────┬─────────────┐
                  ↓             ↓           ↓             ↓
            Documentos      Imagens     Videos        Codigos
            Musicas      Compactados   Outros
                  ↓             ↓           ↓             ↓
                  └─────────────┴─────┬─────┴─────────────┘
                                      ↓
                              Pasta organizada!
```

1. O `watchdog` (biblioteca Python) fica escutando eventos de criação/modificação na pasta
2. Quando um arquivo aparece, o script espera 1-2 segundos (pra garantir que o download terminou)
3. Verifica a extensão no dicionário `EXTENSIONS`
4. Move o arquivo para a subpasta correspondente (cria a pasta se não existir)
5. Ignora arquivos temporários (`.tmp`, `.crdownload`, `.part`) e o próprio `downsort.py`

---

## 📁 Estrutura do projeto

```
Downsort/
│
├── downsort.py          # 🔧 Script principal em Python (monitor + organizador)
├── Downsort.bat         # 🏁 Launcher: dê dois cliques para abrir o menu
├── Downsort.ps1         # 🎨 Menu interativo em PowerShell (cores + opções)
├── Downsort.vbs         # 🕵️ Launcher invisível para iniciar com Windows
├── _cats_helper.py      # 📋 Helper que lista as categorias no menu
├── requirements.txt     # 📦 Dependência: watchdog>=4.0.0
├── .gitignore           # 🙈 Ignora cache do Python e logs
└── README.md            # 📖 Este arquivo
```

---

## ❓ Perguntas frequentes

**O Downsort mexe em arquivos que já estão nas subpastas?**  
Não. Ele só move arquivos que estão soltos na raiz da pasta monitorada.

**E se eu baixar um arquivo com o mesmo nome de um que já foi movido?**  
O Python renomeia automaticamente com um número no final (ex: `arquivo (1).pdf`).

**Consigo monitorar mais de uma pasta?**  
Abra dois terminais com `python downsort.py "C:\OutraPasta"` cada um.

**O menu fecha sozinho?**  
Não. O menu fica aberto até você escolher `[0] Sair`. O monitor continua rodando mesmo depois de fechar o menu.

**Como desinstalar?**  
Delete a pasta do Downsort. Se tiver ativado o startup, rode `shell:startup` e delete o atalho "Downsort".

---

## 🛠️ Tecnologias

- **Python 3.8+** — Lógica principal
- **watchdog** — Monitoramento de arquivos em tempo real
- **PowerShell 5.1+** — Menu interativo com ANSI colors
- **VBScript** — Launcher invisível para background

---

Feito por [Adriel20201](https://github.com/Adriel20201)
