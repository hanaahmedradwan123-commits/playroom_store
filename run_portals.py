"""Run all three local Flask websites using the current Python environment."""
import socket, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent
PORTS = {"customer": 5201, "admin": 5202, "supplier": 5203}
def main():
    if not (ROOT / "website/.env").is_file():
        sys.exit("Run setup_portable.py first, or configure website/.env.")
    for port in PORTS.values():
        with socket.socket() as sock:
            if sock.connect_ex(("127.0.0.1", port)) == 0:
                sys.exit(f"Port {port} is occupied. Stop its server before starting.")
    processes = []
    try:
        for role, port in PORTS.items():
            processes.append(subprocess.Popen([sys.executable, str(ROOT / "website/app.py"), "--portal", role, "--port", str(port)], cwd=ROOT))
        print("Customer: http://127.0.0.1:5201/\nAdmin: http://127.0.0.1:5202/admin/login\nSupplier: http://127.0.0.1:5203/supplier/login\nKeep this terminal open; Ctrl+C stops all three.", flush=True)
        while all(p.poll() is None for p in processes):
            time.sleep(.5)
    except KeyboardInterrupt:
        pass
    finally:
        for p in processes:
            if p.poll() is None:
                p.terminate()
        for p in processes:
            try: p.wait(timeout=5)
            except subprocess.TimeoutExpired: p.kill(); p.wait()

if __name__ == "__main__":
    main()
