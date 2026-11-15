import 'package:material_ui/material_ui.dart';

import '../../models/kullanici.dart';
import '../../utils/buttons.dart';
import '../../utils/islemler.dart';
import '../../utils/post.dart';
import '../../widgets/input.dart';
import 'kullanici_hesaplari.dart';

class KullaniciEkleDuzenleSayfasi extends StatefulWidget {
  const KullaniciEkleDuzenleSayfasi({
    super.key,
    required this.kullaniciMain,
    required this.kullaniciHesapTuru,
    this.kullaniciModel,
    this.kullanicilariYenile,
  });

  final KullaniciAuthModel kullaniciMain;
  final KullaniciModel? kullaniciModel;
  final VoidCallback? kullanicilariYenile;
  final KullaniciHesapTuru kullaniciHesapTuru;

  @override
  State<KullaniciEkleDuzenleSayfasi> createState() =>
      _KullaniciEkleDuzenleSayfasiState();
}

class _KullaniciEkleDuzenleSayfasiState
    extends State<KullaniciEkleDuzenleSayfasi> {
  bool girildi = false;
  TextEditingController adSoyadTextEditingController = TextEditingController();
  String? adSoyadError;
  FocusNode adSoyadFocusNode = FocusNode();

  TextEditingController kullaniciAdiTextEditingController =
      TextEditingController();
  String? kullaniciAdiError;
  FocusNode kullaniciAdiFocusNode = FocusNode();

  TextEditingController sifreTextEditingController = TextEditingController();
  String? sifreError;
  FocusNode sifreFocusNode = FocusNode();

  int? hesapTuru;
  String? hesapTuruHata;

  int? teknikServis;
  String? teknikServisHata;

  int? sifreler;
  String? sifrelerHata;

  @override
  void initState() {
    super.initState();
    if (widget.kullaniciModel != null) {
      adSoyadTextEditingController.text = widget.kullaniciModel!.adSoyad;
      kullaniciAdiTextEditingController.text =
          widget.kullaniciModel!.kullaniciAdi;
      hesapTuru = widget.kullaniciModel?.yonetici ?? false ? 1 : 0;
      teknikServis = widget.kullaniciModel?.teknikservis ?? false ? 1 : 0;
      sifreler = widget.kullaniciModel?.sifreler ?? false ? 1 : 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }
        if (girildi) {
          NavigatorState navigatorState = Navigator.of(context);
          bool? result = await showDialog<bool>(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text("Değişiklikler Kaydedilmedi"),
                content: Text(
                  "Kaydedilmeyen değişiklikleriniz var. Çıkmak istediğinize emin misiniz?",
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      navigatorState.pop(true);
                    },
                    child: Text(
                      "İptal Et ve Çık",
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      navigatorState.pop(false);
                    },
                    child: Text("Kal"),
                  ),
                ],
              );
            },
          );
          if (result == true) {
            cik();
            navigatorState.pop<bool>(result);
          }
        } else {
          cik();
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.kullaniciModel != null ? "Hesap Düzenle" : "Hesap Ekle",
          ),
        ),
        body: SafeArea(
          child: Container(
            padding: EdgeInsets.all(5),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: Column(
                      children: [
                        BiltekTextField(
                          label: "Ad Soyad",
                          controller: adSoyadTextEditingController,
                          currentFocus: adSoyadFocusNode,
                          textInputAction: TextInputAction.next,
                          nextFocus: kullaniciAdiFocusNode,
                          errorText: adSoyadError,
                          onChanged: (v) {
                            setState(() {
                              adSoyadError = null;
                              girildi = true;
                            });
                          },
                        ),
                        BiltekTextField(
                          label: "Kullanıcı Adı",
                          controller: kullaniciAdiTextEditingController,
                          currentFocus: kullaniciAdiFocusNode,
                          textInputAction: TextInputAction.next,
                          nextFocus: sifreFocusNode,
                          errorText: kullaniciAdiError,
                          onChanged: (v) {
                            setState(() {
                              kullaniciAdiError = null;
                              girildi = true;
                            });
                          },
                        ),
                        BiltekSifre(
                          label: "Şifre",
                          controller: sifreTextEditingController,
                          currentFocus: sifreFocusNode,
                          textInputAction:
                              widget.kullaniciHesapTuru ==
                                  KullaniciHesapTuru.musteri
                              ? TextInputAction.done
                              : TextInputAction.next,
                          nextFocus: sifreFocusNode,
                          errorText: sifreError,
                          onChanged: (v) {
                            setState(() {
                              sifreError = null;
                              girildi = true;
                            });
                          },
                          onSubmitted:
                              widget.kullaniciHesapTuru ==
                                  KullaniciHesapTuru.musteri
                              ? (v) {
                                  _kaydet();
                                }
                              : null,
                        ),
                        if (widget.kullaniciHesapTuru !=
                            KullaniciHesapTuru.musteri) ...[
                          BiltekSelect<int?>(
                            title: "Hesap Türü",
                            value: hesapTuru,
                            items: [
                              DropdownMenuItem(
                                value: 0,
                                child: Text("Personel"),
                              ),
                              DropdownMenuItem(
                                value: 1,
                                child: Text("Yönetici"),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                hesapTuru = value;
                                hesapTuruHata = null;
                                girildi = true;
                              });
                            },
                            errorText: hesapTuruHata,
                          ),
                          BiltekSelect<int?>(
                            title: "Teknik Servis Elemanı",
                            value: teknikServis,
                            items: [
                              DropdownMenuItem(value: 1, child: Text("Evet")),
                              DropdownMenuItem(value: 0, child: Text("Hayır")),
                            ],
                            onChanged: (value) {
                              setState(() {
                                teknikServis = value;
                                teknikServisHata = null;
                                girildi = true;
                              });
                            },
                            errorText: teknikServisHata,
                          ),
                          BiltekSelect<int?>(
                            title: "Şifreler",
                            value: sifreler,
                            items: [
                              DropdownMenuItem(value: 1, child: Text("Evet")),
                              DropdownMenuItem(value: 0, child: Text("Hayır")),
                            ],
                            onChanged: (value) {
                              setState(() {
                                sifreler = value;
                                sifrelerHata = null;
                                girildi = true;
                              });
                            },
                            errorText: sifrelerHata,
                            readOnly:
                                widget.kullaniciModel != null &&
                                (widget.kullaniciModel?.yonetici ?? false),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 80,
                  width: MediaQuery.of(context).size.width,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      PrimaryButton(
                        onPressed: () {
                          _kaydet();
                        },
                        backgroundColor: Islemler.arkaRenk(
                          "bg-success",
                          alpha: 1,
                        ),
                        label: "Kaydet",
                      ),
                      SizedBox(width: 8),
                      PrimaryButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        backgroundColor: Islemler.arkaRenk(
                          "bg-danger",
                          alpha: 1,
                        ),
                        label: "İptal",
                      ),
                      SizedBox(width: 8),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _kaydet() async {
    String adSoyad = adSoyadTextEditingController.text;
    String kullaniciAdi = kullaniciAdiTextEditingController.text;
    String sifre = sifreTextEditingController.text;
    int? hesapTuru2 = hesapTuru ?? 0;
    int? teknikServis2 = teknikServis ?? 0;
    int? sifreler2 = sifreler ?? 0;
    bool devamEdebilir = true;
    if (adSoyad.isEmpty) {
      devamEdebilir = false;
      setState(() {
        adSoyadError = "Bu alan gerekli";
      });
    }
    if (kullaniciAdi.isEmpty) {
      devamEdebilir = false;
      setState(() {
        kullaniciAdiError = "Bu alan gerekli";
      });
    }
    if (kullaniciAdi.length < 3) {
      devamEdebilir = false;
      setState(() {
        kullaniciAdiError = "Kullanıcı adı en az 3 karakter olmalıdır";
      });
    }
    if (widget.kullaniciModel == null && sifre.isEmpty) {
      devamEdebilir = false;
      setState(() {
        sifreError = "Bu alan gerekli";
      });
    }
    if (widget.kullaniciModel == null && sifre.length < 6) {
      devamEdebilir = false;
      setState(() {
        sifreError = "Şifre en az 6 karakter olmalıdır";
      });
    }
    if (!devamEdebilir) {
      return;
    }
    setState(() {
      girildi = false;
    });
    NavigatorState navigatorState = Navigator.of(context);
    bool duzenle = false;
    if (widget.kullaniciModel != null) {
      duzenle = await BiltekPost.of(widget.kullaniciMain.auth).kullaniciDuzenle(
        id: widget.kullaniciModel!.id,
        adSoyad: adSoyad,
        kullaniciAdi: kullaniciAdi,
        sifre: sifre.isNotEmpty ? sifre : null,
        hesapTuru: widget.kullaniciHesapTuru.index,
        yonetici: hesapTuru2,
        teknikServis: teknikServis2,
        sifreler: sifreler2,
      );
    } else {
      duzenle = await BiltekPost.of(widget.kullaniciMain.auth).kullaniciEkle(
        adSoyad: adSoyad,
        kullaniciAdi: kullaniciAdi,
        sifre: sifre,
        hesapTuru: widget.kullaniciHesapTuru.index,
        yonetici: hesapTuru2,
        teknikServis: teknikServis2,
        sifreler: sifreler2,
      );
    }
    if (duzenle) {
      widget.kullanicilariYenile?.call();
      navigatorState.pop();
    } else {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(
              widget.kullaniciModel != null
                  ? "Hesap Düzenlenemedi"
                  : "Hesap Eklenemedi",
            ),
            content: Text(
              "Hesap ${widget.kullaniciModel != null ? "düzenlenirken" : "eklenirken"} bir hata oluştu. Lütfen daha sonra tekrar deneyin!",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text("Kapat"),
              ),
            ],
          ),
        );
      }
    }
  }

  void cik() {
    widget.kullanicilariYenile?.call();
  }
}
