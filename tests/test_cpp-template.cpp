#include <catch2/catch_test_macros.hpp>
#include <cpp-template/cpp-template.hpp>

TEST_CASE("sumTo adds 1..n") {
	CHECK(sumTo(0) == 0);
	CHECK(sumTo(10) == 55);
}
