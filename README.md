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

### Modo único (organiza uma vez e sai)

```cmd
python downsort.py --once
```

### Modo monitor (fica vigiando em tempo real)

```cmd
python downsort.py
```

Pressione `Ctrl + C` para parar.

### Monitorar outra pasta

```cmd
python downsort.py "C:\Users\SeuNome\Desktop\MeusArquivos"
```

---

## 🔄 Iniciar com o Windows (rodar em segundo plano)

Para o Downsort iniciar automaticamente quando o PC ligar:

### Opção 1: Atalho na pasta Inicializar (simples)

1. Pressione `Win + R`, digite `shell:startup` e dê Enter
2. Crie um atalho para `pythonw.exe` com o argumento `downsort.py` apontando para a pasta do Downsort

### Opção 2: Usando o Downsort.vbs (recomendado)

1. Edite o arquivo `Downsort.vbs` e ajuste o caminho do Python se necessário:
   ```vbs
   ' Linha 3: ajuste para sua versão do Python
   WshShell.Run """C:\Program Files\Python313\pythonw.exe"" downsort.py", 0, False
   ```
2. Pressione `Win + R`, digite `shell:startup` e dê Enter
3. Copie o `Downsort.vbs` para dentro da pasta que abriu
4. Pronto — vai iniciar escondido toda vez que ligar o PC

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
├── Downsort.vbs      # Launcher invisível (opcional)
├── requirements.txt  # Dependências
└── README.md         # Este arquivo
```

---

Feito com ❤️ por [Adriel20201](https://github.com/Adriel20201)
