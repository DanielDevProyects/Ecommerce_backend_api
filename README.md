# README
* Rails 7.2.0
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
* Generar una clave secreta
  + rails secret
* Configurar las credenciales
  + rails credentials:edit --environment=development
* Agregar la clave secret_key_basey y pegar la cadena que copiaste.

# DER
[erd.pdf](https://github.com/user-attachments/files/21823121/erd.pdf)
