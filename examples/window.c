/* A GEM window with some text in it. */
#include <gem.h>

static short handle, cw, ch, bw, bh;

static void draw(short win, GRECT *dirty)
{
	GRECT r, work;
	short p[4];
	wind_update(BEG_UPDATE);
	graf_mouse(M_OFF, 0);
	wind_get_grect(win, WF_WORKXYWH, &work);
	wind_get_grect(win, WF_FIRSTXYWH, &r);
	while (r.g_w && r.g_h) {
		if (rc_intersect(dirty, &r)) {
			grect_to_array(&r, p);
			vs_clip(handle, 1, p);
			vsf_color(handle, G_WHITE);
			vr_recfl(handle, p);
			v_gtext(handle, work.g_x + 2 * cw, work.g_y + 2 * ch, "Hello from TOS/x86");
			vs_clip(handle, 0, p);
		}
		wind_get_grect(win, WF_NEXTXYWH, &r);
	}
	graf_mouse(M_ON, 0);
	wind_update(END_UPDATE);
}

int main(void)
{
	static short in[11] = { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2 }, out[57];
	short win, msg[8];
	GRECT r;
	if (appl_init() < 0)
		return 1;
	handle = graf_handle(&cw, &ch, &bw, &bh);
	v_opnvwk(in, &handle, out);
	wind_get_grect(0, WF_WORKXYWH, &r);
	win = wind_create_grect(NAME | CLOSER | MOVER, &r);
	wind_set_str(win, WF_NAME, "Window");
	r.g_x += 40; r.g_y += 40; r.g_w = 30 * cw; r.g_h = 8 * ch;
	wind_open_grect(win, &r);
	graf_mouse(ARROW, 0);
	for (;;) {
		evnt_mesag(msg);
		if (msg[0] == WM_REDRAW)
			draw(msg[3], (GRECT *)&msg[4]);
		else if (msg[0] == WM_TOPPED)
			wind_set(msg[3], WF_TOP, 0, 0, 0, 0);
		else if (msg[0] == WM_MOVED)
			wind_set_grect(msg[3], WF_CURRXYWH, (GRECT *)&msg[4]);
		else if (msg[0] == WM_CLOSED)
			break;
	}
	wind_close(win);
	wind_delete(win);
	v_clsvwk(handle);
	appl_exit();
	return 0;
}
