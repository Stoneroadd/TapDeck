# TapDeck

Un panel tactil para reutilizar un telefono Android como tablero del computador: indicadores del PC, sesiones de herramientas de IA, musica, accesos rapidos y controles. Funciona con agente de escritorio para Windows, Linux y macOS, conectado por USB o por Wi-Fi local.

> TapDeck es una derivacion independiente de [PhoneBox](https://github.com/ersinkoc/phonebox), publicada bajo la licencia MIT original. No es un producto oficial ni esta afiliada al proyecto original. Se conserva el aviso de copyright en `LICENSE`; las modificaciones de esta derivacion se documentan aqui.

## Que aporta esta derivacion

- **APK Android Release mas compacto:** R8 esta activado y protege de la minificacion los metodos `@JavascriptInterface` que el panel llama por JavaScript.
- **CI comprueba Release y Debug:** el workflow compila ambas variantes, ejecuta las comprobaciones ya definidas y adjunta los dos APK al artefacto de Actions.
- **Flujo de conexion local:** el panel usa el agente en el PC; no requiere una cuenta TapDeck ni un servicio cloud.
- **Ingenieria inversa documentada:** [arquitectura, emparejamiento y limites de esta derivacion](docs/TAPDECK-REVERSE-ENGINEERING.md).

La aplicacion conserva partes internas del proyecto de origen, incluidos nombres de paquete y textos heredados. TapDeck identifica esta distribucion de codigo; todavia no hay instalador ni APK de lanzamiento firmado con identidad propia. Los APK de CI son artefactos de compilacion.

## Capacidades heredadas

- Estado del sistema: CPU, memoria, GPU, disco y red.
- Sesiones de codificacion con IA y notificaciones de permisos cuando el proveedor local las expone.
- Panel visual configurable con widgets, varias paginas, temas y vista previa.
- Control tactil de accesos directos, audio, medios y automatizaciones locales.
- Emparejamiento del telefono con uno o varios computadores.

El inventario exacto de widgets depende de la revision fuente indicada en el historial del repositorio.

## Compilar

Requisitos: JDK 17, Android SDK (API 35), y .NET SDK 10 para el agente de escritorio.

```powershell
cd android
.\gradlew.bat lintDebug assembleDebug testDebugUnitTest lintRelease assembleRelease
```

El agente se compila y prueba con:

```powershell
dotnet test agent/PhoneBox.Agent.Tests --nologo
dotnet publish agent/PhoneBox.Agent -c Release -f net10.0 -r win-x64 --self-contained true -p:PublishSingleFile=true -o out
```

Los comandos del agente deben ejecutarse desde la raiz del repositorio. Para las instrucciones completas de configuracion del agente en otros sistemas, consulta [docs/](docs/).

En GitHub, el workflow `build` publica temporalmente los APK Debug y Release en **Actions → build → Artifacts**; no hay un Release estable hasta que se prueben y firmen los instaladores de esta derivacion.

## Seguridad y privacidad

El agente se ejecuta en tu computador. USB utiliza el tunel local de ADB y TLS; Wi-Fi usa TLS con certificado fijado durante el emparejamiento y un token. Revisa [PRIVACY.md](PRIVACY.md) y [SECURITY.md](SECURITY.md) antes de habilitar integraciones externas o exponer el agente en una red.

## Licencia y origen

El codigo heredado se distribuye bajo [MIT](LICENSE). El repositorio original es [ersinkoc/phonebox](https://github.com/ersinkoc/phonebox). Se conserva su aviso de copyright; las modificaciones de TapDeck se publican bajo la misma licencia.