#include <librpc.hpp>
#include <libcore.hpp>
#include <iostream>

void librpc_announce() {
  std::cout << "librpc" << std::endl;
  libcore_announce();
}
