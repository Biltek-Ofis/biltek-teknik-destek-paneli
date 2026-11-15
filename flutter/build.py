#!/usr/bin/env python3

import os
import sys
import argparse
import re
from dotenv import load_dotenv
from datetime import date
from pathlib import Path
import subprocess, shutil

skip_android_dependency_validation = False

load_dotenv()

ENV_DOSYASI = ".env"

ANDROID_STORE_PASSWORD=os.getenv("ANDROID_STORE_PASSWORD")
ANDROID_KEY_PASSWORD=os.getenv("ANDROID_KEY_PASSWORD")
ANDROID_KEY_ALIAS=os.getenv("ANDROID_KEY_ALIAS")
ANDROID_STORE_FILE=os.getenv("ANDROID_STORE_FILE")
keyStoreOlusturuldu = False

WEB_BUILD_DIR = Path("build/web")

def update_build_date(file_path: str = ENV_DOSYASI) -> None:
    path = Path(file_path)
 
    if not path.exists():
        raise FileNotFoundError(f"'{file_path}' bulunamadı.")
 
    today = date.today().strftime("%Y-%m-%d")
    content = path.read_text(encoding="utf-8")
 
    new_content, update_count = re.subn(
        r'^(SURUM_TARIHI=").*?(")',
        rf'\g<1>{today}\g<2>',
        content,
        flags=re.MULTILINE,
    )
 
    if update_count == 0:
        print("\033[33mSURUM_TARIHI anahtarı .env dosyasında bulunamadı. Yenisi oluşturulacak.\033[0m")
        path.write_text(f"{content}\nSURUM_TARIHI=\"{today}\"", encoding="utf-8")
    else:
        path.write_text(new_content, encoding="utf-8")
    print(f"\033[32mSURUM_TARIHI '{today}' olarak güncellendi.\033[0m")

def system2(cmd):
    print(f"Komut calistiriliyor: {cmd}")
    exit_code = os.system(cmd)
    if exit_code != 0:
        sys.stderr.write(f"Error occurred when executing: `{cmd}`. Exiting.\n")
        sys.exit(-1)

def get_flutter_version():
    flutter_path = shutil.which("flutter")
    result = subprocess.run(
        [flutter_path, "--version"],
        capture_output=True,
        text=True,
        check=True
    )

    match = re.search(
        r"Flutter (\d+)\.(\d+)\.(\d+)",
        result.stdout
    )

    if not match:
        raise RuntimeError("Flutter versiyonu tespit edilemedi!")

    return tuple(map(int, match.groups()))

def make_parser():
    parser = argparse.ArgumentParser(description='Build script.')
    parser.add_argument(
        '-v',
        '--verbose',
        action='store_true',
        help='Derleme loglarını detaylı gösterir'
    )
    parser.add_argument(
        '--apk',
        action='store_true',
        help='APK Derle'
    )
    parser.add_argument(
        '--bundle',
        action='store_true',
        help='Play Store için Bundle derleme'
    )
    parser.add_argument(
        '--web',
        action='store_true',
        help='Web versiyonu derleme'
    )
    parser.add_argument(
        '--web-hash',
        action='store_true',
        help='Web versiyonu icin hash ayar dosyalarini olusturur. Daha fazla bilgi icin README.md okuyun.'
    )
    parser.add_argument(
        '--base-href',
        type=str,
        default='/',
        help='Web build için ana dizini belirtin değeri. '
        '\nhttps://example.com/m/ şeklindeyse --base-href /m/ olarak verilmelidir.'
        '\nDeğer verilmezse varsayılan "/" olarak ayarlanır.'
    )
    parser.add_argument(
        '--all',
        action='store_true',
        help='Tüm desteklenen platformlar için derleme yapar.'
    )
    parser.add_argument(
        '--release',
        action='store_true',
        help='Tüm desteklenen platformlar için derleme yapar.'
    )
    parser.add_argument(
        '--run',
        type=str,
        nargs='?',
        const='default',
        default=None,
        help='Belirtilen cihazda uygulamayı çalıştır. (Örneğin: --run windows, --run chrome)'
            '\nBoş değer verilirse varsayılan cihazda çalıştırır.'
    )
    return parser

def clean_web_files():
    print("Gereksiz dosyalar siliniyor.")
    files_to_clean = {
        "firebase-variables.js.example"
    }

    for file_name in files_to_clean:
        file_path = WEB_BUILD_DIR / file_name

        if file_path.is_file():
            file_path.unlink()
            print(f"Silindi: {file_name}")

def main():
    global ANDROID_STORE_FILE, keyStoreOlusturuldu
    parser = make_parser()
    args = parser.parse_args()
    calisti = False
    if args.all:
        args.apk = True
        args.bundle = True
        args.web = True
        args.web_hash = False
    
    if args.release:
        args.apk = False
        args.bundle = True
        args.web = True
        args.web_hash = False

    if args.all and args.release:
        print("\033[33mNot: --all ve --release seçenekleri birlikte kullanıldığında sadece Play Store için Bundle ve Web derlemesi yapılır. APK derlemesi yapılmaz.\033[0m")
    ekArgs = ""
    if args.verbose:
        ekArgs += " -v"
    ekArgsAndroid = ekArgs
    if skip_android_dependency_validation:
        ekArgsAndroid += " --android-skip-build-dependency-validation"
    if args.apk or args.bundle or args.run:
        check_keystore = False
        if check_keystore and not all([
            ANDROID_STORE_PASSWORD,
            ANDROID_KEY_PASSWORD,
            ANDROID_KEY_ALIAS,
            ANDROID_STORE_FILE
        ]):
            print("\033[31mHata: Android imzalama bilgileri eksik!\033[0m")
            return
        if ANDROID_STORE_FILE and not keyStoreOlusturuldu:
            ANDROID_STORE_FILE = ANDROID_STORE_FILE.replace("\\", "\\\\")
        keyStoreOlusturuldu = True
        keypropertieslocation = r"android/key.properties"
        with open(keypropertieslocation, "w", encoding="utf-8") as keyproperties:
            keyproperties.write("""storePassword={0}
keyPassword={1}
keyAlias={2}
storeFile={3}
""".format(
        ANDROID_STORE_PASSWORD if ANDROID_STORE_PASSWORD else "placeholder",
        ANDROID_KEY_PASSWORD if ANDROID_KEY_PASSWORD else "placeholder",
        ANDROID_KEY_ALIAS if ANDROID_KEY_ALIAS else "placeholder",
        ANDROID_STORE_FILE if ANDROID_STORE_FILE else "placeholder"
    ))

    if args.apk:
        if not calisti:
            update_build_date()
        calisti = True
        print("APK derleniyor...")
        system2(f"flutter build apk{ekArgsAndroid} --dart-define-from-file=.env")
    if args.bundle:
        if not calisti:
            update_build_date()
        calisti = True
        print("Play Store için Bundle derleniyor...")
        system2(f"flutter build appbundle{ekArgsAndroid} --dart-define-from-file=.env --release --obfuscate --split-debug-info ./split-debug-info")
    if args.web:
        if not calisti:
            update_build_date()
        calisti = True
        print("Web versionu derleniyor...")
        flutter_version = get_flutter_version()
        run_cmd = f"flutter build web{ekArgs} --dart-define-from-file=.env --release"
        if flutter_version >= (3, 50, 0):
            run_cmd += f" --web-content-hash"
            print("\033[32mWeb content hash aktif.\033[0m")
        else:
            print("\033[33mWeb content hash desteklenmeyen flutter surumu, lütfen 3.50.0 ve sonrasini kullanin.\033[0m")
        run_cmd += f" --base-href \"{args.base_href}\""
        system2(run_cmd)
        clean_web_files()
        if flutter_version >= (3, 50, 0):
            system2(f"dart run tool/cache_config_generator.dart")
            print("\033[33mDosyalari yuklemeden once. Hash'li dosyalarininiz karismamasi icin onceki dosyalarinizi silin.\033[0m")
        args.web_hash = False
        klasor_adi = Path("build/web")
        print(f"Build konumu: \033[32m{klasor_adi}\033[0m")


    if args.web_hash:
        calisti = True
        flutter_version = get_flutter_version()
        if flutter_version >= (3, 50, 0):
            print("\033[32mWeb content hash aktif.\033[0m")
            system2(f"dart run tool/cache_config_generator.dart")
        else:
            print("\033[33mWeb content hash desteklenmeyen flutter surumu, lütfen 3.50.0 ve sonrasini kullanin.\033[0m")

    if args.run is not None:
        if not calisti:
            update_build_date()
        calisti = True
        run_cmd = f"flutter run"
        run_cmd += ekArgsAndroid
        if args.run == "default":
            print("Uygulama varsayılan cihazda çalıştırılıyor...")
        else:
            print(f"Uygulama '{args.run}' cihazında çalıştırılıyor...")
            run_cmd += f" -d \"{args.run}\""
        run_cmd += " --dart-define-from-file=.env"
        system2(run_cmd)
    if calisti:
        print("\033[32mİşlem tamamlandı.\033[0m")
    else:
        print("\033[31mHiçbir işlem seçilmedi. Lütfen en az bir seçenek belirtin. Yardım için --help kullanın.\033[0m")
if __name__ == "__main__":
    main() 
