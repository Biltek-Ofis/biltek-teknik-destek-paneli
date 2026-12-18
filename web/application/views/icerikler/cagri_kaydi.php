<?php
$this->load->view("inc/datatables_scripts");
$this->load->view("inc/style_tablo");
$this->load->view("inc/styles_important");
$ayarlar = $this->Ayarlar_Model->getir();
function donusturOnclick($oge)
{
    return str_replace("'", "\'", trim(preg_replace('/\s\s+/', '<br>', $oge)));
}
?>
<script>
    var sayfaSayisiKonumu = "1";
    var sayfaSayisiGoster = true;
    var customize = function (doc) {
        /*doc["header"] = (function(page, pages) {
            return {
                columns: [
                    {
                        alignment: "left",
                        text: [
                            { text: "Cihaz Sayısı: " + cihazSayisi() + (ucretGoster ?  ", KDV\'siz Tutar: " + tutarHesapla() + " TL, KDV: " + kdvHesapla() + " TL, Genel Toplam: " + genelToplamHesapla() + " TL" : ""), italics: true },
                        ]
                    }
                ],
                margin: [10, 10],
                fontSize:16
            }
        });*/
        if (sayfaSayisiGoster) {
            doc["footer"] = (function (page, pages) {
                return {
                    columns: [
                        sayfaSayisiKonumu == "3" ? {
                            alignment: "left",
                            text: [
                                { text: page.toString(), italics: true },
                            ]
                        } : "",
                        sayfaSayisiKonumu == "2" ? {
                            alignment: "center",
                            text: [
                                { text: page.toString(), italics: true },
                            ]
                        } : "",
                        sayfaSayisiKonumu == "1" ? {
                            alignment: "right",
                            text: [
                                { text: page.toString(), italics: true },
                            ]
                        } : ""
                    ],
                    margin: [10, 10],
                    fontSize: 16
                }
            });
        }
        //doc.defaultStyle.fontSize = 16;
    }
    function baslik() {
        var bugun = new Date();
        return "<?= $ayarlar->site_basligi; ?> Teknik Servis Raporu - " + bugun.getFullYear() + "/"
            + ("0" + (bugun.getMonth() + 1)).slice(-2) + "/"
            + ("0" + bugun.getDate()).slice(-2) + " " + ("0" + (bugun.getHours())).slice(-2) + ":" + ("0" + (bugun.getMinutes())).slice(-2);
    }
    $(document).ready(function () {
        <?php
        if (isset($_GET["servisNo"])) {
            ?>
            $("#yeniCagriKaydiModal").modal("show");
            <?php
        }
        ?>
        ayrilma_durumu_tetikle = false;
        try {
            var columnFilters = ':not(:last-child):not(:nth-last-child(2))<?= (($this->Giris_Model->kullaniciGiris()) ? ":not(:nth-last-child(3)):not(:eq(1))": "");?>';
            var cagriTablosu = $("#cagriKaydiTablosu").DataTable(<?= $this->Islemler_Model->datatablesAyarlari('[0, "desc"]', 'true', '
                "buttons": [{
                    extend: "csv",
                    title: baslik(),
                    pageSize: "LEGAL",
                    title: baslik(),
                    exportOptions: { columns: columnFilters }
                }, {
                    extend: "excel",
                    title: baslik(),
                    pageSize: "LEGAL",
                    exportOptions: { columns: columnFilters }
                }, {
                    extend: "pdfHtml5",
                    orientation: "landscape",
                    pageSize: "LEGAL",
                    title: baslik(),
                    customize: customize,
                    exportOptions: { columns: columnFilters }
                }],', "", TRUE, array('{ targets: 6, visible: false }')); ?>);
            $("#csvDonustur").on("click", function () {
                cagriTablosu.button(0).trigger();
            });
            $("#excDonustur").on("click", function () {
                cagriTablosu.button(1).trigger();
            });
            $("#pdfDonustur").on("click", function () {
                cagriTablosu.button(2).trigger();
            });
        } catch (error) {
            console.error(error);
        }
    });
</script>
<?php
if ($this->Giris_Model->kullaniciGiris()) {
    ?>
    <script>
        $(document).ready(function () {
            $("#cagriKaydiniSilModal").on("hidden.bs.modal", function (e) {
                $("#CagriKaydiNo").html("");
                $("#MusteriAdi").html("");
                $("#silOnayBtn").attr("href", "#");
            });
            $("#cagriKaydiDuzenleModal").on("hidden.bs.modal", function (e) {
                $("#cagriKaydiDuzenleForm").attr("action", "");
                $("#cagriKaydiDuzenleForm #bolge").val("");
                $("#cagriKaydiDuzenleForm #birim").val("");
                $("#cagriKaydiDuzenleForm #telefon_numarasi1").val("");
                $("#cagriKaydiDuzenleForm #cihaz_turu").val("");
                $("#cagriKaydiDuzenleForm #cihaz").val("");
                $("#cagriKaydiDuzenleForm #cihaz_modeli").val("");
                $("#cagriKaydiDuzenleForm #seri_no").val("");
                $("#cagriKaydiDuzenleForm #ariza_aciklamasi").val("");
            });
        });
        function cagriKaydiDuzenle(cihaz_var, servis_no, id, bolge, birim, tel, cihazTuru, cihaz, cihazModeli, seriNo, ariza) {
            $("#cagriKaydiDuzenleForm").attr("action", "<?= base_url("cagrikayitlari/duzenle"); ?>/" + id);
            $("#cagriKaydiDuzenleForm #bolge").val(bolge);
            $("#cagriKaydiDuzenleForm #birim").val(birim);

            $("#cagriKaydiDuzenleForm #telefon_numarasi2").val(tel);
            $("#cagriKaydiDuzenleForm #telefon_numarasi2").prop("readonly", cihaz_var);

            $("#cagriKaydiDuzenleForm #cihaz_turu").val(cihazTuru);
            $("#cagriKaydiDuzenleForm #cihaz_turu").prop("disabled", cihaz_var);

            $("#cagriKaydiDuzenleForm #cihaz").val(cihaz);
            $("#cagriKaydiDuzenleForm #cihaz").prop("readonly", cihaz_var);

            $("#cagriKaydiDuzenleForm #cihaz_modeli").val(cihazModeli);
            $("#cagriKaydiDuzenleForm #cihaz_modeli").prop("readonly", cihaz_var);

            $("#cagriKaydiDuzenleForm #seri_no").val(seriNo);
            $("#cagriKaydiDuzenleForm #seri_no").prop("readonly", cihaz_var);

            $("#cagriKaydiDuzenleForm #ariza_aciklamasi").val(ariza);
            $("#cagriKaydiDuzenleForm #ariza_aciklamasi").prop("readonly", cihaz_var);

            if (cihaz_var) {
                $("#cagriKaydiDuzenleAlert").attr("style", "");
                $("#cagriDuzenleServisNo").html("Servis No: " + servis_no);
            } else {
                $("#cagriKaydiDuzenleAlert").attr("style", "display:none;");
                $("#cagriDuzenleServisNo").html("");
            }

            $("#cagriKaydiDuzenleModal").modal("show");
        }
        function silModaliGoster(id, musteri_adi) {
            $("#silOnayBtn").attr("href", "<?= base_url("cagrikayitlari/sil"); ?>/" + id);

            $("#CagriKaydiNo").html(id);
            $("#MusteriAdi").html(musteri_adi);

            $("#cagriKaydiniSilModal").modal("show");
        }
    </script>
    <?php
}
?>
<div class="content-wrapper">
    <section class="content-header py-4">
        <div class="container-fluid">
            <div class="row mb-2 w-100">
                <div class="col-sm-6">
                    <h3 class="card-title">Çağrı Kayıtları</h3>
                </div>
                <div class="col-sm-6 text-end">
                    <ol class="breadcrumb float-sm-end">
                        <li class="breadcrumb-item">
                            <a href="<?= base_url(); ?>">Anasayfa</a>
                        </li>
                        <li class="breadcrumb-item active">Çağrı Kayıtları </li>
                    </ol>
                </div>
            </div>
        </div>
    </section>
    <?php
    $cagriKayitlari = $this->Cihazlar_Model->cagriKayitlari(($this->Giris_Model->kullaniciGiris(TRUE) ? $this->Kullanicilar_Model->kullaniciBilgileri()["id"] : 0));
    ?>
    <section class="content">
        <div class="card">
            <div class="card-header">
            </div>
            <div class="card-body px-0 mx-0">
                <div class="row w-100">
                    <div class="col-6 col-lg-6">
                    </div>
                    <div class="col-6 col-lg-6 text-end">
                        <button id="yeniCagriKaydiBtn" type="button" class="btn btn-primary me-2 mb-2"
                            data-bs-toggle="modal" data-bs-target="#yeniCagriKaydiModal">
                            Yeni Çağrı Kaydı
                        </button>
                    </div>
                </div>
                <?php
                if ($this->Giris_Model->kullaniciGiris()) {
                    ?>
                    <div class="row w-100">
                        <div class="col-6 col-lg-6">
                        </div>
                        <div class="col-6 col-lg-6 text-end">
                            <?php
                            $toplamOdenmeyen = 0;
                            foreach ($cagriKayitlari as $cagri) {
                                if ($cagri->cihazInfo != null) {
                                    if ($this->Cihazlar_Model->cihazDurumuIsım($cagri->cihazInfo->guncel_durum) == "Teslim Edildi / Ödeme Alınmadı") {
                                        $toplamOdenmeyen += floatval($cagri->toplamUcret);
                                    }
                                }
                            }
                            if ($toplamOdenmeyen > 0) {
                                ?>
                                <div class="alert alert-danger">Teslim Edilip Ödeme Alınmayan Toplam Ücret:
                                    <?= number_format($toplamOdenmeyen, 2, ",", "."); ?> TL
                                </div>
                                <?php
                            }
                            ?>
                        </div>
                    </div>
                    <?php
                }
                ?>

                <div class="row w-100">
                    <div class="col-6 col-lg-6">
                    </div>
                    <div class="col-6 col-lg-6 text-end">
                        <button id="csvDonustur" type="button" class="btn btn-primary mr-2 mb-2">
                            CSV
                        </button>
                        <button id="excDonustur" type="button" class="btn btn-primary mr-2 mb-2">
                            Excel
                        </button>
                        <button id="pdfDonustur" type="button" class="btn btn-primary mb-2">
                            PDF
                        </button>
                    </div>
                </div>
            </div>
        </div>
        <div class="table-responsive">
            <table id="cagriKaydiTablosu" class="table" style="width:100%">
                <thead>
                    <tr>
                        <th>Çağrı No</th>
                        <?php
                        if ($this->Giris_Model->kullaniciGiris()) {
                            ?>
                            <th>Müşteri</th>
                            <?php
                        }
                        ?>
                        <th>Bölge / Birim</th>
                        <th>Servis No</th>
                        <th>Cihaz Türü</th>
                        <th>Cihaz Marka - Model</th>
                        <th>Seri No</th>
                        <th>Kayıt Tarihi</th>
                        <th>Durum</th>
                        <?php
                        if ($this->Giris_Model->kullaniciGiris()) {
                            ?>
                            <th>Toplam Ücret</th>
                            <?php
                        } ?>
                        <th>İşlemler</th>
                    </tr>
                </thead>
                <tbody>
                    <?php

                    foreach ($cagriKayitlari as $cagri) {
                        $musteri = $this->Kullanicilar_Model->kullaniciGetir($cagri->kull_id);
                        ?>
                        <tr class="<?php
                        if ($cagri->cihazInfo != null) {
                            echo $this->Cihazlar_Model->
                                cihazDurumuRenk($cagri->cihazInfo->guncel_durum);
                        } else {
                            echo "bg-warning";
                        }
                        ?>">
                            <th><?= $cagri->id; ?></th>
                            <?php
                            if ($this->Giris_Model->kullaniciGiris()) {
                                ?>
                                <td><?= $musteri[0]->ad_soyad; ?></td>
                                <?php
                            }
                            ?>
                            <td><?= $cagri->cihazInfo != null ? $cagri->cihazInfo->musteri_adi : $cagri->bolge . " - " . $cagri->birim; ?>
                            </td>
                            <td><?= $cagri->cihazInfo != null ? $cagri->cihazInfo->servis_no : "-"; ?></td>
                            <td><?= $this->Cihazlar_Model->cihazTuru($cagri->cihazInfo != null ? $cagri->cihazInfo->cihaz_turu : $cagri->cihaz_turu); ?>
                            </td>
                            <td><?= ($cagri->cihazInfo != null ? $cagri->cihazInfo->cihaz : $cagri->cihaz) . ' - ' . ($cagri->cihazInfo != null ? $cagri->cihazInfo->cihaz_modeli : $cagri->cihaz_modeli); ?>
                            </td>
                            <td><?= ($cagri->cihazInfo != null ? $cagri->cihazInfo->seri_no : $cagri->seri_no); ?>
                            </td>
                            <td><?= $this->Islemler_Model->tarihDonustur($cagri->tarih); ?></td>
                            <td>
                                <?php
                                if ($cagri->cihazInfo != null) {
                                    echo $this->Cihazlar_Model->cihazDurumuIsım($cagri->cihazInfo->guncel_durum);
                                } else {
                                    ?>
                                    İşlem Bekleniyor
                                    <?php
                                }
                                ?>
                            </td>
                            <?php
                            if ($this->Giris_Model->kullaniciGiris()) {
                                ?>
                                <td><?php
                                if ($cagri->cihazInfo != null) {
                                    $ucret = $cagri->toplamUcret;
                                    if (floatval($ucret) > 0) {
                                        echo number_format($ucret, 2, ",", ".") . " TL";
                                    } else {
                                        echo "-";
                                    }
                                } else {
                                    echo "-";
                                }
                                ?></td>
                                <?php
                            }
                            ?>
                            <td>
                                <a href="<?= base_url("cagrikayitlari/detay/" . $cagri->id); ?>"
                                    class="btn btn-sm btn-primary">Detaylar</a>
                                <?php
                                if ($this->Giris_Model->kullaniciGiris()) {
                                    if ($cagri->cihazInfo == null) {
                                        ?>
                                        <a href="<?= base_url("?yeniCihaz=1&musteri_id=" . $cagri->kull_id . "&musteri_adi=" . $cagri->bolge . "" . (strlen($cagri->birim) > 0 ? " " . $cagri->birim : "") . "&gsm=" . $cagri->telefon_numarasi . "&cagri_id=" . $cagri->id . "&cihazTuru=" . $cagri->cihaz_turu . "&cihaz=" . $cagri->cihaz . "&model=" . $cagri->cihaz_modeli . "&seri_no=" . $cagri->seri_no . "&ariza=" . $cagri->ariza_aciklamasi); ?>"
                                            class="btn btn-sm btn-success">Kayıt Aç</a>
                                        <?php
                                    } else {
                                        $kullanici = $this->Kullanicilar_Model->kullaniciBilgileri();
                                        ?>

                                        <a href="<?= base_url($kullanici["teknikservis"] == 1 ? "cihazlarim/?servisNo=" . $cagri->cihazInfo->servis_no : "?servisNo=" . $cagri->cihazInfo->servis_no); ?>"
                                            class="btn btn-sm btn-success">Servis Kaydı</a>
                                        <?php
                                    }
                                    ?>
                                    <button class="btn btn-sm btn-info text-white"
                                        onclick="cagriKaydiDuzenle(<?= $cagri->cihazInfo != null ? 'true' : 'false'; ?>, '<?= donusturOnclick($cagri->cihazInfo != null ? $cagri->cihazInfo->servis_no : '0'); ?>' ,'<?= donusturOnclick($cagri->id); ?>', '<?= donusturOnclick($cagri->bolge); ?>', '<?= donusturOnclick($cagri->birim); ?>', '<?= donusturOnclick($cagri->cihazInfo != null ? $cagri->cihazInfo->telefon_numarasi : $cagri->telefon_numarasi); ?>', '<?= donusturOnclick($cagri->cihazInfo != null ? $cagri->cihazInfo->cihaz_turu : $cagri->cihaz_turu); ?>', '<?= donusturOnclick($cagri->cihazInfo != null ? $cagri->cihazInfo->cihaz : $cagri->cihaz); ?>', '<?= donusturOnclick($cagri->cihazInfo != null ? $cagri->cihazInfo->cihaz_modeli : $cagri->cihaz_modeli); ?>', '<?= donusturOnclick($cagri->cihazInfo != null ? $cagri->cihazInfo->seri_no : $cagri->seri_no); ?>', '<?= donusturOnclick($cagri->cihazInfo != null ? $cagri->cihazInfo->ariza_aciklamasi : $cagri->ariza_aciklamasi); ?>')">Düzenle</button>
                                    <button class="btn btn-sm btn-danger"
                                        onclick="silModaliGoster('<?= donusturOnclick($cagri->id); ?>', '<?= donusturOnclick($musteri[0]->ad_soyad); ?>')">Sil</button>

                                    <?php

                                }
                                ?>
                            </td>
                        </tr>
                        <?php
                    }
                    ?>
                </tbody>
            </table>
        </div>

        <?php
        if ($this->Giris_Model->kullaniciGiris(TRUE)) {
            $ayarlar = $this->Ayarlar_Model->getir();
            ?>
            <div class="alert alert-success text-center" role="alert">
                Çağrı kaydınız hakkında bilgi almak (istek, fiyat onayı, iade talebi vb) için
                <b><?= $ayarlar->sirket_telefonu; ?></b> numarasından bize ulaşabilirsiniz.
            </div>
            <?php
        }
        ?>
    </section>
</div>

<div class="modal fade" id="yeniCagriKaydiModal" tabindex="-1" role="dialog" aria-labelledby="yeniCagriKaydiModalLabel"
    aria-hidden="true">
    <div class="modal-dialog modal-lg modal-dialog-centered modal-dialog-scrollable" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="yeniCagriKaydiModalTitle">Yeni Çağrı Kaydı</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <form id="yeniCagriKaydiForm"
                    action="<?= base_url("cagrikayitlari/ekle" . (isset($_GET["servisNo"]) ? "?servisNo=" . $_GET["servisNo"] : "")); ?>"
                    method="post">
                    <div class="row">
                        <h6 class="col">Gerekli alanlar * ile belirtilmiştir.</h6>
                    </div>
                    <div class="row">
                        <?php
                        $this->load->view("ogeler/musteri_sec");
                        ?>
                    </div>
                    <div class="row">
                        <?php
                        $this->load->view("ogeler/bolge");
                        ?>
                    </div>
                    <div class="row">
                        <?php
                        $this->load->view("ogeler/birim", array(
                            "birim_value" => isset($_GET["servisNo"]) && isset($_GET["birim"]) ? $_GET["birim"] : "",
                        ));
                        ?>
                    </div>
                    <div class="row">
                        <?php
                        $this->load->view("ogeler/gsm", array(
                            "telefon_numarasi_label" => TRUE,
                            "gsm_id" => "telefon_numarasi1",
                            "telefon_numarasi_value" => isset($_GET["servisNo"]) && isset($_GET["gsm"]) ? $_GET["gsm"] : ""
                        ));
                        ?>
                    </div>
                    <div class="row">
                        <?php
                        $this->load->view("ogeler/cihaz_turleri", array(
                            "cihaz_turleri_label" => TRUE,
                            "cihaz_turu_value" => isset($_GET["servisNo"]) && isset($_GET["cihaz_turu"]) ? $_GET["cihaz_turu"] : ""
                        ));
                        ?>
                    </div>
                    <div class="row">
                        <?php
                        $this->load->view("ogeler/cihaz_markasi", array(
                            "cihaz_markasi_label" => TRUE,
                            "cihaz_value" => isset($_GET["servisNo"]) && isset($_GET["cihaz"]) ? $_GET["cihaz"] : ""
                        ));
                        ?>
                    </div>
                    <div class="row">
                        <?php
                        $this->load->view("ogeler/cihaz_modeli", array(
                            "cihaz_modeli_label" => TRUE,
                            "cihaz_modeli_value" => isset($_GET["servisNo"]) && isset($_GET["model"]) ? $_GET["model"] : ""
                        ));
                        ?>
                    </div>
                    <div class="row">
                        <?php
                        $this->load->view("ogeler/seri_no", array(
                            "seri_no_label" => TRUE,
                            "seri_no_value" => isset($_GET["servisNo"]) && isset($_GET["seriNo"]) ? $_GET["seriNo"] : ""
                        ));
                        ?>
                    </div>
                    <div class="row">
                        <?php
                        $this->load->view("ogeler/ariza_aciklamasi", array(
                            "ariza_aciklamasi_label" => TRUE,
                            "ariza_aciklamasi_value" => isset($_GET["servisNo"]) && isset($_GET["ariza"]) ? $_GET["ariza"] : ""
                        ));
                        ?>
                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button id="yeniCagriKaydiKaydetBtn" class="btn btn-success" type="submit"
                    form="yeniCagriKaydiForm">Kaydet</button>
                <button type="button" onclick="$('#yeniCagriKaydiForm')[0].reset();"
                    class="btn btn-primary">Temizle</button>
                <button type="button" class="btn btn-danger" data-bs-dismiss="modal">İptal</button>
            </div>
        </div>
    </div>
</div>
<?php
if ($this->Giris_Model->kullaniciGiris()) {
    $this->load->view("inc/modal_cagri_kaydi_duzenle", array(
        "bolge_value" => "",
        "birim_value" => "",
        "telefon_numarasi_value" => "",
        "cihaz_turu_value" => "",
        "cihaz_value" => "",
        "cihaz_modeli_value" => "",
        "seri_no_value" => "",
        "ariza_aciklamasi_value" => "",
    ));
    ?>

    <div class="modal fade" id="cagriKaydiniSilModal" tabindex="-1" role="dialog"
        aria-labelledby="cagriKaydiniSilModalLabel" aria-hidden="true">
        <div class="modal-dialog" role="document">
            <div class="modal-content modal-danger">
                <div class="modal-header">
                    <h5 class="modal-title" id="cagriKaydiniSilModalLabel">Çağrı Kaydı Silme İşlemini Onaylayın</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    Bu çağrı kaydını (<span id="CagriKaydiNo"></span> - <span id="MusteriAdi"></span>) silmek istediğinize
                    emin
                    misiniz?
                </div>
                <div class="modal-footer">
                    <a id="silOnayBtn" href="#" class="btn btn-success">Evet</a>
                    <button class="btn btn-danger" data-bs-dismiss="modal">Hayır</button>
                </div>
            </div>
        </div>
    </div>
    <?php

}
?>