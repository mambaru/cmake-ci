#include <libroot.hpp>
#include <libcore.hpp>
#include <libsvc.hpp>
#include <libio.hpp>
#include <librpc.hpp>
#include <iostream>

void libroot_announce() {
  std::cout << "libroot" << std::endl;
  libcore_announce();
  libsvc_announce();
  libio_announce();
  librpc_announce();
}
