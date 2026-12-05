# This file seeds a demo site for an aesthetic clinic. It is idempotent, so it
# is safe to run multiple times with `bin/rails db:seed`.
#
# Credentials (override with ADMIN_EMAIL / ADMIN_PASSWORD):
#   email:    admin@example.com
#   password: password123

admin_email = ENV.fetch("ADMIN_EMAIL", "admin@example.com")
admin_password = ENV.fetch("ADMIN_PASSWORD", "password123")

admin = User.find_or_initialize_by(email_address: admin_email)
admin.password = admin_password
admin.password_confirmation = admin_password
admin.save!

setting = SiteSetting.current
setting.update!(
  clinic_name: "Clínica Luminé",
  tagline: "Belleza natural, cuidado experto.",
  phone: "+34 612 345 678",
  whatsapp: "+34 612 345 678",
  email: "hola@clinicalumine.es",
  address: "Calle Serrano 48, 28001 Madrid",
  opening_hours: "Lun–Vie 9:00–20:00 · Sáb 9:00–14:00",
  instagram: "https://instagram.com/clinicalumine",
  facebook: "https://facebook.com/clinicalumine"
)

categories = {
  "Cuidado facial" => "Rutinas, activos y tratamientos para la piel del rostro.",
  "Tratamientos corporales" => "Rituales para el cuerpo, la firmeza y el bienestar.",
  "Bienestar" => "Hábitos, calma y cuidado personal más allá de la cabina."
}.to_h do |name, _description|
  [ name, Category.find_or_create_by!(name: name) ]
end

tags = %w[skincare rutina hidratación antiaging bienestar].to_h do |name|
  [ name, Tag.find_or_create_by!(name: name) ]
end

posts = [
  {
    title: "Cómo preparar tu piel para el otoño",
    slug: "como-preparar-tu-piel-para-el-otono",
    category: categories["Cuidado facial"],
    excerpt: "El cambio de estación pide menos agresión y más hidratación. Estas son las claves que repetimos en cabina.",
    published_at: 4.days.ago,
    tags: %w[skincare rutina hidratación],
    body: <<~HTML
      <p>Con la llegada del frío, la piel pierde agua más rápido y la barrera cutánea se vuelve más reactiva. No hace falta cambiar toda tu rutina: basta con ajustar tres cosas.</p>
      <h2>1. Limpieza más suave</h2>
      <p>Cambia los geles espumosos por texturas cremosas y evita el agua muy caliente. La piel no tiene que quedar “crujiente” para estar limpia.</p>
      <h2>2. Hidratación en capas</h2>
      <p>Aplica un sérum con ácido hialurónico sobre la piel ligeramente húmeda y sella después con una crema con ceramidas. Es la combinación más eficaz para retener agua.</p>
      <h2>3. Protección solar todo el año</h2>
      <p>Los rayos UVA están presentes también en invierno. Un factor 50 ligero por la mañana sigue siendo el mejor tratamiento antiedad.</p>
      <blockquote>La constancia gana a la intensidad. Una rutina sencilla que puedas mantener vale más que diez pasos que abandonas en una semana.</blockquote>
    HTML
  },
  {
    title: "Ácido hialurónico: qué es y qué puede hacer por tu piel",
    slug: "acido-hialuronico-que-es-y-que-puede-hacer",
    category: categories["Cuidado facial"],
    excerpt: "Hidrata, rellena y mejora la textura. Te contamos qué esperar de uno de los activos más usados en estética.",
    published_at: 2.days.ago,
    tags: %w[skincare antiaging hidratación],
    body: <<~HTML
      <p>El ácido hialurónico es una molécula que ya existe de forma natural en nuestra piel. Su función principal es retener agua, y eso se traduce en una piel más flexible, luminosa y cómoda.</p>
      <h2>No todos los formatos son iguales</h2>
      <ul>
        <li><strong>En crema o sérum:</strong> hidrata en superficie y mejora la sensación de confort.</li>
        <li><strong>Como relleno inyectable:</strong> aporta volumen y corrige surcos de forma temporal.</li>
        <li><strong>En inductores de colágeno:</strong> estimula la calidad de la piel a medio plazo.</li>
      </ul>
      <p>La elección depende de tu objetivo y del diagnóstico profesional. En cabina siempre valoramos primero el estado de la barrera cutánea.</p>
      <h2>Qué esperar</h2>
      <p>La hidratación se nota desde el primer día. Los cambios en firmeza y textura requieren varias sesiones y, sobre todo, protección solar diaria.</p>
    HTML
  },
  {
    title: "Cinco hábitos que transforman tu rutina de cuidado",
    slug: "cinco-habitos-que-transforman-tu-rutina",
    category: categories["Bienestar"],
    excerpt: "Dormir, beber agua y desmaquillarte importan más de lo que crees. Pequeños gestos, resultados visibles.",
    published_at: 1.day.ago,
    tags: %w[rutina bienestar],
    body: <<~HTML
      <p>La mejor crema del mundo no compensa una rutina desordenada. Estos cinco hábitos son los que más diferencias marcan en la consulta.</p>
      <ol>
        <li><strong>Desmaquíllate siempre.</strong> El maquillaje no removido obstruye los poros y acelera el envejecimiento.</li>
        <li><strong>Duerme entre siete y ocho horas.</strong> La piel se regenera durante el sueño profundo.</li>
        <li><strong>Bebe agua a lo largo del día.</strong> La hidratación empieza por dentro.</li>
        <li><strong>No toques la cara con las manos sucias.</strong> Es una de las causas más frecuentes de brotes.</li>
        <li><strong>Reserva una revisión profesional al año.</strong> Tu piel cambia, y tu rutina debería cambiar con ella.</li>
      </ol>
      <p>Si quieres empezar por algo hoy, elige uno solo. Convertirlo en costumbre es más útil que intentar cambiarlo todo a la vez.</p>
    HTML
  }
]

posts.each do |attributes|
  post = Post.find_or_initialize_by(slug: attributes[:slug])
  post.assign_attributes(
    title: attributes[:title],
    category: attributes[:category],
    excerpt: attributes[:excerpt],
    published_at: attributes[:published_at],
    user: admin,
    body: attributes[:body]
  )
  post.save!
  post.tags = attributes[:tags].map { |name| tags[name] }
end

def attach_image(record, filename)
  return if record.image.attached?

  path = Rails.root.join("app/assets/images/clinic", filename)
  return unless path.exist?

  record.image.attach(io: File.open(path), filename: filename)
end

# Creates or updates the sections of a seeded page without touching sections a
# client may have added afterwards.
def seed_sections(page, sections)
  sections.each_with_index do |attributes, index|
    items = attributes.delete(:items) || []
    image = attributes.delete(:image)
    section = page.sections.find_or_initialize_by(position: index)
    section.assign_attributes(attributes)
    section.save!
    attach_image(section, image) if image

    items.each_with_index do |item_attributes, item_index|
      item_image = item_attributes.delete(:image)
      item = section.items.find_or_initialize_by(position: item_index)
      item.assign_attributes(item_attributes)
      item.save!
      attach_image(item, item_image) if item_image
    end
  end
end

pages = [
  {
    title: "Inicio",
    slug: "inicio",
    nav_order: 0,
    show_in_navigation: false,
    published_at: 1.week.ago,
    body: "<p>Bienvenida a Clínica Luminé.</p>",
    sections: [
      {
        kind: "hero",
        eyebrow: "Clínica de estética en Madrid",
        title: "Tu piel, en su mejor momento.",
        subtitle: "Tratamientos personalizados, tecnología avanzada y un espacio pensado para que te sientas en calma.",
        body: "<p>Diagnóstico gratuito en tu primera visita. Sin compromiso.</p>",
        cta_label: "Reservar cita",
        image: "hero.jpg"
      },
      {
        kind: "services",
        eyebrow: "Tratamientos",
        title: "Cuidados diseñados para ti",
        subtitle: "Protocolos personalizados según tu piel y tus objetivos.",
        items: [
          {
            icon: "✦",
            title: "Limpieza facial profunda",
            subtitle: "60 min · 65 €",
            body: "Higiene, extracción suave y activos calmantes para devolver la luminosidad."
          },
          {
            icon: "◈",
            title: "Radiofrecuencia facial",
            subtitle: "45 min · 90 €",
            body: "Estimula el colágeno y mejora la firmeza de forma progresiva y natural."
          },
          {
            icon: "❋",
            title: "Masaje corporal relajante",
            subtitle: "60 min · 70 €",
            body: "Un ritual de presión media para liberar tensión y recuperar el equilibrio."
          }
        ]
      },
      {
        kind: "image_text",
        eyebrow: "Nuestra filosofía",
        title: "Menos filtros, más cuidado real.",
        subtitle: "Creemos en resultados que se ven y se sienten, respetando tu ritmo y tu piel.",
        body: <<~HTML,
          <p>No perseguimos rostros idénticos. Escuchamos, diagnosticamos y diseñamos un plan que tenga sentido para ti, con tratamientos honestos y seguimiento cercano.</p>
          <p>Por eso trabajamos con pocas marcas, productos testados y protocolos que priorizan la salud de tu piel.</p>
        HTML
        cta_label: "Conoce la clínica",
        cta_url: "/pages/la-clinica",
        image: "philosophy.jpg"
      },
      {
        kind: "testimonials",
        eyebrow: "Testimonios",
        title: "Lo que dicen nuestras clientas",
        subtitle: "Cada piel es distinta. Estas son algunas de sus historias.",
        items: [
          {
            title: "María G.",
            subtitle: "Limpieza facial",
            body: "Salí con la piel descansada y sin esa sensación de tirantez que me dejaban otros tratamientos. Se nota que escuchan."
          },
          {
            title: "Lucía R.",
            subtitle: "Radiofrecuencia facial",
            body: "Después de tres sesiones noto el óvalo más firme y la piel con mejor textura. El trato es cercano y muy profesional."
          },
          {
            title: "Carmen P.",
            subtitle: "Masaje corporal",
            body: "El espacio transmite calma desde que entras. Es mi momento de la semana y siempre salgo como nueva."
          }
        ]
      },
      {
        kind: "gallery",
        eyebrow: "El espacio",
        title: "Un lugar para desconectar",
        subtitle: "Luz cálida, materiales naturales y silencio. Todo está pensado para que bajes el ritmo.",
        items: [
          { title: "Sala de tratamiento", subtitle: "Luz natural", image: "gallery-1.jpg" },
          { title: "Ritual facial", subtitle: "Precisión", image: "gallery-2.jpg" },
          { title: "Detalle", subtitle: "Materiales nobles", image: "gallery-3.jpg" },
          { title: "Bienestar", subtitle: "Tu momento", image: "gallery-4.jpg" }
        ]
      },
      {
        kind: "cta",
        eyebrow: "Primera visita",
        title: "Regálate un momento para ti.",
        subtitle: "Reserva tu diagnóstico y diseñemos juntas el tratamiento que tu piel necesita.",
        cta_label: "Pedir cita por WhatsApp"
      }
    ]
  },
  {
    title: "Tratamientos",
    slug: "tratamientos",
    nav_order: 1,
    show_in_navigation: true,
    published_at: 1.week.ago,
    body: "<p>Descubre nuestros tratamientos faciales y corporales.</p>",
    sections: [
      {
        kind: "hero",
        eyebrow: "Tratamientos",
        title: "Faciales y corporales.",
        subtitle: "Protocolos personalizados para cuidar tu piel y tu bienestar, con resultados visibles y sin promesas imposibles.",
        body: "<p>Primera consulta y diagnóstico sin coste.</p>",
        cta_label: "Reservar cita",
        image: "facial.jpg"
      },
      {
        kind: "services",
        eyebrow: "Carta de tratamientos",
        title: "Elige por dónde empezar",
        subtitle: "Precios orientativos. El protocolo final se ajusta en consulta.",
        items: [
          {
            icon: "✦",
            title: "Limpieza facial profunda",
            subtitle: "60 min · 65 €",
            body: "Higiene, extracción suave, mascarilla calmante y protección final."
          },
          {
            icon: "◈",
            title: "Radiofrecuencia facial",
            subtitle: "45 min · 90 €",
            body: "Firmeza y luminosidad mediante estímulo de colágeno. Recomendado en ciclos de 4 sesiones."
          },
          {
            icon: "◇",
            title: "Peeling químico suave",
            subtitle: "45 min · 80 €",
            body: "Renueva la superficie de la piel y mejora manchas y textura."
          },
          {
            icon: "❋",
            title: "Masaje corporal relajante",
            subtitle: "60 min · 70 €",
            body: "Presión media y aceites tibios para liberar tensión y mejorar el descanso."
          },
          {
            icon: "◍",
            title: "Presoterapia",
            subtitle: "30 min · 40 €",
            body: "Drenaje y sensación de ligereza en piernas. Ideal como complemento."
          },
          {
            icon: "✧",
            title: "Ritual de hidratación corporal",
            subtitle: "60 min · 75 €",
            body: "Exfoliación suave, envoltura nutritiva y masaje final con aceite."
          }
        ]
      },
      {
        kind: "image_text",
        eyebrow: "A medida",
        title: "Tu tratamiento empieza con una buena conversación.",
        subtitle: "Antes de aplicar cualquier activo, analizamos tu piel, tus hábitos y tus objetivos.",
        body: "<p>Salimos de la consulta con un plan claro: qué hacer ahora, qué dejar para más adelante y qué no necesita tu piel.</p>",
        cta_label: "Reservar diagnóstico",
        image: "corporal.jpg"
      },
      {
        kind: "cta",
        eyebrow: "Sin compromiso",
        title: "Resuelve tus dudas antes de reservar.",
        subtitle: "Escríbenos por WhatsApp y te ayudamos a elegir el tratamiento adecuado.",
        cta_label: "Hablar con la clínica"
      }
    ]
  },
  {
    title: "La clínica",
    slug: "la-clinica",
    nav_order: 2,
    show_in_navigation: true,
    published_at: 1.week.ago,
    body: "<p>Conoce Clínica Luminé.</p>",
    sections: [
      {
        kind: "hero",
        eyebrow: "La clínica",
        title: "Un espacio para cuidarte sin prisa.",
        subtitle: "En el centro de Madrid, un lugar tranquilo donde la estética se entiende como parte del bienestar.",
        body: "<p>Ven a conocernos. La primera visita siempre incluye diagnóstico.</p>",
        cta_label: "Reservar una visita",
        image: "philosophy.jpg"
      },
      {
        kind: "rich_text",
        eyebrow: "Nuestra historia",
        title: "Nacimos para cuidar la piel con criterio.",
        body: <<~HTML
          <p>Clínica Luminé abrió sus puertas con una idea sencilla: hacer que el cuidado de la piel sea cercano, comprensible y sostenible en el tiempo.</p>
          <p>No trabajamos con paquetes cerrados ni prometemos resultados instantáneos. Preferimos explicarte qué necesita tu piel, cuánto tiempo requiere y qué puedes hacer en casa para mantenerlo.</p>
          <blockquote>La mejor estética es la que te hace sentir bien, no la que te convierte en otra persona.</blockquote>
          <p>Nuestro equipo combina formación en estética avanzada con una atención pausada. Cada cabina es privada y cada protocolo se adapta a la persona que tenemos delante.</p>
        HTML
      },
      {
        kind: "image_text",
        eyebrow: "El equipo",
        title: "Profesionales que escuchan antes de tratar.",
        subtitle: "Diagnóstico honesto, manos cuidadosas y seguimiento real.",
        body: "<p>Nos formamos de forma continua y trabajamos con marcas que comparten nuestra prioridad: la salud de la barrera cutánea.</p>",
        cta_label: "Conoce nuestros tratamientos",
        cta_url: "/pages/tratamientos",
        image: "gallery-2.jpg"
      },
      {
        kind: "cta",
        eyebrow: "Te esperamos",
        title: "El primer paso es una conversación.",
        subtitle: "Reserva tu diagnóstico y resolvemos todas tus dudas sin compromiso.",
        cta_label: "Pedir cita"
      }
    ]
  },
  {
    title: "Contacto",
    slug: "contacto",
    nav_order: 3,
    show_in_navigation: true,
    published_at: 1.week.ago,
    body: "<p>Estamos en Calle Serrano 48, Madrid.</p>",
    sections: [
      {
        kind: "hero",
        eyebrow: "Contacto",
        title: "Estamos aquí para ayudarte.",
        subtitle: "Escríbenos, llámanos o pásate a conocernos. Te responderemos lo antes posible.",
        body: "<p>Lun–Vie 9:00–20:00 · Sáb 9:00–14:00</p>",
        cta_label: "Escribir por WhatsApp"
      },
      {
        kind: "contact",
        eyebrow: "Visítanos",
        title: "Ven a la clínica",
        subtitle: "Calle Serrano 48, 28001 Madrid. Metro Serrano (L4) y Colón (L4).",
        cta_label: "Cómo llegar"
      }
    ]
  }
]

pages.each do |attributes|
  sections = attributes.delete(:sections)
  page = Page.find_or_initialize_by(slug: attributes[:slug])
  page.assign_attributes(attributes)
  page.save!
  seed_sections(page, sections)
end

puts "Seeded #{User.count} user(s), #{Category.count} categories, #{Tag.count} tags, #{Post.count} posts, #{Page.count} pages and #{PageSection.count} page sections."
puts "Sign in with #{admin_email} / #{admin_password}"
