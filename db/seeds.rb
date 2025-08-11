User.destroy_all
Product.destroy_all
Category.destroy_all
Customer.destroy_all
Purchase.destroy_all

# Se crean los usuarios
5.times do |i|
  User.create!(
    first_name: "Admin#{i+1}",
    last_name: "User",
    email: "admin#{i+1}@example.com",
    password: "password123",
    role: :admin
  )
end

5.times do |i|
  User.create!(
    first_name: "Regular#{i+1}",
    last_name: "User",
    email: "regular#{i+1}@example.com",
    password: "password123",
    role: :regular
  )
end

puts "Se crearon 10 usuarios: 5 administradores y 5 regulares."

# Creadores
admin_creator1 = User.find_by(email: "admin1@example.com")
admin_creator2 = User.find_by(email: "admin2@example.com")

# Categorías
electronica = Category.create!(name: "Electrónica")
hogar = Category.create!(name: "Hogar y cocina")
juegos = Category.create!(name: "Videojuegos")
libros = Category.create!(name: "Libros")

puts "Categorías creadas: Electrónica, Hogar y cocina, Videojuegos, Libros."

# Productos
computadora = Product.create!(
  name: "Computadora portátil",
  description: "Una computadora potente para uso diario.",
  price: 1200.00,
  creator: admin_creator1
)

televisor = Product.create!(
  name: "Televisor Smart 4K",
  description: "Televisor de alta definición con funciones inteligentes.",
  price: 850.00,
  creator: admin_creator2
)

mesa = Product.create!(
  name: "Mesa de centro moderna",
  description: "Mesa de centro elegante para la sala de estar.",
  price: 150.00,
  creator: admin_creator1
)

silla = Product.create!(
  name: "Silla ergonómica de oficina",
  description: "Silla cómoda para largas jornadas de trabajo.",
  price: 250.00,
  creator: admin_creator1
)

consola = Product.create!(
  name: "Consola de videojuegos de última generación",
  description: "La consola más popular del mercado.",
  price: 500.00,
  creator: admin_creator2
)

novela = Product.create!(
  name: "Novela de ciencia ficción",
  description: "Un bestseller emocionante de ciencia ficción.",
  price: 20.00,
  creator: admin_creator1
)

puts "Productos creados: Computadora, Televisor, Mesa, Silla, Consola, Novela."

# Asociar productos a categorías
computadora.categories << electronica
televisor.categories << electronica
televisor.categories << hogar 

mesa.categories << hogar
silla.categories << hogar

consola.categories << electronica
consola.categories << juegos

novela.categories << libros

puts "Asociaciones de categorías y productos completadas."

# Se crean 5 clientes de prueba
5.times do |i|
  Customer.create!(
    first_name: "Customer#{i+1}",
    last_name: "Demo",
    address: "Calle Falsa #{i+1}23",
    email: "customer#{i+1}@example.com"
  )
end
puts "Se crearon 5 clientes."

# Clientes
customer1 = Customer.find_by(first_name: "Customer1")
customer2 = Customer.find_by(first_name: "Customer2")

# Compra de 2 computadoras por el cliente 1
Purchase.create!(
  product: computadora,
  customer: customer1,
  quantity: 2,
  price: computadora.price,
  total_price: computadora.price * 2
)

# Compra de 1 televisor por el cliente 2
Purchase.create!(
  product: televisor,
  customer: customer2,
  quantity: 1,
  price: televisor.price,
  total_price: televisor.price
)

# Segunda compra del televisor por el cliente 1
Purchase.create!(
  product: televisor,
  customer: customer1,
  quantity: 1,
  price: televisor.price,
  total_price: televisor.price
)

puts "Se crearon 3 compras de prueba."