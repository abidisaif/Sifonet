<?php

include __DIR__ . '/../../connect.php';

getAllData("producers", "TRIM(producers_name) <> ''");

?>