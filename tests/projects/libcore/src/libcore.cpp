#include <libcore.hpp>
#include <libbase.hpp>
#include <libjson.hpp>
#include <liblog.hpp>
#include <libflow.hpp>
#include <libbuf.hpp>
#include <libmsg.hpp>
#include <libstat.hpp>
#include <iostream>

void libcore_announce() {
  std::cout << "libcore" << std::endl;
  libbase_announce();
  libjson_announce();
  liblog_announce();
  libflow_announce();
  libbuf_announce();
  libmsg_announce();
  libstat_announce();
}
