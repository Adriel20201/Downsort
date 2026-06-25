# Downsort 🗂️

Organizador automático de downloads. Monitora sua pasta de Downloads em tempo real e move arquivos para pastas separadas por tipo.

```
Downloads/
├── Documentos/   ← .pdf .doc .xls .txt ...
├── Imagens/      ← .jpg .png .gif .svg ...
├── Videos/       ← .mp4 .avi .mkv .mov ...
├── Codigos/      ← .py .js .html .css .json ...
├── Musicas/      ← .mp3 .wav .flac .aac ...
├── Compactados/  ← .zip .rar .7z .tar .gz ...
└── Outros/       ← extensões não mapeadas
```

---

## 📥 Instalação

### 1. Instalar o Python 3

Baixe e instale o Python pelo site oficial:

➡️ [python.org/downloads](https://www.python.org/downloads/)

**⚠️ Importante:** durante a instalação, marque a opção **"Add Python to PATH"**.

### 2. Baixar o Downsort

```cmd
git clone https://github.com/Adriel20201/Downsort.git
cd Downsort
```

Ou baixe o ZIP [clicando aqui](https://github.com/Adriel20201/Downsort/archive/refs/heads/main.zip).

### 3. Instalar a dependência

```cmd
pip install watchdog
```

---

## 🚀 Como usar

### 👤 Iniciante: Menu interativo (recomendado)

Dê dois cliques no **`Downsort.bat`** ou execute:

```cmd
Downsort.bat
```

Um menu colorido vai aparecer com as opções:

```
  ================================================
  ||       DOWNSORT - Organizador de Downloads       ||
  ||           v1.0 - github.com/Adriel20201          ||
  ================================================

  [ Python ]   Python 3.13.14
  [ Watchdog ] 6.0.0
  [ Status ]   Parado

  ESCOLHA UMA OPCAO:

    [1]  Monitorar Downloads  (tempo real)
    [2]  Organizar uma vez     (executa e para)
    [3]  Iniciar com Windows   (startup)
    [4]  Ver categorias
    [5]  Reparar instalacao

    [0]  Sair
```

Se não tiver Python instalado, ele baixa e instala automaticamente!

### ⚡ Avançado: Linha de comando

```cmd
python downsort.py --once            # organiza uma vez
python downsort.py                    # monitora em tempo real
python downsort.py "C:\MinhaPasta"   # monitora outra pasta
```

---

## 🔄 Iniciar com o Windows (rodar em segundo plano)

**No menu interativo:** escolha a opção `[3] Iniciar com Windows`.

Ou manualmente: abra `Downsort.bat` e selecione a opção 3. Ele vai criar um atalho na pasta de inicialização do Windows. A partir do próximo login, o Downsort vai iniciar escondido em segundo plano.

Para verificar se está rodando: abra o Gerenciador de Tarefas e procure por `pythonw.exe`.

---

## ⚙️ Personalizar

Edite o dicionário `EXTENSIONS` no arquivo `downsort.py` para adicionar ou remover extensões:

```python
EXTENSIONS = {
    "Documentos": {".pdf", ".doc", ".docx", ...},
    "Imagens":    {".jpg", ".jpeg", ".png", ...},
    # Adicione suas próprias categorias aqui
}
```

---

## 📦 Estrutura do projeto

```
Downsort/
├── downsort.py       # Script principal
├── Downsort.bat      # Menu interativo (dê dois cliques)
├── Downsort.ps1      # Menu em PowerShell (chamado pelo .bat)
├── Downsort.vbs      # Launcher invisível (iniciar com Windows)
├── _cats_helper.py   # Helper para exibir categorias
├── requirements.txt  # Dependências (watchdog)
├── .gitignore
└── README.md
```

---

Feito com ❤️ por [Adriel20201](https://github.com/Adriel20201)
