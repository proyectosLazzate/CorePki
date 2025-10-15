
from flask import Flask, request, Response
import requests
import time
import threading
import os
import signal
import subprocess
from dotenv import load_dotenv


load_dotenv()  # Cargar variables desde .env
app = Flask(__name__)

OCSP_URL = os.environ.get("URL_OCSP", "http://enext1.xyz:8777/ocsp")  # URL del servidor OCSP
last_request_time = time.time()
timeout_duration = 1  # 1 segundo

def check_timeout():
    global last_request_time
    # while True:
    #     time.sleep(0.1)
    #     if time.time() - last_request_time > timeout_duration:
    #         print("Reiniciando el servicio OCSP...")
    #         os.system("sudo systemctl restart ocsp_service")

def validate_ocsp_request(request_data):
    with open("ocsp_request.der", "wb") as f:
        f.write(request_data)

    try:
        result = subprocess.run(
            ["openssl", "ocsp", "-reqin", "ocsp_request.der", "-text"],
            capture_output=True,
            text=True,
            check=True
        )
        return True
    except subprocess.CalledProcessError as e:
        print("Error al validar la solicitud OCSP:")
        print(e.stderr)
        return False

@app.route('/', defaults={'path': ''}, methods=['GET', 'POST'])
@app.route('/<path:path>', methods=['GET', 'POST'])
def ocsp_proxy(path):
    global last_request_time
    last_request_time = time.time()

    print(f"\n--- Solicitud recibida en {request.path} ---")
    print(f"Método: {request.method}")
    print(f"Path: {request.path}")
    print(f"Headers: {dict(request.headers)}")
    print(f"Args: {request.args}")
    print(f"Data (primeros 40 bytes): {request.data[:40]}")

    if request.method == 'GET':
        print("GET recibido, respondiendo estado del servidor OCSP")
        return "El servidor OCSP está corriendo correctamente", 200

    # Validar la solicitud OCSP
    if not validate_ocsp_request(request.data):
        print("Solicitud OCSP inválida")
        return Response("Solicitud OCSP inválida", status=400)

    # Manejar solicitudes POST y reenviarlas al servidor OCSP
    try:
        print("Reenviando solicitud al servidor OCSP externo...")
        response = requests.post(OCSP_URL, data=request.data, headers=request.headers)
        print(f"Respuesta del servidor OCSP externo: {response.status_code}")
        return Response(response.content, status=response.status_code, headers=dict(response.headers))
    except requests.exceptions.RequestException as e:
        print(f"Error al reenviar la solicitud: {e}")
        return str(e), 500

if __name__ == '__main__':
    threading.Thread(target=check_timeout, daemon=True).start()
    port = int(os.environ.get("PORT", 8888))
    app.run(host='0.0.0.0', port=port)
