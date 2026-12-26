<?php
$pdo = new PDO('mysql:host=localhost;dbname=company_sw;charset=utf8mb4', 'root', '');
$stmt = $pdo->query('SELECT * FROM user_software_view LIMIT 50');
$rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
?>
<!doctype html>
<html lang="uk">
<head>
  <meta charset="utf-8">
  <title>Облік ПЗ у фірмі</title>
</head>
<body>
  <h1>Облік роботи з різним ПЗ у фірмі</h1>
  <table border="1" cellpadding="6">
    <tr>
      <th>Користувач</th>
      <th>Програма</th>
      <th>ОС</th>
    </tr>
    <?php foreach ($rows as $row): ?>
      <tr>
        <td><?= htmlspecialchars($row['PIB'] ?? '') ?></td>
        <td><?= htmlspecialchars($row['NazvaProgramy'] ?? '') ?></td>
        <td><?= htmlspecialchars($row['nazvaOS'] ?? '') ?></td>
      </tr>
    <?php endforeach; ?>
  </table>
</body>
</html>
