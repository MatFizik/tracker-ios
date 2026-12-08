#!/bin/sh
# Генерирует Generated/Strings+Generated.swift из файлов локализации.
# Запускается фазой сборки «SwiftGen» перед компиляцией.
# SwiftGen подключён к проекту Swift-пакетом: при первой сборке собираем его утилиту из исходников пакета.

set -e

DERIVED_ROOT="${BUILD_DIR%/Build/*}"
SWIFTGEN_PACKAGE="$DERIVED_ROOT/SourcePackages/checkouts/SwiftGen"
SWIFTGEN_BUILD="$DERIVED_ROOT/SourcePackages/swiftgen-build"
SWIFTGEN="$SWIFTGEN_BUILD/release/swiftgen"

if [ ! -d "$SWIFTGEN_PACKAGE" ]; then
    echo "error: пакет SwiftGen не найден. Выполните File > Packages > Resolve Package Versions"
    exit 1
fi

if [ ! -x "$SWIFTGEN" ]; then
    echo "Сборка утилиты SwiftGen (только при первой сборке)..."
    # Чистое окружение: иначе swift build возьмёт SDK симулятора из настроек сборки Xcode
    # Вывод сборки пишем в лог, чтобы предупреждения из исходников SwiftGen не попадали в Xcode
    SWIFTGEN_LOG="$SWIFTGEN_BUILD/build.log"
    mkdir -p "$SWIFTGEN_BUILD"
    if ! env -i PATH="/usr/bin:/bin" HOME="$HOME" DEVELOPER_DIR="$DEVELOPER_DIR" \
        xcrun --sdk macosx swift build -c release \
        --package-path "$SWIFTGEN_PACKAGE" \
        --scratch-path "$SWIFTGEN_BUILD" \
        --product swiftgen > "$SWIFTGEN_LOG" 2>&1; then
        cat "$SWIFTGEN_LOG"
        echo "error: не удалось собрать SwiftGen, подробности в $SWIFTGEN_LOG"
        exit 1
    fi
fi

cd "$SRCROOT"
mkdir -p Generated
"$SWIFTGEN" config run --config swiftgen.yml
