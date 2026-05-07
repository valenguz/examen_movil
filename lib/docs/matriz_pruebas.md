# Matriz de Pruebas - App de Gastos

Esta matriz documenta las pruebas realizadas para la aplicación de seguimient control de gastos desarrollada en Flutter.

## Pruebas Unitarias

| ID | Caso de Prueba | Descripción | Resultado Esperado | Estado |
|----|---------------|-------------|-------------------|--------|
| UT-001 | Validación del modelo Spent | Crear una instancia de SpentModel con datos válidos | El objeto se crea correctamente sin errores | No ejecutado |
| UT-002 | Validación de campos obligatorios en SpentModel | Intentar crear SpentModel con campos nulos | Debe lanzar una excepción o manejar errores | No ejecutado |

## Pruebas de Widgets

| ID | Caso de Prueba | Descripción | Resultado Esperado | Estado |
|----|---------------|-------------|-------------------|--------|
| WT-001 | Renderizado de SpentPage | Cargar la página principal | La página se renderiza sin errores | No ejecutado |
| WT-002 | Diálogo de formulario SpentFormDialog | Abrir y cerrar el diálogo de formulario | El diálogo aparece y se cierra correctamente | No ejecutado |
| WT-004 | Validación de formulario en SpentFormDialog | Enviar formulario con datos inválidos | Mostrar errores de validación | No ejecutado |

## Pruebas de Integración

| ID | Caso de Prueba | Descripción | Resultado Esperado | Estado |
|----|---------------|-------------|-------------------|--------|
| IT-001 | Conexión a Firebase | Inicializar Firebase y conectar | Conexión exitosa sin errores | No ejecutado |
| IT-002 | Guardar gasto en Firebase | Usar FirebaseService para guardar un gasto | El gasto se guarda en la base de datos | No ejecutado |
| IT-003 | Sincronización de datos | Ejecutar SyncService para sincronizar datos locales con Firebase | Datos se sincronizan correctamente | No ejecutado |
| IT-004 | Almacenamiento local | Usar LocalStorageService para guardar datos | Datos persisten localmente | No ejecutado |



