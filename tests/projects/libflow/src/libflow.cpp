#include <libflow.hpp>
#include <libbase.hpp>
#include <libjson.hpp>
#include <liblog.hpp>
#include <iostream>

void libflow_announce() {
  std::cout << "libflow" << std::endl;
  libbase_announce();
  libjson_announce();
  liblog_announce();
}
