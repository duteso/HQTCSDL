<?php
declare(strict_types=1);
require __DIR__.'/common.php';
require __DIR__.'/checks.php';
try { runChecks(adminDB(),$config,loadPrivate($passfile)); }
catch (Throwable $e) { reportError($e); }
