/* A program for the command line. */
#include <stdio.h>
#include <osbind.h>

int main(int argc, char **argv)
{
	int i;
	printf("Hello from TOS/x86, GEMDOS %d.%02d\n", Sversion() & 0xFF, Sversion() >> 8 & 0xFF);
	for (i = 1; i < argc; i++)
		printf("argument %d: %s\n", i, argv[i]);
	return 0;
}
