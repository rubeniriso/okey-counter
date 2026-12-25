# Contador Okey

App Android en Flutter para llevar los turnos y los puntos del juego Okey.

- De 2 a 6 jugadores, cada uno con su nombre y su color.
- Se elige quién empieza cada ronda (con una pieza más) y la app indica a quién le toca, en el sentido de las agujas del reloj.
- Al acabar cada ronda se apuntan los puntos y se suman. Gana quien menos tenga.
- La partida se guarda en el móvil.

## Compilar

```
flutter pub get
flutter test
flutter build apk --release
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`.

Para firmar con una clave propia, crea `android/key.properties` con `storeFile`, `storePassword`, `keyAlias` y `keyPassword`. Sin ese archivo se firma con la clave de depuración.
