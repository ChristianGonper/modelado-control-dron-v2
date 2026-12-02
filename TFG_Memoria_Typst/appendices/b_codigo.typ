#import "../template/notation.typ": *

Este anejo complementa la descripción metodológica con una lectura de
ingeniería del código. Pretende aislar los puntos que sostienen la
reproducibilidad del trabajo, el contrato de simulación,
la separación entre dinámica, control, telemetría y visualización, y la forma en
que se integra el controlador neuronal dentro del lazo clásico.

#heading(level: 3, numbering: none, outlined: false)[Organización funcional del paquete]

El paquete `simulador_quad` está organizado de forma modular según sus
responsabilidades bajo el directorio `src/simulador_quad/`:
- `dynamics`: Dinámica de cuerpo rígido y actuadores.
- `core`: Sistemas de referencia, contratos de datos y utilidades comunes.
- `control`: Implementación de los diferentes controladores.
- `trajectories`: Generación y gestión de trayectorias de referencia.
- `telemetry`: Registro estructurado de la telemetría de simulación.
- `metrics`: Cálculo de métricas de rendimiento y error.
- `visualization`: Renderizado y salidas gráficas.

Los scripts de `tools/` gestionan la generación de _datasets_, series de PD
expertos, entrenamiento neuronal, ejecución masiva y consolidación de
resultados.

Esta separación es relevante porque el trabajo compara controladores sin
cambiar el entorno físico. La ejecución puede sustituir el lazo externo por una
red, fijar expertos PD o ejecutar una serie OOD, pero el integrador, el
mixer, los actuadores, las perturbaciones y las métricas siguen siendo comunes.

#heading(level: 3, numbering: none, outlined: false)[Bucle de simulación multirate]

El fragmento siguiente resume el núcleo del contrato temporal. En cada ciclo se
comprueban límites de seguridad, se calcula la referencia, se actualiza el
control con bloqueo de orden cero, se aplica el sistema de actuadores, se
registra telemetría a una frecuencia menor y se integra la física mediante
RK4. Esta estructura es la que permite fijar #qty[100][Hz] para la física,
#qty[50][Hz] para control y #qty[10][Hz] para telemetría sin mezclar
responsabilidades.

#figure(
  kind: raw,
  supplement: [Listing],
  caption: [Esquema simplificado del bucle de simulación.],
)[
```python
while True:
    is_saturated = any(current_applied.saturation_flags)
    term, reason = self._check_safety_termination(state, is_saturated)
    if term:
        break

    current_ref = trajectory.get_reference_for_state(time_s, state)

    if time_s - last_control_time >= self.control_dt_s:
        obs_pos, obs_vel = self.noise.apply_noise(
            state.position_W_m,
            state.velocity_W_m_s,
        )
        current_control = controller.compute_control(time_s, current_obs, current_ref)
        current_rotor_cmd = self.mixer.compute_rotor_commands(
            current_control.collective_thrust_N,
            current_control.body_moments_Nm,
        )

    current_applied, torque_B, thrust_B = \
        self.actuators.compute_applied_forces(current_rotor_cmd.target_omega_rad_s)

    if time_s - last_telemetry_time >= self.telemetry_dt_s:
        telemetry.append(sample_from_state_control_and_reference(...))

    state = rk4_step(..., thrust_B, torque_B, wind_W_m_s, drag_coefficients)
```
] <lst:bucle-simulacion>

#heading(level: 3, numbering: none, outlined: false)[Integración del controlador neuronal]

El controlador neuronal no sustituye todo el control.
La red estima la fuerza deseada del lazo externo en el
sistema mundo y el controlador clásico conserva la conversión fuerza-actitud,
el lazo interno, las saturaciones y el mixer. La inferencia recurrente se hace
con una ventana de longitud fija; por tanto, la red no se ejecuta en modo
_stateful_ persistente, sino reconstruyendo la entrada secuencial en cada
paso a partir de la cola FIFO de muestras normalizadas.

#figure(
  kind: raw,
  supplement: [Listing],
  caption: [Preparación de entrada para MLP y redes recurrentes.],
)[
```python
x = build_outer_force_min_features_from_observation(obs_state, reference)
x_norm = self.normalizer.normalize_x(torch.tensor(x, dtype=torch.float32))

if self.architecture == "mlp":
    model_input = x_norm.unsqueeze(0)          # [1, input_dim]
else:
    self.window.append(x_norm)
    while len(self.window) < self.sequence_length:
        self.window.appendleft(x_norm)
    model_input = torch.stack(list(self.window)).unsqueeze(0)  # [1, 20, input_dim]

with torch.no_grad():
    y_norm = self.model(model_input).squeeze(0)
```
] <lst:ventana-inferencia>

Esta decisión facilita una interfaz común entre MLP, GRU y LSTM y evita
que el estado oculto dependa de ejecuciones previas. Como contrapartida,
introduce recálculo de las muestras históricas en cada inferencia recurrente.

#heading(level: 3, numbering: none, outlined: false)[Trazabilidad de salidas]

Cada ejecución escribe `telemetry.json` y `metrics.json`. La
telemetría conserva estado, observación, referencia, orden de control, comando
de rotores, actuación aplicada, viento y, cuando procede, fuerzas neuronales
antes y después del recorte. Las métricas agregan RMSE, error máximo, duración,
causa de finalización, saturación, degradación del mixer y metadatos de
procedencia.
