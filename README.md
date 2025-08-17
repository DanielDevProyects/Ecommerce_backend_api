# README

Instrucciones para levantar el proyecto:
* Construir las imágenes y levantar contenedores
  + docker compose up --build 
* Ejecutar las migraciones
  + docker compose exec web bash
  + rails db:migrate
* Configurar el entorno de pruebas 
  + rails db:environment:set RAILS_ENV=test
* Cargar los datos en la db
  + rails db:seed

# Postman
* Esta en la raiz del proyecto con el nombre de EcommerceApi.postman_collection.json
  
# Registro de que usuario Administrador hizo algún cambio.
* En el proyecto utilicé la gema Audited, la cual permite llevar un historial de modificaciones en los modelos Category y Product, registrando automáticamente la creación, actualización y eliminación de registros.

# JWT
* Para simplificar el entorno de desarrollo y las pruebas, he incluido el archivo config/credentials/development.key en el repositorio.
* Esto lo hice únicamente para facilitar la configuración inicial y permitir que los tokens JWT generados en un entorno local funcionen sin necesidad de sincronizar claves.

# DER
[erd.pdf](https://github.com/user-attachments/files/21823121/erd.pdf)
