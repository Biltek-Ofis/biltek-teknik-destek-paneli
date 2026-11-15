import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/kullanici.dart';
import '../../utils/common.dart';
import '../../utils/post.dart';
import '../../utils/types.dart';
import '../cihazlar.dart';
import 'kullanici_ekle_duzenle.dart';

enum KullaniciHesapTuru { personel, yonetici, musteri }

class KullaniciHesaplari extends StatefulWidget {
  const KullaniciHesaplari({
    super.key,
    required this.kullanici,
    required this.kullaniciHesapTuru,
  });

  final KullaniciAuthModel kullanici;
  final KullaniciHesapTuru kullaniciHesapTuru;

  @override
  State<KullaniciHesaplari> createState() => _KullaniciHesaplariState();
}

class _KullaniciHesaplariState extends State<KullaniciHesaplari> {
  List<KullaniciModel>? kullanicilar;

  FocusNode searchbarFocus = FocusNode();

  String arama = "";
  bool aramaEtkin = false;

  Timer? debounce;

  AramaAppBar? aramaAppBar;

  StreamSubscription<bool>? keyboardSubscription;
  bool klavyeAcik = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () async {
      await _hesaplariGetir();
    });
    var keyboardVisibilityController = KeyboardVisibilityController();

    keyboardSubscription = keyboardVisibilityController.onChange.listen((
      bool visible,
    ) {
      setState(() {
        klavyeAcik = visible;
      });
      biltekPrint("Klavye Durumu: $visible");
      if (!visible) {
        _aramaDurumuDuzenle(false, klavyeYoluyla: true);
      }
    });
  }

  @override
  void dispose() {
    keyboardSubscription?.cancel();
    debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    aramaAppBar = AramaAppBar(
      searchbarFocus: searchbarFocus,
      aramaText: (value) async {
        debounce?.cancel();
        debounce = Timer(const Duration(milliseconds: 400), () async {
          setState(() {
            arama = value;
          });
          await _hesaplariGetir();
        });
      },
      aramaDurumu: (durum) {
        _aramaDurumuDuzenle(durum);
      },
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }
        //NavigatorState navigatorState = Navigator.of(context);
        bool kapat = true;
        if (aramaEtkin || arama.isNotEmpty) {
          _aramaDurumuDuzenle(false);
          kapat = false;
          await _hesaplariGetir();
        }

        if (kapat) {
          SystemChannels.platform.invokeMethod('SystemNavigator.pop');
          //navigatorState.pop(result);
        }
      },
      child: Scaffold(
        drawer: aramaEtkin
            ? null
            : biltekDrawer(
                context,
                kullanici: widget.kullanici,
                seciliSayfa:
                    widget.kullaniciHesapTuru == KullaniciHesapTuru.yonetici
                    ? "yönetici_hesapları"
                    : (widget.kullaniciHesapTuru == KullaniciHesapTuru.personel
                          ? "personel_hesapları"
                          : (widget.kullaniciHesapTuru ==
                                    KullaniciHesapTuru.musteri
                                ? "musteri_hesapları"
                                : "")),
              ),
        appBar: aramaEtkin
            ? AppBar(
                automaticallyImplyLeading: false,
                flexibleSpace: aramaAppBar,
              )
            : AppBar(
                title: Text(
                  arama.isNotEmpty
                      ? "\"$arama\" Arama Sonuçları"
                      : (widget.kullaniciHesapTuru ==
                                KullaniciHesapTuru.yonetici
                            ? "Yönetici Hesapları"
                            : (widget.kullaniciHesapTuru ==
                                      KullaniciHesapTuru.personel
                                  ? "Personel Hesapları"
                                  : widget.kullaniciHesapTuru ==
                                        KullaniciHesapTuru.musteri
                                  ? "Müşteri Hesapları"
                                  : "Hesaplar")),
                ),
                actions: [
                  IconButton(
                    icon: Icon(CupertinoIcons.search),
                    onPressed: () {
                      _aramaDurumuDuzenle(true);
                    },
                  ),
                ],
              ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => KullaniciEkleDuzenleSayfasi(
                  kullaniciMain: widget.kullanici,
                  kullaniciHesapTuru: widget.kullaniciHesapTuru,
                  kullanicilariYenile: () async {
                    await _hesaplariGetir();
                  },
                ),
              ),
            );
          },
          child: Icon(Icons.add),
        ),
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: SizedBox(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: kullanicilar != null
                ? RefreshIndicator(
                    onRefresh: () async {
                      setState(() {
                        arama = "";
                      });
                      await _hesaplariGetir();
                    },
                    child: kullanicilar!.isEmpty
                        ? ListView.builder(
                            itemCount: 1,
                            itemBuilder: (context, index) {
                              return SizedBox(
                                width: MediaQuery.of(context).size.width,
                                height: MediaQuery.of(context).size.height,
                                child: Center(
                                  child: Text("Henüz bir hesap eklenmemiş."),
                                ),
                              );
                            },
                          )
                        : ListView.builder(
                            itemCount: kullanicilar!.length,
                            itemBuilder: (context, index) {
                              KullaniciModel kullanici = kullanicilar![index];
                              Color? renk = Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.color;
                              return ListTile(
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                    color: Colors.black,
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                title: RichText(
                                  text: TextSpan(
                                    children: <TextSpan>[
                                      TextSpan(
                                        text: "Hesap Kodu: ",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: renk,
                                        ),
                                      ),
                                      TextSpan(
                                        text: kullanici.id.toString(),
                                        style: TextStyle(color: renk),
                                      ),
                                    ],
                                  ),
                                ),
                                subtitle: RichText(
                                  text: TextSpan(
                                    children: <InlineSpan>[
                                      TextSpan(
                                        text: "\nİsim: ",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: renk,
                                        ),
                                      ),
                                      TextSpan(
                                        text: kullanici.adSoyad,
                                        style: TextStyle(color: renk),
                                      ),
                                      TextSpan(
                                        text: "\nKullanıcı Adı: ",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: renk,
                                        ),
                                      ),
                                      TextSpan(
                                        text: kullanici.kullaniciAdi,
                                        style: TextStyle(color: renk),
                                      ),
                                      if (widget.kullaniciHesapTuru !=
                                          KullaniciHesapTuru.musteri) ...[
                                        TextSpan(
                                          text: "\nTeknik Servis Elemanı: ",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: renk,
                                          ),
                                        ),
                                        TextSpan(
                                          text: kullanici.teknikservis
                                              ? "Evet"
                                              : "Hayır",
                                          style: TextStyle(color: renk),
                                        ),
                                        TextSpan(
                                          text: "\nŞifreler: ",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: renk,
                                          ),
                                        ),
                                        TextSpan(
                                          text: kullanici.sifreler
                                              ? "Evet"
                                              : "Hayır",
                                          style: TextStyle(color: renk),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                trailing: kullanici.id != widget.kullanici.id
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          IconButton(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      KullaniciEkleDuzenleSayfasi(
                                                        kullaniciMain:
                                                            widget.kullanici,
                                                        kullaniciHesapTuru: widget
                                                            .kullaniciHesapTuru,
                                                        kullaniciModel:
                                                            kullanici,
                                                        kullanicilariYenile: () async {
                                                          await _hesaplariGetir();
                                                        },
                                                      ),
                                                ),
                                              );
                                            },
                                            icon: Icon(CupertinoIcons.pen),
                                          ),
                                          IconButton(
                                            onPressed: () {
                                              _kullaniciSil(kullanici.id);
                                            },
                                            icon: Icon(CupertinoIcons.delete),
                                          ),
                                        ],
                                      )
                                    : null,
                              );
                            },
                          ),
                  )
                : Center(child: CircularProgressIndicator()),
          ),
        ),
      ),
    );
  }

  Future<void> _hesaplariGetir() async {
    setState(() {
      kullanicilar = null;
    });
    List<KullaniciModel> kullanicilarTemp =
        await BiltekPost.of(widget.kullanici.auth).kullanicilariGetir(
          kullaniciTuru: widget.kullaniciHesapTuru.index.toString(),
          arama: arama.isNotEmpty ? arama : null,
        );

    setState(() {
      kullanicilar = kullanicilarTemp;
    });
  }

  void _kullaniciSil(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Hesap Sil"),
          content: Text("Bu hesabı silmek istediğinize emin misiniz?"),
          actions: [
            TextButton(
              onPressed: () async {
                NavigatorState navigatorState = Navigator.of(context);
                navigatorState.pop();
                bool sil = await BiltekPost.of(widget.kullanici.auth)
                    .kullaniciSil(id: id);
                if (sil) {
                  await _hesaplariGetir();
                } else {
                  if (context.mounted) {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text("Hesap silinemedi."),
                        content: Text(
                          "Hesap silinirken bir hata oluştu. Lütfen daha sonra tekrar deneyin.",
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
              },
              child: Text("Evet"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Hayır"),
            ),
          ],
        );
      },
    );
  }

  void _aramaDurumuDuzenle(bool durum, {bool klavyeYoluyla = false}) async {
    setState(() {
      aramaEtkin = durum;
    });
    if (durum) {
      Future.delayed(Duration(milliseconds: 100), () {
        if (mounted) {
          FocusScopeNode focusScopeNode = FocusScope.of(context);
          if (focusScopeNode.hasFocus) {
            SystemChannels.textInput.invokeMethod("TextInput.show");
          }
          focusScopeNode.requestFocus(aramaAppBar?.searchbarFocus);
        }
      });
    } else {
      if (klavyeYoluyla) {
      } else {
        setState(() {
          arama = "";
        });
        await _hesaplariGetir();
      }
    }
  }
}
