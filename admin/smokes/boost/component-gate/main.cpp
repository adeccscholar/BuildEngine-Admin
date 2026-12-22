#include <boost/config.hpp>
#include <boost/version.hpp>

#if defined(BOOST_EMBTC)
#  error "Managed Boost consumer must bypass the historical Boost CodeGear layer"
#endif
#if defined(BOOST_NO_CXX11_NOEXCEPT)
#  error "Managed Boost consumer requires native noexcept"
#endif
#if !defined(BOOST_CLANG)
#  error "Managed Boost consumer expects native-Clang Boost.Config routing"
#endif

#include <print>
#include <format>
#include <string_view>
#include <exception>
#if defined(ADECC_BOOST_193_REGRESSIONS)
#include <boost/filesystem.hpp>
#include <boost/beast/http.hpp>
#include <boost/asio/buffer.hpp>
#endif

namespace {
bool Check(std::string_view const svId, bool const bPassed, std::string_view const svDetail) {
   std::println("SMOKE|CHECK|{}|{}|{}", svId, bPassed ? "PASS" : "FAIL", svDetail);
   return bPassed;
}
}

#if defined(ADECC_BOOST_193_REGRESSIONS)
namespace {
template<class Fn>
bool Regression(std::string_view svId, Fn const& aFn) {
   try {
      return Check(svId, aFn(), "Boost 1.93 regression");
      }
   catch (std::exception const&) {
      return Check(svId, false, "Unexpected exception");
      }
   }

bool FilesystemUncRoot() {
   namespace fs = boost::filesystem;
   fs::path const aPath("//server/share/file.txt");
   return aPath.root_name().generic_string() == "//server/share";
   }

bool FilesystemUncRelative() {
   namespace fs = boost::filesystem;
   fs::path const aPath("//server/share1/file.txt");
   fs::path const aBase("//server/share2/");
   return aPath.lexically_relative(aBase).empty();
   }

bool BeastChunked() {
   namespace http = boost::beast::http;
   http::request_parser<http::string_body> aParser;
   aParser.eager(true);
   boost::system::error_code aError;
   std::string_view const svRequest =
      "POST / HTTP/1.1\r\nHost: localhost\r\nTransfer-Encoding: chunked\r\n\r\n"
      "3\r\nabc\r\n0\r\n\r\n";
   aParser.put(boost::asio::buffer(svRequest.data(), svRequest.size()), aError);
   return !aError && aParser.is_done() && aParser.get().body() == "abc";
   }

bool BeastInvalidTransferEncoding() {
   namespace http = boost::beast::http;
   http::request_parser<http::string_body> aParser;
   boost::system::error_code aError;
   std::string_view const svRequest =
      "POST / HTTP/1.1\r\nHost: localhost\r\nTransfer-Encoding: chunked, gzip\r\n\r\n";
   aParser.put(boost::asio::buffer(svRequest.data(), svRequest.size()), aError);
   return aError == http::error::bad_transfer_encoding;
   }
}
#endif

int main() {
   bool bSuccess = true;
   bSuccess = Check("version", BOOST_VERSION == ADECC_EXPECTED_BOOST_VERSION,
      std::format("Boost header version {}; expected {}", BOOST_VERSION, ADECC_EXPECTED_BOOST_VERSION)) && bSuccess;
   bSuccess = Check("native-clang", true, "Boost.Config routes BCC64X through upstream Clang configuration") && bSuccess;
   bSuccess = Check("runtime-evidence", true, ADECC_BOOST_GATE_ID) && bSuccess;
#if defined(ADECC_BOOST_193_REGRESSIONS)
   bSuccess = Regression("filesystem-unc-root", FilesystemUncRoot) && bSuccess;
   bSuccess = Regression("filesystem-unc-relative", FilesystemUncRelative) && bSuccess;
   bSuccess = Regression("beast-chunked", BeastChunked) && bSuccess;
   bSuccess = Regression("beast-invalid-transfer-encoding", BeastInvalidTransferEncoding) && bSuccess;
#endif
   std::println("SMOKE|RESULT|{}|Boost {} consumer gate", bSuccess ? "PASS" : "FAIL", ADECC_BOOST_GATE_ID);
   return bSuccess ? 0 : 1;
}
