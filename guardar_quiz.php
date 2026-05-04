<?php
// =============================================
// guardar_quiz.php — Valida respuestas y guarda sesión
// =============================================
require_once 'config.php';

// 1. Validar que sea petición POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(['ok' => false, 'msg' => 'Método no permitido'], 405);
}

// 2. Leer los datos enviados desde JavaScript
$body       = json_decode(file_get_contents('php://input'), true);
$usuarioId  = (int)($body['usuario_id'] ?? 0);
$appNombre  = trim($body['app_nombre']  ?? '');
$respuestas = $body['respuestas']       ?? [];

// Validar que vengan las 3 respuestas
if (!$usuarioId || !$appNombre || count($respuestas) !== 3) {
    jsonResponse(['ok' => false, 'msg' => 'Datos incompletos. Debes responder las 3 preguntas.'], 400);
}

$db = getDB();

// 3. Validar que el usuario exista
$stmt = $db->prepare("SELECT id FROM usuarios WHERE id = ?");
$stmt->execute([$usuarioId]);
if (!$stmt->fetch()) {
    jsonResponse(['ok' => false, 'msg' => 'Usuario no encontrado'], 404);
}

// 4. Evaluar las respuestas (revisar contra la base de datos)
$correctas = 0;
$detalle   = [];

foreach ($respuestas as $r) {
    $preguntaId    = (int)$r['pregunta_id'];
    $respuestaDada = strtoupper(trim($r['respuesta'] ?? ''));

    $stmt = $db->prepare("SELECT correcta FROM preguntas WHERE id = ?");
    $stmt->execute([$preguntaId]);
    $fila = $stmt->fetch();

    // Si la respuesta coincide con la correcta
    $esCorrecta = ($fila && $fila['correcta'] === $respuestaDada) ? 1 : 0;
    if ($esCorrecta) {
        $correctas++;
    }

    $detalle[] = [
        'pregunta_id'    => $preguntaId,
        'respuesta_dada' => $respuestaDada,
        'es_correcta'    => $esCorrecta
    ];
}

// 5. Determinar si aprueba o reprueba (Mínimo 2 aciertos de 3)
$acceso = ($correctas >= 2) ? 1 : 0;
$minutosGanados = ($acceso === 1) ? 90 : 0;

// 6. Guardar el historial general (sesiones_quiz)
$stmt = $db->prepare("
    INSERT INTO sesiones_quiz (usuario_id, app_nombre, total_correctas, acceso_concedido, minutos_ganados)
    VALUES (?, ?, ?, ?, ?)
");
// ¡Aquí está la corrección! Mandamos las variables exactas
$stmt->execute([$usuarioId, $appNombre, $correctas, $acceso, $minutosGanados]);
$sesionId = $db->lastInsertId();

// 7. Guardar el historial de cada pregunta (respuestas_quiz)
$stmtDet = $db->prepare("
    INSERT INTO respuestas_quiz (sesion_id, pregunta_id, respuesta_dada, es_correcta)
    VALUES (?, ?, ?, ?)
");
foreach ($detalle as $d) {
    $stmtDet->execute([$sesionId, $d['pregunta_id'], $d['respuesta_dada'], $d['es_correcta']]);
}

// 8. Responder a la pantalla de Quiz con los resultados
jsonResponse([
    'ok' => true,
    'resultados' => [
        'correctas'        => $correctas,
        'acceso_concedido' => (bool)$acceso,
        'minutos_ganados'  => $minutosGanados
    ]
]);