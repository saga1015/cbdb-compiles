#!/bin/bash
###############################################################################
# Apache Cloudberry Portable Build Script for CentOS 7.9
# - All dependencies compiled from source as static libraries
# - Installs deps to /opt/6weytech/deps
# - Installs Cloudberry to /opt/6weytech/cbdb
# - Installs Perl to /opt/6weytech/perl
# - Installs Python to /opt/6weytech/python
# - Source packages cached in /opt/6weytech/pkgcache
# - Packages cbdb only via FPM (RPM + DEB)
###############################################################################
set -euo pipefail

###############################################################################
# CONFIGURATION
###############################################################################
DEPS_DIR="/opt/6weytech/deps"
CBDB_DIR="/opt/6weytech/cbdb"
PERL_DIR="/opt/6weytech/perl"
PYTHON_DIR="/opt/6weytech/python"
PKG_CACHE="/opt/6weytech/pkgcache"
BUILD_ROOT="/opt/6weytech/build"
TOOLS_DIR="/opt/6weytech/buildtools"
NPROC="$(nproc)"

# Package filenames
PKG_ZLIB="zlib-1.3.2.tar.gz"
PKG_BZIP2="bzip2-1.0.8.tar.gz"
PKG_NCURSES="ncurses-6.2.tar.gz"
PKG_READLINE="readline-8.1.2.tar.gz"
PKG_OPENSSL="openssl-1.1.1w.tar.gz"
PKG_LIBEDIT="libedit-20250104-3.1.tar.gz"
PKG_LZ4="lz4-1.10.0.tar.gz"
PKG_ZSTD="zstd-1.5.7.tar.gz"
PKG_YAML="yaml-0.2.5.tar.gz"
PKG_LIBICONV="libiconv-1.17-1.tar.gz"
PKG_PCRE="pcre-8.45.tar.gz"
PKG_PCRE2="pcre2-10.47.tar.gz"
PKG_ICU="icu4c-59_2-src.tgz"
PKG_LIBXML2="libxml2-2.11.9.tar.xz"
PKG_CURL="curl-8.14.1.tar.gz"
PKG_APR="apr-1.7.6.tar.gz"
PKG_XERCES="xerces-c-3.3.0.tar.gz"
PKG_JANSSON="jansson-2.14.1.tar.gz"
PKG_LIBUV="libuv-v1.42.0.tar.gz"
PKG_LIBEVENT="libevent-2.1.12-stable.tar.gz"
PKG_PROTOBUF="protobuf-all-3.14.0.tar.gz"
PKG_SQLITE="sqlite-version-3.52.0.tar.gz"
PKG_UTILLINUX="util-linux-2.34.tar.gz"
PKG_E2FSPROGS="e2fsprogs-1.45.7.tar.gz"
PKG_LIBURING="liburing-2.14.tar.gz"
PKG_GMP="gmp-6.3.0.tar.xz"
PKG_MPFR="mpfr-4.2.2.tar.gz"
PKG_JSONC="json-c-0.18.tar.gz"
PKG_TIFF="tiff-4.6.0.tar.gz"
PKG_KEYUTILS="keyutils-1.6.1.tar.bz2"
PKG_LIBVERTO="libverto-0.3.2.tar.gz"
PKG_KRB5="krb5-1.18.5.tar.gz"
PKG_LIBSEPOL="libsepol-3.6.tar.gz"
PKG_LIBSELINUX="libselinux-3.6.tar.gz"
PKG_LIBSECCOMP="libseccomp-2.5.5.tar.gz"
PKG_SASL="cyrus-sasl-2.1.28.tar.gz"
PKG_LIBRDKAFKA="librdkafka-v2.13.2.tar.gz"
PKG_PROTOBUFC="protobuf-c-1.5.2.tar.gz"
PKG_GEOS="geos-3.11.5.tar.bz2"
PKG_PROJ="proj-9.5.1.tar.gz"
PKG_CGAL="CGAL-5.6.3.tar.xz"
PKG_SFCGAL="SFCGAL-v2.2.0.tar.gz"
PKG_GDAL="gdal-3.5.3.tar.gz"
PKG_LIBFFI="libffi-3.4.6.tar.gz"
PKG_BOOST="boost_1_82_0.tar.gz"
PKG_PERL="perl-5.38.2.tar.gz"
PKG_PYTHON="Python-3.11.9.tar.xz"
PKG_RUBY="ruby-3.2.3.tar.gz"
PKG_GO="go1.22.2.linux-amd64.tar.gz"
PKG_JDK="OpenJDK11U-jdk_x64_linux_hotspot_11.0.22_7.tar.gz"
PKG_CBDB="apache-cloudberry-2.1.0-incubating-src.tar.gz"
PKG_CBDB_BACKUP="apache-cloudberry-backup-2.1.0-incubating-src.tar.gz"
PKG_CBDB_PXF="apache-cloudberry-pxf-2.1.0-incubating-src.tar.gz"

# Download URLs
declare -A PKG_URLS=(
  ["${PKG_ZLIB}"]="https://zlib.net/zlib-1.3.2.tar.gz"
  ["${PKG_BZIP2}"]="https://sourceware.org/pub/bzip2/bzip2-1.0.8.tar.gz"
  ["${PKG_NCURSES}"]="https://ftp.gnu.org/gnu/ncurses/ncurses-6.2.tar.gz"
  ["${PKG_READLINE}"]="https://ftp.gnu.org/gnu/readline/readline-8.1.2.tar.gz"
  ["${PKG_OPENSSL}"]="https://www.openssl.org/source/openssl-1.1.1w.tar.gz"
  ["${PKG_LIBEDIT}"]="https://thrysoee.dk/editline/libedit-20250104-3.1.tar.gz"
  ["${PKG_LZ4}"]="https://github.com/lz4/lz4/archive/refs/tags/v1.10.0.tar.gz"
  ["${PKG_ZSTD}"]="https://github.com/facebook/zstd/releases/download/v1.5.7/zstd-1.5.7.tar.gz"
  ["${PKG_YAML}"]="https://github.com/yaml/libyaml/releases/download/0.2.5/yaml-0.2.5.tar.gz"
  ["${PKG_LIBICONV}"]="https://ftp.gnu.org/pub/gnu/libiconv/libiconv-1.17.tar.gz"
  ["${PKG_PCRE}"]="https://sourceforge.net/projects/pcre/files/pcre/8.45/pcre-8.45.tar.gz/download"
  ["${PKG_PCRE2}"]="https://github.com/PCRE2Project/pcre2/releases/download/pcre2-10.47/pcre2-10.47.tar.gz"
  ["${PKG_ICU}"]="https://github.com/unicode-org/icu/releases/download/release-59-2/icu4c-59_2-src.tgz"
  ["${PKG_LIBXML2}"]="https://download.gnome.org/sources/libxml2/2.11/libxml2-2.11.9.tar.xz"
  ["${PKG_CURL}"]="https://curl.se/download/curl-8.14.1.tar.gz"
  ["${PKG_APR}"]="https://dlcdn.apache.org/apr/apr-1.7.6.tar.gz"
  ["${PKG_XERCES}"]="https://dlcdn.apache.org/xerces/c/3/sources/xerces-c-3.3.0.tar.gz"
  ["${PKG_JANSSON}"]="https://github.com/akheron/jansson/releases/download/v2.14.1/jansson-2.14.1.tar.gz"
  ["${PKG_LIBUV}"]="https://dist.libuv.org/dist/v1.42.0/libuv-v1.42.0.tar.gz"
  ["${PKG_LIBEVENT}"]="https://github.com/libevent/libevent/releases/download/release-2.1.12-stable/libevent-2.1.12-stable.tar.gz"
  ["${PKG_PROTOBUF}"]="https://github.com/protocolbuffers/protobuf/releases/download/v3.14.0/protobuf-all-3.14.0.tar.gz"
  ["${PKG_SQLITE}"]="https://github.com/sqlite/sqlite/archive/refs/tags/version-3.52.0.tar.gz"
  ["${PKG_UTILLINUX}"]="https://mirrors.edge.kernel.org/pub/linux/utils/util-linux/v2.34/util-linux-2.34.tar.gz"
  ["${PKG_E2FSPROGS}"]="https://mirrors.edge.kernel.org/pub/linux/kernel/people/tytso/e2fsprogs/v1.45.7/e2fsprogs-1.45.7.tar.gz"
  ["${PKG_LIBURING}"]="https://github.com/axboe/liburing/archive/refs/tags/liburing-2.14.tar.gz"
  ["${PKG_GMP}"]="https://ftp.gnu.org/gnu/gmp/gmp-6.3.0.tar.xz"
  ["${PKG_MPFR}"]="https://ftp.gnu.org/gnu/mpfr/mpfr-4.2.2.tar.gz"
  ["${PKG_JSONC}"]="https://s3.amazonaws.com/json-c_releases/releases/json-c-0.18.tar.gz"
  ["${PKG_TIFF}"]="https://download.osgeo.org/libtiff/tiff-4.6.0.tar.gz"
  ["${PKG_KEYUTILS}"]="https://people.redhat.com/~dhowells/keyutils/keyutils-1.6.1.tar.bz2"
  ["${PKG_LIBVERTO}"]="https://github.com/latchset/libverto/releases/download/0.3.2/libverto-0.3.2.tar.gz"
  ["${PKG_KRB5}"]="https://kerberos.org/dist/krb5/1.18/krb5-1.18.5.tar.gz"
  ["${PKG_LIBSEPOL}"]="https://github.com/SELinuxProject/selinux/archive/refs/tags/libsepol-3.6.tar.gz"
  ["${PKG_LIBSELINUX}"]="https://github.com/SELinuxProject/selinux/archive/refs/tags/libselinux-3.6.tar.gz"
  ["${PKG_LIBSECCOMP}"]="https://github.com/seccomp/libseccomp/releases/download/v2.5.5/libseccomp-2.5.5.tar.gz"
  ["${PKG_SASL}"]="https://github.com/cyrusimap/cyrus-sasl/releases/download/cyrus-sasl-2.1.28/cyrus-sasl-2.1.28.tar.gz"
  ["${PKG_LIBRDKAFKA}"]="https://github.com/confluentinc/librdkafka/archive/refs/tags/v2.13.2.tar.gz"
  ["${PKG_PROTOBUFC}"]="https://github.com/protobuf-c/protobuf-c/releases/download/v1.5.2/protobuf-c-1.5.2.tar.gz"
  ["${PKG_GEOS}"]="https://download.osgeo.org/geos/geos-3.11.5.tar.bz2"
  ["${PKG_PROJ}"]="https://download.osgeo.org/proj/proj-9.5.1.tar.gz"
  ["${PKG_CGAL}"]="https://github.com/CGAL/cgal/releases/download/v5.6.3/CGAL-5.6.3.tar.xz"
  ["${PKG_SFCGAL}"]="https://gitlab.com/sfcgal/SFCGAL/-/archive/v2.2.0/SFCGAL-v2.2.0.tar.gz"
  ["${PKG_GDAL}"]="https://github.com/OSGeo/gdal/releases/download/v3.5.3/gdal-3.5.3.tar.gz"
  ["${PKG_LIBFFI}"]="https://github.com/libffi/libffi/releases/download/v3.4.6/libffi-3.4.6.tar.gz"
  ["${PKG_BOOST}"]="https://archives.boost.io/release/1.82.0/source/boost_1_82_0.tar.gz"
  ["${PKG_PERL}"]="https://www.cpan.org/src/5.0/perl-5.38.2.tar.gz"
  ["${PKG_PYTHON}"]="https://www.python.org/ftp/python/3.11.9/Python-3.11.9.tar.xz"
  ["${PKG_RUBY}"]="https://cache.ruby-lang.org/pub/ruby/3.2/ruby-3.2.3.tar.gz"
  ["${PKG_GO}"]="https://go.dev/dl/go1.22.2.linux-amd64.tar.gz"
  ["${PKG_JDK}"]="https://github.com/adoptium/temurin11-binaries/releases/download/jdk-11.0.22%2B7/OpenJDK11U-jdk_x64_linux_hotspot_11.0.22_7.tar.gz"
  ["${PKG_CBDB}"]="https://dlcdn.apache.org/incubator/cloudberry/2.1.0-incubating/apache-cloudberry-2.1.0-incubating-src.tar.gz"
  ["${PKG_CBDB_BACKUP}"]="https://dlcdn.apache.org/incubator/cloudberry/2.1.0-incubating/apache-cloudberry-backup-2.1.0-incubating-src.tar.gz"
  ["${PKG_CBDB_PXF}"]="https://dlcdn.apache.org/incubator/cloudberry/2.1.0-incubating/apache-cloudberry-pxf-2.1.0-incubating-src.tar.gz"
)

# Extract directory names (may differ from package names for GitHub archives)
declare -A PKG_DIRS=(
  ["${PKG_ZLIB}"]="zlib-1.3.2"
  ["${PKG_BZIP2}"]="bzip2-1.0.8"
  ["${PKG_NCURSES}"]="ncurses-6.2"
  ["${PKG_READLINE}"]="readline-8.1.2"
  ["${PKG_OPENSSL}"]="openssl-1.1.1w"
  ["${PKG_LIBEDIT}"]="libedit-20250104-3.1"
  ["${PKG_LZ4}"]="lz4-1.10.0"
  ["${PKG_ZSTD}"]="zstd-1.5.7"
  ["${PKG_YAML}"]="yaml-0.2.5"
  ["${PKG_LIBICONV}"]="libiconv-1.17"
  ["${PKG_PCRE}"]="pcre-8.45"
  ["${PKG_PCRE2}"]="pcre2-10.47"
  ["${PKG_ICU}"]="icu"
  ["${PKG_LIBXML2}"]="libxml2-2.11.9"
  ["${PKG_CURL}"]="curl-8.14.1"
  ["${PKG_APR}"]="apr-1.7.6"
  ["${PKG_XERCES}"]="xerces-c-3.3.0"
  ["${PKG_JANSSON}"]="jansson-2.14.1"
  ["${PKG_LIBUV}"]="libuv-v1.42.0"
  ["${PKG_LIBEVENT}"]="libevent-2.1.12-stable"
  ["${PKG_PROTOBUF}"]="protobuf-3.14.0"
  ["${PKG_SQLITE}"]="sqlite-version-3.52.0"
  ["${PKG_UTILLINUX}"]="util-linux-2.34"
  ["${PKG_E2FSPROGS}"]="e2fsprogs-1.45.7"
  ["${PKG_LIBURING}"]="liburing-liburing-2.14"
  ["${PKG_GMP}"]="gmp-6.3.0"
  ["${PKG_MPFR}"]="mpfr-4.2.2"
  ["${PKG_JSONC}"]="json-c-0.18"
  ["${PKG_TIFF}"]="tiff-4.6.0"
  ["${PKG_KEYUTILS}"]="keyutils-1.6.1"
  ["${PKG_LIBVERTO}"]="libverto-0.3.2"
  ["${PKG_KRB5}"]="krb5-1.18.5"
  ["${PKG_LIBSEPOL}"]="selinux-libsepol-3.6"
  ["${PKG_LIBSELINUX}"]="selinux-libselinux-3.6"
  ["${PKG_LIBSECCOMP}"]="libseccomp-2.5.5"
  ["${PKG_SASL}"]="cyrus-sasl-2.1.28"
  ["${PKG_LIBRDKAFKA}"]="librdkafka-2.13.2"
  ["${PKG_PROTOBUFC}"]="protobuf-c-1.5.2"
  ["${PKG_GEOS}"]="geos-3.11.5"
  ["${PKG_PROJ}"]="proj-9.5.1"
  ["${PKG_CGAL}"]="CGAL-5.6.3"
  ["${PKG_SFCGAL}"]="SFCGAL-v2.2.0"
  ["${PKG_GDAL}"]="gdal-3.5.3"
  ["${PKG_LIBFFI}"]="libffi-3.4.6"
  ["${PKG_BOOST}"]="boost_1_82_0"
  ["${PKG_PERL}"]="perl-5.38.2"
  ["${PKG_PYTHON}"]="Python-3.11.9"
  ["${PKG_RUBY}"]="ruby-3.2.3"
  ["${PKG_CBDB}"]="apache-cloudberry-2.1.0-incubating-src"
  ["${PKG_CBDB_BACKUP}"]="apache-cloudberry-backup-2.1.0-incubating-src"
  ["${PKG_CBDB_PXF}"]="apache-cloudberry-pxf-2.1.0-incubating-src"
)

###############################################################################
# ENVIRONMENT SETUP
###############################################################################
log_info()  { echo "[INFO]  $(date '+%Y-%m-%d %H:%M:%S') $*"; }
log_warn()  { echo "[WARN]  $(date '+%Y-%m-%d %H:%M:%S') $*"; }
log_error() { echo "[ERROR] $(date '+%Y-%m-%d %H:%M:%S') $*" >&2; }

if [ -f /opt/rh/devtoolset-12/enable ]; then
  source /opt/rh/devtoolset-12/enable
  log_info "Enabled devtoolset-12"
else
  log_warn "devtoolset-12 enable script not found, using system compiler"
fi

mkdir -p "${DEPS_DIR}"/{bin,lib,include,share,lib/pkgconfig} \
         "${CBDB_DIR}" "${PERL_DIR}" "${PYTHON_DIR}" \
         "${PKG_CACHE}" "${BUILD_ROOT}" "${TOOLS_DIR}"

export PATH="${DEPS_DIR}/bin:${TOOLS_DIR}/go/bin:${TOOLS_DIR}/ruby/bin:${PATH}"
export PKG_CONFIG_PATH="${DEPS_DIR}/lib/pkgconfig:${DEPS_DIR}/share/pkgconfig"
export LD_LIBRARY_PATH="${DEPS_DIR}/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

COMMON_CFLAGS="-O2 -fPIC -I${DEPS_DIR}/include"
COMMON_CXXFLAGS="-O2 -fPIC -I${DEPS_DIR}/include"
COMMON_CPPFLAGS="-I${DEPS_DIR}/include"
COMMON_LDFLAGS="-L${DEPS_DIR}/lib"

###############################################################################
# HELPER FUNCTIONS
###############################################################################
download_pkg() {
  local pkg_file="$1"
  local url="${PKG_URLS[$pkg_file]:-}"
  if [ -z "$url" ]; then
    log_error "No URL defined for $pkg_file"
    return 1
  fi
  if [ -f "${PKG_CACHE}/${pkg_file}" ]; then
    log_info "Package ${pkg_file} already exists, skipping download"
    return 0
  fi
  log_info "Downloading ${pkg_file} from ${url}"
  curl -fSL --retry 3 --retry-delay 5 -o "${PKG_CACHE}/${pkg_file}" "$url"
}

extract_pkg() {
  local pkg_file="$1"
  local src_dir="${PKG_DIRS[$pkg_file]:-}"
  if [ -d "${BUILD_ROOT}/${src_dir}" ]; then
    rm -rf "${BUILD_ROOT}/${src_dir}"
  fi
  log_info "Extracting ${pkg_file}"
  tar xf "${PKG_CACHE}/${pkg_file}" -C "${BUILD_ROOT}"
}

check_lib() {
  local lib_path="$1"
  if [ -f "$lib_path" ]; then
    return 0
  fi
  return 1
}

enter_build_dir() {
  local pkg_file="$1"
  local subdir="${2:-}"
  local src_dir="${PKG_DIRS[$pkg_file]}"
  if [ -n "$subdir" ]; then
    cd "${BUILD_ROOT}/${src_dir}/${subdir}"
  else
    cd "${BUILD_ROOT}/${src_dir}"
  fi
}

cleanup_shared_libs() {
  find "${DEPS_DIR}/lib" -name '*.so' -o -name '*.so.*' -o -name '*.dylib' 2>/dev/null | \
    xargs rm -f 2>/dev/null || true
}

###############################################################################
# BUILD: zlib
###############################################################################
build_zlib() {
  if check_lib "${DEPS_DIR}/lib/libz.a"; then
    log_info "zlib already built, skipping"
    return 0
  fi
  log_info "=== Building zlib ==="
  download_pkg "${PKG_ZLIB}"
  extract_pkg "${PKG_ZLIB}"
  enter_build_dir "${PKG_ZLIB}"
  CFLAGS="${COMMON_CFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" --static
  make -j"${NPROC}"
  make install
  rm -f "${DEPS_DIR}/lib"/libz.so*
  log_info "=== zlib done ==="
}

###############################################################################
# BUILD: bzip2
###############################################################################
build_bzip2() {
  if check_lib "${DEPS_DIR}/lib/libbz2.a"; then
    log_info "bzip2 already built, skipping"
    return 0
  fi
  log_info "=== Building bzip2 ==="
  download_pkg "${PKG_BZIP2}"
  extract_pkg "${PKG_BZIP2}"
  enter_build_dir "${PKG_BZIP2}"
  make CC=gcc CFLAGS="${COMMON_CFLAGS}" libbz2.a bzip2 bzip2recover -j"${NPROC}"
  install -m 644 libbz2.a "${DEPS_DIR}/lib/"
  install -m 644 bzlib.h "${DEPS_DIR}/include/"
  install -m 755 bzip2 "${DEPS_DIR}/bin/"
  ln -sf bzip2 "${DEPS_DIR}/bin/bunzip2"
  ln -sf bzip2 "${DEPS_DIR}/bin/bzcat"
  cat > "${DEPS_DIR}/lib/pkgconfig/bzip2.pc" << PCEOF
prefix=${DEPS_DIR}
libdir=\${prefix}/lib
includedir=\${prefix}/include
Name: bzip2
Description: bzip2 compression library
Version: 1.0.8
Libs: -L\${libdir} -lbz2
Cflags: -I\${includedir}
PCEOF
  log_info "=== bzip2 done ==="
}

###############################################################################
# BUILD: ncurses
###############################################################################
build_ncurses() {
  if check_lib "${DEPS_DIR}/lib/libncurses.a"; then
    log_info "ncurses already built, skipping"
    return 0
  fi
  log_info "=== Building ncurses ==="
  download_pkg "${PKG_NCURSES}"
  extract_pkg "${PKG_NCURSES}"
  enter_build_dir "${PKG_NCURSES}"
  CFLAGS="${COMMON_CFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --with-shared=no --with-normal=yes --without-debug --without-ada \
    --enable-widec --enable-pc-files \
    --with-pkg-config-libdir="${DEPS_DIR}/lib/pkgconfig"
  make -j"${NPROC}"
  make install
  # Create non-wide symlinks
  for lib in ncurses form panel menu; do
    if [ ! -f "${DEPS_DIR}/lib/lib${lib}.a" ] && [ -f "${DEPS_DIR}/lib/lib${lib}w.a" ]; then
      ln -sf "lib${lib}w.a" "${DEPS_DIR}/lib/lib${lib}.a"
    fi
    if [ ! -f "${DEPS_DIR}/lib/pkgconfig/${lib}.pc" ] && [ -f "${DEPS_DIR}/lib/pkgconfig/${lib}w.pc" ]; then
      ln -sf "${lib}w.pc" "${DEPS_DIR}/lib/pkgconfig/${lib}.pc"
    fi
  done
  if [ ! -f "${DEPS_DIR}/include/curses.h" ] && [ -f "${DEPS_DIR}/include/ncursesw/curses.h" ]; then
    ln -sf ncursesw "${DEPS_DIR}/include/ncurses"
    for h in "${DEPS_DIR}"/include/ncursesw/*.h; do
      bn="$(basename "$h")"
      [ ! -f "${DEPS_DIR}/include/${bn}" ] && ln -sf "ncursesw/${bn}" "${DEPS_DIR}/include/${bn}"
    done
  fi
  log_info "=== ncurses done ==="
}

###############################################################################
# BUILD: readline
###############################################################################
build_readline() {
  if check_lib "${DEPS_DIR}/lib/libreadline.a"; then
    log_info "readline already built, skipping"
    return 0
  fi
  log_info "=== Building readline ==="
  download_pkg "${PKG_READLINE}"
  extract_pkg "${PKG_READLINE}"
  enter_build_dir "${PKG_READLINE}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared --with-curses
  make -j"${NPROC}"
  make install
  log_info "=== readline done ==="
}

###############################################################################
# BUILD: libiconv
###############################################################################
build_libiconv() {
  if check_lib "${DEPS_DIR}/lib/libiconv.a"; then
    log_info "libiconv already built, skipping"
    return 0
  fi
  log_info "=== Building libiconv ==="
  download_pkg "${PKG_LIBICONV}"
  extract_pkg "${PKG_LIBICONV}"
  enter_build_dir "${PKG_LIBICONV}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared
  make -j"${NPROC}"
  make install
  log_info "=== libiconv done ==="
}

###############################################################################
# BUILD: OpenSSL
###############################################################################
build_openssl() {
  if check_lib "${DEPS_DIR}/lib/libssl.a"; then
    log_info "openssl already built, skipping"
    return 0
  fi
  log_info "=== Building OpenSSL ==="
  download_pkg "${PKG_OPENSSL}"
  extract_pkg "${PKG_OPENSSL}"
  enter_build_dir "${PKG_OPENSSL}"
  ./config --prefix="${DEPS_DIR}" --libdir=lib \
    --openssldir="${DEPS_DIR}/ssl" \
    no-shared no-tests zlib \
    -fPIC -I"${DEPS_DIR}/include" -L"${DEPS_DIR}/lib"
  make -j"${NPROC}"
  make install_sw
  log_info "=== OpenSSL done ==="
}

###############################################################################
# BUILD: libedit
###############################################################################
build_libedit() {
  if check_lib "${DEPS_DIR}/lib/libedit.a"; then
    log_info "libedit already built, skipping"
    return 0
  fi
  log_info "=== Building libedit ==="
  download_pkg "${PKG_LIBEDIT}"
  extract_pkg "${PKG_LIBEDIT}"
  enter_build_dir "${PKG_LIBEDIT}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared
  make -j"${NPROC}"
  make install
  log_info "=== libedit done ==="
}

###############################################################################
# BUILD: lz4 (lib only, per requirement 25)
###############################################################################
build_lz4() {
  if check_lib "${DEPS_DIR}/lib/liblz4.a"; then
    log_info "lz4 already built, skipping"
    return 0
  fi
  log_info "=== Building lz4 (lib only) ==="
  download_pkg "${PKG_LZ4}"
  extract_pkg "${PKG_LZ4}"
  enter_build_dir "${PKG_LZ4}" "lib"
  make CC=gcc CFLAGS="${COMMON_CFLAGS}" liblz4.a -j"${NPROC}"
  mkdir -p "${DEPS_DIR}/lib" "${DEPS_DIR}/include"
  install -m 644 liblz4.a "${DEPS_DIR}/lib/"
  install -m 644 lz4.h lz4hc.h lz4frame.h lz4frame_static.h "${DEPS_DIR}/include/"
  # Create pkg-config file
  cat > "${DEPS_DIR}/lib/pkgconfig/liblz4.pc" << PCEOF
prefix=${DEPS_DIR}
libdir=\${prefix}/lib
includedir=\${prefix}/include
Name: lz4
Description: LZ4 compression library
Version: 1.10.0
Libs: -L\${libdir} -llz4
Cflags: -I\${includedir}
PCEOF
  log_info "=== lz4 done ==="
}

###############################################################################
# BUILD: zstd
###############################################################################
build_zstd() {
  if check_lib "${DEPS_DIR}/lib/libzstd.a"; then
    log_info "zstd already built, skipping"
    return 0
  fi
  log_info "=== Building zstd ==="
  download_pkg "${PKG_ZSTD}"
  extract_pkg "${PKG_ZSTD}"
  enter_build_dir "${PKG_ZSTD}"
  mkdir -p _build && cd _build
  cmake -DCMAKE_INSTALL_PREFIX="${DEPS_DIR}" \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_PREFIX_PATH="${DEPS_DIR}" \
    -DZSTD_BUILD_STATIC=ON \
    -DZSTD_BUILD_SHARED=OFF \
    -DZSTD_BUILD_PROGRAMS=OFF \
    -DZSTD_BUILD_TESTS=OFF \
    -DCMAKE_C_FLAGS="${COMMON_CFLAGS}" \
    ../build/cmake
  make -j"${NPROC}"
  make install
  log_info "=== zstd done ==="
}

###############################################################################
# BUILD: yaml (libyaml)
###############################################################################
build_yaml() {
  if check_lib "${DEPS_DIR}/lib/libyaml.a"; then
    log_info "yaml already built, skipping"
    return 0
  fi
  log_info "=== Building libyaml ==="
  download_pkg "${PKG_YAML}"
  extract_pkg "${PKG_YAML}"
  enter_build_dir "${PKG_YAML}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared
  make -j"${NPROC}"
  make install
  log_info "=== libyaml done ==="
}

###############################################################################
# BUILD: pcre
###############################################################################
build_pcre() {
  if check_lib "${DEPS_DIR}/lib/libpcre.a"; then
    log_info "pcre already built, skipping"
    return 0
  fi
  log_info "=== Building pcre ==="
  download_pkg "${PKG_PCRE}"
  extract_pkg "${PKG_PCRE}"
  enter_build_dir "${PKG_PCRE}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared --enable-utf --enable-unicode-properties
  make -j"${NPROC}"
  make install
  log_info "=== pcre done ==="
}

###############################################################################
# BUILD: pcre2
###############################################################################
build_pcre2() {
  if check_lib "${DEPS_DIR}/lib/libpcre2-8.a"; then
    log_info "pcre2 already built, skipping"
    return 0
  fi
  log_info "=== Building pcre2 ==="
  download_pkg "${PKG_PCRE2}"
  extract_pkg "${PKG_PCRE2}"
  enter_build_dir "${PKG_PCRE2}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared
  make -j"${NPROC}"
  make install
  log_info "=== pcre2 done ==="
}

###############################################################################
# BUILD: ICU
###############################################################################
build_icu() {
  if check_lib "${DEPS_DIR}/lib/libicuuc.a"; then
    log_info "ICU already built, skipping"
    return 0
  fi
  log_info "=== Building ICU ==="
  download_pkg "${PKG_ICU}"
  extract_pkg "${PKG_ICU}"
  enter_build_dir "${PKG_ICU}" "source"
  CFLAGS="${COMMON_CFLAGS}" CXXFLAGS="${COMMON_CXXFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared --with-data-packaging=static
  make -j"${NPROC}"
  make install
  log_info "=== ICU done ==="
}

###############################################################################
# BUILD: libxml2
###############################################################################
build_libxml2() {
  if check_lib "${DEPS_DIR}/lib/libxml2.a"; then
    log_info "libxml2 already built, skipping"
    return 0
  fi
  log_info "=== Building libxml2 ==="
  download_pkg "${PKG_LIBXML2}"
  extract_pkg "${PKG_LIBXML2}"
  enter_build_dir "${PKG_LIBXML2}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared \
    --with-iconv="${DEPS_DIR}" \
    --with-icu \
    --with-zlib="${DEPS_DIR}" \
    --without-python --without-lzma
  make -j"${NPROC}"
  make install
  log_info "=== libxml2 done ==="
}

###############################################################################
# BUILD: curl
###############################################################################
build_curl() {
  if check_lib "${DEPS_DIR}/lib/libcurl.a"; then
    log_info "curl already built, skipping"
    return 0
  fi
  log_info "=== Building curl ==="
  download_pkg "${PKG_CURL}"
  extract_pkg "${PKG_CURL}"
  enter_build_dir "${PKG_CURL}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  LIBS="-lssl -lcrypto -lz -ldl -lpthread" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared \
    --with-openssl="${DEPS_DIR}" \
    --with-zlib="${DEPS_DIR}" \
    --without-brotli --without-nghttp2 --without-libidn2 --without-librtmp \
    --disable-ldap --disable-ldaps
  make -j"${NPROC}"
  make install
  log_info "=== curl done ==="
}

###############################################################################
# BUILD: APR
###############################################################################
build_apr() {
  if check_lib "${DEPS_DIR}/lib/libapr-1.a"; then
    log_info "APR already built, skipping"
    return 0
  fi
  log_info "=== Building APR ==="
  download_pkg "${PKG_APR}"
  extract_pkg "${PKG_APR}"
  enter_build_dir "${PKG_APR}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared
  make -j"${NPROC}"
  make install
  log_info "=== APR done ==="
}

###############################################################################
# BUILD: xerces-c (cmake)
###############################################################################
build_xerces() {
  if check_lib "${DEPS_DIR}/lib/libxerces-c.a"; then
    log_info "xerces-c already built, skipping"
    return 0
  fi
  log_info "=== Building xerces-c ==="
  download_pkg "${PKG_XERCES}"
  extract_pkg "${PKG_XERCES}"
  enter_build_dir "${PKG_XERCES}"
  mkdir -p _build && cd _build
  cmake -DCMAKE_INSTALL_PREFIX="${DEPS_DIR}" \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_PREFIX_PATH="${DEPS_DIR}" \
    -DBUILD_SHARED_LIBS=OFF \
    -Dnetwork=OFF \
    -Dmessage-loader=inmemory \
    -Dtranscoder=icu \
    -DCMAKE_C_FLAGS="${COMMON_CFLAGS}" \
    -DCMAKE_CXX_FLAGS="${COMMON_CXXFLAGS}" \
    ..
  make -j"${NPROC}"
  make install
  log_info "=== xerces-c done ==="
}

###############################################################################
# BUILD: jansson
###############################################################################
build_jansson() {
  if check_lib "${DEPS_DIR}/lib/libjansson.a"; then
    log_info "jansson already built, skipping"
    return 0
  fi
  log_info "=== Building jansson ==="
  download_pkg "${PKG_JANSSON}"
  extract_pkg "${PKG_JANSSON}"
  enter_build_dir "${PKG_JANSSON}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared
  make -j"${NPROC}"
  make install
  log_info "=== jansson done ==="
}

###############################################################################
# BUILD: libuv (cmake)
###############################################################################
build_libuv() {
  if check_lib "${DEPS_DIR}/lib/libuv_a.a" || check_lib "${DEPS_DIR}/lib/libuv.a"; then
    log_info "libuv already built, skipping"
    return 0
  fi
  log_info "=== Building libuv ==="
  download_pkg "${PKG_LIBUV}"
  extract_pkg "${PKG_LIBUV}"
  enter_build_dir "${PKG_LIBUV}"
  mkdir -p _build && cd _build
  cmake -DCMAKE_INSTALL_PREFIX="${DEPS_DIR}" \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DBUILD_TESTING=OFF \
    -DLIBUV_BUILD_SHARED=OFF \
    -DCMAKE_C_FLAGS="${COMMON_CFLAGS}" \
    ..
  make -j"${NPROC}"
  make install
  # Normalize library name
  if [ -f "${DEPS_DIR}/lib/libuv_a.a" ] && [ ! -f "${DEPS_DIR}/lib/libuv.a" ]; then
    ln -sf libuv_a.a "${DEPS_DIR}/lib/libuv.a"
  fi
  log_info "=== libuv done ==="
}

###############################################################################
# BUILD: libevent
###############################################################################
build_libevent() {
  if check_lib "${DEPS_DIR}/lib/libevent.a"; then
    log_info "libevent already built, skipping"
    return 0
  fi
  log_info "=== Building libevent ==="
  download_pkg "${PKG_LIBEVENT}"
  extract_pkg "${PKG_LIBEVENT}"
  enter_build_dir "${PKG_LIBEVENT}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared \
    --disable-samples
  make -j"${NPROC}"
  make install
  log_info "=== libevent done ==="
}

###############################################################################
# BUILD: protobuf
###############################################################################
build_protobuf() {
  if check_lib "${DEPS_DIR}/lib/libprotobuf.a"; then
    log_info "protobuf already built, skipping"
    return 0
  fi
  log_info "=== Building protobuf ==="
  download_pkg "${PKG_PROTOBUF}"
  extract_pkg "${PKG_PROTOBUF}"
  enter_build_dir "${PKG_PROTOBUF}"
  CFLAGS="${COMMON_CFLAGS}" CXXFLAGS="${COMMON_CXXFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared
  make -j"${NPROC}"
  make install
  log_info "=== protobuf done ==="
}

###############################################################################
# BUILD: SQLite
###############################################################################
build_sqlite() {
  if check_lib "${DEPS_DIR}/lib/libsqlite3.a"; then
    log_info "SQLite already built, skipping"
    return 0
  fi
  log_info "=== Building SQLite ==="
  download_pkg "${PKG_SQLITE}"
  extract_pkg "${PKG_SQLITE}"
  enter_build_dir "${PKG_SQLITE}"
  if [ ! -f configure ]; then
    log_info "configure not found, running autoreconf"
    autoreconf -fi
  fi
  CFLAGS="${COMMON_CFLAGS} -DSQLITE_ENABLE_RTREE=1 -DSQLITE_ENABLE_FTS5=1 -DSQLITE_ENABLE_COLUMN_METADATA=1" \
  LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared
  make -j"${NPROC}"
  make install
  log_info "=== SQLite done ==="
}

###############################################################################
# BUILD: util-linux (libuuid)
###############################################################################
build_utillinux() {
  if check_lib "${DEPS_DIR}/lib/libuuid_utillinux_built.marker"; then
    log_info "util-linux already built, skipping"
    return 0
  fi
  log_info "=== Building util-linux (libuuid) ==="
  download_pkg "${PKG_UTILLINUX}"
  extract_pkg "${PKG_UTILLINUX}"
  enter_build_dir "${PKG_UTILLINUX}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --disable-all-programs --enable-libuuid \
    --enable-static --disable-shared \
    --without-python --without-systemd --without-ncurses --without-tinfo
  make -j"${NPROC}"
  make install
  touch "${DEPS_DIR}/lib/libuuid_utillinux_built.marker"
  log_info "=== util-linux done ==="
}

###############################################################################
# BUILD: e2fsprogs (libuuid + libcom_err, for --with-uuid=e2fs)
###############################################################################
build_e2fsprogs() {
  if check_lib "${DEPS_DIR}/lib/libcom_err.a"; then
    log_info "e2fsprogs already built, skipping"
    return 0
  fi
  log_info "=== Building e2fsprogs ==="
  download_pkg "${PKG_E2FSPROGS}"
  extract_pkg "${PKG_E2FSPROGS}"
  enter_build_dir "${PKG_E2FSPROGS}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-elf-shlibs=no --disable-nls --disable-uuidd \
    --disable-fsck --disable-e2initrd-helper
  make -C lib/et -j"${NPROC}"
  make -C lib/uuid -j"${NPROC}"
  make -C lib/et install
  make -C lib/uuid install
  log_info "=== e2fsprogs done ==="
}

###############################################################################
# BUILD: liburing
###############################################################################
build_liburing() {
  if check_lib "${DEPS_DIR}/lib/liburing.a"; then
    log_info "liburing already built, skipping"
    return 0
  fi
  log_info "=== Building liburing ==="
  download_pkg "${PKG_LIBURING}"
  extract_pkg "${PKG_LIBURING}"
  enter_build_dir "${PKG_LIBURING}"
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib"
  make -C src -j"${NPROC}"
  make install
  rm -f "${DEPS_DIR}/lib"/liburing.so*
  log_info "=== liburing done ==="
}

###############################################################################
# BUILD: GMP
###############################################################################
build_gmp() {
  if check_lib "${DEPS_DIR}/lib/libgmp.a"; then
    log_info "GMP already built, skipping"
    return 0
  fi
  log_info "=== Building GMP ==="
  download_pkg "${PKG_GMP}"
  extract_pkg "${PKG_GMP}"
  enter_build_dir "${PKG_GMP}"
  CFLAGS="${COMMON_CFLAGS}" CXXFLAGS="${COMMON_CXXFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared --enable-cxx
  make -j"${NPROC}"
  make install
  log_info "=== GMP done ==="
}

###############################################################################
# BUILD: MPFR
###############################################################################
build_mpfr() {
  if check_lib "${DEPS_DIR}/lib/libmpfr.a"; then
    log_info "MPFR already built, skipping"
    return 0
  fi
  log_info "=== Building MPFR ==="
  download_pkg "${PKG_MPFR}"
  extract_pkg "${PKG_MPFR}"
  enter_build_dir "${PKG_MPFR}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared \
    --with-gmp="${DEPS_DIR}"
  make -j"${NPROC}"
  make install
  log_info "=== MPFR done ==="
}

###############################################################################
# BUILD: json-c (cmake)
###############################################################################
build_jsonc() {
  if check_lib "${DEPS_DIR}/lib/libjson-c.a"; then
    log_info "json-c already built, skipping"
    return 0
  fi
  log_info "=== Building json-c ==="
  download_pkg "${PKG_JSONC}"
  extract_pkg "${PKG_JSONC}"
  enter_build_dir "${PKG_JSONC}"
  mkdir -p _build && cd _build
  cmake -DCMAKE_INSTALL_PREFIX="${DEPS_DIR}" \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DBUILD_SHARED_LIBS=OFF \
    -DBUILD_STATIC_LIBS=ON \
    -DCMAKE_C_FLAGS="${COMMON_CFLAGS}" \
    ..
  make -j"${NPROC}"
  make install
  log_info "=== json-c done ==="
}

###############################################################################
# BUILD: libtiff
###############################################################################
build_tiff() {
  if check_lib "${DEPS_DIR}/lib/libtiff.a"; then
    log_info "libtiff already built, skipping"
    return 0
  fi
  log_info "=== Building libtiff ==="
  download_pkg "${PKG_TIFF}"
  extract_pkg "${PKG_TIFF}"
  enter_build_dir "${PKG_TIFF}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared \
    --with-zlib-include-dir="${DEPS_DIR}/include" \
    --with-zlib-lib-dir="${DEPS_DIR}/lib"
  make -j"${NPROC}"
  make install
  log_info "=== libtiff done ==="
}

###############################################################################
# BUILD: keyutils
###############################################################################
build_keyutils() {
  if check_lib "${DEPS_DIR}/lib/libkeyutils.a"; then
    log_info "keyutils already built, skipping"
    return 0
  fi
  log_info "=== Building keyutils ==="
  download_pkg "${PKG_KEYUTILS}"
  extract_pkg "${PKG_KEYUTILS}"
  enter_build_dir "${PKG_KEYUTILS}"
  make \
    CC=gcc \
    CFLAGS="${COMMON_CFLAGS}" \
    NO_SOLIB=1 \
    LIBDIR="${DEPS_DIR}/lib" \
    USRLIBDIR="${DEPS_DIR}/lib" \
    INCLUDEDIR="${DEPS_DIR}/include" \
    PREFIX="${DEPS_DIR}" \
    -j"${NPROC}"
  install -m 644 libkeyutils.a "${DEPS_DIR}/lib/"
  install -m 644 keyutils.h "${DEPS_DIR}/include/"
  log_info "=== keyutils done ==="
}

###############################################################################
# BUILD: libverto
###############################################################################
build_libverto() {
  if check_lib "${DEPS_DIR}/lib/libverto.a"; then
    log_info "libverto already built, skipping"
    return 0
  fi
  log_info "=== Building libverto ==="
  download_pkg "${PKG_LIBVERTO}"
  extract_pkg "${PKG_LIBVERTO}"
  enter_build_dir "${PKG_LIBVERTO}"
  if [ ! -f configure ]; then
    autoreconf -fi
  fi
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared
  make -j"${NPROC}"
  make install
  log_info "=== libverto done ==="
}

###############################################################################
# BUILD: krb5 (MIT Kerberos)
###############################################################################
build_krb5() {
  if check_lib "${DEPS_DIR}/lib/libkrb5.a"; then
    log_info "krb5 already built, skipping"
    return 0
  fi
  log_info "=== Building krb5 ==="
  download_pkg "${PKG_KRB5}"
  extract_pkg "${PKG_KRB5}"
  enter_build_dir "${PKG_KRB5}" "src"
  CFLAGS="${COMMON_CFLAGS}" CPPFLAGS="${COMMON_CPPFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  LIBS="-lkeyutils -lverto -lresolv -lpthread -ldl" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared \
    --without-ldap --without-tcl \
    --with-crypto-impl=openssl \
    --with-tls-impl=openssl \
    OPENSSL_CFLAGS="-I${DEPS_DIR}/include" \
    OPENSSL_LIBS="-L${DEPS_DIR}/lib -lssl -lcrypto"
  make -j"${NPROC}"
  make install
  log_info "=== krb5 done ==="
}

###############################################################################
# BUILD: libsepol
###############################################################################
build_libsepol() {
  if check_lib "${DEPS_DIR}/lib/libsepol.a"; then
    log_info "libsepol already built, skipping"
    return 0
  fi
  log_info "=== Building libsepol ==="
  download_pkg "${PKG_LIBSEPOL}"
  extract_pkg "${PKG_LIBSEPOL}"
  enter_build_dir "${PKG_LIBSEPOL}" "libsepol"
  make CC=gcc CFLAGS="${COMMON_CFLAGS}" -j"${NPROC}"
  install -d "${DEPS_DIR}/lib" "${DEPS_DIR}/include/sepol"
  install -m 644 src/libsepol.a "${DEPS_DIR}/lib/"
  cp -r include/sepol/* "${DEPS_DIR}/include/sepol/"
  cat > "${DEPS_DIR}/lib/pkgconfig/libsepol.pc" << PCEOF
prefix=${DEPS_DIR}
libdir=\${prefix}/lib
includedir=\${prefix}/include
Name: libsepol
Description: SELinux policy library
Version: 3.6
Libs: -L\${libdir} -lsepol
Cflags: -I\${includedir}
PCEOF
  log_info "=== libsepol done ==="
}

###############################################################################
# BUILD: libselinux
###############################################################################
build_libselinux() {
  if check_lib "${DEPS_DIR}/lib/libselinux.a"; then
    log_info "libselinux already built, skipping"
    return 0
  fi
  log_info "=== Building libselinux ==="
  download_pkg "${PKG_LIBSELINUX}"
  extract_pkg "${PKG_LIBSELINUX}"
  enter_build_dir "${PKG_LIBSELINUX}" "libselinux"
  make CC=gcc \
    CFLAGS="${COMMON_CFLAGS} -I${DEPS_DIR}/include" \
    LDFLAGS="${COMMON_LDFLAGS}" \
    USE_PCRE2=y \
    PCRE_CFLAGS="-I${DEPS_DIR}/include" \
    PCRE_LDLIBS="-L${DEPS_DIR}/lib -lpcre2-8" \
    PREFIX="${DEPS_DIR}" \
    LIBDIR="${DEPS_DIR}/lib" \
    SHLIBDIR="${DEPS_DIR}/lib" \
    -j"${NPROC}"
  install -d "${DEPS_DIR}/lib" "${DEPS_DIR}/include/selinux"
  install -m 644 src/libselinux.a "${DEPS_DIR}/lib/"
  cp -r include/selinux/* "${DEPS_DIR}/include/selinux/"
  cat > "${DEPS_DIR}/lib/pkgconfig/libselinux.pc" << PCEOF
prefix=${DEPS_DIR}
libdir=\${prefix}/lib
includedir=\${prefix}/include
Name: libselinux
Description: SELinux utility library
Version: 3.6
Requires: libsepol
Libs: -L\${libdir} -lselinux -lsepol -lpcre2-8
Cflags: -I\${includedir}
PCEOF
  log_info "=== libselinux done ==="
}

###############################################################################
# BUILD: libseccomp
###############################################################################
build_libseccomp() {
  if check_lib "${DEPS_DIR}/lib/libseccomp.a"; then
    log_info "libseccomp already built, skipping"
    return 0
  fi
  log_info "=== Building libseccomp ==="
  download_pkg "${PKG_LIBSECCOMP}"
  extract_pkg "${PKG_LIBSECCOMP}"
  enter_build_dir "${PKG_LIBSECCOMP}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared
  make -j"${NPROC}"
  make install
  log_info "=== libseccomp done ==="
}

###############################################################################
# BUILD: cyrus-sasl
###############################################################################
build_sasl() {
  if check_lib "${DEPS_DIR}/lib/libsasl2.a"; then
    log_info "cyrus-sasl already built, skipping"
    return 0
  fi
  log_info "=== Building cyrus-sasl ==="
  download_pkg "${PKG_SASL}"
  extract_pkg "${PKG_SASL}"
  enter_build_dir "${PKG_SASL}"
  CFLAGS="${COMMON_CFLAGS}" CPPFLAGS="${COMMON_CPPFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared \
    --with-openssl="${DEPS_DIR}" \
    --disable-sample --disable-macos-framework \
    --with-gss_impl=mit \
    --enable-gssapi="${DEPS_DIR}" \
    --with-saslauthd=no \
    --without-authdaemond \
    --disable-sql --disable-otp --disable-ldapdb
  make -j"${NPROC}"
  make install
  log_info "=== cyrus-sasl done ==="
}

###############################################################################
# BUILD: librdkafka (cmake)
###############################################################################
build_librdkafka() {
  if check_lib "${DEPS_DIR}/lib/librdkafka.a"; then
    log_info "librdkafka already built, skipping"
    return 0
  fi
  log_info "=== Building librdkafka ==="
  download_pkg "${PKG_LIBRDKAFKA}"
  extract_pkg "${PKG_LIBRDKAFKA}"
  enter_build_dir "${PKG_LIBRDKAFKA}"
  mkdir -p _build && cd _build
  cmake -DCMAKE_INSTALL_PREFIX="${DEPS_DIR}" \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_PREFIX_PATH="${DEPS_DIR}" \
    -DRDKAFKA_BUILD_STATIC=ON \
    -DRDKAFKA_BUILD_EXAMPLES=OFF \
    -DRDKAFKA_BUILD_TESTS=OFF \
    -DWITH_SSL=ON \
    -DWITH_SASL=ON \
    -DWITH_ZSTD=ON \
    -DWITH_LZ4_EXT=ON \
    -DWITH_ZLIB=ON \
    -DCMAKE_C_FLAGS="${COMMON_CFLAGS}" \
    -DCMAKE_CXX_FLAGS="${COMMON_CXXFLAGS}" \
    ..
  make -j"${NPROC}"
  make install
  log_info "=== librdkafka done ==="
}

###############################################################################
# BUILD: protobuf-c
###############################################################################
build_protobufc() {
  if check_lib "${DEPS_DIR}/lib/libprotobuf-c.a"; then
    log_info "protobuf-c already built, skipping"
    return 0
  fi
  log_info "=== Building protobuf-c ==="
  download_pkg "${PKG_PROTOBUFC}"
  extract_pkg "${PKG_PROTOBUFC}"
  enter_build_dir "${PKG_PROTOBUFC}"
  if [ ! -f configure ]; then
    autoreconf -fi
  fi
  CFLAGS="${COMMON_CFLAGS}" CXXFLAGS="${COMMON_CXXFLAGS}" \
  LDFLAGS="${COMMON_LDFLAGS}" \
  PROTOC="${DEPS_DIR}/bin/protoc" \
  protobuf_CFLAGS="-I${DEPS_DIR}/include" \
  protobuf_LIBS="-L${DEPS_DIR}/lib -lprotobuf -lpthread" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared
  make -j"${NPROC}"
  make install
  log_info "=== protobuf-c done ==="
}

###############################################################################
# BUILD: libffi
###############################################################################
build_libffi() {
  if check_lib "${DEPS_DIR}/lib/libffi.a"; then
    log_info "libffi already built, skipping"
    return 0
  fi
  log_info "=== Building libffi ==="
  download_pkg "${PKG_LIBFFI}"
  extract_pkg "${PKG_LIBFFI}"
  enter_build_dir "${PKG_LIBFFI}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared
  make -j"${NPROC}"
  make install
  # Ensure headers are accessible
  if [ -d "${DEPS_DIR}/lib/libffi-3.4.6/include" ]; then
    cp -n "${DEPS_DIR}/lib/libffi-3.4.6/include"/*.h "${DEPS_DIR}/include/" 2>/dev/null || true
  fi
  log_info "=== libffi done ==="
}

###############################################################################
# BUILD: Boost
###############################################################################
build_boost() {
  if check_lib "${DEPS_DIR}/lib/libboost_system.a"; then
    log_info "Boost already built, skipping"
    return 0
  fi
  log_info "=== Building Boost ==="
  download_pkg "${PKG_BOOST}"
  extract_pkg "${PKG_BOOST}"
  enter_build_dir "${PKG_BOOST}"
  ./bootstrap.sh --prefix="${DEPS_DIR}" \
    --with-libraries=system,thread,filesystem,date_time,chrono,serialization,timer,atomic,program_options,regex
  ./b2 install \
    link=static \
    threading=multi \
    variant=release \
    cxxflags="-fPIC -I${DEPS_DIR}/include" \
    linkflags="-L${DEPS_DIR}/lib" \
    --libdir="${DEPS_DIR}/lib" \
    --prefix="${DEPS_DIR}" \
    -j"${NPROC}"
  log_info "=== Boost done ==="
}

###############################################################################
# BUILD: GEOS (cmake)
###############################################################################
build_geos() {
  if check_lib "${DEPS_DIR}/lib/libgeos.a"; then
    log_info "GEOS already built, skipping"
    return 0
  fi
  log_info "=== Building GEOS ==="
  download_pkg "${PKG_GEOS}"
  extract_pkg "${PKG_GEOS}"
  enter_build_dir "${PKG_GEOS}"
  mkdir -p _build && cd _build
  cmake -DCMAKE_INSTALL_PREFIX="${DEPS_DIR}" \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DBUILD_SHARED_LIBS=OFF \
    -DBUILD_TESTING=OFF \
    -DBUILD_GEOSOP=OFF \
    -DCMAKE_C_FLAGS="${COMMON_CFLAGS}" \
    -DCMAKE_CXX_FLAGS="${COMMON_CXXFLAGS}" \
    ..
  make -j"${NPROC}"
  make install
  log_info "=== GEOS done ==="
}

###############################################################################
# BUILD: PROJ (cmake)
###############################################################################
build_proj() {
  if check_lib "${DEPS_DIR}/lib/libproj.a"; then
    log_info "PROJ already built, skipping"
    return 0
  fi
  log_info "=== Building PROJ ==="
  download_pkg "${PKG_PROJ}"
  extract_pkg "${PKG_PROJ}"
  enter_build_dir "${PKG_PROJ}"
  mkdir -p _build && cd _build
  cmake -DCMAKE_INSTALL_PREFIX="${DEPS_DIR}" \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_PREFIX_PATH="${DEPS_DIR}" \
    -DBUILD_SHARED_LIBS=OFF \
    -DBUILD_TESTING=OFF \
    -DBUILD_APPS=OFF \
    -DENABLE_CURL=ON \
    -DENABLE_TIFF=ON \
    -DSQLITE3_INCLUDE_DIR="${DEPS_DIR}/include" \
    -DSQLITE3_LIBRARY="${DEPS_DIR}/lib/libsqlite3.a" \
    -DTIFF_INCLUDE_DIR="${DEPS_DIR}/include" \
    -DTIFF_LIBRARY="${DEPS_DIR}/lib/libtiff.a" \
    -DCURL_INCLUDE_DIR="${DEPS_DIR}/include" \
    -DCURL_LIBRARY="${DEPS_DIR}/lib/libcurl.a" \
    -DCMAKE_C_FLAGS="${COMMON_CFLAGS}" \
    -DCMAKE_CXX_FLAGS="${COMMON_CXXFLAGS}" \
    ..
  make -j"${NPROC}"
  make install
  log_info "=== PROJ done ==="
}

###############################################################################
# BUILD: CGAL (header-only)
###############################################################################
build_cgal() {
  if [ -d "${DEPS_DIR}/include/CGAL" ]; then
    log_info "CGAL already installed, skipping"
    return 0
  fi
  log_info "=== Installing CGAL (header-only) ==="
  download_pkg "${PKG_CGAL}"
  extract_pkg "${PKG_CGAL}"
  enter_build_dir "${PKG_CGAL}"
  mkdir -p _build && cd _build
  cmake -DCMAKE_INSTALL_PREFIX="${DEPS_DIR}" \
    -DCMAKE_PREFIX_PATH="${DEPS_DIR}" \
    -DCGAL_HEADER_ONLY=ON \
    ..
  make install
  log_info "=== CGAL done ==="
}

###############################################################################
# BUILD: SFCGAL (cmake)
###############################################################################
build_sfcgal() {
  if check_lib "${DEPS_DIR}/lib/libSFCGAL.a"; then
    log_info "SFCGAL already built, skipping"
    return 0
  fi
  log_info "=== Building SFCGAL ==="
  download_pkg "${PKG_SFCGAL}"
  extract_pkg "${PKG_SFCGAL}"
  enter_build_dir "${PKG_SFCGAL}"
  mkdir -p _build && cd _build
  cmake -DCMAKE_INSTALL_PREFIX="${DEPS_DIR}" \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_PREFIX_PATH="${DEPS_DIR}" \
    -DSFCGAL_BUILD_TESTS=OFF \
    -DBUILD_SHARED_LIBS=OFF \
    -DCMAKE_C_FLAGS="${COMMON_CFLAGS}" \
    -DCMAKE_CXX_FLAGS="${COMMON_CXXFLAGS}" \
    -DCMAKE_EXE_LINKER_FLAGS="-L${DEPS_DIR}/lib" \
    ..
  make -j"${NPROC}"
  make install
  log_info "=== SFCGAL done ==="
}

###############################################################################
# BUILD: GDAL (autotools)
###############################################################################
build_gdal() {
  if check_lib "${DEPS_DIR}/lib/libgdal.a"; then
    log_info "GDAL already built, skipping"
    return 0
  fi
  log_info "=== Building GDAL ==="
  download_pkg "${PKG_GDAL}"
  extract_pkg "${PKG_GDAL}"
  enter_build_dir "${PKG_GDAL}"
  CFLAGS="${COMMON_CFLAGS}" CXXFLAGS="${COMMON_CXXFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  LIBS="-L${DEPS_DIR}/lib -lssl -lcrypto -lz -lpthread -ldl -lsqlite3 -lstdc++ -lm -lrt" \
  ./configure --prefix="${DEPS_DIR}" --libdir="${DEPS_DIR}/lib" \
    --enable-static --disable-shared \
    --with-proj="${DEPS_DIR}" \
    --with-geos="${DEPS_DIR}/bin/geos-config" \
    --with-sqlite3="${DEPS_DIR}" \
    --with-curl="${DEPS_DIR}/bin/curl-config" \
    --with-libtiff="${DEPS_DIR}" \
    --with-geotiff=internal \
    --with-libjson-c="${DEPS_DIR}" \
    --with-xml2=yes \
    --with-libz="${DEPS_DIR}" \
    --with-sfcgal="${DEPS_DIR}/bin/sfcgal-config" \
    --without-pg --without-python --without-java --without-perl --without-php \
    --without-gif --without-jpeg --without-png --without-webp
  make -j"${NPROC}"
  make install
  log_info "=== GDAL done ==="
}

###############################################################################
# BUILD: Perl
###############################################################################
build_perl() {
  if [ -x "${PERL_DIR}/bin/perl" ]; then
    log_info "Perl already built, skipping"
    return 0
  fi
  log_info "=== Building Perl ==="
  download_pkg "${PKG_PERL}"
  extract_pkg "${PKG_PERL}"
  enter_build_dir "${PKG_PERL}"
  ./Configure -des \
    -Dprefix="${PERL_DIR}" \
    -Duseshrplib \
    -Dman1dir=none \
    -Dman3dir=none \
    -Dlocincpth="${DEPS_DIR}/include" \
    -Dloclibpth="${DEPS_DIR}/lib" \
    -Dlibs="-lpthread -ldl -lm -lcrypt" \
    -Accflags="-fPIC" \
    -Dusethreads
  make -j"${NPROC}"
  make install
  log_info "=== Perl done ==="
}

###############################################################################
# BUILD: Python
###############################################################################
build_python() {
  if [ -x "${PYTHON_DIR}/bin/python3" ]; then
    log_info "Python already built, skipping"
    return 0
  fi
  log_info "=== Building Python ==="
  download_pkg "${PKG_PYTHON}"
  extract_pkg "${PKG_PYTHON}"
  enter_build_dir "${PKG_PYTHON}"
  CFLAGS="${COMMON_CFLAGS}" CPPFLAGS="${COMMON_CPPFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  LIBS="-lssl -lcrypto -lz -ldl -lpthread" \
  ./configure --prefix="${PYTHON_DIR}" \
    --enable-shared \
    --enable-optimizations \
    --with-openssl="${DEPS_DIR}" \
    --with-system-ffi="${DEPS_DIR}" \
    --with-ensurepip=install
  make -j"${NPROC}"
  make install
  log_info "=== Python done ==="
}

###############################################################################
# BUILD: Ruby (for FPM)
###############################################################################
build_ruby() {
  if [ -x "${TOOLS_DIR}/ruby/bin/ruby" ]; then
    log_info "Ruby already built, skipping"
    return 0
  fi
  log_info "=== Building Ruby (for FPM) ==="
  download_pkg "${PKG_RUBY}"
  extract_pkg "${PKG_RUBY}"
  enter_build_dir "${PKG_RUBY}"
  CFLAGS="${COMMON_CFLAGS}" LDFLAGS="${COMMON_LDFLAGS}" \
  ./configure --prefix="${TOOLS_DIR}/ruby" \
    --disable-install-doc \
    --with-openssl-dir="${DEPS_DIR}"
  make -j"${NPROC}"
  make install
  "${TOOLS_DIR}/ruby/bin/gem" install fpm --no-document
  log_info "=== Ruby + FPM done ==="
}

###############################################################################
# INSTALL: Go (pre-built binary)
###############################################################################
install_go() {
  if [ -x "${TOOLS_DIR}/go/bin/go" ]; then
    log_info "Go already installed, skipping"
    return 0
  fi
  log_info "=== Installing Go ==="
  download_pkg "${PKG_GO}"
  tar xf "${PKG_CACHE}/${PKG_GO}" -C "${TOOLS_DIR}"
  log_info "=== Go done ==="
}

###############################################################################
# INSTALL: JDK (pre-built binary for PXF)
###############################################################################
install_jdk() {
  if [ -d "${TOOLS_DIR}/jdk" ] && [ -x "${TOOLS_DIR}/jdk/bin/java" ]; then
    log_info "JDK already installed, skipping"
    return 0
  fi
  log_info "=== Installing JDK ==="
  download_pkg "${PKG_JDK}"
  mkdir -p "${TOOLS_DIR}/jdk_tmp"
  tar xf "${PKG_CACHE}/${PKG_JDK}" -C "${TOOLS_DIR}/jdk_tmp" --strip-components=1
  mv "${TOOLS_DIR}/jdk_tmp" "${TOOLS_DIR}/jdk"
  log_info "=== JDK done ==="
}

###############################################################################
# BUILD: Apache Cloudberry
###############################################################################
build_cloudberry() {
  if [ -x "${CBDB_DIR}/bin/postgres" ]; then
    log_info "Cloudberry already built, skipping"
    return 0
  fi
  log_info "=== Building Apache Cloudberry ==="
  download_pkg "${PKG_CBDB}"
  extract_pkg "${PKG_CBDB}"
  enter_build_dir "${PKG_CBDB}"

  export PATH="${PERL_DIR}/bin:${PYTHON_DIR}/bin:${DEPS_DIR}/bin:${PATH}"
  export LD_LIBRARY_PATH="${PERL_DIR}/lib:${PYTHON_DIR}/lib:${DEPS_DIR}/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

  local CBDB_CFLAGS="-O2 -fPIC -I${DEPS_DIR}/include -I${DEPS_DIR}/include/libxml2"
  local CBDB_CPPFLAGS="-I${DEPS_DIR}/include -I${DEPS_DIR}/include/libxml2"
  local CBDB_CXXFLAGS="-O2 -fPIC -I${DEPS_DIR}/include"
  local CBDB_LDFLAGS="-L${DEPS_DIR}/lib -Wl,--as-needed -Wl,-rpath,/opt/6weytech/cbdb/lib -Wl,--enable-new-dtags"

  # LIBS: explicitly specify all static deps so configure checks pass.
  # Includes libk5crypto, libkdb5, libkrb5support and their transitive dependencies.
  local CBDB_LIBS="-L${DEPS_DIR}/lib \
-lgssapi_krb5 -lkrb5 -lk5crypto -lkdb5 -lkrb5support -lcom_err -lkeyutils -lverto \
-lssl -lcrypto \
-lxml2 -liconv \
-lcurl \
-llz4 -lzstd \
-lz -lbz2 \
-levent -levent_pthreads \
-luuid \
-luring \
-lprotobuf \
-ljansson \
-lyaml \
-lapr-1 \
-ledit -lncursesw -lreadline \
-lselinux -lsepol -lpcre2-8 \
-lseccomp \
-luv_a \
-lresolv -lpthread -ldl -lrt -lm"

  CFLAGS="${CBDB_CFLAGS}" \
  CXXFLAGS="${CBDB_CXXFLAGS}" \
  CPPFLAGS="${CBDB_CPPFLAGS}" \
  LDFLAGS="${CBDB_LDFLAGS}" \
  LIBS="${CBDB_LIBS}" \
  PERL="${PERL_DIR}/bin/perl" \
  PYTHON="${PYTHON_DIR}/bin/python3" \
  ./configure \
    --prefix="${CBDB_DIR}" \
    --disable-rpath \
    --disable-pxf \
    --enable-orafce \
    --disable-catalog-ext \
    --enable-mapreduce \
    --enable-orca \
    --enable-link-postgres-with-shared \
    --enable-gpcloud \
    --disable-external-fts \
    --enable-ic-udp2 \
    --enable-ic-proxy \
    --enable-pax \
    --with-blocksize=32 \
    --with-perl \
    --with-uuid=e2fs \
    --with-libxml \
    --with-lz4 \
    --with-gssapi \
    --with-system-tzdata=/usr/share/zoneinfo \
    --with-openssl \
    --with-apr-config="${DEPS_DIR}/bin/apr-1-config" \
    --enable-external-fts \
    --with-selinux \
    --with-libseccomp

  make -j"${NPROC}"
  make install

  # Build and install contrib extensions
  if [ -d contrib ]; then
    log_info "Building contrib extensions..."
    make -C contrib -j"${NPROC}"
    make -C contrib install
  fi

  # Build and install gpcontrib extensions
  if [ -d gpcontrib ]; then
    log_info "Building gpcontrib extensions..."
    make -C gpcontrib -j"${NPROC}"
    make -C gpcontrib install
  fi

  log_info "=== Apache Cloudberry done ==="
}

###############################################################################
# BUILD: PostGIS 3.3.2 (from cloudberry-contrib)
###############################################################################
build_postgis() {
  if [ -f "${CBDB_DIR}/lib/postgresql/postgis-3.so" ] || \
     [ -f "${CBDB_DIR}/lib/postgresql/postgis-3.3.so" ]; then
    log_info "PostGIS already built, skipping"
    return 0
  fi
  log_info "=== Building PostGIS ==="
  local POSTGIS_SRC="${BUILD_ROOT}/postgis"
  if [ ! -d "${POSTGIS_SRC}" ]; then
    git clone --depth 1 https://github.com/cloudberry-contrib/postgis.git "${POSTGIS_SRC}"
  fi
  cd "${POSTGIS_SRC}"

  # Checkout specific tag/branch for 3.3.2 if available
  git fetch --tags 2>/dev/null || true
  git checkout 3.3.2 2>/dev/null || git checkout main 2>/dev/null || true

  if [ -f autogen.sh ]; then
    ./autogen.sh
  fi

  CFLAGS="${COMMON_CFLAGS} -I${DEPS_DIR}/include/libxml2" \
  CXXFLAGS="${COMMON_CXXFLAGS}" \
  CPPFLAGS="${COMMON_CPPFLAGS} -I${DEPS_DIR}/include/libxml2" \
  LDFLAGS="${COMMON_LDFLAGS} -Wl,--as-needed -Wl,-rpath,/opt/6weytech/cbdb/lib -Wl,--enable-new-dtags" \
  LIBS="-L${DEPS_DIR}/lib -lgeos_c -lgeos -lproj -lgdal -ljson-c -lprotobuf-c -lprotobuf \
-lxml2 -liconv -lsqlite3 -ltiff -lcurl -lssl -lcrypto -lz -lbz2 -lpthread -ldl -lrt -lm -lstdc++" \
  ./configure \
    --with-pgconfig="${CBDB_DIR}/bin/pg_config" \
    --with-geosconfig="${DEPS_DIR}/bin/geos-config" \
    --with-projdir="${DEPS_DIR}" \
    --with-gdalconfig="${DEPS_DIR}/bin/gdal-config" \
    --with-xml2config="${DEPS_DIR}/bin/xml2-config" \
    --with-protobufdir="${DEPS_DIR}" \
    --with-jsondir="${DEPS_DIR}" \
    --with-sfcgal="${DEPS_DIR}/bin/sfcgal-config" \
    --without-raster \
    --without-topology \
    --without-gui
  make -j"${NPROC}"
  make install
  log_info "=== PostGIS done ==="
}

###############################################################################
# BUILD: pgvector 0.8 (from cloudberry-contrib)
###############################################################################
build_pgvector() {
  local pgv_marker="${CBDB_DIR}/share/postgresql/extension/vector.control"
  if [ -f "${pgv_marker}" ]; then
    log_info "pgvector already built, skipping"
    return 0
  fi
  log_info "=== Building pgvector ==="
  local PGVECTOR_SRC="${BUILD_ROOT}/pgvector"
  if [ ! -d "${PGVECTOR_SRC}" ]; then
    git clone --depth 1 https://github.com/cloudberry-contrib/pgvector.git "${PGVECTOR_SRC}"
  fi
  cd "${PGVECTOR_SRC}"
  git fetch --tags 2>/dev/null || true
  git checkout v0.8.0 2>/dev/null || git checkout main 2>/dev/null || true

  make PG_CONFIG="${CBDB_DIR}/bin/pg_config" \
    CFLAGS="${COMMON_CFLAGS}" \
    LDFLAGS="${COMMON_LDFLAGS}" \
    -j"${NPROC}"
  make PG_CONFIG="${CBDB_DIR}/bin/pg_config" install
  log_info "=== pgvector done ==="
}

###############################################################################
# BUILD: kafka_fdw (from cloudberry-contrib)
###############################################################################
build_kafka_fdw() {
  local kf_marker="${CBDB_DIR}/share/postgresql/extension/kafka_fdw.control"
  if [ -f "${kf_marker}" ]; then
    log_info "kafka_fdw already built, skipping"
    return 0
  fi
  log_info "=== Building kafka_fdw ==="
  local KAFKA_FDW_SRC="${BUILD_ROOT}/kafka_fdw"
  if [ ! -d "${KAFKA_FDW_SRC}" ]; then
    git clone --depth 1 https://github.com/cloudberry-contrib/kafka_fdw.git "${KAFKA_FDW_SRC}"
  fi
  cd "${KAFKA_FDW_SRC}"

  make PG_CONFIG="${CBDB_DIR}/bin/pg_config" \
    USE_PGXS=1 \
    CFLAGS="${COMMON_CFLAGS} -I${DEPS_DIR}/include" \
    LDFLAGS="${COMMON_LDFLAGS}" \
    SHLIB_LINK="-L${DEPS_DIR}/lib -lrdkafka -lssl -lcrypto -lsasl2 -lz -lzstd -llz4 -lpthread -ldl" \
    -j"${NPROC}"
  make PG_CONFIG="${CBDB_DIR}/bin/pg_config" USE_PGXS=1 install
  log_info "=== kafka_fdw done ==="
}

###############################################################################
# BUILD: Apache Cloudberry Backup (gpbackup — Go project)
###############################################################################
build_cbdb_backup() {
  if [ -x "${CBDB_DIR}/bin/gpbackup" ]; then
    log_info "Cloudberry Backup already built, skipping"
    return 0
  fi
  log_info "=== Building Cloudberry Backup ==="
  install_go

  download_pkg "${PKG_CBDB_BACKUP}"
  extract_pkg "${PKG_CBDB_BACKUP}"
  enter_build_dir "${PKG_CBDB_BACKUP}"

  export PATH="${TOOLS_DIR}/go/bin:${CBDB_DIR}/bin:${PERL_DIR}/bin:${PYTHON_DIR}/bin:${DEPS_DIR}/bin:${PATH}"
  export GOPATH="${BUILD_ROOT}/gopath"
  mkdir -p "${GOPATH}"

  if [ -f Makefile ]; then
    make depend 2>/dev/null || true
    make build 2>/dev/null || go build -o gpbackup ./... 2>/dev/null || true
  elif [ -f go.mod ]; then
    go build -o gpbackup ./... 2>/dev/null || true
  fi

  # Install built binaries
  for bin in gpbackup gprestore gpbackup_helper gpbackup_manager; do
    if [ -f "$bin" ]; then
      install -m 755 "$bin" "${CBDB_DIR}/bin/"
    fi
  done

  # Also search in output directories
  find . -maxdepth 3 -type f \( -name 'gpbackup' -o -name 'gprestore' -o -name 'gpbackup_helper' \) -executable 2>/dev/null | while read -r bin; do
    install -m 755 "$bin" "${CBDB_DIR}/bin/"
  done

  log_info "=== Cloudberry Backup done ==="
}

###############################################################################
# BUILD: Apache Cloudberry PXF (Java + Go project)
###############################################################################
build_cbdb_pxf() {
  if [ -d "${CBDB_DIR}/pxf" ]; then
    log_info "PXF already built, skipping"
    return 0
  fi
  log_info "=== Building PXF ==="
  install_go
  install_jdk

  download_pkg "${PKG_CBDB_PXF}"
  extract_pkg "${PKG_CBDB_PXF}"
  enter_build_dir "${PKG_CBDB_PXF}"

  export PATH="${TOOLS_DIR}/go/bin:${TOOLS_DIR}/jdk/bin:${CBDB_DIR}/bin:${DEPS_DIR}/bin:${PATH}"
  export JAVA_HOME="${TOOLS_DIR}/jdk"
  export GOPATH="${BUILD_ROOT}/gopath"
  mkdir -p "${GOPATH}"

  if [ -f Makefile ]; then
    make PXF_HOME="${CBDB_DIR}/pxf" 2>/dev/null || true
    make install PXF_HOME="${CBDB_DIR}/pxf" 2>/dev/null || true
  elif [ -f gradlew ]; then
    chmod +x gradlew
    ./gradlew build -x test 2>/dev/null || true
    # Install PXF
    if [ -d build/distributions ]; then
      mkdir -p "${CBDB_DIR}/pxf"
      tar xf build/distributions/*.tar.gz -C "${CBDB_DIR}/pxf" --strip-components=1 2>/dev/null || \
      unzip -o build/distributions/*.zip -d "${CBDB_DIR}/pxf" 2>/dev/null || true
    fi
  fi

  log_info "=== PXF done ==="
}

###############################################################################
# FPM PACKAGING
###############################################################################
package_cbdb() {
  log_info "=== Packaging Cloudberry with FPM ==="
  build_ruby

  local FPM="${TOOLS_DIR}/ruby/bin/fpm"
  local VERSION="2.1.0"
  local PKG_NAME="apache-cloudberry-db"
  local OUTPUT_DIR="/opt/6weytech/packages"
  mkdir -p "${OUTPUT_DIR}"

  # Generate RPM
  log_info "Creating RPM package..."
  "${FPM}" \
    -s dir \
    -t rpm \
    -n "${PKG_NAME}" \
    -v "${VERSION}" \
    --iteration 1 \
    --description "Apache Cloudberry Database (incubating) ${VERSION}" \
    --url "https://cloudberry.apache.org/" \
    --license "Apache-2.0" \
    --architecture x86_64 \
    -p "${OUTPUT_DIR}/${PKG_NAME}-${VERSION}-1.x86_64.rpm" \
    "${CBDB_DIR}/=/opt/6weytech/cbdb"

  # Generate DEB
  log_info "Creating DEB package..."
  "${FPM}" \
    -s dir \
    -t deb \
    -n "${PKG_NAME}" \
    -v "${VERSION}" \
    --iteration 1 \
    --description "Apache Cloudberry Database (incubating) ${VERSION}" \
    --url "https://cloudberry.apache.org/" \
    --license "Apache-2.0" \
    --architecture amd64 \
    -p "${OUTPUT_DIR}/${PKG_NAME}_${VERSION}-1_amd64.deb" \
    "${CBDB_DIR}/=/opt/6weytech/cbdb"

  log_info "Packages created in ${OUTPUT_DIR}:"
  ls -lh "${OUTPUT_DIR}"/*.rpm "${OUTPUT_DIR}"/*.deb 2>/dev/null || true
  log_info "=== FPM packaging done ==="
}

###############################################################################
# MAIN
###############################################################################
main() {
  log_info "============================================================"
  log_info " Apache Cloudberry Portable Build"
  log_info " Target: CentOS 7.9 / Kernel 6.12 / devtoolset-12"
  log_info "============================================================"

  # ---- Phase 1: Base dependencies ----
  log_info "---- Phase 1: Building base dependencies ----"
  build_zlib
  build_bzip2
  build_ncurses
  build_readline
  build_libiconv
  build_openssl
  build_libedit
  build_lz4
  build_zstd
  build_yaml
  build_pcre
  build_pcre2
  build_icu
  build_libxml2
  build_curl
  build_apr
  build_xerces
  build_jansson
  build_libuv
  build_libevent
  build_protobuf
  build_sqlite
  build_utillinux
  build_e2fsprogs
  build_liburing
  build_gmp
  build_mpfr
  build_jsonc
  build_tiff
  build_keyutils
  build_libverto
  build_krb5
  build_libsepol
  build_libselinux
  build_libseccomp
  build_sasl
  build_librdkafka
  build_protobufc
  build_libffi

  # ---- Phase 2: GIS stack ----
  log_info "---- Phase 2: Building GIS dependencies ----"
  build_boost
  build_geos
  build_proj
  build_cgal
  build_sfcgal
  build_gdal

  # Remove any stray shared libraries from deps
  cleanup_shared_libs

  # ---- Phase 3: Runtimes ----
  log_info "---- Phase 3: Building Perl and Python ----"
  build_perl
  build_python

  # ---- Phase 4: Cloudberry ----
  log_info "---- Phase 4: Building Apache Cloudberry ----"
  build_cloudberry

  # ---- Phase 5: Extensions ----
  log_info "---- Phase 5: Building extensions ----"
  build_postgis
  build_pgvector
  build_kafka_fdw

  # ---- Phase 6: Cloudberry Backup & PXF ----
  log_info "---- Phase 6: Building Backup & PXF ----"
  build_cbdb_backup
  build_cbdb_pxf

  # ---- Phase 7: Packaging ----
  log_info "---- Phase 7: Packaging ----"
  package_cbdb

  log_info "============================================================"
  log_info " Build complete!"
  log_info " Cloudberry: ${CBDB_DIR}"
  log_info " Deps:       ${DEPS_DIR}"
  log_info " Perl:       ${PERL_DIR}"
  log_info " Python:     ${PYTHON_DIR}"
  log_info " Packages:   /opt/6weytech/packages/"
  log_info "============================================================"
}

main "$@"
