extern void nuga_apply_all_relr(void);

__attribute__((constructor))
static void nuga_el_init(void) {
    nuga_apply_all_relr();
}
