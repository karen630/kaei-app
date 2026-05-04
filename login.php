<?php
// =============================================
// api/login.php — Inicio de sesión
// POST: correo, contrasena
// =============================================
require_once 'config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(['ok' => false, 'msg' => 'Método no permitido'], 405);
}

$body = json_decode(file_get_contents('php://input'), true);

$correo    = trim($body['correo']    ?? '');
$contrasena = $body['contrasena']   ?? '';

if (!$correo || !$contrasena) {
    jsonResponse(['ok' => false, 'msg' => 'Completa todos los campos'], 400);
}

$db   = getDB();
// AGREGADO: Seleccionamos también el correo de la base de datos
$stmt = $db->prepare("SELECT id, nombre, correo, contrasena, edad FROM usuarios WHERE correo = ?");
$stmt->execute([$correo]);
$user = $stmt->fetch();

if (!$user || !password_verify($contrasena, $user['contrasena'])) {
    jsonResponse(['ok' => false, 'msg' => 'Correo o contraseña incorrectos'], 401);
}

session_start();
$_SESSION['usuario_id'] = $user['id'];
$_SESSION['nombre']     = $user['nombre'];
$_SESSION['edad']       = $user['edad'];

jsonResponse([
    'ok'     => true,
    'msg'    => 'Sesión iniciada',
    'usuario' => [
        'id'     => $user['id'],
        'nombre' => $user['nombre'],
        'correo' => $user['correo'], // AGREGADO: Es vital para detectar a Karencia en quiz.html
        'edad'   => $user['edad']
    ]
]);
