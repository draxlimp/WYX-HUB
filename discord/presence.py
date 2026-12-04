"""Optional WYX HUB desktop Discord activity. No user token required."""
import argparse
import time
from pypresence import Presence

def main():
    parser = argparse.ArgumentParser(description="WYX HUB Rich Presence")
    parser.add_argument("--app-id", required=True, help="Discord application ID")
    parser.add_argument("--game", required=True, help="Name of the current game")
    parser.add_argument("--image", default="https://raw.githubusercontent.com/draxlimp/WYX-HUB/main/assets/wyx-flame.gif")
    parser.add_argument("--place-id", type=int)
    args = parser.parse_args()
    if not args.app_id.isdigit():
        parser.error("Application ID must contain only digits")
    rpc = Presence(args.app_id)
    connected = False
    try:
        rpc.connect()
        connected = True
        activity = {
            "details": args.game[:128],
            "state": "WYX HUB • Interface",
            "start": int(time.time()),
            "large_image": args.image,
            "large_text": "WYX HUB",
            "instance": False,
        }
        if args.place_id and args.place_id > 0:
            activity["buttons"] = [{"label": "Ver jogo", "url": f"https://www.roblox.com/games/{args.place_id}"}]
        rpc.update(**activity)
        print("Atividade enviada ao Discord. Ctrl+C para encerrar.")
        while True:
            time.sleep(30)
    except KeyboardInterrupt:
        pass
    finally:
        if connected:
            try:
                rpc.clear()
            finally:
                rpc.close()

if __name__ == "__main__":
    main()
