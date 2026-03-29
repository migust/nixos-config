/* user and group to drop privileges to */
static const char *user  = "nobody";
static const char *group = "nogroup";

static const char *colorname[NUMCOLS] = {
	[INIT] =   "#1a1a1a",   /* idle */
	[INPUT] =  "#4a4a4a",   /* typing */
	[FAILED] = "#7a7a7a",   /* wrong password */
};

/* treat a cleared input like a wrong password (input is cleared) */
static const int failonclear = 1;
