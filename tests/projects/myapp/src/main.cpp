#include <libroot.hpp>
#include <libpack.hpp>
#include <iostream>

int main() {
  std::cout << "myapp" << std::endl;
  libroot_announce();
  libpack_announce();
  return 0;
}
