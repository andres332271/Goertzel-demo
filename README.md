# Demostración del Algoritmo de Goertzel

Este proyecto implementa el algoritmo de Goertzel para detectar la amplitud y fase de una frecuencia específica en una señal discreta.

## Requisitos

- GNU Octave (>=6.0)
- Paquetes de Octave:
  - signal
  - control

## Instalación de paquetes

```bash
octave --eval "pkg install -forge control signal"
```

## Uso

```bash
octave goertzel_demo.m
```

## Características

- Generación de señal senoidal con parámetros configurables (amplitud, fase, frecuencia)
- Adición de ruido gaussiano
- Implementación del algoritmo de Goertzel
- Visualización de:
  - Señal de entrada con ruido
  - Señales intermedias del algoritmo
  - Respuesta en frecuencia del filtro IIR
  - Detección de amplitud y fase
