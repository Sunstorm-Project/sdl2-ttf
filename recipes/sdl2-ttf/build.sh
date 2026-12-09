PKG_CODE="SSTsdttf"
VERSION="2.24.0"
URL="https://github.com/libsdl-org/SDL_ttf/releases/download/release-2.24.0/SDL2_ttf-2.24.0.tar.gz"
SHA256="0b2bf1e7b6568adbdbc9bb924643f79d9dedafe061fa1ed687d1d9ac4e453bfd"

build_sdl2_ttf() {
    banner "Building: SDL2_ttf ${VERSION}"
    local staging_destination="${STAGING}/sdl2-ttf"
    rm -rf "$staging_destination" "${WORK}/SDL2_ttf-${VERSION}"

    ensure_deps sdl2-ttf

    download "${URL}" "${SOURCES}/SDL2_ttf-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/SDL2_ttf-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/SDL2_ttf-${VERSION}.tar.gz"

    std_cross_build sdl2-ttf "${WORK}/SDL2_ttf-${VERSION}" "$staging_destination" \
        --disable-freetype-builtin \
        --disable-harfbuzz \
        --disable-harfbuzz-builtin \
        SDL_CFLAGS="-I${SYSROOT}${PREFIX}/include/SDL2" \
        SDL_LIBS="-lSDL2" \
        FT2_CFLAGS="-I${SYSROOT}${PREFIX}/include/freetype2" \
        FT2_LIBS="-lfreetype"

    # Stage headers, libs, and pkgconfig for downstream
    cp -rP "${staging_destination}${PREFIX}/lib"/libSDL2_ttf*.so* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -rP "${staging_destination}${PREFIX}/lib"/libSDL2_ttf*.a   "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${staging_destination}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${staging_destination}${PREFIX}/lib/pkgconfig"/SDL2_ttf*.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/sdl2-ttf"
}
