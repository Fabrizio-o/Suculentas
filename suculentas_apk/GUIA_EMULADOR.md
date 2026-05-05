# 📱 Guía de Solución de Problemas del Emulador

Esta guía contiene los comandos y pasos necesarios para solucionar problemas comunes con el emulador de Android en Flutter, especialmente cuando aparece como "offline" o no inicia correctamente.

## 1. Comandos Básicos (Terminal)

### Listar emuladores disponibles
```powershell
flutter emulators
```

### Iniciar el emulador específico
```powershell
flutter emulators --launch Medium_Phone_API_36.1
```

### Verificar dispositivos conectados
```powershell
flutter devices
```

---

## 2. Solución al error "Device is offline"

Si el emulador abre pero `flutter devices` dice que está `offline`, intenta lo siguiente:

### Paso A: Forzar el cierre de procesos trabados
Copia y pega este comando en PowerShell para cerrar el emulador completamente:
```powershell
taskkill /F /IM "qemu-system-x86_64.exe" /T
```

### Paso B: Reiniciar el servidor de comunicación (ADB)
Como `adb` a veces no está en la ruta global, usa `flutter doctor` para obligar a Flutter a refrescar sus servicios:
```powershell
flutter doctor
```

---

## 3. Inicio en Frío (Cold Boot) desde Android Studio

Si el emulador sigue fallando, la forma más efectiva es un **Cold Boot**:

1. Abre **Android Studio**.
2. Ve a **Tools** > **Device Manager**.
3. Localiza el dispositivo `Medium Phone API 36.1`.
4. Haz clic en la pequeña flecha o en los **tres puntos (⋮)** a la derecha.
5. Selecciona **Cold Boot Now**. Esto iniciará el celular desde cero (como si lo estuvieras prendiendo después de estar apagado), lo cual limpia errores temporales.

---

## 4. Ejecutar la Aplicación

Una vez que el emulador esté encendido y veas el escritorio de Android:

```powershell
# Asegúrate de estar en la carpeta del proyecto
cd suculentas_apk

# Ejecutar seleccionando el emulador
flutter run -d emulator-5554
```

---

## 5. Tips Adicionales
* **Memoria:** Asegúrate de tener al menos 4GB de RAM libres antes de iniciar el emulador.
* **Aceleración:** Si el emulador va muy lento, verifica que la "Virtualización" (VT-x o AMD-V) esté activa en la BIOS de tu computadora.
