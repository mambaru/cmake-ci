#include <libio.hpp>
#include <libcore.hpp>
#include <iostream>

void libio_announce() {
  std::cout << "libio" << std::endl;
  libcore_announce();
}
