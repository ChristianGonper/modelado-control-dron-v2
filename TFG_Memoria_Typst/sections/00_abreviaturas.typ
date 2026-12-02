#import "../template/ule-tfg.typ": show-chrome, unnumbered-section

#show-chrome.update(false)
#unnumbered-section[Abreviaturas y acrónimos]

#{
  set par(first-line-indent: 0pt, leading: 0.65em)
  set text(size: 10.5pt)

  let items = (
    ("6DOF", [Seis grados de libertad.]),
    ("ALVINN", [Vehículo terrestre autónomo en una red neuronal (_Autonomous Land Vehicle in a Neural Network_).]),
    ("BPTT", [Retropropagación a través del tiempo (_Backpropagation Through Time_).]),
    ("CCW", [Sentido de giro antihorario (_Counter-Clockwise_).]),
    ("CM", [Centro de masas.]),
    ("CPU", [Unidad central de procesamiento (_Central Processing Unit_).]),
    ("CSV", [Valores separados por comas (_Comma-Separated Values_).]),
    ("CW", [Sentido de giro horario (_Clockwise_).]),
    ("DAgger", [Agregación de conjuntos de datos (_Dataset Aggregation_).]),
    ("ENU", [Sistema de referencia local East--North--Up.]),
    ("FIFO", [Primero en entrar, primero en salir (_First In, First Out_).]),
    ("FRD", [Sistema de referencia de cuerpo Forward--Right--Down.]),
    ("GNSS", [Sistema global de navegación por satélite (_Global Navigation Satellite System_).]),
    ("GPU", [Unidad de procesamiento gráfico (_Graphics Processing Unit_).]),
    ("GRU", [Unidad recurrente con compuertas (_Gated Recurrent Unit_).]),
    ("ID", [Dentro de la distribución de entrenamiento (_in-distribution_).]),
    ("IMU", [Unidad de medida inercial (_Inertial Measurement Unit_).]),
    ("JSON", [Notación de objetos de JavaScript (_JavaScript Object Notation_).]),
    ("LSTM", [Memoria a corto y largo plazo (_Long Short-Term Memory_).]),
    ("MAE", [Error absoluto medio (_Mean Absolute Error_).]),
    ("MLP", [Perceptrón multicapa (_Multilayer Perceptron_).]),
    ("MSE", [Error cuadrático medio (_Mean Squared Error_).]),
    ("NaN", [No es un número (_Not a Number_).]),
    ("OOD", [Fuera de la distribución de entrenamiento (_out-of-distribution_).]),
    ("PD", [Controlador proporcional--derivativo.]),
    ("PID", [Controlador proporcional--integral--derivativo.]),
    ("ReLU", [Unidad lineal rectificada (_Rectified Linear Unit_).]),
    ("RK4", [Método de Runge--Kutta de cuarto orden.]),
    ("RMS", [Raíz del valor cuadrático medio (_Root Mean Square_).]),
    ("RMSE", [Raíz del error cuadrático medio (_Root Mean Square Error_).]),
    ("RNN", [Red neuronal recurrente (_Recurrent Neural Network_).]),
    ("TOML", [Formato de configuración minimalista (_Tom's Obvious Minimal Language_).]),
    ("UAV", [Vehículo aéreo no tripulado (_Unmanned Aerial Vehicle_).]),
    ("YAML", [Formato de serialización de datos (_YAML Ain't Markup Language_).]),
    ("ZOH", [Bloqueador de orden cero (_Zero-Order Hold_).]),
  )

  grid(
    columns: (2.4cm, 1fr),
    row-gutter: 5pt,
    column-gutter: 8pt,
    ..items.map(((k, v)) => ([*#k*], v)).flatten(),
  )
}
