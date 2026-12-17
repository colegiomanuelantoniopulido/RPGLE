import os
import textwrap
from PIL import Image, ImageDraw, ImageFont

# Crear carpeta de salida
os.makedirs("stickers_connectve", exist_ok=True)

frases = [
    # 1. Saludos y expresiones diarias (1-30)
    "¿Qué es lo que es?", "¡Activo papá!", "¿Cómo anda la vaina?", "¡Épale mi pana!",
    "¿Todo fino?", "Activo y resolviendo", "Aquí andamos, en la lucha", "¡Habla claro!",
    "¿Qué pasó menor?", "Dime a ver", "Todo chévere", "Más fino que un peluquín",
    "¡Qué molleja!", "Na' guará", "¡Vergación!", "Achantado pero feliz",
    "En la jugada", "Pila puesta", "Sin novedad en el frente", "Echándole pichón",
    "¿Qué más pues?", "Todo bajo control", "¡Arriba ese ánimo!", "De lo mejor",
    "Súper activo", "Activo 24/7", "Al tiro", "En todas",
    "Puro power", "Con toda la actitud",

    # 2. Asombro, incredulidad y drama (31-60)
    "¡No puede ser!", "¿En serio me lo dices?", "¡Qué locura!", "¡Me quedé loco!",
    "¡No me jodas!", "¡Cónchale vale!", "¡Ay chamo!", "Se prendió esta vaina",
    "¡Qué bochinche!", "Puro teatro", "No te creo ni media", "¡Qué descaro!",
    "¡Qué nivel!", "Se pasó de lanza", "¡Brutal!", "¡Qué barbaridad!",
    "¡Santo cielo!", "Me dejaste frío", "Sin palabras", "¡Qué fuerte!",
    "¡Qué intenso!", "Ni pendiente", "Qué show", "Tremendo beta",
    "¡Qué rollo!", "Se formó el peo", "No hay manera", "¡Qué exagerado!",
    "¡Qué vaina tan buena!", "¡Qué vaina tan loca!",

    # 3. Dinero, trabajo y emprendimiento (61-90)
    "Estoy limpio", "No tengo ni medio", "Esperando la quincena", "Cayó el pago",
    "A trabajar se ha dicho", "Produciendo", "En modo chamba", "Haciendo diligencias",
    "Resolviendo el día", "Puro billete", "Ahorrando para el futuro", "Sin real",
    "¡Qué caro está todo!", "Buscando el pan", "Modo empresario", "Todo por la plata",
    "Falta poco pa' cobrar", "Ya casi es viernes", "Cero estrés, puro trabajo", "A millón",
    "Full chamba", "No hay plata", "Tirando flechas", "Buscando oficio",
    "En la oficina", "Saliendo del trabajo", "Hoy se cobra", "Modo ahorro",
    "Invirtiendo", "Éxito total",

    # 4. Comida y bebida (91-120)
    "Tengo un filo", "Vamos por unas arepas", "Provoca una empanada", "Con malta bien fría",
    "¡Qué ricura!", "A comer se ha dicho", "Full barriga", "Café con leche",
    "Un cafecito pa' despertar", "Puro sabor", "Provoca una polar", "Vamos por unos perros",
    "Tequeños son vida", "Sin tequeños no hay fiesta", "Hambre nivel Dios", "Buen provecho",
    "Almorzando rico", "Un dulce por favor", "Cachapa con queso", "Pabellón criollo",
    "Hallaca en diciembre", "Pan de jamón", "Chicha bien fría", "Jugo de parchita",
    "Cocada en la playa", "Patacón maracucho", "Pastelitos andinos", "Unas frías",
    "Hora del café", "¡Qué hambre!",

    # 5. Fiesta, rumba y fin de semana (121-150)
    "Hoy se bebe", "Activa la rumba", "Viernes social", "Sábado de pana",
    "Domingo de descanso", "Enratonado", "No tomo más nunca", "Una sola y nos vamos",
    "¡Que suene la música!", "A bailar se ha dicho", "Modo fiesta", "Activos pa' la playa",
    "Fin de semana largo", "Cero dieta hoy", "La noche es joven", "Con los panas",
    "Reunión activa", "Parrilla en casa", "Sopa pa'l ratón", "Resaca nivel 100",
    "¡Salud!", "Brindemos por eso", "Activo pa'l bochinche", "De rumba",
    "Hoy no se duerme", "A gozar", "Puro disfrute", "Relajado en casa",
    "Domingo de flojera", "Listo pa' salir",

    # 6. Respuestas rápidas y chat (151-180)
    "Ya voy", "Estoy llegando", "En 5 minutos estoy ahí", "Voy en camino",
    "Avísame cuando llegues", "Déjame ver", "Ya te respondo", "Estoy ocupado",
    "Llámame", "Manda nota de voz", "No puedo hablar ahorita", "Visto",
    "No me dejes en visto", "Ok perfecto", "Dale pues", "Listo el pollo",
    "Hecho", "De una", "Cuenta con eso", "No hay problema",
    "Tranqui", "Relájate", "Paciencia", "Todo a su tiempo",
    "Ya veremos", "Puede ser", "Ni idea", "Ni pendiente",
    "Después hablamos", "Un abrazo",

    # 7. Cariño, amistad y humor (181-200)
    "Eres un crack", "Mi pana del alma", "Te quiero mucho", "Gracias mi pana",
    "Dios te bendiga", "Un millón de gracias", "Eres lo máximo", "Qué buen dato",
    "Me hiciste el día", "Jajajaja me muero", "Qué risa", "No aguanto la risa",
    "Eres un personaje", "Qué calidad", "Pura calidad", "Orgullo venezolano",
    "Lo mejor de lo mejor", "Siempre contigo", "Aquí estoy pa' lo que sea", "¡Éxitos!"
]

colores_texto = ["#FFD700", "#00E5FF", "#FF4081", "#76FF03", "#FFFFFF", "#FF9100"]

for idx, frase in enumerate(frases, start=1):
    # Lienzo transparente 512x512 (estándar stickers)
    img = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Cargar fuente (usa arial.ttf en Windows o DejaVuSans-Bold en Linux)
    try:
        font_main = ImageFont.truetype("arialbd.ttf", 54)
        font_firma = ImageFont.truetype("arialbd.ttf", 22)
    except IOError:
        font_main = ImageFont.load_default()
        font_firma = ImageFont.load_default()

    # Ajustar texto en varias líneas
    lineas = textwrap.wrap(frase.upper(), width=14)
    y_text = 210 - (len(lineas) * 32)
    color_actual = colores_texto[idx % len(colores_texto)]

    for linea in lineas:
        bbox = draw.textbbox((0, 0), linea, font=font_main)
        w = bbox[2] - bbox[0]
        x_text = (512 - w) / 2

        # Dibujar contorno negro grueso estilo sticker
        for dx in range(-4, 5):
            for dy in range(-4, 5):
                draw.text((x_text + dx, y_text + dy), linea, font=font_main, fill=(0, 0, 0, 255))

        # Texto principal
        draw.text((x_text, y_text), linea, font=font_main, fill=color_actual)
        y_text += 65

    # Dibujar etiqueta/firma de ConnectVE en la parte inferior
    firma = "ConnectVE"
    bbox_f = draw.textbbox((0, 0), firma, font=font_firma)
    wf = bbox_f[2] - bbox_f[0]
    xf = (512 - wf) / 2
    yf = 455

    # Cápsula semitransparente para la firma
    draw.rounded_rectangle([xf - 16, yf - 6, xf + wf + 16, yf + 30], radius=14, fill=(15, 23, 42, 220))
    draw.text((xf, yf), firma, font=font_firma, fill=(56, 189, 248, 255))

    # Guardar como WebP transparente
    nombre_archivo = f"stickers_connectve/sticker_{idx:03d}.webp"
    img.save(nombre_archivo, "WEBP")

print("¡200 stickers generados con éxito en la carpeta 'stickers_connectve'!")
