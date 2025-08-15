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
customer3 = Customer.find_by(first_name: "Customer3")
customer4 = Customer.find_by(first_name: "Customer4")
customer5 = Customer.find_by(first_name: "Customer5")

puts "Creando compras diversas para probar el método get_most_purchased_products_by_category..."

# CATEGORÍA ELECTRÓNICA - Múltiples compras
# Computadora (producto más comprado en electrónica)
Purchase.create!(product: computadora, customer: customer1, quantity: 2, price: computadora.price, total_price: computadora.price * 2)
Purchase.create!(product: computadora, customer: customer2, quantity: 1, price: computadora.price, total_price: computadora.price * 1)
Purchase.create!(product: computadora, customer: customer3, quantity: 3, price: computadora.price, total_price: computadora.price * 3)
Purchase.create!(product: computadora, customer: customer4, quantity: 1, price: computadora.price, total_price: computadora.price * 1)
Purchase.create!(product: computadora, customer: customer5, quantity: 2, price: computadora.price, total_price: computadora.price * 2)

# Televisor (segundo más comprado en electrónica)
Purchase.create!(product: televisor, customer: customer1, quantity: 1, price: televisor.price, total_price: televisor.price * 1)
Purchase.create!(product: televisor, customer: customer2, quantity: 1, price: televisor.price, total_price: televisor.price * 1)
Purchase.create!(product: televisor, customer: customer3, quantity: 2, price: televisor.price, total_price: televisor.price * 2)
Purchase.create!(product: televisor, customer: customer5, quantity: 1, price: televisor.price, total_price: televisor.price * 1)

# Consola (menos comprado en electrónica)
Purchase.create!(product: consola, customer: customer1, quantity: 1, price: consola.price, total_price: consola.price * 1)
Purchase.create!(product: consola, customer: customer4, quantity: 1, price: consola.price, total_price: consola.price * 1)

# CATEGORÍA HOGAR Y COCINA
# Mesa (más comprado en hogar)
Purchase.create!(product: mesa, customer: customer2, quantity: 2, price: mesa.price, total_price: mesa.price * 2)
Purchase.create!(product: mesa, customer: customer3, quantity: 1, price: mesa.price, total_price: mesa.price * 1)
Purchase.create!(product: mesa, customer: customer4, quantity: 3, price: mesa.price, total_price: mesa.price * 3)
Purchase.create!(product: mesa, customer: customer5, quantity: 1, price: mesa.price, total_price: mesa.price * 1)

# Silla (segundo en hogar)
Purchase.create!(product: silla, customer: customer1, quantity: 4, price: silla.price, total_price: silla.price * 4)
Purchase.create!(product: silla, customer: customer2, quantity: 2, price: silla.price, total_price: silla.price * 2)
Purchase.create!(product: silla, customer: customer5, quantity: 1, price: silla.price, total_price: silla.price * 1)

# Televisor también está en hogar (compras adicionales)
Purchase.create!(product: televisor, customer: customer4, quantity: 1, price: televisor.price, total_price: televisor.price * 1)

# CATEGORÍA VIDEOJUEGOS
# Consola (también en videojuegos - más compras)
Purchase.create!(product: consola, customer: customer2, quantity: 1, price: consola.price, total_price: consola.price * 1)
Purchase.create!(product: consola, customer: customer3, quantity: 2, price: consola.price, total_price: consola.price * 2)
Purchase.create!(product: consola, customer: customer5, quantity: 1, price: consola.price, total_price: consola.price * 1)

# CATEGORÍA LIBROS
# Novela (único en libros)
Purchase.create!(product: novela, customer: customer1, quantity: 3, price: novela.price, total_price: novela.price * 3)
Purchase.create!(product: novela, customer: customer3, quantity: 2, price: novela.price, total_price: novela.price * 2)
Purchase.create!(product: novela, customer: customer4, quantity: 1, price: novela.price, total_price: novela.price * 1)
Purchase.create!(product: novela, customer: customer5, quantity: 4, price: novela.price, total_price: novela.price * 4)

# Se crean algunas compras con fechas anteriores para simular historial
[computadora, televisor, mesa].each do |product|
  2.times do |i|
    Purchase.create!(
      product: product,
      customer: [customer1, customer2, customer3].sample,
      quantity: rand(1..2),
      price: product.price,
      total_price: product.price * rand(1..2),
      created_at: rand(30.days).seconds.ago
    )
  end
end

puts "Se crearon múltiples compras para probar el ranking por categorías:"
puts "- Electrónica: Computadora (9 compras), Televisor (6 compras), Consola (6 compras)"
puts "- Hogar y cocina: Mesa (9 compras), Silla (7 compras), Televisor (6 compras)"
puts "- Videojuegos: Consola (6 compras)"
puts "- Libros: Novela (10 compras)"
puts "Total de compras creadas: #{Purchase.count}"