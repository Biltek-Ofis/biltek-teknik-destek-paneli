<?php

require FCPATH . 'composer/google-api/vendor/autoload.php';
use Kedniko\FCM\FCM;
class Kullanicilar_Model extends CI_Model
{
    public function __construct()
    {
        parent::__construct();
    }
    public function girisUyari($konum = "", $hata = "")
    {
        echo '<script>
        var r = confirm("' . ($hata == "" ? "Bu işlemi gerçekleştirmek için gerekli yetkiniz bulunmuyor!" : $hata) . '");
        if (r == true) {
            window.location.replace("' . base_url($konum) . '");
        }else{
            window.location.replace("' . base_url($konum) . '");
        }</script>';
    }
    public function kullanicilarTabloAdi()
    {
        return DB_ON_EK_STR . "kullanicilar";
    }
    public function kullaniciAuthTabloAdi()
    {
        return DB_ON_EK_STR . "kullanici_auth";
    }
    public function kullaniciBildirimleriTabloAdi()
    {
        return DB_ON_EK_STR . "kullanici_bildirimleri";
    }

    public function kullaniciQRTabloAdi()
    {
        return DB_ON_EK_STR . "kullanici_qr";
    }
    public function kullaniciKodTabloAdi()
    {
        return DB_ON_EK_STR . "kullanici_kodlar";
    }
    public function kullaniciTablosu($id = "", $kullanici_adi = "", $ad_soyad = "", $sifre = "", $yonetici = 0, $teknikservis = 0, $urunduzenleme = 0, $sifreler = 0, $musteri = 0, $tema = "oto")
    {
        return array(
            "id" => $id,
            "kullanici_adi" => $kullanici_adi,
            "ad_soyad" => $ad_soyad,
            "sifre" => $sifre,
            "yonetici" => $yonetici,
            "teknikservis" => $teknikservis,
            "urunduzenleme" => $urunduzenleme,
            "sifreler" => $sifreler,
            "musteri" => $musteri,
            "tema" => $tema,
        );
    }

    public function kullaniciBilgileri()
    {
        if ($this->Giris_Model->kullaniciTanimi()) {
            $kullaniciTablo = $this->db->reset_query()->where("id", $_SESSION["KULLANICI_ID"])->get($this->kullanicilarTabloAdi());
            if ($kullaniciTablo->num_rows() > 0) {
                $kullanici = $kullaniciTablo->result()[0];
                return $this->kullaniciTablosu($kullanici->id, $kullanici->kullanici_adi, $kullanici->ad_soyad, $kullanici->sifre, $kullanici->yonetici, $kullanici->teknikservis, $kullanici->urunduzenleme, $kullanici->sifreler, $kullanici->musteri, $kullanici->tema);
            } else {
                return $this->kullaniciTablosu();
            }
        } else {
            return $this->kullaniciTablosu();
        }
    }
    public function yonetici()
    {
        return $this->kullaniciBilgileri()["yonetici"] == 1;
    }
    public function kullaniciGetir($id = "")
    {
        return $this->db->reset_query()->where(array("id" => $id))->get($this->kullanicilarTabloAdi())->result();
    }
    public function kullaniciGetirAuth($auth = "")
    {
        if (strlen(trim($auth)) == 0) {
            return array();
        }
        $at = $this->db->reset_query()->where(array("auth" => $auth))->get($this->kullaniciAuthTabloAdi());
        if ($at->num_rows() > 0) {
            $authBilgileri = $at->result()[0];
            return $this->kullaniciGetir($authBilgileri->kullanici_id);
        }
        return array();
    }
    public function kullaniciKontrol()
    {
        $auth = $this->input->post("authM");
        if (!isset($auth)) {
            return null;
        }
        if (strlen(trim($auth)) == 0) {
            return null;
        }
        $kullanici = $this->kullaniciGetirAuth($auth);
        if (count($kullanici) > 0) {
            return $kullanici[0];
        } else {
            return null;
        }
    }
    public function kullanicilar($where = array(), $arama = "")
    {
        $kullanici_adi_var = False;
        foreach ($where as $key => $value) {
            if (substr($key, 0, 13) == "kullanici_adi") {
                $kullanici_adi_var = True;
            }
        }
        $query = $this->db->reset_query();
        if(strlen($arama) > 0){
            if($kullanici_adi_var){
                unset($where["kullanici_adi"]);
            }
            $query = $query->group_start();
            $query = $query->like("kullanici_adi", $arama);
            $query = $query->or_like("ad_soyad", $arama);
            $query = $query->group_end();
        }
        $query = $query->where($where);
        return $query->get($this->kullanicilarTabloAdi())->result();
    }
    public function teknikServis($where = array()){
        $where["teknikservis"] = "1";

        return $this->kullanicilar($where);
    }
    public function tekKullanici($id)
    {
        $sonuc = $this->db->reset_query()->where(array("id" => $id))->get($this->kullanicilarTabloAdi());
        if ($sonuc->num_rows() > 0) {
            return $sonuc->result()[0];
        } else {
            return null;
        }
    }
    public function tekKullanici_array($id)
    {
        $sonuc = $this->db->reset_query()->where(array("id" => $id))->get($this->kullanicilarTabloAdi());
        if ($sonuc->num_rows() > 0) {
            return $sonuc->result_array()[0];
        } else {
            return null;
        }
    }
    public function tekKullaniciIsım($isim)
    {
        $sonuc = $this->db->reset_query()->where(array("ad_soyad" => $isim))->get($this->kullanicilarTabloAdi());
        if ($sonuc->num_rows() > 0) {
            return $sonuc->result()[0];
        } else {
            return null;
        }
    }
    public function tekKullaniciAdi($kullaniciAdi)
    {
        $sonuc = $this->db->reset_query()->where(array("kullanici_adi" => $kullaniciAdi))->get($this->kullanicilarTabloAdi());
        if ($sonuc->num_rows() > 0) {
            return $sonuc->result()[0];
        } else {
            return null;
        }
    }

    public $format = "Y-m-d H:i:s";
    public $bitisZamani = (7 * 24 * 60 * 60);
    public function ekle($veri)
    {
        return $this->db->reset_query()->insert($this->kullanicilarTabloAdi(), $veri);
    }
    public function duzenle($id, $veri)
    {
        return $this->db->reset_query()->where("id", $id)->update($this->kullanicilarTabloAdi(), $veri);
    }

    public function guncelle($id)
    {
        $veri = $this->kullaniciPost(false);
        $kullanici = $this->kullaniciGetir($id);
        if (count($kullanici) > 0) {
            $kullanici = $kullanici[0];
            if (strlen($veri["kullanici_adi"]) >= 3) {
                if ($this->kullaniciAdiKontrol($veri["kullanici_adi"]) || $veri["kullanici_adi"] == $this->input->post("kullanici_adi_orj")) {
                    $eski_sifre = $this->input->post("eski_sifre");
                    if ($this->Islemler_Model->sifreKontrol($eski_sifre, $kullanici->sifre)) {
                        $eski_sifre = $this->Islemler_Model->sifrele($eski_sifre);
                        $yeni_sifre = $this->input->post("yeni_sifre");
                        $yeni_sifre_tekrar = $this->input->post("yeni_sifre_tekrar");
                        if (!isset($yeni_sifre) || (isset($yeni_sifre) && strlen($yeni_sifre) == 0)) {
                            unset($veri["sifre"]);
                        } else if (isset($yeni_sifre) && strlen($yeni_sifre) > 0) {
                            if (strlen($yeni_sifre) >= 6) {
                                if ($yeni_sifre == $yeni_sifre_tekrar) {
                                    $veri["sifre"] = $this->Islemler_Model->sifrele($yeni_sifre);
                                } else {
                                    return "Yeni şifre ve tekrarı eşleşmiyor.";
                                }
                            } else {
                                return "Şifreniz en az 6 karakter olmalıdır.";
                            }
                        }
                        $duzenle = $this->duzenle($kullanici->id, $veri);
                        if ($duzenle) {
                            return null;
                        } else {
                            return "Bilgileriniz güncellenemedi lütfen daha sonra tekrar deneyin";
                        }
                    } else {
                        return "Eski şifreniz uyuşmuyor lütfen tekrar deneyin.";
                    }
                } else {
                    return "Bu kullanıcı adı zaten mevcut.";
                }
            } else {
                return "Kullanıcı adınız en az 3 karakter olmalıdır.";
            }
        } else {
            return "Kullanıcı bulunamadı.";
        }
    }
    public function sil($id)
    {
        return $this->db->reset_query()->where("id", $id)->delete($this->kullanicilarTabloAdi());
    }
    public function authOlustur($kullaniciBilgileri, $auth, $cihazID)
    {

        ///2024-12-22 10:46:21.00000
        $bitis = time() + $this->bitisZamani;
        $veri = array(
            "kullanici_id" => $kullaniciBilgileri->id,
            "auth" => $auth,
            "bitis" => date($this->format, $bitis),
            "cihazID" => $cihazID,
        );
        if (isset($fcmToken)) {
            $this->fcmTokenSifirla($fcmToken);
            $veri["fcmToken"] = $fcmToken;
        }
        $this->authEkle($veri);
    }
    public function authEkle($veri)
    {
        $query = $this->db->reset_query()->where(array("cihazID" => $veri["cihazID"]))->get($this->kullaniciAuthTabloAdi());
        if ($query->num_rows() > 0) {
            return $this->db->reset_query()->where("cihazID", $veri["cihazID"])->update($this->kullaniciAuthTabloAdi(), $veri);
        } else {
            return $this->db->reset_query()->insert($this->kullaniciAuthTabloAdi(), $veri);
        }
    }
    public function authSil($auth)
    {
        return $this->db->reset_query()->where("auth", $auth)->delete($this->kullaniciAuthTabloAdi());
    }
    public function authDuzenle($auth, $veri)
    {
        return $this->db->reset_query()->where("auth", $auth)->update($this->kullaniciAuthTabloAdi(), $veri);
    }
    public function gecerliAuth($auth)
    {
        $query = $this->db->reset_query()->where("auth", $auth)->get($this->kullaniciAuthTabloAdi());
        if ($query->num_rows() > 0) {
            $sonuc = $query->result()[0];
            if ($this->gecerliAuthTarih($sonuc->bitis)) {
                return TRUE;
            }
        }
        return FALSE;
    }
    public function gecerliAuthTarih($bitis)
    {
        $bitis = DateTime::createFromFormat($this->format, $bitis)->getTimestamp();
        $guncel = time();
        return $guncel < $bitis;
    }

    public function fcmTokenSifirla($fcmToken)
    {
        return $this->db->reset_query()->where("fcmToken", $fcmToken)->update($this->kullaniciAuthTabloAdi(), array("fcmToken" => ""));
    }
    public function bildirimGonder($ids, $baslik = "", $icerik = "", $tip = "standart", $bildirimID = "0")
    {
        if ($this->firebaseAyarlandi()) {
            $tokens = array();
            if (is_array($ids)) {
                foreach ($ids as $id) {
                    $token = $this->getFCMTokens($id);
                    if ($token != null) {
                        $tokens = array_merge($tokens, $token);
                    }
                }
            } else {
                $token = $this->getFCMTokens($ids);
                if ($token != null) {
                    $tokens = array_merge($tokens, $token);
                }
            }
            if (empty($tokens)) {
                return;
            }
            $tokens = array_unique($tokens, SORT_REGULAR);
            $authKeyContent = json_decode(file_get_contents(FCPATH . "assets/biltek-teknik-servis-firebase-adminsdk-blxjr-56f5e63332.json"), true);
            $bearerToken = FCM::getBearerToken($authKeyContent);
            $chunks = array_chunk($tokens, 500);
            foreach ($chunks as $chunk) {
                $data = [
                    'title' => $baslik,
                    'body' => $icerik,
                    'tip' => $tip,
                    'id' => $bildirimID,
                ];
                try {
                    FCM::sendParallel($bearerToken, FIREBASE_CONFIG["projectId"], $chunk, $data);
                } catch (Exception $e) {

                }
            }
        }
    }
    public function getFCMTokens($id)
    {
        $query = $this->db->reset_query();
        $query = $query->where(array("kullanici_id" => $id, "fcmToken !=" => ""));
        $query = $query->where("fcmToken IS NOT NULL");
        $query = $query->where("bitis >= DATE_SUB(NOW(), INTERVAL 1 MONTH)");
        $query = $query->get($this->kullaniciAuthTabloAdi());
        if ($query->num_rows() > 0) {
            $tokens = array_values(array_filter(
                array_column($query->result_array(), "fcmToken"),
                fn($t) => strlen($t) > 0
            ));
            if (empty($tokens)) {
                return null;
            }
            return $tokens;
        } else {
            return null;
        }
    }
    public function bildirimGonderCihaz($id, $cihaz_id)
    {
        $bildirimler = $this->bildirimleriGetirKullaniciTur($id, "cihaz");

        $cihaz = $this->Cihazlar_Model->cihazBul($cihaz_id);
        if ($cihaz->num_rows() > 0) {
            $cihaz = $cihaz->result()[0];
            $baslik = 'Yeni cihaz girişi yapıldı.';
            $mesaj = $cihaz->musteri_adi . " - " . $cihaz->cihaz . "" . (strlen($cihaz->cihaz_modeli) > 0 ? " " . $cihaz->cihaz_modeli : "") . " - " . $cihaz->ariza_aciklamasi;
            if (count($bildirimler) > 0) {
                $bildirim = $bildirimler[0];
                if (strval($bildirim->durum) == "1") {
                    $this->bildirimGonder($id, $baslik, $mesaj, "cihaz", $cihaz->servis_no);
                }
            } else {
                $this->bildirimGonder($id, $baslik, $mesaj, "cihaz", $cihaz->servis_no);
            }
        }
    }
    public function bildirimGonderCagri($tur_id, $cagri_id, $tip = "")
    {
        if (strlen($tip) == 0) {
            return;
        }
        $bildirimler = $this->bildirimleriGetirTur("cagri-" . $tur_id);
        $cagri = $this->Cihazlar_Model->cagriKaydiGetir($cagri_id);
        if ($cagri != null) {
            foreach ($bildirimler as $bildirim) {
                if (strval($bildirim->durum) == "1") {
                    $baslik = 'Yeni Çağrı Kaydı';
                    $mesaj = "";

                    $cihaz = $this->Cihazlar_Model->cagriCihazi($cagri->id);
                    if ($cihaz != null) {
                        $mesaj .= $cihaz->servis_no . " - ";
                    }
                    $mesaj .= $cagri->bolge . " " . $cagri->birim . " - " . $cagri->cihaz . "" . (strlen($cagri->cihaz_modeli) > 0 ? " " . $cagri->cihaz_modeli : "") . " - " . $cagri->ariza_aciklamasi;
                    if ($tip == "fiyatonay") {
                        $baslik = 'Çağrı Kaydı Fiyatı Onaylandı';
                    } else if ($tip == 'fiyatret') {
                        $baslik = 'Çağrı Kaydı Fiyatı Reddedildi';
                    }
                    $this->bildirimGonder($bildirim->kullanici_id, $baslik, $mesaj, "cagri", $cagri->id);
                }
            }
        }
    }
    public function bildirimGonderMusteriCagriServis($id, $cagri_id, $tur, $baslik = "Yeni çağrı kaydı eklendi")
    {
        $bildirimler = $this->bildirimleriGetirKullaniciTur($id, $tur);

        $cagri = $this->Cihazlar_Model->cagriKaydiGetir($cagri_id);
        if ($cagri != null) {
            $mesaj = $cagri->bolge . " " . $cagri->birim . " - " . $cagri->cihaz . (strlen($cagri->cihaz_modeli) > 0 ? " " . $cagri->cihaz_modeli : "") . " - " . $cagri->ariza_aciklamasi;
            if (count($bildirimler) > 0) {
                $bildirim = $bildirimler[0];
                if (strval($bildirim->durum) == "1") {
                    $this->bildirimGonder($id, $baslik, $mesaj, $tur, $cagri->id);
                }
            } else {
                $this->bildirimGonder($id, $baslik, $mesaj, $tur, $cagri->id);
            }
        }
    }
    public function bildirimGonderMusteriServis($id, $cagri_id)
    {
        $bildirimler = $this->bildirimleriGetirKullaniciTur($id, "cagri_kaydi_musteri");

        $cagri = $this->Cihazlar_Model->cagriKaydiGetir($cagri_id);
        if ($cagri != null) {
            $baslik = 'Yeni çağrı kaydı eklend.';
            $mesaj = $cagri->bolge . " " . $cagri->birim . " - " . $cagri->cihaz . (strlen($cagri->cihaz_modeli) > 0 ? " " . $cagri->cihaz_modeli : "") . " - " . $cagri->ariza_aciklamasi;
            if (count($bildirimler) > 0) {
                $bildirim = $bildirimler[0];
                if (strval($bildirim->durum) == "1") {
                    $this->bildirimGonder($id, $baslik, $mesaj, "cagri_kaydi_musteri", $cagri->id);
                }
            } else {
                $this->bildirimGonder($id, $baslik, $mesaj, "cagri_kaydi_musteri", $cagri->id);
            }
        }
    }
    public function girisDurumuAuth($auth)
    {
        $query = $this->db->reset_query()->where(array("auth" => $auth))->get($this->kullaniciAuthTabloAdi());
        if ($query->num_rows() > 0) {
            $sonuc = $query->result()[0];
            if ($this->gecerliAuthTarih($sonuc->bitis)) {
                return $this->tekKullanici_array($sonuc->kullanici_id);
            } else {
                $this->authSil($auth);
            }
        } else {
            return array();
        }
    }
    public function kullaniciPost($yonetici_dahil = false)
    {
        $veri = array(
            "kullanici_adi" => $this->input->post("kullanici_adi"),
            "ad_soyad" => $this->input->post("ad_soyad"),
        );
        $sifre = $this->input->post("sifre");
        $teknikservis = $this->input->post("teknikservis");
        $urunduzenleme = $this->input->post("urunduzenleme");
        $sifreler = $this->input->post("sifreler");
        $musteri = $this->input->post("musteri");
        if (isset($sifre)) {
            $veri["sifre"] = $sifre;
        }
        if (isset($teknikservis)) {
            $veri["teknikservis"] = $teknikservis;
        }
        if (isset($urunduzenleme)) {
            $veri["urunduzenleme"] = $urunduzenleme;
        }
        if (isset($sifreler)) {
            $veri["sifreler"] = $sifreler;
        }
        $yonetici = $this->input->post("yonetici");
        if ($yonetici_dahil && isset($yonetici)) {
            $veri["yonetici"] = $yonetici;
        }
        if (isset($musteri)) {
            $veri["musteri"] = $musteri;
        }
        return $veri;
    }
    public function kullaniciAdiKontrol($kullanici_adi)
    {
        $where = array(
            "kullanici_adi" => $kullanici_adi
        );
        $query = $this->db->reset_query()->where($where)->get($this->kullanicilarTabloAdi());
        return !($query->num_rows() > 0);
    }
    public function musteriBilgileri()
    {
        $this->load->model("Firma_Model");
        return $this->db->reset_query()->order_by("musteri_adi", "ASC")->get($this->Firma_Model->musteriTablosu())->result();
    }
    public function musteriPost($veri)
    {
        return array(
            "musteri_adi" => $this->input->post("musteri_adi"),
            "adres" => $this->input->post("adres"),
            "telefon_numarasi" => $this->input->post("telefon_numarasi")
        );
    }
    public function musteriEkle($veri)
    {
        return $this->db->reset_query()->insert($this->Firma_Model->musteriTablosu(), $veri);
    }
    public function musteriDuzenle($id, $veri)
    {
        return $this->db->reset_query()->where("id", $id)->update($this->Firma_Model->musteriTablosu(), $veri);
    }
    public function musteriSil($id)
    {
        return $this->db->reset_query()->where("id", $id)->delete($this->Firma_Model->musteriTablosu());
    }
    public function bildirimleriGetirTur($tur)
    {
        return $this->db->reset_query()->where(array("tur" => $tur))->get($this->kullaniciBildirimleriTabloAdi())->result();
    }
    public function bildirimleriGetirKullaniciTur($kullanici_id, $tur)
    {
        return $this->db->reset_query()->where(array("kullanici_id" => $kullanici_id, "tur" => $tur))->get($this->kullaniciBildirimleriTabloAdi())->result();
    }
    public function bildirimleriGetir($kullanici_id)
    {
        return $this->db->reset_query()->where(array("kullanici_id" => $kullanici_id))->get($this->kullaniciBildirimleriTabloAdi())->result();
    }
    public function bildirimAyarla($kullanici_id, $tur, $durum)
    {
        $whereVeri = array(
            "kullanici_id" => $kullanici_id,
            "tur" => $tur,
        );
        $bildirim = $this->db->reset_query()->where($whereVeri)->get($this->kullaniciBildirimleriTabloAdi());
        $durumDuz = strval($durum);
        if (is_bool($durum)) {
            $durumDuz = $durum ? "1" : "0";
        } else if (is_numeric($durum)) {
            $durumDuz = $durum == 1 ? "1" : "0";
        } else if (is_string($durum)) {
            if ($durum == "1") {
                $durumDuz = "1";
            } else if (strtolower($durum) == "true") {
                $durumDuz = "1";
            } else {
                $durumDuz = "0";
            }
        }
        if ($bildirim->num_rows() > 0) {
            return $this->db->reset_query()->where($whereVeri)->update($this->kullaniciBildirimleriTabloAdi(), array(
                "durum" => $durumDuz == "1" ? 1 : 0,
            ));
        } else {
            return $this->db->reset_query()->insert($this->kullaniciBildirimleriTabloAdi(), array(
                "kullanici_id" => $kullanici_id,
                "tur" => $tur,
                "durum" => $durumDuz == "1" ? 1 : 0,
            ));
        }

    }
    public function firebaseAyarlandi()
    {
        if (defined("FIREBASE_CONFIG")) {
            if (
                isset(FIREBASE_CONFIG["apiKey"]) && strlen(FIREBASE_CONFIG["apiKey"]) > 0
                && isset(FIREBASE_CONFIG["authDomain"]) && strlen(FIREBASE_CONFIG["authDomain"]) > 0
                && isset(FIREBASE_CONFIG["projectId"]) && strlen(FIREBASE_CONFIG["projectId"]) > 0
                && isset(FIREBASE_CONFIG["storageBucket"]) && strlen(FIREBASE_CONFIG["storageBucket"]) > 0
                && isset(FIREBASE_CONFIG["messagingSenderId"]) && strlen(FIREBASE_CONFIG["messagingSenderId"]) > 0
                && isset(FIREBASE_CONFIG["appId"]) && strlen(FIREBASE_CONFIG["appId"]) > 0
                && isset(FIREBASE_CONFIG["webPushCertificates"]) && strlen(FIREBASE_CONFIG["webPushCertificates"]) > 0
            ) {
                return TRUE;
            }
        }
        return FALSE;
    }
    public function qrEkle($kullanici_id, $qr)
    {
        $veri = array(
            "kullanici_id" => $kullanici_id,
            "qr" => $qr,
        );
        $this->db->reset_query()->where("kullanici_id", $kullanici_id)->delete($this->kullaniciQRTabloAdi());
        return $this->db->reset_query()->insert($this->kullaniciQRTabloAdi(), $veri);
    }
    public function qrCheck($qr, $ekServisNo = "")
    {
        $query = $this->db->reset_query()->where("qr", $qr)->get($this->kullaniciQRTabloAdi());
        if ($query->num_rows() > 0) {
            $resp = $query->result()[0];
            $this->db->reset_query()->where("qr", $qr)->delete($this->kullaniciQRTabloAdi());
            $kullanici = $this->tekKullanici($resp->kullanici_id);
            $this->Giris_Model->kullaniciGirisYap($kullanici->kullanici_adi, $ekServisNo, FALSE);
            return $resp;
        }
        return null;
    }
    public function kodGonder($authOnayKodu, $kullanici_adi)
    {
        $kullanici_query = $this->db->reset_query()->where(array("kullanici_adi" => $kullanici_adi))->get($this->kullanicilarTabloAdi());
        if ($kullanici_query->num_rows() > 0) {
            $kullanici = $kullanici_query->first_row();

            $this->db->reset_query()->where(array(
                "kullanici_id" => $kullanici->id,
                'bitis <' => date('Y-m-d H:i:s'),
            ))->delete($this->kullaniciKodTabloAdi());

            $where = array(
                "auth" => $authOnayKodu,
                "kullanici_id" => $kullanici->id,
            );
            $query = $this->db->reset_query()->where($where)->get($this->kullaniciKodTabloAdi());
            $kod = random_string('numeric', 4);
            $dt = new DateTime();
            $dt->modify('+5 minutes');
            $bitis = $dt->format('Y-m-d H:i:s');
            $sonuc = FALSE;
            if ($query->num_rows() > 0) {
                $sonuc = $this->db->reset_query()->where($where)->update($this->kullaniciKodTabloAdi(), array(
                    "kod" => $kod,
                    "bitis" => $bitis,
                ));
            } else {
                $where["kod"] = $kod;
                $where["bitis"] = $bitis;
                $sonuc = $this->db->reset_query()->insert($this->kullaniciKodTabloAdi(), $where);
            }
            if ($sonuc) {
                $this->bildirimGonder($kullanici->id, "Giriş Onay Kodunuz", $kod, "onaykodu", "1" . $kod);
            }
            return array(
                $sonuc,
                "Kod gönderme başarısız.",
            );
        } else {
            return array(
                FALSE,
                "Kullanıcı bulunamadı"
            );
        }
    }
    public function kodOnayla($authOnayKodu, $kullanici_adi, $onay_kodu)
    {
        $kullanici_query = $this->db->reset_query()->where(array("kullanici_adi" => $kullanici_adi))->get($this->kullanicilarTabloAdi());
        if ($kullanici_query->num_rows() > 0) {
            $kullanici = $kullanici_query->first_row();
            $where = array(
                "auth" => $authOnayKodu,
                "kod" => $onay_kodu,
                "kullanici_id" => $kullanici->id,
            );
            $query = $this->db->reset_query()->where($where)->get($this->kullaniciKodTabloAdi());
            if ($query->num_rows() > 0) {
                $kod = $query->first_row();
                if (date('Y-m-d H:i:s') <= $kod->bitis) {
                    $this->db->reset_query()->where($where)->delete($this->kullaniciKodTabloAdi());
                    $this->Giris_Model->kullaniciGirisYap($kullanici->kullanici_adi, "", FALSE);
                    return array(
                        TRUE,
                        "Giriş başarılı."
                    );
                } else {
                    return array(
                        FALSE,
                        "Kodun geçerlilik süresi dolmuş. Lütfen yeni bir kod alın."
                    );
                }
            } else {
                return array(
                    FALSE,
                    "Kod geçersiz!"
                );
            }
        } else {
            return array(
                FALSE,
                "Kullanıcı bulunamadı"
            );
        }

    }
}
