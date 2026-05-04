<?php
// =============================================
// api/register.php — Registro de usuario
// POST: nombre, correo, contrasena, edad
// =============================================
require_once 'config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(['ok' => false, 'msg' => 'Método no permitido'], 405);
}

$body = json_decode(file_get_contents('php://input'), true);

$nombre    = trim($body['nombre']    ?? '');
$correo    = trim($body['correo']    ?? '');
$contrasena = $body['contrasena']   ?? '';
$edad      = (int)($body['edad']    ?? 0);

// Validaciones
if (!$nombre || !$correo || !$contrasena || $edad < 5 || $edad > 120) {
    jsonResponse(['ok' => false, 'msg' => 'Datos incompletos o inválidos'], 400);
}
if (!filter_var($correo, FILTER_VALIDATE_EMAIL)) {
    jsonResponse(['ok' => false, 'msg' => 'Correo no válido'], 400);
}
if (strlen($contrasena) < 6) {
    jsonResponse(['ok' => false, 'msg' => 'La contraseña debe tener mínimo 6 caracteres'], 400);
}

$db = getDB();

// ¿Ya existe el correo?
$stmt = $db->prepare("SELECT id FROM usuarios WHERE correo = ?");
$stmt->execute([$correo]);
if ($stmt->fetch()) {
    jsonResponse(['ok' => false, 'msg' => 'Este correo ya está registrado'], 409);
}

$hash = password_hash($contrasena, PASSWORD_BCRYPT);

$stmt = $db->prepare(
    "INSERT INTO usuarios (nombre, correo, contrasena, edad) VALUES (?, ?, ?, ?)"
);
$stmt->execute([$nombre, $correo, $hash, $edad]);
$userId = $db->lastInsertId();

session_start();
$_SESSION['usuario_id']  = $userId;
$_SESSION['nombre']      = $nombre;
$_SESSION['edad']        = $edad;

jsonResponse([
    'ok'     => true,
    'msg'    => 'Registro exitoso',
    'usuario' => ['id' => $userId, 'nombre' => $nombre, 'edad' => $edad]
]);
