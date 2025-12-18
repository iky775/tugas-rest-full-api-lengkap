<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS"); 
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    http_response_code(200);
    exit();
}

header("Content-Type: application/json; charset=UTF-8");


$koneksi = mysqli_connect("localhost", "root", "", "toko_db");

$method = $_SERVER['REQUEST_METHOD'];


if ($method == 'GET') {
    $query = "SELECT * FROM produk ORDER BY id DESC";
    $result = mysqli_query($koneksi, $query);
    $data = [];
    while ($row = mysqli_fetch_assoc($result)) {
        $data[] = $row;
    }
    echo json_encode($data);
}


elseif ($method == 'POST') {
    $nama = isset($_POST['nama']) ? $_POST['nama'] : '';
    $harga = isset($_POST['harga']) ? $_POST['harga'] : '';
    

    if (empty($nama) || empty($harga)) {
        $json = json_decode(file_get_contents('php://input'), true);
        $nama = $json['nama'] ?? '';
        $harga = $json['harga'] ?? '';
    }

    if (!empty($nama) && !empty($harga)) {
        mysqli_query($koneksi, "INSERT INTO produk (nama, harga) VALUES ('$nama', '$harga')");
        echo json_encode(["pesan" => "Berhasil disimpan"]);
    } else {
        echo json_encode(["pesan" => "Data tidak lengkap"]);
    }
}


elseif ($method == 'PUT') {

    $json = json_decode(file_get_contents('php://input'), true);
    
    $id = $json['id'] ?? '';
    $nama = $json['nama'] ?? '';
    $harga = $json['harga'] ?? '';

    if (!empty($id) && !empty($nama) && !empty($harga)) {
        $query = "UPDATE produk SET nama='$nama', harga='$harga' WHERE id='$id'";
        if (mysqli_query($koneksi, $query)) {
            echo json_encode(["pesan" => "Berhasil diupdate"]);
        } else {
            echo json_encode(["pesan" => "Gagal update"]);
        }
    } else {
        echo json_encode(["pesan" => "Data ID/Nama/Harga kurang"]);
    }
}


elseif ($method == 'DELETE') {

    $id = $_GET['id'] ?? '';
    
   
    if (empty($id)) {
        $json = json_decode(file_get_contents('php://input'), true);
        $id = $json['id'] ?? '';
    }

    if (!empty($id)) {
        $query = "DELETE FROM produk WHERE id='$id'";
        if (mysqli_query($koneksi, $query)) {
            echo json_encode(["pesan" => "Berhasil dihapus"]);
        } else {
            echo json_encode(["pesan" => "Gagal hapus"]);
        }
    } else {
        echo json_encode(["pesan" => "ID tidak ditemukan"]);
    }
}
?>