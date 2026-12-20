<?php
// ثابت الحجم
if (!defined('MB')) {
    define("MB", 1048576);
}

/* =======================================================
   FILTER REQUEST
======================================================= */
if (!function_exists('filterRequest')) {
    function filterRequest($key)
    {
        if (isset($_POST[$key])) return trim(htmlspecialchars($_POST[$key]));
        if (isset($_GET[$key]))  return trim(htmlspecialchars($_GET[$key]));
        return "";
    }
}

/* =======================================================
   JSON SUCCESS / FAILURE  (مهم جداً لعدم ظهور undefined)
======================================================= */
if (!function_exists('printSuccess')) {
    function printSuccess($message, $extra = [])
    {
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode(array_merge([
            "status"  => "success",
            "message" => $message
        ], $extra));
        exit;
    }
}

if (!function_exists('printFailure')) {
    function printFailure($message, $extra = [])
    {
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode(array_merge([
            "status"  => "fail",
            "message" => $message
        ], $extra));
        exit;
    }
}

/* =======================================================
   INSERT DATA
======================================================= */
if (!function_exists('insertData')) {
    function insertData($table, $data, $json = true)
    {
        global $con;

        $fields = implode(",", array_keys($data));
        $placeholders = ":" . implode(",:", array_keys($data));

        $sql = "INSERT INTO $table ($fields) VALUES ($placeholders)";
        $stmt = $con->prepare($sql);

        try {
            foreach ($data as $key => $value) {
                $stmt->bindValue(":$key", $value);
            }

            $stmt->execute();
            $count = $stmt->rowCount();

            if ($json) {
                echo json_encode([
                    "status" => $count > 0 ? "success" : "fail"
                ]);
            }

            return $count;

        } catch (PDOException $e) {

            if ($json)
                printFailure("DB_ERROR: " . $e->getMessage());

            return 0;
        }
    }
}

/* =======================================================
   UPDATE DATA
======================================================= */
if (!function_exists('updateData')) {
    function updateData($table, $data, $where, $json = true)
    {
        global $con;

        $set = [];
        $vals = [];

        foreach ($data as $k => $v) {
            $set[]  = "`$k`=?";
            $vals[] = $v;
        }

        $sql = "UPDATE $table SET ".implode(",", $set)." WHERE $where";
        $stmt = $con->prepare($sql);
        $stmt->execute($vals);

        $count = $stmt->rowCount();

        if ($json) {
            echo json_encode([
                "status" => $count > 0 ? "success" : "fail"
            ]);
        }

        return $count;
    }
}

/* =======================================================
   SEND EMAIL (PHPMailer)
======================================================= */
if (!function_exists('sendEmail')) {
    function sendEmail($to, $subject, $body)
    {
        $SMTP_USER = 'association.joudhour@gmail.com';
        $SMTP_PASS = getenv('SIFONET_SMTP_PASS') ?: '';
        $base = __DIR__ . '/phpmailer/src/';

        if (!file_exists($base . 'PHPMailer.php')) {
            return "PHPMailer missing";
        }

        require_once $base . 'Exception.php';
        require_once $base . 'PHPMailer.php';
        require_once $base . 'SMTP.php';

        $mail = new PHPMailer\PHPMailer\PHPMailer(true);

        try {
            $mail->isSMTP();
            $mail->Host       = 'smtp.gmail.com';
            $mail->SMTPAuth   = true;
            $mail->Username   = $SMTP_USER;
            $mail->Password   = $SMTP_PASS;
            $mail->SMTPSecure = 'tls';
            $mail->Port       = 587;

            $mail->setFrom($SMTP_USER, 'Sifonet');
            $mail->addAddress($to);

            $mail->isHTML(true);
            $mail->Subject = $subject;
            $mail->Body    = $body;

            $mail->send();
            return true;

        } catch (Exception $e) {
            return "MAIL_ERROR: ".$mail->ErrorInfo;
        }
    }
}

/* =======================================================
   VERIFY CODE GENERATOR
======================================================= */
if (!function_exists('generateVerifyCode')) {
    function generateVerifyCode($length = 5)
    {
        if ($length < 1) $length = 5;
        return str_pad(rand(0, pow(10, $length)-1), $length, "0", STR_PAD_LEFT);
    }
}

/* =======================================================
   GET ALL DATA
======================================================= */
if (!function_exists('getAllData')) {

    function getAllData($table, $where = null, $values = null, $json = true)
    {
        global $con;

        if ($where == null) {
            $stmt = $con->prepare("SELECT * FROM $table");
            $stmt->execute();
        } else {
            $stmt = $con->prepare("SELECT * FROM $table WHERE $where");
            $stmt->execute($values);
        }

        $data  = $stmt->fetchAll(PDO::FETCH_ASSOC);
        $count = $stmt->rowCount();

        // ✅ في حالة الإخراج المباشر JSON
        if ($json == true) {
            echo json_encode([
                "status" => $count > 0 ? "success" : "fail",
                "data"   => $count > 0 ? $data : []
            ], JSON_UNESCAPED_UNICODE);

            return $count;
        }

        // ✅ في حالة الاسترجاع فقط (كما في home.php)
        return $count > 0 ? $data : [];
    }

}

/* =======================================================
   DELETE DATA
======================================================= */
if (!function_exists('deleteData')) {
    function deleteData($table, $where, $params = [], $json = true)
    {
        global $con;

        try {
            $sql  = "DELETE FROM $table WHERE $where";
            $stmt = $con->prepare($sql);
            $stmt->execute($params);

            $count = $stmt->rowCount();

            if ($json) {
                echo json_encode([
                    "status" => $count > 0 ? "success" : "fail"
                ]);
            }

            return $count;

        } catch (PDOException $e) {

            if ($json) {
                echo json_encode([
                    "status"  => "fail",
                    "message" => "DB_ERROR: " . $e->getMessage()
                ]);
            }

            return 0;
        }
    }
}

/* =======================================================
   GET ONE DATA (SAFE & FLEXIBLE)
======================================================= */
if (!function_exists('getOneData')) {

    function getOneData($table, $where, $values = [], $json = true)
    {
        global $con;

        try {
            $stmt = $con->prepare("SELECT * FROM $table WHERE $where LIMIT 1");
            $stmt->execute($values);

            $data  = $stmt->fetch(PDO::FETCH_ASSOC);
            $count = $stmt->rowCount();

            if ($json) {
                if ($count > 0) {
                    echo json_encode([
                        "status" => "success",
                        "data"   => $data
                    ], JSON_UNESCAPED_UNICODE);
                } else {
                    echo json_encode([
                        "status" => "fail"
                    ]);
                }
            }

            return [
                "count" => $count,
                "data"  => $data
            ];

        } catch (PDOException $e) {

            if ($json) {
                printFailure("DB_ERROR", [
                    "error" => $e->getMessage()
                ]);
            }

            return [
                "count" => 0,
                "data"  => null
            ];
        }
    }
}

/* =======================================================
   SEND FCM NOTIFICATION
======================================================= */
if (!function_exists('sendGCM')) {

function sendGCM($title, $message, $topic, $pageid = null, $pagename = null)
{

    $url = "https://fcm.googleapis.com/v1/projects/sifonet-fd36f/messages:send";

    $fields = [
        "to" => "/topics/" . $topic,
        "priority" => "high",
        "content_available" => true,

        "notification" => [
            "title" => $title,
            "body"  => $message,
            "click_action" => "FLUTTER_NOTIFICATION_CLICK",
            "sound" => "default"
        ],

        "data" => [
            "pageid"   => $pageid,
            "pagename" => $pagename
        ]
    ];

    $headers = [
        "Authorization: key=YOUR_SERVER_KEY",
        "Content-Type: application/json"
    ];

    $ch = curl_init();

    curl_setopt($ch, CURLOPT_URL, $url);
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($fields));

    $result = curl_exec($ch);

    if ($result === FALSE) {
        return curl_error($ch);
    }

    curl_close($ch);

    return $result;
}

}

/* =======================================================
   INSERT NOTIFICATION (SAVE IN DB)
======================================================= */
if (!function_exists('insertNotify')) {

    function insertNotify($title, $body, $userid)
    {
        global $con;

        $stmt = $con->prepare("INSERT INTO notification
        (notification_title,`notification_body`,`notification_userid`,notification_datetime)
        VALUES (?,?,?,?)");

        $stmt->execute(array($title,$body,$userid,date("Y-m-d H:i:s")));

        return $stmt->rowCount();
    }
}

/* =======================================================
   IMAGE UPLOAD
======================================================= */
if (!function_exists('imageUpload')) {

function imageUpload($dir, $imageRequest)
{
    global $msgError;

    if(isset($_FILES[$imageRequest]) && $_FILES[$imageRequest]['error'] == 0){

        $imagename = time() . rand(1000,10000) . "_" . basename($_FILES[$imageRequest]['name']);
        $imagetmp  = $_FILES[$imageRequest]['tmp_name'];
        $imagesize = $_FILES[$imageRequest]['size'];

        $allowExt = ["jpg","jpeg","png","gif","svg","pdf","mp3"];

        $ext = strtolower(pathinfo($imagename, PATHINFO_EXTENSION));

        if(!in_array($ext,$allowExt)){
            $msgError = "EXT";
        }

        if($imagesize > 2 * MB){
            $msgError = "SIZE";
        }

        if(empty($msgError)){

            if(!is_dir($dir)){
                mkdir($dir,0777,true);
            }

            move_uploaded_file($imagetmp , $dir . "/" . $imagename);

            return $imagename;

        }else{

            return "fail";

        }

    }else{

        return "empty";

    }
}

}

/* =======================================================
   DELETE FILE
======================================================= */
if (!function_exists('deleteFile')) {

function deleteFile($dir , $imagename)
{
    if (file_exists($dir . "/" . $imagename)) {
        unlink($dir . "/" . $imagename);
    }
}

}


?>
