# mock-services-demo

Ejemplos prácticos de uso de la biblioteca [**mock-services**](https://github.com/mpernia/mock-services) — servidores mock embebidos para REST, SOAP, FTP, MQTT y SFTP, sin necesidad de contenedores ni procesos externos.

---

## Ejemplos

| Ejemplo | Protocolo | Archivo |
|---------|-----------|---------|
| **REST** | HTTP/1.1 | [`rest_example.cpp`](rest_example.cpp) |
| **SOAP** | SOAP 1.1 / 1.2 | [`soap_example.cpp`](soap_example.cpp) |
| **FTP** | RFC 959 | [`ftp_example.cpp`](ftp_example.cpp) |
| **MQTT** | MQTT 3.1.1 | [`mqtt_example.cpp`](mqtt_example.cpp) |
| **SFTP** | SFTP v3 | [`sftp_example.cpp`](sftp_example.cpp) |

Cada ejemplo levanta un servidor mock en `127.0.0.1` con un puerto dinámico, muestra su estado, y espera <kbd>Enter</kbd> para detenerse.

---

## Requisitos

- **Compilador**: GCC ≥ 4.8 o Clang ≥ 3.3 (C++11)
- **make**
- **curl**, **jq**, **tar** (para `configure.sh`)
- **Conexión a internet** (la primera vez, para descargar la biblioteca precompilada)
- **SFTP**: el tarball de release incluye SFTP compilado. Si compilás la biblioteca desde fuente, necesitás `libssh-dev` y `MOCK_SERVICES_ENABLE_SFTP=ON`.

---

## Compilar y ejecutar

```bash
# 1. Descargar la biblioteca precompilada (solo la primera vez)
./configure.sh

# 2. Compilar
make
make -j$(nproc)   # compilación paralela

# 3. Ejecutar
./bin/rest_example
./bin/soap_example
./bin/ftp_example
./bin/mqtt_example
./bin/sftp_example

# Limpiar
make clean
```

Para desactivar SFTP (si el tarball no incluye las dependencias):

```bash
make MOCK_SERVICES_ENABLE_SFTP=OFF
```

---

## Estructura del proyecto

```
mock-services-demo/
├── bin/                  ← binarios compilados
├── build/                ← objetos y temporales de compilación
├── configure.sh          ← descarga la biblioteca precompilada
├── lib/
│   └── .gitkeep
├── CMakeLists.txt
├── Makefile
├── rest_example.cpp
├── soap_example.cpp
├── ftp_example.cpp
├── mqtt_example.cpp
├── sftp_example.cpp
└── README.md
```

La biblioteca (`lib/mock-services/`) se descarga al ejecutar `./configure.sh` y no se incluye en el repositorio. El tarball contiene los headers, las bibliotecas estáticas, y la licencia.

---

## Notas sobre SFTP

El ejemplo SFTP se compila automáticamente si `libssh.a` está presente en `lib/mock-services/lib/`.
Si el tarball de la release no incluye las dependencias de SFTP, se puede desactivar con:

```bash
make MOCK_SERVICES_ENABLE_SFTP=OFF
```

Para compilar la biblioteca mock-services desde fuente con soporte SFTP:
1. Cloná [mock-services](https://github.com/mpernia/mock-services)
2. Compilá con `MOCK_SERVICES_ENABLE_SFTP=ON` (requiere `libssh-dev`)
3. Copiá los `.a` a `lib/mock-services/lib/`

---

## Licencia

[MIT](lib/mock-services/LICENSE) — igual que la biblioteca mock-services.
