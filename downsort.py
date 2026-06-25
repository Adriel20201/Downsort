import os
import shutil
import time
import logging
from pathlib import Path
from watchdog.observers import Observer
from watchdog.events import FileSystemEventHandler

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    datefmt="%H:%M:%S",
)
log = logging.getLogger("downsort")

EXTENSIONS = {
    "Documentos": {".pdf", ".doc", ".docx", ".xls", ".xlsx", ".ppt", ".pptx", ".txt", ".rtf", ".odt", ".csv"},
    "Imagens":    {".jpg", ".jpeg", ".png", ".gif", ".bmp", ".svg", ".webp", ".ico", ".tiff", ".raw"},
    "Videos":     {".mp4", ".avi", ".mkv", ".mov", ".wmv", ".flv", ".webm", ".m4v", ".mpg", ".mpeg"},
    "Codigos":    {".py", ".js", ".ts", ".html", ".htm", ".css", ".scss", ".java", ".cpp", ".c", ".h", ".go", ".rs", ".rb", ".php", ".sh", ".bat", ".ps1", ".sql", ".json", ".xml", ".yaml", ".yml", ".toml", ".ini", ".cfg"},
    "Musicas":    {".mp3", ".wav", ".flac", ".aac", ".ogg", ".wma", ".m4a", ".opus"},
    "Compactados":{".zip", ".rar", ".7z", ".tar", ".gz", ".bz2", ".xz", ".zst", ".iso"},
}

def pasta_destino(caminho_arquivo: Path, base: Path) -> Path | None:
    ext = caminho_arquivo.suffix.lower()
    for nome_pasta, exts in EXTENSIONS.items():
        if ext in exts:
            destino = base / nome_pasta
            destino.mkdir(parents=True, exist_ok=True)
            return destino
    return None

def organizar(arquivo: Path, base: Path) -> None:
    if not arquivo.is_file():
        return
    nome = arquivo.name.lower()
    if nome.startswith("downsort"):
        return
    dest = pasta_destino(arquivo, base)
    if dest is None:
        dest = base / "Outros"
        dest.mkdir(parents=True, exist_ok=True)
    try:
        shutil.move(str(arquivo), str(dest / arquivo.name))
        log.info("Movido: %s -> %s", arquivo.name, dest.name)
    except Exception as e:
        log.error("Erro ao mover %s: %s", arquivo.name, e)

def organizar_tudo(pasta: Path) -> None:
    for item in pasta.iterdir():
        organizar(item, pasta)

class Handler(FileSystemEventHandler):
    def __init__(self, pasta: Path):
        self.pasta = pasta

    def on_created(self, event):
        if event.is_directory:
            return
        time.sleep(1)
        organizar(Path(event.src_path), self.pasta)

    def on_modified(self, event):
        if event.is_directory:
            return
        ext = Path(event.src_path).suffix.lower()
        if ext in {".tmp", ".crdownload", ".part"}:
            return
        time.sleep(2)
        organizar(Path(event.src_path), self.pasta)

def main():
    import argparse
    parser = argparse.ArgumentParser(description="Downsort - Organizador automatico de downloads")
    parser.add_argument("pasta", nargs="?", default=str(Path.home() / "Downloads"), help="Pasta a monitorar")
    parser.add_argument("--once", action="store_true", help="Executa uma vez e sai")
    args = parser.parse_args()

    pasta = Path(args.pasta).resolve()
    if not pasta.is_dir():
        log.error("Pasta nao encontrada: %s", pasta)
        return

    log.info("Downsort iniciado em: %s", pasta)
    organizar_tudo(pasta)

    if args.once:
        log.info("Execucao unica concluida.")
        return

    event_handler = Handler(pasta)
    observer = Observer()
    observer.schedule(event_handler, str(pasta), recursive=False)
    observer.start()
    log.info("Monitorando... Ctrl+C para parar.")

    try:
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        observer.stop()
    observer.join()
    log.info("Downsort encerrado.")

if __name__ == "__main__":
    main()
