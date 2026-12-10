# TapDeck: ingenieria inversa del sistema

Este documento resume el flujo que se desprende del codigo de la revision base
de PhoneBox. Sirve para que esta derivacion pueda cambiarse con trazabilidad;
no reemplaza la documentacion del proyecto original.

## Componentes y responsabilidades

| Componente | Ubicacion | Responsabilidad observada |
| --- | --- | --- |
| Agente de escritorio | `agent/PhoneBox.Agent/Program.cs` | Proceso .NET 10; recopila el estado local, expone rutas HTTP y WebSocket y administra controles del computador. |
| Configuracion y monitores | `agent/PhoneBox.Agent/` | Persistencia local, telemetria, sesiones de herramientas, controles multimedia y fuentes optativas. |
| Shell Android | `android/app/src/main/java/net/oxog/phonebox/deskpanel/MainActivity.kt` | WebView, ciclo de vida de la app, permisos del dispositivo y puente Android/JavaScript. |
| Cliente de conexion | `android/app/src/main/java/net/oxog/phonebox/deskpanel/AgentLink.kt` | Resuelve enlaces USB/Wi-Fi, descubre computadores emparejados y fija el certificado TLS del agente. |
| Panel | `android/app/src/main/assets/www/` | HTML, CSS y modulos ES para paginas, navegacion, temas y widgets. `registry.js` registra widgets y `main.js` arma el tablero. |

## Flujos reconstruidos

### Apertura del panel

1. Android crea un `WebViewAssetLoader` para servir los recursos incluidos en
   el APK desde un origen local controlado.
2. `MainActivity` carga `assets/www/index.html` y agrega el puente nativo
   `Android` para capacidades concretas del telefono.
3. `main.js` restaura configuracion y solicita al agente el estado, el diseno de
   paginas y los datos que requieren los widgets.
4. Cada pagina construye sus widgets desde `W` (`registry.js`). Las actualizaciones
   de datos se entregan a las paginas visibles; las paginas fuera de pantalla
   quedan marcadas para actualizarse cuando vuelvan a mostrarse.

### Emparejamiento y transporte

```text
Android/WebView -> AgentLink -> USB/ADB reverse o TLS por Wi-Fi -> agente .NET
      |                             |                               |
      |                       pin de certificado              API local + token
      +--- puente Android (funciones nativas del telefono) ---------------+
```

- El agente escucha en loopback para la configuracion local. Si Wi-Fi esta
  habilitado, abre un listener TLS adicional para la LAN.
- En USB, la app usa el tunel local de ADB y TLS con el certificado del agente.
- Para Wi-Fi, se crea un codigo de emparejamiento temporal; la app guarda la
  identidad fijada, la direccion, el puerto y el token para peticiones futuras.
- Durante la busqueda de una direccion, el telefono verifica el certificado
  fijado antes de enviar el token. Un host que solo tenga el puerto abierto no
  se considera el computador emparejado.
- El agente filtra las peticiones por canal, origen y credencial antes de
  ejecutar las rutas protegidas. Los detalles dependen de `RequestGate.cs` y
  `Lan.cs`.

## Optimizacion introducida en TapDeck

El build Android Release ahora activa R8 con optimizacion. Los metodos anotados
`@JavascriptInterface` quedan preservados por nombre y anotacion, ya que el
panel los invoca desde JavaScript. El workflow compila `lintRelease` y
`assembleRelease` ademas de las comprobaciones Debug existentes, y publica ambos
APK como artefacto temporal de Actions.

Esto reduce codigo DEX que se distribuye en el APK Release; **no** minifica los
archivos web incluidos como assets, ni cambia el protocolo de red o el modelo
de permisos. El tamano final se debe medir contra un APK Release sin R8, y el
flujo de emparejamiento debe verificarse en un telefono antes de emitir un
Release estable.

## Limites conocidos de esta revision

- Los nombres de paquetes, procesos, instaladores y varias cadenas visibles
  mantienen la identidad heredada PhoneBox.
- No se ha emitido un instalador propio ni un APK firmado con una clave TapDeck.
- El pipeline de Actions crea artefactos de compilacion, no una distribucion
  publicada en **Releases**.
- Esta derivacion mantiene el aviso MIT del codigo fuente. Revisar la licencia
  antes de separar o redistribuir componentes de terceros incluidos en el repo.
