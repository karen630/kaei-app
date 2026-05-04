<?php
// =============================================
// preguntas.php — MODO PRUEBA SIN FILTROS
// =============================================
require_once 'config.php';

$db = getDB();

// Obligamos a la base de datos a traer 3 preguntas, ignorando la edad y la categoría
$stmt = $db->prepare("
    SELECT id, 'General' AS categoria, pregunta,
           opcion_a, opcion_b, opcion_c, opcion_d, correcta
    FROM preguntas
    ORDER BY RAND()
    LIMIT 3
");
$stmt->execute();
$preguntas = $stmt->fetchAll();

$seguras = array_map(function($p) {
    return [
        'id'        => $p['id'],
        'categoria' => $p['categoria'],
        'pregunta'  => $p['pregunta'],
        'opciones'  => [
            'A' => $p['opcion_a'],
            'B' => $p['opcion_b'],
            'C' => $p['opcion_c'],
            'D' => $p['opcion_d'],
        ]
    ];
}, $preguntas);

jsonResponse(['ok' => true, 'preguntas' => $seguras]);
