/* See LICENSE file for copyright and license details. */

/* interval between updates (in ms) */
const unsigned int interval = 1000;

/* text to show if no value can be retrieved */
static const char unknown_str[] = "n/a";

/* maximum output string length */
#define MAXLEN 2048

static const struct arg args[] = {
	/* function        format                argument */
	// { wifi_essid,      "WiFi %s | ",         "wlp0s20f3" },
	{ run_command,     "VOL %s | ",          "wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{if ($3 == \"[MUTED]\") print \"mute\"; else printf \"%d\", $2 * 100}'" },
	// { run_command,     "BRI %s%% | ",        "sh -c 'cur=$(cat /sys/class/backlight/intel_backlight/brightness); max=$(cat /sys/class/backlight/intel_backlight/max_brightness); awk -v c=\"$cur\" -v m=\"$max\" \"BEGIN { printf \\\"%d\\\", (c * 100) / m }\"'" },
	{ battery_perc,    "BAT %s%% | ",        "BAT0" },
	{ ram_used,        "RAM %s | ",          NULL },
	{ datetime,        "%s",                 "%a %d %b %H:%M" },
};
