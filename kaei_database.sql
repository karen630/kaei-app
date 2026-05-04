-- =============================================
-- KAEI APP - Script SQL
-- Base de datos para control parental
-- =============================================

CREATE DATABASE IF NOT EXISTS kaei_app
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE kaei_app;

-- =============================================
-- TABLA: usuarios
-- =============================================
CREATE TABLE IF NOT EXISTS usuarios (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    nombre      VARCHAR(100)        NOT NULL,
    correo      VARCHAR(150)        NOT NULL UNIQUE,
    contrasena  VARCHAR(255)        NOT NULL,   -- bcrypt hash
    edad        TINYINT UNSIGNED    NOT NULL,
    creado_en   DATETIME            DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =============================================
-- TABLA: categorias
-- =============================================
CREATE TABLE IF NOT EXISTS categorias (
    id      INT AUTO_INCREMENT PRIMARY KEY,
    nombre  VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

INSERT INTO categorias (nombre) VALUES
    ('Biología'),
    ('Matemáticas'),
    ('Historia'),
    ('Geografía'),
    ('Química'),
    ('Ciencias'),
    ('Lengua');

-- =============================================
-- TABLA: preguntas
-- =============================================
CREATE TABLE IF NOT EXISTS preguntas (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    categoria_id    INT             NOT NULL,
    edad_minima     TINYINT UNSIGNED NOT NULL DEFAULT 12,
    pregunta        TEXT            NOT NULL,
    opcion_a        VARCHAR(200)    NOT NULL,
    opcion_b        VARCHAR(200)    NOT NULL,
    opcion_c        VARCHAR(200)    NOT NULL,
    opcion_d        VARCHAR(200)    NOT NULL,
    correcta        CHAR(1)         NOT NULL CHECK (correcta IN ('A','B','C','D')),
    FOREIGN KEY (categoria_id) REFERENCES categorias(id)
) ENGINE=InnoDB;

INSERT INTO preguntas (categoria_id, edad_minima, pregunta, opcion_a, opcion_b, opcion_c, opcion_d, correcta) VALUES
-- Biología (id=1)
(1, 12, '¿Cuál es la unidad básica de la vida?',                     'Átomo',    'Célula',   'ADN',      'Proteína', 'B'),
(1, 13, '¿Qué orgánulo produce energía en la célula?',               'Núcleo',   'Ribosoma', 'Mitocondria','Vacuola','C'),
(1, 14, '¿Cuántos cromosomas tiene el ser humano?',                  '23',       '44',       '46',       '48',       'C'),
-- Matemáticas (id=2)
(2, 12, '¿Cuánto es 8 × 7?',                                         '48',       '56',       '64',       '72',       'B'),
(2, 13, '¿Cuál es la raíz cuadrada de 144?',                         '10',       '11',       '12',       '14',       'C'),
(2, 14, '¿Cuánto es 15²?',                                           '125',      '200',      '225',      '250',      'C'),
(2, 15, 'Si x + 5 = 12, ¿cuánto vale x?',                           '6',        '7',        '8',        '9',        'B'),
-- Historia (id=3)
(3, 12, '¿En qué año inició la Revolución Mexicana?',                '1810',     '1910',     '1920',     '1857',     'B'),
(3, 13, '¿Quién fue el primer presidente de México?',                'Juárez',   'Hidalgo',  'Guadalupe Victoria','Morelos','C'),
(3, 14, '¿En qué año terminó la Segunda Guerra Mundial?',            '1943',     '1944',     '1945',     '1946',     'C'),
(3, 15, '¿En qué año cayó el Muro de Berlín?',                       '1987',     '1988',     '1989',     '1991',     'C'),
-- Geografía (id=4)
(4, 12, '¿Cuál es la capital de México?',                            'Puebla',   'CDMX',     'Monterrey','Cancún',   'B'),
(4, 13, '¿Cuál es el río más largo del mundo?',                      'Nilo',     'Amazonas', 'Misisipi', 'Yangtsé',  'A'),
(4, 14, '¿Cuántos estados tiene México?',                            '28',       '30',       '31',       '32',       'D'),
-- Química (id=5)
(5, 14, '¿Cuál es el símbolo del Oxígeno?',                          'Ox',       'O',        'Om',       'Og',       'B'),
(5, 15, '¿Cuál es el número atómico del Carbono?',                   '4',        '6',        '8',        '12',       'B'),
(5, 16, '¿Qué gas compone la mayor parte del aire?',                 'Oxígeno',  'CO₂',      'Nitrógeno','Hidrógeno','C'),
-- Ciencias (id=6)
(6, 12, '¿A cuántos grados centígrados hierve el agua?',             '90',       '95',       '100',      '110',      'C'),
(6, 13, '¿Cuántos planetas tiene el sistema solar?',                 '7',        '8',        '9',        '10',       'B'),
-- Lengua (id=7)
(7, 12, '¿Cuál de estas palabras es un sustantivo?',                 'correr',   'rápido',   'mesa',     'felizmente','C'),
(7, 14, '¿Qué figura retórica compara sin usar "como"?',             'Símil',    'Metáfora', 'Hipérbole','Anáfora',  'B');
USE kaei_app;

-- Limpieza previa para que no haya errores
TRUNCATE TABLE respuestas_quiz;
DELETE FROM preguntas;
ALTER TABLE preguntas AUTO_INCREMENT = 1;

INSERT INTO preguntas (categoria_id, edad_minima, pregunta, opcion_a, opcion_b, opcion_c, opcion_d, correcta) VALUES
-- Biología (id=1)
(1, 5, '¿Cómo se llaman los animales que comen carne?', 'Herbívoros', 'Carnívoros', 'Omnívoros', 'Insectívoros', 'B'),
(1, 5, '¿Cuál es el animal más alto de la tierra?', 'Elefante', 'Jirafa', 'Caballo', 'León', 'B'),
(1, 13, '¿Qué órgano bombea la sangre a todo el cuerpo?', 'Cerebro', 'Pulmones', 'Corazón', 'Hígado', 'C'),
(1, 13, '¿Cómo se llama el proceso por el que las plantas fabrican alimento?', 'Respiración', 'Digestión', 'Fotosíntesis', 'Oxidación', 'C'),
(1, 14, '¿Qué parte de la célula contiene el material genético?', 'Membrana', 'Citoplasma', 'Núcleo', 'Aparato de Golgi', 'C'),
(1, 5, '¿Qué animal pone huevos?', 'Perro', 'Gato', 'Gallina', 'Conejo', 'C'),
(1, 13, '¿Cuál es el hueso más largo del cuerpo humano?', 'Húmero', 'Radio', 'Fémur', 'Tibia', 'C'),
(1, 15, '¿Cuántos corazones tiene un pulpo?', '1', '2', '3', '4', 'C'),
(1, 12, '¿Qué tipo de animal es el tiburón?', 'Mamífero', 'Pez', 'Reptil', 'Anfibio', 'B'),
(1, 5, '¿Dónde viven los peces?', 'Tierra', 'Aire', 'Agua', 'Fuego', 'C'),

-- Matemáticas (id=2)
(2, 5, '¿Cuánto es 5 + 5?', '8', '10', '12', '15', 'B'),
(2, 5, '¿Cuántos lados tiene un cuadrado?', '3', '4', '5', '6', 'B'),
(2, 13, '¿Cuánto es 12 x 12?', '124', '140', '144', '154', 'C'),
(2, 14, '¿Cuál es el valor de Pi (aproximadamente)?', '3.12', '3.14', '3.16', '3.18', 'B'),
(2, 15, '¿Cómo se llama el triángulo con 3 lados iguales?', 'Isósceles', 'Escaleno', 'Equilátero', 'Rectángulo', 'C'),
(2, 5, '¿Qué número sigue: 2, 4, 6...?', '7', '8', '9', '10', 'B'),
(2, 12, '¿Cuántos minutos tiene una hora?', '30', '50', '60', '100', 'C'),
(2, 13, '¿Cuánto es la mitad de 500?', '200', '250', '300', '150', 'B'),
(2, 14, '¿Cómo se llama el ángulo de 90 grados?', 'Agudo', 'Obtuso', 'Recto', 'Llano', 'C'),
(2, 16, '¿Cuál es el resultado de 100 / 4?', '20', '25', '40', '50', 'B'),

-- Historia (id=3)
(3, 12, '¿Quién pintó la Mona Lisa?', 'Picasso', 'Van Gogh', 'Da Vinci', 'Dalí', 'C'),
(3, 13, '¿En qué país están las pirámides de Giza?', 'México', 'Grecia', 'Egipto', 'China', 'C'),
(3, 5, '¿Quién fue Cristóbal Colón?', 'Un músico', 'Un astronauta', 'Un explorador', 'Un chef', 'C'),
(3, 14, '¿Cuál era el nombre de la capital del Imperio Azteca?', 'Cuzco', 'Tenochtitlan', 'Tulum', 'Palenque', 'B'),
(3, 15, '¿Qué civilización inventó los jeroglíficos?', 'Mayas', 'Incas', 'Egipcios', 'Romanos', 'C'),
(3, 5, '¿En qué país se inventaron los Juegos Olímpicos?', 'Francia', 'Italia', 'Grecia', 'España', 'C'),
(3, 14, '¿Quién fue el primer hombre en pisar la Luna?', 'Neil Armstrong', 'Yuri Gagarin', 'Elon Musk', 'Buzz Aldrin', 'A'),
(3, 12, '¿Qué imperio construyó el Coliseo?', 'Griego', 'Egipto', 'Romano', 'Azteca', 'C'),
(3, 15, '¿En qué año se descubrió América?', '1490', '1492', '1500', '1482', 'B'),
(3, 16, '¿Quién fue la primera mujer ganadora de un Nobel?', 'Marie Curie', 'Frida Kahlo', 'Rosa Parks', 'Ada Lovelace', 'A'),

-- Geografía (id=4)
(4, 5, '¿En qué país vives?', 'Japón', 'México', 'Francia', 'Canadá', 'B'),
(4, 13, '¿Cuál es el océano más grande del mundo?', 'Atlántico', 'Índico', 'Pacífico', 'Ártico', 'C'),
(4, 14, '¿En qué continente está Francia?', 'América', 'Asia', 'Europa', 'África', 'C'),
(4, 15, '¿Cuál es el monte más alto del mundo?', 'K2', 'Everest', 'Aconcagua', 'Kilimanjaro', 'B'),
(4, 5, '¿Cuántos continentes hay?', '3', '5', '7', '10', 'B'),
(4, 12, '¿Qué país tiene forma de bota?', 'Chile', 'Italia', 'Portugal', 'Grecia', 'B'),
(4, 13, '¿Cuál es el país más grande del mundo?', 'China', 'EE.UU.', 'Rusia', 'Brasil', 'C'),
(4, 14, '¿Cuál es el desierto más caluroso?', 'Gobi', 'Sahara', 'Atacama', 'Sonora', 'B'),
(4, 5, '¿Cuál es la capital de España?', 'Barcelona', 'Sevilla', 'Madrid', 'Valencia', 'C'),
(4, 16, '¿Qué país tiene más población?', 'Rusia', 'Canadá', 'India', 'México', 'C'),

-- Química (id=5)
(5, 14, '¿Qué es el H2O?', 'Aire', 'Sal', 'Agua', 'Azúcar', 'C'),
(5, 15, '¿Cuál es el símbolo químico del Oro?', 'Or', 'Au', 'Ag', 'Fe', 'B'),
(5, 16, '¿Cuál es el elemento más ligero?', 'Oxígeno', 'Helio', 'Hidrógeno', 'Carbono', 'C'),
(5, 14, '¿Qué gas usamos para que los globos floten?', 'Oxígeno', 'CO2', 'Helio', 'Nitrógeno', 'C'),
(5, 15, '¿Cuál es el símbolo de la Plata?', 'Pt', 'Pl', 'Ag', 'Au', 'C'),
(5, 16, '¿Cómo se llama la tabla que organiza los elementos?', 'Tabla Real', 'Tabla Periódica', 'Tabla Química', 'Tabla de Oro', 'B'),
(5, 14, '¿Qué gas respiramos principalmente?', 'Nitrógeno', 'Oxígeno', 'Hidrógeno', 'Argón', 'B'),
(5, 15, '¿Cuál es el símbolo del Hierro?', 'H', 'He', 'Fe', 'Ir', 'C'),
(5, 13, '¿Cuál es el estado del agua cuando es hielo?', 'Líquido', 'Gaseoso', 'Sólido', 'Plasma', 'C'),
(5, 16, '¿Qué carga tiene un protón?', 'Negativa', 'Neutra', 'Positiva', 'Ninguna', 'C'),

-- Ciencias (id=6)
(6, 5, '¿Cuál es la estrella más grande cerca de nosotros?', 'Luna', 'Sol', 'Marte', 'Júpiter', 'B'),
(6, 5, '¿Qué planeta tiene anillos?', 'Venus', 'Tierra', 'Saturno', 'Plutón', 'C'),
(6, 12, '¿Qué fuerza nos mantiene en el suelo?', 'Magnetismo', 'Fricción', 'Gravedad', 'Inercia', 'C'),
(6, 13, '¿Cuál es el planeta rojo?', 'Venus', 'Marte', 'Mercurio', 'Neptuno', 'B'),
(6, 14, '¿A qué velocidad viaja la luz?', '1000 km/h', '300,000 km/s', '50,000 km/s', '340 m/s', 'B'),
(6, 5, '¿Cuál es el planeta más grande?', 'Tierra', 'Urano', 'Júpiter', 'Saturno', 'C'),
(6, 12, '¿Qué gas expulsamos al respirar?', 'Oxígeno', 'Dióxido de Carbono', 'Helio', 'Nitrógeno', 'B'),
(6, 13, '¿Cuántos días tarda la Tierra en dar la vuelta al Sol?', '30', '100', '365', '24', 'C'),
(6, 5, '¿Qué satélite natural tiene la Tierra?', 'Sol', 'Luna', 'Estrella', 'Nube', 'B'),
(6, 14, '¿Quién propuso la ley de gravitación?', 'Einstein', 'Newton', 'Galileo', 'Darwin', 'B'),

-- Lengua (id=7)
(7, 5, '¿Cuál es una vocal?', 'B', 'A', 'M', 'P', 'B'),
(7, 5, '¿Cómo se dice "Hello" en español?', 'Adiós', 'Gracias', 'Hola', 'Por favor', 'C'),
(7, 12, '¿Cuál es el antónimo de "Rápido"?', 'Veloz', 'Correr', 'Lento', 'Fuerte', 'C'),
(7, 13, '¿Cuál de estas es una palabra aguda?', 'Árbol', 'Mesa', 'Camión', 'Silla', 'C'),
(7, 14, '¿Quién escribió Romeo y Julieta?', 'Cervantes', 'Shakespeare', 'Dante', 'Poe', 'B'),
(7, 5, '¿Cuál es el plural de "Pez"?', 'Pezs', 'Pezes', 'Peces', 'Pescados', 'C'),
(7, 12, '¿Qué tipo de palabra es "Saltar"?', 'Sustantivo', 'Adjetivo', 'Verbo', 'Adverbio', 'C'),
(7, 13, '¿Cuál es la letra inicial de "Zapato"?', 'S', 'C', 'Z', 'X', 'C'),
(7, 15, '¿Cómo se llama la parte que indica el nombre en una oración?', 'Verbo', 'Sujeto', 'Predicado', 'Adjetivo', 'B'),
(7, 14, '¿Cuál es una palabra esdrújula?', 'Cantar', 'Teléfono', 'Papel', 'Amor', 'B'),

-- Más variadas para completar el volumen
(1, 12, '¿Cuántas patas tiene una araña?', '4', '6', '8', '10', 'C'),
(2, 5, '¿Cuánto es 20 - 5?', '10', '15', '18', '25', 'B'),
(3, 13, '¿Qué ciudad fue famosa por su caballo de madera?', 'Roma', 'Esparta', 'Troya', 'Atenas', 'C'),
(4, 12, '¿Cuál es la capital de Italia?', 'Venecia', 'Milán', 'Roma', 'Florencia', 'C'),
(6, 5, '¿De qué color es la clorofila?', 'Rojo', 'Azul', 'Verde', 'Amarillo', 'C'),
(7, 12, '¿Qué signo se usa para preguntar?', '¡ !', '? ?', '¿ ?', '. .', 'C'),
(2, 13, '¿Cuál es el doble de 15?', '20', '25', '30', '45', 'C'),
(1, 5, '¿Qué animal es Simba?', 'Tigre', 'León', 'Gato', 'Lobo', 'B'),
(4, 14, '¿Qué país tiene más volcanes?', 'Indonesia', 'Islandia', 'Japón', 'México', 'A'),
(6, 12, '¿Cuántos huesos tiene el cuerpo adulto?', '150', '200', '206', '300', 'C');

-- =============================================
-- TABLA: sesiones_quiz
-- Registra cada intento del usuario
-- =============================================
CREATE TABLE IF NOT EXISTS sesiones_quiz (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id      INT             NOT NULL,
    app_nombre      VARCHAR(80)     NOT NULL,
    total_correctas TINYINT         NOT NULL DEFAULT 0,
    acceso_concedido TINYINT(1)     NOT NULL DEFAULT 0,
    minutos_ganados  SMALLINT       NOT NULL DEFAULT 0,
    jugado_en       DATETIME        DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
) ENGINE=InnoDB;

-- =============================================
-- TABLA: respuestas_quiz
-- Detalle pregunta a pregunta
-- =============================================
CREATE TABLE IF NOT EXISTS respuestas_quiz (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    sesion_id       INT             NOT NULL,
    pregunta_id     INT             NOT NULL,
    respuesta_dada  CHAR(1),
    es_correcta     TINYINT(1)      NOT NULL DEFAULT 0,
    FOREIGN KEY (sesion_id)   REFERENCES sesiones_quiz(id),
    FOREIGN KEY (pregunta_id) REFERENCES preguntas(id)
) ENGINE=InnoDB;

-- =============================================
-- USUARIO DE EJEMPLO (contraseña: kaei1234)
-- Hash bcrypt generado con password_hash()
-- =============================================
INSERT INTO usuarios (nombre, correo, contrasena, edad) VALUES
    ('karen', 'karen@16', '12345k', 18);
