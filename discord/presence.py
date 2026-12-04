"""Interactive Discord desktop presence. Stores only non-secret settings."""
import argparse
import json
import os
from pathlib import Path
import time
from pypresence import Presence

CONFIG = Path(os.environ.get("APPDATA", str(Path.home()))) / "WYX HUB" / "presence.json"
DEFAULT_IMAGE = "https://raw.githubusercontent.com/draxlimp/WYX-HUB/main/assets/wyx-flame.gif"

def load():
    try:
        data = json.loads(CONFIG.read_text(encoding="utf-8"))
        return data if isinstance(data, dict) else {}
    except (OSError, ValueError):
        return {}

def save(data):
    CONFIG.parent.mkdir(parents=True, exist_ok=True)
    temp = CONFIG.with_suffix(".tmp")
    temp.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
    temp.replace(CONFIG)

def prompt(label, default="", check=lambda x: bool(x)):
    while True:
        answer = input(f"{label}{' [' + str(default) + ']' if default else ''}: ").strip() or str(default)
        if check(answer):
            return answer
        print("Valor invalido. Tente novamente.")

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--app-id")
    parser.add_argument("--game")
    parser.add_argument("--image")
    parser.add_argument("--place-id", type=int)
    parser.add_argument("--setup", action="store_true")
    args = parser.parse_args()
    cfg = load()
    print("\n  W Y X   H U B  |  Discord Presence\n")
    if args.setup or not cfg.get("app_id") or not cfg.get("game"):
        print("Crie uma aplicacao WYX HUB em https://discord.com/developers/applications")
        print("Copie o Application ID em General Information. Nao informe seu token.")
        cfg["app_id"] = args.app_id or prompt("Application ID", cfg.get("app_id", ""), str.isdigit)
        cfg["game"] = args.game or prompt("Nome do jogo", cfg.get("game", "MVSD Duelos de Assassinos"))
        cfg["image"] = args.image or DEFAULT_IMAGE
    elif not args.app_id and not args.game:
        print("Aplicacao:", cfg["app_id"], "| Jogo:", cfg["game"])
        if input("Alterar configuracao? [s/N]: ").strip().lower() == "s":
            cfg["app_id"] = prompt("Application ID", cfg["app_id"], str.isdigit)
            cfg["game"] = prompt("Nome do jogo", cfg["game"])
            cfg["image"] = prompt("URL ou chave da imagem", cfg.get("image", DEFAULT_IMAGE))
    if args.app_id: cfg["app_id"] = args.app_id
    if args.game: cfg["game"] = args.game
    if args.image: cfg["image"] = args.image
    if args.place_id: cfg["place_id"] = args.place_id
    if not str(cfg["app_id"]).isdigit():
        parser.error("Application ID invalido")
    save(cfg)
    print("Configuracao salva em:", CONFIG)
    rpc = Presence(str(cfg["app_id"]))
    connected = False
    try:
        rpc.connect()
        connected = True
        activity = dict(details=cfg["game"][:128], state="WYX HUB | Interface", start=int(time.time()), large_image=cfg.get("image", DEFAULT_IMAGE), large_text="WYX HUB", instance=False)
        if cfg.get("place_id"):
            activity["buttons"] = [{"label":"Ver jogo","url":f"https://www.roblox.com/games/{cfg['place_id']}"}]
        rpc.update(**activity)
        print("Rich Presence enviado. Mantenha esta janela aberta. Ctrl+C para parar.")
        while True: time.sleep(30)
    except KeyboardInterrupt:
        pass
    except Exception as exc:
        print("Falha de conexao/atividade:", exc)
        print("Abra o Discord desktop e confira o Application ID.")
        return 1
    finally:
        if connected:
            try: rpc.clear()
            except Exception: pass
            try: rpc.close()
            except Exception: pass
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
