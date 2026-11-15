import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:flutter_ringtone_player_plus/flutter_ringtone_player_plus.dart';
import 'package:provider/provider.dart';
import 'package:simple_barcode_scanner/screens/shared.dart';
import 'package:simple_barcode_scanner/simple_barcode_scanner.dart';
import 'package:universal_io/io.dart';

import '../ayarlar.dart';
import '../models/cihaz.dart';
import '../models/kullanici.dart';
import '../sayfalar/detaylar/detaylar.dart';
import '../utils/assets.dart';
import '../utils/barkod_okuyucu.dart';
import '../utils/buttons.dart';
import '../utils/common.dart';
import '../utils/islemler.dart';
import '../utils/my_notifier.dart';
import '../utils/notification.dart';
import '../utils/post.dart';
import '../utils/secure_storage.dart';
import '../utils/types.dart';
import '../widgets/dizayn.dart';
import '../widgets/navigators.dart';
import 'ai_chat_page.dart';
import 'anasayfa.dart';
import 'ayarlar/ayarlar.dart';
import 'cihaz_durumu/cihaz_durumu_giris.dart';
import 'lisans/lisans.dart';
import 'lisans/versiyon.dart';
import 'yeni_cihaz.dart';

class CihazlarSayfasi extends StatefulWidget {
  const CihazlarSayfasi({
    super.key,
    required this.kullanici,
    required this.seciliSayfa,
    this.sorumlu,
  });
  final KullaniciAuthModel kullanici;
  final String seciliSayfa;
  final int? sorumlu;

  @override
  State<CihazlarSayfasi> createState() => _CihazlarSayfasiState();
}

class _CihazlarSayfasiState extends State<CihazlarSayfasi> {
  List<Cihaz>? cihazlar;

  ScrollController scrollController = ScrollController();
  bool cihazlarYukleniyor = false;
  int suankiIndex = 0;
  int suankiIndexTemp = 0;

  FocusNode searchbarFocus = FocusNode();
  String arama = "";
  bool aramaEtkin = false;
  Timer? debounce;

  AramaAppBar? aramaAppBar;

  StreamSubscription<bool>? keyboardSubscription;
  bool klavyeAcik = false;

  bool yukariKaydir = false;

  BarkodOkuyucu? barkodOkuyucu;

  bool chatEnabled = true;

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  void initState() {
    Future.delayed(Duration.zero, () async {
      await pcYenile();
    });
    scrollController.addListener(() async {
      if (scrollController.position.pixels > 50) {
        setState(() {
          yukariKaydir = true;
        });
      } else {
        setState(() {
          yukariKaydir = false;
        });
      }
      if (!cihazlarYukleniyor &&
          scrollController.position.pixels ==
              scrollController.position.maxScrollExtent) {
        try {
          biltekPrint("Max scroll");
          setState(() {
            cihazlarYukleniyor = true;
            suankiIndex += 1;
          });
          await _cihazlariYenile(sifirla: false);
          setState(() {
            cihazlarYukleniyor = false;
            suankiIndexTemp = suankiIndex;
          });
        } on Exception catch (e) {
          if (suankiIndex != suankiIndexTemp) {
            suankiIndex = suankiIndexTemp;
          }
          setState(() {
            cihazlarYukleniyor = false;
          });
          biltekPrint(e.toString());
        }
      }
    });
    Future.delayed(Duration.zero, () async {
      await _cihazlariYenile();
    });
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      NativeNotification.bildirimBaslat(context, kullanici: widget.kullanici);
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
    scrollController.dispose();
    NativeNotification.unregisterMessaging();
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
          await _cihazlariYenile();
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
        bool kapat = true;
        if (aramaEtkin || arama.isNotEmpty) {
          _aramaDurumuDuzenle(false);
          kapat = false;
          await _cihazlariYenile();
        }

        if (kapat) {
          SystemChannels.platform.invokeMethod('SystemNavigator.pop');
          //Navigator.of(context).pop(result);
        }
      },
      child: Consumer<MyNotifier>(
        builder: (context, MyNotifier myNotifier, child) {
          return Scaffold(
            key: scaffoldKey,
            drawer: aramaEtkin
                ? null
                : biltekDrawer(
                    context,
                    kullanici: widget.kullanici,
                    seciliSayfa: widget.seciliSayfa,
                  ),
            appBar: aramaEtkin
                ? AppBar(flexibleSpace: aramaAppBar)
                : AppBar(
                    automaticallyImplyLeading: false,
                    title: Text(
                      arama.isNotEmpty
                          ? "\"$arama\" Arama Sonuçları"
                          : widget.seciliSayfa == "Anasayfa"
                          ? "Biltek Teknik Servis"
                          : widget.seciliSayfa,
                    ),
                    actions: [
                      IconButton(
                        icon: Icon(CupertinoIcons.search),
                        onPressed: () {
                          _aramaDurumuDuzenle(true);
                        },
                      ),
                      if (chatEnabled)
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => YeniCihazSayfasi(
                                  kullanici: widget.kullanici,
                                  cihazlariYenile: () async {
                                    await _cihazlariYenile();
                                  },
                                ),
                              ),
                            );
                          },
                          icon: Icon(CupertinoIcons.add),
                        ),
                    ],
                  ),
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: klavyeAcik
                ? null
                : BiltekBottomNavigationBar(
                    items: [
                      BottomNavigationBarItem(
                        icon: Icon(CupertinoIcons.line_horizontal_3),
                        label: "Menü",
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(CupertinoIcons.qrcode),
                        label: "Barkod Tara",
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(CupertinoIcons.search),
                        label: "Cihaz Ara",
                      ),
                      BottomNavigationBarItem(
                        icon: Icon(CupertinoIcons.gear),
                        label: "Ayarlar",
                      ),
                    ],
                    selectedItemColor: Theme.of(context)
                        .appBarTheme
                        .iconTheme
                        ?.color,
                    onTap: (index) async {
                      biltekPrint("Index: $index");
                      switch (index) {
                        case 0:
                          biltekPrint("Index burasi $aramaEtkin");
                          scaffoldKey.currentState?.openDrawer();
                          break;
                        case 1:
                          await barkodTara(
                            context,
                            kullanici: widget.kullanici,
                            cihazlariYenile: () async {
                              await _cihazlariYenile();
                            },
                            pcYenile: () async {
                              await pcYenile();
                            },
                          );
                          break;
                        case 2:
                          _aramaDurumuDuzenle(true);
                          break;
                        case 3:
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => AyarlarSayfasi(
                                pcYenile: pcYenile,
                                kullanici: widget.kullanici,
                              ),
                            ),
                          );
                          break;
                      }
                    },
                  ),
            floatingActionButtonLocation: chatEnabled
                ? FloatingActionButtonLocation.endFloat
                : FloatingActionButtonLocation.centerDocked,
            extendBody: true,
            floatingActionButton: klavyeAcik
                ? null
                : (chatEnabled
                      ? FloatingActionButton(
                          heroTag: "chat_fab",
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    AIChatPage(kullanici: widget.kullanici),
                              ),
                            );
                          },
                          shape: const CircleBorder(),
                          backgroundColor: Colors.green,
                          child: Icon(
                            CupertinoIcons.sparkles,
                            color: Colors.white,
                          ),
                        )
                      : FloatingActionButton(
                          shape: const CircleBorder(),
                          onPressed: () {
                            if (yukariKaydir) {
                              scrollController.animateTo(
                                0,
                                duration: Duration(seconds: 1),
                                curve: Curves.bounceIn,
                              );
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => YeniCihazSayfasi(
                                    kullanici: widget.kullanici,
                                    cihazlariYenile: () async {
                                      await _cihazlariYenile();
                                    },
                                  ),
                                ),
                              );
                            }
                          },
                          backgroundColor: Theme.of(context)
                              .appBarTheme
                              .backgroundColor,
                          child: Icon(
                            yukariKaydir
                                ? CupertinoIcons.arrow_up
                                : CupertinoIcons.add,
                            color:
                                Theme.of(context)
                                    .appBarTheme
                                    .iconTheme
                                    ?.color ??
                                Colors.white,
                          ),
                        )),
            body: SafeArea(
              child: Container(
                decoration: BoxDecoration(color: Colors.white),
                width: MediaQuery.of(context).size.width,
                child: cihazlar == null
                    ? Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: () async {
                          setState(() {
                            arama = "";
                          });
                          await _cihazlariYenile();
                        },
                        child: ListView.builder(
                          itemCount: cihazlar!.length,
                          controller: scrollController,
                          physics: AlwaysScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            Cihaz cihaz = cihazlar![index];
                            Color? renkTemp = Islemler.yaziRengi(
                              cihaz.guncelDurumRenk,
                            );
                            return SectionCard(
                              darkTheme: false,
                              backgroundColor: Islemler.arkaRenk(
                                cihaz.guncelDurumRenk,
                              ),
                              padding: EdgeInsets.symmetric(
                                vertical: 0,
                                horizontal: 0,
                              ),
                              children: [
                                ListTile(
                                  title: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      InfoTileList(
                                        label: "Servis No",
                                        value: cihaz.servisNo.toString(),
                                        textColor: renkTemp,
                                      ),
                                      InfoTileList(
                                        label: "Müşteri Adı",
                                        value: cihaz.musteriAdi,
                                        textColor: renkTemp,
                                      ),
                                      InfoTileList(
                                        label: "Cihaz Tür",
                                        value: cihaz.cihazTuru,
                                        textColor: renkTemp,
                                      ),
                                      if (widget.sorumlu == null)
                                        InfoTileList(
                                          label: "Sorumlu",
                                          value: cihaz.sorumlu,
                                          textColor: renkTemp,
                                        ),
                                      InfoTileList(
                                        label: "Cihaz",
                                        value:
                                            "${cihaz.cihaz}${(cihaz.cihazModeli.isNotEmpty ? " ${cihaz.cihazModeli}" : "")}",
                                        textColor: renkTemp,
                                      ),
                                      InfoTileList(
                                        label: "Giriş Tarihi",
                                        value: cihaz.tarih,
                                        textColor: renkTemp,
                                      ),
                                    ],
                                  ),
                                  subtitle: Text(
                                    cihaz.guncelDurumText.toString(),
                                    style: TextStyle(color: renkTemp),
                                  ),
                                  trailing: PrimaryButton(
                                    width: 40,
                                    height: 40,
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => DetaylarSayfasi(
                                            kullanici: widget.kullanici,
                                            no: cihaz.servisNo,
                                            cihazlariYenile: () async {
                                              await _cihazlariYenile();
                                            },
                                          ),
                                        ),
                                      );
                                    },
                                    icon: Icons.list_alt,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _cihazlariYenile({bool sifirla = true}) async {
    if (sifirla) {
      setState(() {
        suankiIndex = 0;
        suankiIndexTemp = 0;
      });
    }
    List<Cihaz> cihazlarTemp = await BiltekPost.of(widget.kullanici.auth)
        .cihazlariGetir(
          sorumlu: widget.sorumlu,
          arama: arama.isNotEmpty ? arama : null,
          offset: suankiIndex * 50,
        );
    if (mounted) {
      setState(() {
        if (sifirla) {
          cihazlar = cihazlarTemp;
        } else {
          cihazlar ??= [];
          cihazlar?.addAll(cihazlarTemp);
        }
      });
    } else {
      if (sifirla) {
        cihazlar = cihazlarTemp;
      } else {
        cihazlar ??= [];
        cihazlar?.addAll(cihazlarTemp);
      }
    }
  }

  Future<void> pcYenile() async {
    BarkodOkuyucu? barkodOkuyucuTemp = await BarkodOkuyucu.getir();
    if (mounted) {
      setState(() {
        barkodOkuyucu = barkodOkuyucuTemp;
      });
    } else {
      barkodOkuyucu = barkodOkuyucuTemp;
    }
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
        await _cihazlariYenile();
      }
    }
  }
}

class CihazNo {
  BuildContext context;
  CihazNo._(this.context);

  factory CihazNo.of(BuildContext context) {
    return CihazNo._(context);
  }

  Future<void> ac({
    required int no,
    required KullaniciAuthModel kullanici,
    required VoidCallback cihazlariYenile,
    bool bilgisayardaAc = true,
  }) async {
    if (kullanici.musteri) {
      acMusteri(no: no);
      return;
    }
    NavigatorState navigatorState = Navigator.of(context);

    if (bilgisayardaAc) {
      await BiltekPost.bilgisayardaAc(kullaniciID: kullanici.id, no: no);
    }
    navigatorState.push(
      MaterialPageRoute(
        builder: (context) => DetaylarSayfasi(
          kullanici: kullanici,
          no: no,
          cihazlariYenile: () {
            cihazlariYenile.call();
          },
        ),
      ),
    );
    if (bilgisayardaAc) {
      BarkodOkuyucu? barkodOkuyucu = await BarkodOkuyucu.getir();
      await barkodOkuyucu?.no(no);
    }
  }

  Future<void> acMusteri({required int no, bool bilgisayardaAc = true}) async {
    NavigatorState navigatorState = Navigator.of(context);

    navigatorState.push(
      MaterialPageRoute(builder: (context) => CihazDurumuGiris(no: no)),
    );
  }

  Future<void> qrAc({
    required String qr,
    required KullaniciAuthModel kullanici,
    required VoidCallback cihazlariYenile,
  }) async {
    try {
      if (isValidCihaz(qr)) {
        final ts = noFromUrl(qr);
        int no = int.parse(ts);
        await ac(
          no: no,
          kullanici: kullanici,
          cihazlariYenile: cihazlariYenile,
        );
      }
    } on Exception catch (e) {
      biltekPrint(e.toString());
      if (context.mounted) {
        barkodGecersiz(context);
      }
    }
  }

  Future<void> qrAcMusteri({required String qr}) async {
    try {
      if (isValidCihaz(qr)) {
        final ts = noFromUrl(qr);
        int no = int.parse(ts);
        await acMusteri(no: no);
      }
    } on Exception catch (e) {
      biltekPrint(e.toString());
      if (context.mounted) {
        barkodGecersiz(context);
      }
    }
  }

  bool isValidCihaz(String qr) {
    return qr.startsWith(Ayarlar.cihazDurumu) ||
        qr.startsWith(Ayarlar.cihazDurumuDeep);
  }

  String noFromUrl(String qr) {
    final ts = qr
        .replaceAll(Ayarlar.cihazDurumu, "")
        .replaceAll(Ayarlar.cihazDurumuDeep, "")
        .replaceAll("/", "");
    return ts;
  }
}

void barkodGecersiz(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text("QR/Barkod Geçersiz"),
        content: Text("Taranan QR/Barkod geçersiz."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("Kapat"),
          ),
        ],
      );
    },
  );
}

bool malzemeTeslimiAktif =
    false; // TODO: Malzeme teslim sayfası aktif edilince burası kaldırılacak
Drawer biltekDrawer(
  BuildContext context, {
  required KullaniciAuthModel kullanici,
  String seciliSayfa = "",
}) {
  EdgeInsetsGeometry titlePadding = EdgeInsets.symmetric(
    vertical: 0,
    horizontal: 8,
  );
  EdgeInsetsGeometry linkPadding = EdgeInsets.symmetric(
    vertical: 0,
    horizontal: 6,
  );
  return Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: [
        DrawerHeader(child: Image.asset(BiltekAssets.logo)),
        SizedBox(height: 5),
        SizedBox(
          width: MediaQuery.of(context).size.width,
          child: Container(
            alignment: Alignment.topCenter,
            child: Text(kullanici.adSoyad),
          ),
        ),
        SizedBox(height: 5),
        if (kullanici.yonetici && Ayarlar.lisansEtkin)
          ListTile(
            contentPadding: titlePadding,
            title: const Text(
              "Teknik Servis",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ListTile(
          contentPadding: linkPadding,
          title: const Text("Anasayfa"),
          selected: seciliSayfa == "Anasayfa",
          onTap: () {
            Navigator.pop(context);
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) =>
                    Anasayfa(sayfa: "anasayfa", kullanici: kullanici),
              ),
              (route) => false,
            );
          },
        ),
        if (kullanici.teknikservis)
          ListTile(
            contentPadding: linkPadding,
            title: const Text("Cihazlarım"),
            selected: seciliSayfa == "Cihazlarım",
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) =>
                      Anasayfa(sayfa: "cihazlarim", kullanici: kullanici),
                ),
                (route) => false,
              );
            },
          ),
        if (!kullanici.musteri)
          ListTile(
            contentPadding: linkPadding,
            title: const Text("Notlar"),
            selected: seciliSayfa == "notlar",
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      Anasayfa(sayfa: "notlar", kullanici: kullanici),
                ),
              );
            },
          ),
        if (!kullanici.musteri && (kullanici.yonetici || kullanici.sifreler))
          ListTile(
            contentPadding: linkPadding,
            title: const Text("Şifreler"),
            selected: seciliSayfa == "sifreler",
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      Anasayfa(sayfa: "sifreler", kullanici: kullanici),
                ),
              );
            },
          ),
        if (!kullanici.musteri && malzemeTeslimiAktif)
          ListTile(
            contentPadding: linkPadding,
            title: const Text("Malzeme Teslimi"),
            selected: seciliSayfa == "malzeme_teslimi",
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      Anasayfa(sayfa: "malzeme_teslimi", kullanici: kullanici),
                ),
              );
            },
          ),
        ListTile(
          contentPadding: linkPadding,
          title: const Text("Çağrı Kayıtları"),
          selected: seciliSayfa == "Çağrı Kayıtları",
          onTap: () {
            Navigator.pop(context);
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) =>
                    Anasayfa(sayfa: "cagri", kullanici: kullanici),
              ),
              (route) => false,
            );
          },
        ),
        if (kullanici.yonetici && Ayarlar.lisansEtkin)
          ListTile(
            contentPadding: titlePadding,
            title: const Text(
              "Lisanslar",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        if (kullanici.yonetici && Ayarlar.lisansEtkin)
          ListTile(
            contentPadding: linkPadding,
            title: const Text("Lisansları Yönet"),
            selected: seciliSayfa == "Lisanslar",
            onTap: seciliSayfa != "Lisanslar"
                ? () {
                    Navigator.pop(context);
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) =>
                            LisansSayfasi(kullanici: kullanici),
                      ),
                      (route) => false,
                    );
                  }
                : null,
          ),
        if (kullanici.yonetici && Ayarlar.lisansEtkin)
          ListTile(
            contentPadding: linkPadding,
            title: const Text("Versiyonları Yönet"),
            selected: seciliSayfa == "Versiyonlar",
            onTap: seciliSayfa != "Versiyonlar"
                ? () {
                    Navigator.pop(context);
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) =>
                            VersiyonSayfasi(kullanici: kullanici),
                      ),
                      (route) => false,
                    );
                  }
                : null,
          ),
        if (kullanici.yonetici)
          ListTile(
            contentPadding: titlePadding,
            title: const Text(
              "Yönetim",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        if (kullanici.yonetici) ...[
          ListTile(
            contentPadding: linkPadding,
            title: const Text("Yönetici Hesapları"),
            selected: seciliSayfa == "Yönetici Hesapları",
            onTap: seciliSayfa != "Yönetici Hesapları"
                ? () {
                    Navigator.pop(context);
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => Anasayfa(
                          sayfa: "yönetici_hesapları",
                          kullanici: kullanici,
                        ),
                      ),
                      (route) => false,
                    );
                  }
                : null,
          ),
          ListTile(
            contentPadding: linkPadding,
            title: const Text("Personel Hesapları"),
            selected: seciliSayfa == "Personel Hesapları",
            onTap: seciliSayfa != "Personel Hesapları"
                ? () {
                    Navigator.pop(context);
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => Anasayfa(
                          sayfa: "personel_hesapları",
                          kullanici: kullanici,
                        ),
                      ),
                      (route) => false,
                    );
                  }
                : null,
          ),
          ListTile(
            contentPadding: linkPadding,
            title: const Text("Müşteri Hesapları"),
            selected: seciliSayfa == "Müşteri Hesapları",
            onTap: seciliSayfa != "Müşteri Hesapları"
                ? () {
                    Navigator.pop(context);
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => Anasayfa(
                          sayfa: "musteri_hesapları",
                          kullanici: kullanici,
                        ),
                      ),
                      (route) => false,
                    );
                  }
                : null,
          ),
        ],
      ],
    ),
  );
}

Future<void> barkodTara(
  BuildContext context, {
  required KullaniciAuthModel kullanici,
  required VoidCallback cihazlariYenile,
  required VoidCallback pcYenile,
  bool sadeceGiris = false,
}) async {
  CihazNo cihazNoCls = CihazNo.of(context);

  Navigator.push<String>(
    context,
    MaterialPageRoute(
      builder: (context) => BarcodeScanner(
        lineColor: "#ff6666",
        cancelButtonText: "İptal",
        isShowFlashIcon: true,
        scanType: ScanType.barcode,
        cameraFace: CameraFace.back,
        barcodeAppBar: const BarcodeAppBar(
          appBarTitle: 'Barkod Tara',
          centerTitle: false,
          enableBackButton: true,
          backButtonIcon: Icon(CupertinoIcons.arrow_left),
        ),
        delayMillis: 2000,
        scanFormat: ScanFormat.ALL_FORMATS,
        onScanned: (res) async {
          NavigatorState navigatorState = Navigator.of(context);
          if (!kIsWeb &&
              (Platform.isAndroid || Platform.isIOS) &&
              !sadeceGiris) {
            await RingtonePlayer().play(
              RingtoneSource.asset(BiltekAssets.barkod),
              options: const PlaybackOptions(
                volume: 0.5,
                looping: false,
                usage: SoundUsage.notification,
              ),
            );
          }
          Future.delayed(Duration(seconds: 1), () async {
            navigatorState.pop();
            biltekPrint("Sonuc: $res");
            if (sadeceGiris) {
              biltekPrint("Giriş sadece modunda tarandı: $res");
              if (res.isNotEmpty && res.startsWith("giris:")) {
                var splt = res.split(":");
                if (splt.length == 2) {
                  bool sonuc = await BiltekPost.of(kullanici.auth)
                      .barkodGiris(id: kullanici.id, qr: splt[1]);
                  if (sonuc) {
                    if (context.mounted) {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            title: Text("Giriş Başarılı"),
                            content: Icon(
                              CupertinoIcons.check_mark_circled,
                              color: Colors.green,
                              size: 50,
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: Text("Tamam"),
                              ),
                            ],
                          );
                        },
                      );
                    }
                  } else {
                    if (context.mounted) {
                      barkodGecersiz(context);
                    }
                  }
                } else {
                  if (context.mounted) {
                    barkodGecersiz(context);
                  }
                }
              } else {
                if (context.mounted) {
                  barkodGecersiz(context);
                }
              }
              return;
            }
            if (res.isNotEmpty && res != "-1" && cihazNoCls.isValidCihaz(res)) {
              cihazNoCls.qrAc(
                qr: res,
                kullanici: kullanici,
                cihazlariYenile: cihazlariYenile,
              );
            } else if (res.isNotEmpty &&
                res != "-1" &&
                res.split(":").length == 2) {
              var splt = res.split(":");
              switch (splt[0]) {
                case "servisNo":
                case "no":
                  try {
                    int no = int.parse(splt[1]);
                    await cihazNoCls.ac(
                      no: no,
                      kullanici: kullanici,
                      cihazlariYenile: cihazlariYenile,
                      bilgisayardaAc: false,
                    );
                  } on Exception catch (e) {
                    biltekPrint(e.toString());
                    if (context.mounted) {
                      barkodGecersiz(context);
                    }
                  }
                  break;
                default:
                  if ('.'.allMatches(splt[0]).length == 3) {
                    try {
                      await SecureStorage.setString(
                        SecureStorage.barkodIP,
                        splt[0],
                      );
                      await SecureStorage.setInt(
                        SecureStorage.barkodPort,
                        int.parse(splt[1]),
                      );
                      pcYenile.call();
                      if (context.mounted) {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: Text("Eşleştirme"),
                              content: Text(
                                "Windows uygulamasında yeşil onay resmi görüyorsanız işlem başarılı demektir.",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  child: Text("Tamam"),
                                ),
                              ],
                            );
                          },
                        );
                      }
                      BarkodOkuyucu? barkodOkuyucu =
                          await BarkodOkuyucu.getir();
                      await barkodOkuyucu?.eslestir();
                    } on Exception catch (e) {
                      biltekPrint(e.toString());
                      if (context.mounted) {
                        barkodGecersiz(context);
                      }
                    }
                  } else {
                    if (context.mounted) {
                      barkodGecersiz(context);
                    }
                  }
                  break;
              }
            } else {
              if (context.mounted) {
                barkodGecersiz(context);
              }
            }
            /*if (kDebugMode) {
            int servisNo2 = 2025000007;
            await BiltekPost.bilgisayardaAc(
              kullaniciID: kullanici.id,
              servisNo: servisNo2,
            );
            await Islemler.barkodOkuyucuAc(servisNo2.toString());
          }*/
          });
        },
      ),
    ),
  );
}
