#include <libsvc.hpp>
#include <libcore.hpp>
#include <iostream>

void libsvc_announce() {
  std::cout << "libsvc" << std::endl;
  libcore_announce();
}
