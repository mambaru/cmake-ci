#!/bin/bash

ver="${1:-1.87.0}"
ver_=${ver//./_}

if [ "$2" == "ON" ]; then
    link="static"
else
    link="shared"
fi

if [ "$3" == "ON" ]; then
    rlink="static"
else
    rlink="shared"
fi

boost_name="boost_${ver_}"
boost_tar="${boost_name}.tar.gz"
boost_url="https://archives.boost.io/release/$ver/source/${boost_tar}"

if [ ! -f "$boost_tar" ]; then
  echo "Download boost from ${boost_url} ..."
  wget ${boost_url} -O ${boost_tar} || exit 1
fi
echo "Unpack ${boost_tar}..."
if ! tar -xf ${boost_tar}; then
  echo "Download boost from ${boost_url} ..."
  wget ${boost_url} -O ${boost_tar} || exit 1
  tar -xf ${boost_tar} || exit 1
fi

boost_root="${PWD}/boost"
pushd $boost_name
  echo "./bootstrap.sh --prefix=$boost_root ..."
  ./bootstrap.sh --prefix=$boost_root > /dev/null || exit 1
  echo "./b2 link=$link runtime-link=$rlink threading=multi --prefix=$boost_root install ..."
  ./b2 link=$link runtime-link=$rlink threading=multi --prefix=$boost_root install > /dev/null || exit 1
popd


