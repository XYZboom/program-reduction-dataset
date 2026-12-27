#include <stddef.h>
#include <stdlib.h>

typedef void (*sel_freefunc)(void *);

struct gmx_ana_selmethod_t
{
  sel_freefunc free;
  int nparams;
  int *param;
};

void gmx_selelem_free_method(struct gmx_ana_selmethod_t* method, void* mdata);

void gmx_selelem_free_method(struct gmx_ana_selmethod_t* method, void* mdata)
{
    sel_freefunc free_func = NULL;

    /* Save the pointer to the free function. */
    if (method && method->free)
    {
        free_func = method->free;
    }

    /* Free the method itself.
     * Has to be done before freeing the method data, because parameter
     * values are typically stored in the method data, and here we may
     * access them. */
    if (method)
    {
        /* Free the memory allocated for the parameters that are not managed
         * by the selection method itself. */
        for (int i = 0; i < method->nparams; ++i)
        {
            free(&method->param[i]);
        }
        free(method->param);
        free(method);
    }
    /* Free method data. */
    if (mdata)
    {
        if (free_func)
            free_func(mdata);
    }
}