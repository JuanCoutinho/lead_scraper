# Seed de categorias comuns para facilitar as buscas

categories = [
  { name: "Restaurantes", google_maps_category: "restaurant" },
  { name: "Bares e Pubs", google_maps_category: "bar" },
  { name: "Cafeterias", google_maps_category: "cafe" },
  { name: "Padarias", google_maps_category: "bakery" },
  { name: "Academias", google_maps_category: "gym" },
  { name: "Salões de Beleza", google_maps_category: "beauty_salon" },
  { name: "Barbearias", google_maps_category: "hair_care" },
  { name: "Clínicas Médicas", google_maps_category: "doctor" },
  { name: "Clínicas Odontológicas", google_maps_category: "dentist" },
  { name: "Pet Shops", google_maps_category: "pet_store" },
  { name: "Lojas de Roupas", google_maps_category: "clothing_store" },
  { name: "Lojas de Calçados", google_maps_category: "shoe_store" },
  { name: "Farmácias", google_maps_category: "pharmacy" },
  { name: "Supermercados", google_maps_category: "supermarket" },
  { name: "Padarias", google_maps_category: "bakery" },
  { name: "Hotéis", google_maps_category: "lodging" },
  { name: "Oficinas Mecânicas", google_maps_category: "car_repair" },
  { name: "Lava-Rápidos", google_maps_category: "car_wash" },
  { name: "Escolas", google_maps_category: "school" },
  { name: "Cursos e Treinamentos", google_maps_category: "school" },
  { name: "Imobiliárias", google_maps_category: "real_estate_agency" },
  { name: "Escritórios de Advocacia", google_maps_category: "lawyer" },
  { name: "Contabilidade", google_maps_category: "accounting" },
  { name: "Agências de Marketing", google_maps_category: "marketing_agency" },
  { name: "Gráficas", google_maps_category: "print_shop" },
  { name: "Floriculturas", google_maps_category: "florist" },
  { name: "Lojas de Móveis", google_maps_category: "furniture_store" },
  { name: "Lojas de Eletrônicos", google_maps_category: "electronics_store" },
  { name: "Assistências Técnicas", google_maps_category: "electronics_repair_shop" },
  { name: "Lavanderias", google_maps_category: "laundry" }
]

puts "Criando categorias..."

categories.each do |cat_data|
  category = Category.find_or_create_by(name: cat_data[:name]) do |c|
    c.google_maps_category = cat_data[:google_maps_category]
    c.description = "Categoria #{cat_data[:name]}"
  end
  
  puts "✓ #{category.name}"
end

puts "\n#{Category.count} categorias criadas!"
