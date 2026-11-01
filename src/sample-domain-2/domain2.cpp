#include "sample-domain-2/domain2.hpp"
#include "sample-domain-1/domain1.hpp"

int sumRange(int first, int last) {
	int sum = 0;
	for (int i = first; i <= last; ++i)
		sum = add(sum, i);
	return sum;
}
