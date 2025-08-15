# README

Instrucciones para levantar el proyecto:
# Contruccion de imagenes de docker
1 - docker compose up --build 
# Ejecutar las migraciones
2 - rails db:migrate
# Establecer el entorno de bd test 
3 - rails db:environment:set RAILS_ENV=test
# Cargar los datos en la db
4 - rails db:seed


