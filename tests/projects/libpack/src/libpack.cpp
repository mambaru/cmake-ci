#include <libpack.hpp>
#include <libcore.hpp>
#include <iostream>

void libpack_announce() {
  std::cout << "libpack" << std::endl;
  libcore_announce();
}
