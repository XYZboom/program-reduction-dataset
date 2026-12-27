#include <stdio.h>
signed char p[4] = {1, -2, 3, -4};
long z[4], o[4], q[4];
void f(void) {
    o[0] = p[1] + z[0];
    o[1] = p[1] + z[1];
    o[2] = (unsigned)p[0] + z[2];
    o[3] = (unsigned)p[0] + z[3];
    q[0] = (unsigned)p[0];
    q[1] = (unsigned)p[1];
    q[2] = (unsigned)p[2];
    q[3] = (unsigned)p[3];
}
void (*g)(void) = f;
int main(void) {
    g();
    printf("%ld\n", o[0]);
}
