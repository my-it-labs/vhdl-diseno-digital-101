# Placa virtual genérica: conecta un diseño VHDL simulado en GHDL con una página web.
# No hay que tocar este fichero: cada laboratorio describe su placa en placa.yaml.
#
#   navegador (controles)  --HTTP-->  este programa  --cocotb/VPI-->  GHDL (tu VHDL)
#
# Bucle: aplica entradas -> avanza el tiempo simulado -> lee salidas -> repite.
# El osciloscopio es un historial en memoria (no se escribe ningún fichero).
import json, os, threading, time
from collections import deque
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import cocotb
import yaml
from cocotb.clock import Clock
from cocotb.triggers import Timer
from cocotb.utils import get_sim_time

CONFIG = yaml.safe_load(Path(os.environ["PLACA_CONFIG"]).read_text())
ESQUEMA = Path("build/esquema.svg")       # lo genera scripts/placa.sh con Yosys
HTML = (Path(__file__).parent / "placa.html").read_bytes()
PUERTO = int(os.environ.get("PLACA_PUERTO", "8080"))

pendientes = deque()                  # cambios de entradas llegados del navegador
estado = {"t": 0, "hist": []}         # lo que se envía al navegador
historial = deque(maxlen=400)         # últimos cambios: {"t": ..., "v": {señal: valor}}


class Web(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def responder(self, cuerpo, tipo="application/json"):
        self.send_response(200)
        self.send_header("Content-Type", tipo)
        self.end_headers()
        self.wfile.write(cuerpo)

    def do_GET(self):
        if self.path == "/":
            self.responder(HTML, "text/html; charset=utf-8")
        elif self.path == "/esquema" and ESQUEMA.exists():
            self.responder(ESQUEMA.read_bytes(), "image/svg+xml")
        elif self.path == "/config":
            self.responder(json.dumps(CONFIG).encode())
        else:
            self.responder(json.dumps(estado).encode())

    def do_POST(self):
        n = int(self.headers["Content-Length"])
        cambio = json.loads(self.rfile.read(n))       # un cambio, o una lista (p. ej. tecla + pulso)
        pendientes.extend(cambio if isinstance(cambio, list) else [cambio])
        self.send_response(204)
        self.end_headers()


def registrar(dut, nombres):
    """Guarda una muestra en el historial si algo ha cambiado desde la anterior."""
    valores = {n: leer(getattr(dut, n)) for n in nombres}
    if not historial or historial[-1]["v"] != valores:
        historial.append({"t": get_sim_time("ns"), "v": valores})


async def vigilar(dut, senal, nombres):
    """Apunta cada cambio de una salida en el instante exacto en que ocurre
    (aunque el bucle principal avance a pasos grandes)."""
    while True:
        await senal.value_change
        registrar(dut, nombres)


def leer(senal):
    """Valor entero de un pin, o None si tiene 'U', 'X', 'Z'..."""
    try:
        return int(str(senal.value), 2)
    except ValueError:
        return None


@cocotb.test()
async def placa(dut):
    entradas = []                                   # pines que controla la placa
    for e in CONFIG.get("entradas", []):
        entradas += [e["senal"]] + ([e["pulso"]] if "pulso" in e else [])
    salidas = [s["senal"] for s in CONFIG.get("salidas", [])]
    for nombre in entradas:                         # todas las entradas empiezan a 0
        getattr(dut, nombre).value = 0

    reloj = CONFIG.get("reloj")
    if reloj:                                       # genera el reloj, como el oscilador de la placa
        # empieza en bajo: los flancos de subida caen a mitad de paso, lejos de los cambios de entrada
        Clock(getattr(dut, reloj["senal"]), reloj["periodo_ns"], unit="ns").start(start_high=False)

    paso_ns = CONFIG.get("ns_por_paso", 10)
    espera = 1 / CONFIG.get("pasos_por_segundo", 30)

    servidor = ThreadingHTTPServer(("0.0.0.0", PUERTO), Web)
    threading.Thread(target=servidor.serve_forever, daemon=True).start()
    dut._log.info(f"Placa virtual de '{CONFIG['top']}' en http://localhost:{PUERTO}  (Ctrl+C para parar)")

    nombres = entradas + salidas
    for nombre in dict.fromkeys(salidas):           # cada salida, vigilada por separado
        cocotb.start_soon(vigilar(dut, getattr(dut, nombre), nombres))

    while True:
        if pendientes:                              # un cambio por paso: ningún pulso se pierde
            for nombre, valor in pendientes.popleft().items():
                if nombre in entradas:              # ignora pines que no son entradas de esta placa
                    getattr(dut, nombre).value = valor
        await Timer(paso_ns, unit="ns")             # el tiempo simulado avanza
        registrar(dut, nombres)                     # recoge los cambios de las entradas
        estado["t"], estado["hist"] = get_sim_time("ns"), list(historial)
        time.sleep(espera)
