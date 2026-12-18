/* SPDX-License-Identifier: MIT */
/* STIC raw frame delivery (plan 06-09; D-12, D-13, D-16, A-03, A-06): the geometry derived at run time from the primary inputs, the
 * render entry point, the slot writer and the domain-16 chain.
 *
 * One slot per completed frame, written at the FRAME_END event (stamp E_k = S_(k+1)): a frame contains the accesses stamped strictly
 * below E_k, because the machine catches the STIC up to an access stamp before the access acts. The slot is a 32-byte header written
 * byte by byte, big-endian (be64 tick E_k, be64 index = the frames completed before this one, be32 width, be32 height, be32 flags with
 * bit 0 IVS_FRAME_F_DISPLAYED, be32 reserved 0) followed by `height` rows of `width` index bytes (the working plane is card_columns x
 * card_w wide, the published rows are its first `width` bytes: the cut-off 20th column, D-12). No struct is ever hashed by memory.
 *
 * The chain (domain 16) is h0 = SHA-256 of the 16 ASCII bytes IVS-VIDEO-LOG-V1 and h(n+1) = SHA-256(h(n) || header || rows), streamed
 * through the incremental SHA-256 over exactly the delivered slot bytes. It is advanced for every completed frame whether or not a
 * buffer is present, so the machine state never depends on a buffer and a sliced run equals one call (the chain is per frame, not per
 * call).
 *
 * Render (plans 06-10 and 06-11): a display-off frame is filled with the border color index (stic_reg 0x2C and 0xF,
 * video.display_off_fill border, C99); a display-on frame, Foreground/Background or Color Stack, is decoded card row by card row from
 * the row latches and the registers by the pure renderer of stic_cards.c, the color-stack pointer carried across the rows from 0; the
 * final pointer of a display-on frame is stored in s->cs_ptr (observable through the plan 06-07 report, not cleared at frame start).
 * Plan 08-04: each card row goes through ivs_stic_compose_card_row (this file), which renders the card row and overlays the moving objects
 * of stic_mob.c on its plane rows; the streamed slot and the whole plane (ivs_stic_render_plane_cs) share that one path, so they are equal
 * by construction. With every MOB register at 0 the composition returns the card row untouched.
 * Plan 08-05 (collision, D-06): ivs_stic_frame_deliver takes a non-const memory system, accumulates the collision of the frame in a local
 * uint32_t[8] while it composes the card rows (ivs_stic_collide_lines) and ORs it into the collision registers of the register file at the
 * end of the frame, with or without a video buffer (named fault COLLISION_NOT_STICKY: the write-back assigns instead of ORing).
 *
 * Plan 08-06 (border extension, delay; D-02, D-03, D-07): the plane rows of a frame, streamed or whole, come out of ONE row generator
 * (ivs_stic_rows below) that composes the card rows in order into a single card-row buffer and finishes each plane row in place: the delay
 * shift (rule STIC-R46: cards and MOBs move together, one plane position per step, right for the horizontal register and down for the vertical
 * register, clipped at the plane edges) and the two border-extension strips (rule STIC-R48, painted last over cards and MOBs). No second buffer and
 * no carry exist: output row y shows source row y - v, so a vertical delay only changes which source row feeds which output row, every source row
 * is consumed once and in order, and the bottom v source rows are never published. The columns and rows a delay exposes show the border
 * color unless a profile field says otherwise (rule STIC-R47). Collision is evaluated on the undelayed scene (the card layer and the MOBs together),
 * so a delay never changes a collision bit, and nothing here reads a delay register for timing: the schedule of stic_events.c and stic_lines.c is a
 * function of the profile and the state only (D-07, C92). Named fault DELAY_DIRECTION (plan 08-06): both delays shift the opposite way, left and up.
 *
 * Named faults (plan 06-09): VIDEO_STATE_DEPENDS_ON_BUFFER (with no buffer the chain and the count do not advance),
 * VIDEO_CHAIN_FRAMING_STRUCT_HASH (the chain hashes an image of a struct instead of the framed bytes). The file holds no static or
 * global state. */
#include "common/ivs_prelude.h"

#include "common/ivs_sha256.h"
#include "stic/stic.h"

/* The border color register of the STIC register file (stic.regmap, $2C). */
#define IVS_STIC_REG_BORDER 0x2Cu
/* The first of the four color-stack registers ($28..$2B). */
#define IVS_STIC_REG_STACK0 0x28u

uint64_t ivs_stic_next_frame_end(const ivs_stic_params *p, const ivs_stic_state *s)
{
  /* E_next = phase + (frame_index + 1) x F, from the state: the frame index is a count of FRAME_END events, never now / F (D-07). */
  return (uint64_t)p->frame_phase_ticks + (s->frame_index + 1u) * (uint64_t)p->frame_ticks;
}

ivs_stic_geom ivs_stic_geom_derive(const ivs_stic_params *p)
{
  ivs_stic_geom g;
  g.width = (p->video_card_columns - 1u) * p->video_card_w + p->video_last_column_px;
  g.height = p->video_height;
  g.stride = g.width;
  g.plane_bytes = g.width * g.height;
  g.header_bytes = IVS_FRAME_HEADER_BYTES;
  g.slot_bytes = g.header_bytes + g.plane_bytes;
  return g;
}

void ivs_video_chain_init(ivs_stic_video_row *row)
{
  static const char tag[] = "IVS-VIDEO-LOG-V1";
  memset(row, 0, sizeof *row);
  ivs_sha256_digest((const uint8_t *)tag, sizeof tag - 1u, row->chain);
}

/* 1 when the card decoder draws card row cr under the geometry of p (20 x 12 cards of 8 x 8 positions): the one condition under which a
 * display-on row is decoded from the row latches and moving objects are overlaid. */
static uint32_t ivs_stic_cards_drawable(const ivs_stic_params *p, uint32_t cr)
{
  return (p->video_card_columns == IVS_STIC_ROW_WORDS && p->video_card_w == 8u && p->video_card_h == 8u && cr < IVS_STIC_LATCH_ROWS) ? 1u : 0u;
}

/* The inputs of the card renderer from the mode of s and the border and color-stack registers of mem, each masked to 4 bits. */
static void ivs_stic_cardin_get(const ivs_stic_state *s, const ivs_memsys *mem, ivs_stic_cardin *in)
{
  uint32_t k;
  in->mode = s->mode;
  in->border = (uint32_t)mem->stic_reg[IVS_STIC_REG_BORDER] & 0xFu;
  for (k = 0u; k < 4u; k++) {
    in->stack[k] = (uint32_t)mem->stic_reg[IVS_STIC_REG_STACK0 + k] & 0xFu;
  }
}

uint32_t ivs_stic_render_card_row(const ivs_stic_params *p, const ivs_stic_state *s, const ivs_memsys *mem, uint32_t displayed, uint32_t cr,
                                  uint32_t *cs_pos, uint8_t *out)
{
  uint32_t work = p->video_card_columns * p->video_card_w * p->video_card_h;
  uint8_t fill;
  if (work > IVS_STIC_CARDROW_MAX) {
    return 0u;
  }
  if (displayed != 0u) {
    if (ivs_stic_cards_drawable(p, cr) != 0u) {
      ivs_stic_cardin in;
      ivs_stic_cardin_get(s, mem, &in);
      return ivs_stic_render_cards_row(&in, s->row_latch[cr], mem, cs_pos, out);
    }
    fill = (uint8_t)p->video_blank_value; /* a geometry the card decoder does not draw: every position not displayed */
  } else {
    fill = (uint8_t)(mem->stic_reg[IVS_STIC_REG_BORDER] & 0xFu); /* display off: the border color index */
  }
  memset(out, fill, work);
  return work;
}

uint32_t ivs_stic_compose_card_row(const ivs_stic_params *p, const ivs_stic_state *s, const ivs_memsys *mem, uint32_t displayed, uint32_t cr,
                                   uint32_t *cs_pos, uint8_t *out, uint32_t *hit)
{
  ivs_stic_mob mobs[IVS_STIC_MOBS];
  uint8_t on_mask[IVS_STIC_ROW_WORDS * 8u]; /* the on pixels of the card layer of this card row, 20 bytes per pixel row */
  uint32_t work_w = p->video_card_columns * p->video_card_w;
  uint32_t rl = p->video_row_lines;
  uint32_t n = ivs_stic_render_card_row(p, s, mem, displayed, cr, cs_pos, out);
  uint32_t k;
  uint32_t tl;
  uint32_t n_on;
  uint32_t n_act = 0u;
  uint32_t need_mask = 0u;
  if (n == 0u) {
    return 0u;
  }
  /* The card row is composed once (card_h pixel rows of the working width) and each pixel row is written to its rl television lines: row k to
   * rows rl k .. rl k + rl - 1. The copy runs bottom-up so an unread source row is never overwritten, and it happens before the early returns
   * below so a display-off or undrawable row cannot publish stale odd lines (plan 91-01, Pitfall 2). */
  for (k = p->video_card_h; k-- > 0u;) {
    uint32_t t;
    memmove(out + (size_t)(rl * k) * work_w, out + (size_t)k * work_w, work_w);
    for (t = 1u; t < rl; t++) {
      memcpy(out + (size_t)(rl * k + t) * work_w, out + (size_t)(rl * k) * work_w, work_w);
    }
  }
  if (displayed == 0u || ivs_stic_cards_drawable(p, cr) == 0u) {
    return n * rl; /* a display-off row is the border fill and draws no MOB; an undrawable row is blank */
  }
  n_on = ivs_stic_mob_decode(p, mem, s->mode, mobs);
  for (k = 0u; k < IVS_STIC_MOBS; k++) {
    n_act += mobs[k].act;
    need_mask |= (mobs[k].on != 0u && (mobs[k].flags & IVS_STIC_MOB_F_PRIO) != 0u) ? 1u : 0u;
  }
  if (hit == NULL) {
    n_act = 0u; /* the whole-plane entry points do not evaluate collision */
  }
  if (n_on == 0u && n_act == 0u) {
    return n * rl; /* no MOB is on or interacts: the duplicated card layer exactly (every MOB register at its reset value draws nothing) */
  }
  need_mask |= n_act != 0u ? 1u : 0u; /* the on pixels of the card layer matter to a MOB with the priority bit set and to the background collision bit */
  if (need_mask != 0u) {
    ivs_stic_cardin in;
    ivs_stic_cardin_get(s, mem, &in);
    (void)ivs_stic_cards_on_row(&in, s->row_latch[cr], mem, on_mask);
  }
  if (n_on != 0u) {
    for (tl = 0u; tl < p->video_card_h * rl; tl++) {
      ivs_stic_overlay_mobs_row(p, mem, mobs, cr * p->video_card_h * rl + tl,
                                need_mask != 0u ? on_mask + (size_t)(tl / rl) * IVS_STIC_ROW_WORDS : NULL, out + (size_t)tl * work_w);
    }
  }
  if (n_act != 0u) {
    /* plan 08-05: the television lines of this card row, video_row_lines per plane row */
    ivs_stic_collide_lines(p, mem, mobs, (int32_t)(cr * p->video_card_h * p->video_row_lines), p->video_card_h * p->video_row_lines, on_mask, hit);
  }
  return p->video_card_h * rl * work_w;
}

/* ---- the plane row generator (plan 08-06) ---- */

/* The registers of the border extension and the color of the strips ($32 bits 1..0 and $2C, the last masked to 4 bits as everywhere). */
#define IVS_STIC_REG_BORDER_EXT 0x32u
/* The delay registers (stic.regmap $30 and $31, written under the mask 0007): the horizontal delay in plane columns and the vertical delay in plane rows. */
#define IVS_STIC_REG_DELAY_H 0x30u
#define IVS_STIC_REG_DELAY_V 0x31u

/* The generator of the plane rows of one frame: the source card rows are composed in order into one card-row buffer (buf, caller-owned,
 * IVS_STIC_CARDROW_MAX bytes) and each output row is finished in place. y is the next output plane row, cr the next card row to compose. */
typedef struct ivs_stic_rows {
  const ivs_stic_params *p;
  const ivs_stic_state *s;
  const ivs_memsys *mem;
  uint32_t *cs_pos;   /* the color-stack pointer carried across the card rows */
  uint32_t *hit;      /* the collision accumulation of the frame, NULL for the whole-plane entry points */
  uint8_t *buf;       /* one composed card row, then its rows finished in place */
  uint32_t displayed;
  uint32_t work_w;    /* the working width of a plane row */
  uint32_t height;    /* plane rows */
  uint32_t ext;       /* the border-extension register, bit 0 the left strip and bit 1 the top strip */
  uint32_t border;    /* the border color index, the color of the strips */
  int32_t sh;         /* the horizontal delay: output column x shows source column x - sh (positive moves the picture right) */
  int32_t sv;         /* the vertical delay: output row y shows source row y - sv (positive moves the picture down) */
  uint32_t y;
  uint32_t cr;
  uint32_t failed;    /* 1 when a card row could not be composed: the row generator stops */
} ivs_stic_rows;

static void ivs_stic_rows_init(ivs_stic_rows *r, const ivs_stic_params *p, const ivs_stic_state *s, const ivs_memsys *mem, uint32_t displayed,
                               uint32_t *cs_pos, uint32_t *hit, uint8_t *buf)
{
  memset(r, 0, sizeof *r);
  r->p = p;
  r->s = s;
  r->mem = mem;
  r->cs_pos = cs_pos;
  r->hit = hit;
  r->buf = buf;
  r->displayed = displayed;
  r->work_w = p->video_card_columns * p->video_card_w;
  r->height = p->video_height; /* the published television-line count, one plane row per TV line */
  if (displayed != 0u && ivs_stic_cards_drawable(p, 0u) != 0u) {
    /* a display-off frame is the border fill and a geometry the card decoder does not draw is blank: neither takes the strips */
    r->ext = (uint32_t)mem->stic_reg[IVS_STIC_REG_BORDER_EXT] & 3u;
    r->border = (uint32_t)mem->stic_reg[IVS_STIC_REG_BORDER] & 0xFu;
    r->sh = (int32_t)((uint32_t)mem->stic_reg[IVS_STIC_REG_DELAY_H] & 7u); /* the three-bit register width is the delay range (held by absence) */
    r->sv = (int32_t)((uint32_t)mem->stic_reg[IVS_STIC_REG_DELAY_V] & 7u);
#ifdef IVS_FAULT_DELAY_DIRECTION
    r->sh = -r->sh; /* named fault DELAY_DIRECTION: both delays shift the opposite way (left and up), so the exposed area is on the right and below */
    r->sv = -r->sv;
#endif
  }
}

/* Composes the card rows up to and including card row last (never twice, never past the last card row); 0 and r->failed when one fails. */
static uint32_t ivs_stic_rows_compose_to(ivs_stic_rows *r, uint32_t last)
{
  while (r->cr <= last && r->cr < r->p->video_card_rows) {
    if (ivs_stic_compose_card_row(r->p, r->s, r->mem, r->displayed, r->cr, r->cs_pos, r->buf, r->hit) == 0u) {
      r->failed = 1u;
      return 0u;
    }
    r->cr += 1u;
  }
  return 1u;
}

/* Paints the extension strips of the plane row pr over the published columns of row (rule STIC-R48, painted last over cards and MOBs): bit 1 the
 * first video_border_ext_rows display rows, each covering video_row_lines television lines (16 for the first profile), entirely, bit 0 the first
 * video_border_ext_cols columns of every row. The cut-off column is never painted. pr is the row index of the coordinate system the strip lives in:
 * the output row for a strip fixed to the display, the source row for a strip that follows the delay (video_border_follows_delay). */
static void ivs_stic_rows_strips(const ivs_stic_rows *r, uint8_t *row, uint32_t pr)
{
  uint32_t width = r->p->video_width;
  if ((r->ext & 2u) != 0u && pr < r->p->video_border_ext_rows * r->p->video_row_lines) {
    memset(row, (int)r->border, width);
    return;
  }
  if ((r->ext & 1u) != 0u) {
    memset(row, (int)r->border, r->p->video_border_ext_cols < width ? r->p->video_border_ext_cols : width);
  }
}

/* The value of the positions a delay exposes (rule STIC-R47, pinned): the border color with video_delay_exposed_fill, else the not-displayed value. */
static uint8_t ivs_stic_rows_exposed_value(const ivs_stic_rows *r)
{
  return r->p->video_delay_exposed_fill != 0u ? (uint8_t)r->border : (uint8_t)r->p->video_blank_value;
}

/* The published columns [lo, hi) of an output row take the source columns [lo - sh, hi - sh): a positive delay moves the picture right and exposes
 * the columns [0, sh), a negative one (the named fault only) moves it left and exposes [width + sh, width). The cut-off column is not touched. */
static void ivs_stic_rows_shift(const ivs_stic_rows *r, uint8_t *row, int32_t *lo_out, int32_t *hi_out)
{
  int32_t width = (int32_t)r->p->video_width;
  int32_t lo = r->sh > 0 ? r->sh : 0;
  int32_t hi = r->sh < 0 ? width + r->sh : width;
  uint8_t fill = ivs_stic_rows_exposed_value(r);
  memmove(row + lo, row + (lo - r->sh), (size_t)(hi - lo));
  memset(row, (int)fill, (size_t)lo);
  memset(row + hi, (int)fill, (size_t)(width - hi));
  *lo_out = lo;
  *hi_out = hi;
}

/* The pinned remainder of the exposed area (video_delay_mob_in_exposed 1, rule STIC-R47): the MOB pixels that the delay shifts out of the margin of
 * the object field into the exposed columns [0, lo) and [hi, width) of an output row (all published columns for a row that is itself exposed) are
 * drawn there. The MOBs are decoded again and moved by the delay (left by sh, top by sv plane rows of video_row_lines lines), overlaid on a scratch
 * copy of the row at output row y, and only the exposed columns are copied back. The MOBs of the source plane are not touched. */
static void ivs_stic_rows_mob_margin(const ivs_stic_rows *r, uint8_t *row, uint32_t y, int32_t lo, int32_t hi)
{
  ivs_stic_mob mobs[IVS_STIC_MOBS];
  uint8_t tmp[IVS_STIC_ROW_WORDS * 8u];
  int32_t width = (int32_t)r->p->video_width;
  uint32_t k;
  if (r->work_w > sizeof tmp) {
    return; /* unreachable for a geometry the card decoder draws (20 columns of 8 positions) */
  }
  (void)ivs_stic_mob_decode(r->p, r->mem, r->s->mode, mobs);
  for (k = 0u; k < IVS_STIC_MOBS; k++) {
    mobs[k].left = (int16_t)(mobs[k].left + r->sh);
    mobs[k].top = (int16_t)(mobs[k].top + (int32_t)r->p->video_row_lines * r->sv);
  }
  memcpy(tmp, row, r->work_w);
  ivs_stic_overlay_mobs_row(r->p, r->mem, mobs, y, NULL, tmp);
  memcpy(row, tmp, (size_t)lo);
  memcpy(row + hi, tmp + hi, (size_t)(width - hi));
}

/* The next finished plane row (work_w bytes, valid until the next call), or NULL when the frame is complete or a card row failed (r->failed). Output
 * row y is the source row y - sv with its columns moved by sh; a row with no source row (the top rows a positive vertical delay exposes) is the
 * exposed value, and the strips come last. Source rows are consumed in order, each once, so the one card-row buffer is all the storage there is; the
 * call that finds every row delivered composes whatever card rows are left, so the collision accumulation and the final color-stack pointer cover the
 * whole frame. */
static const uint8_t *ivs_stic_rows_next(ivs_stic_rows *r)
{
  const ivs_stic_params *p = r->p;
  uint32_t y = r->y;
  int32_t sy;
  int32_t lo = 0;
  int32_t hi = (int32_t)p->video_width;
  uint8_t *row;
  if (r->failed != 0u) {
    return NULL;
  }
  if (y >= r->height) {
    (void)ivs_stic_rows_compose_to(r, p->video_card_rows);
    return NULL;
  }
  sy = (int32_t)y - r->sv * (int32_t)p->video_row_lines; /* the vertical delay register is in display rows; the plane is in television lines */
  if (sy < 0 || sy >= (int32_t)r->height) {
    /* no source row feeds this output row: it is exposed (the card-row buffer holds no source row that is still to be published here) */
    row = r->buf;
    memset(row, (int)ivs_stic_rows_exposed_value(r), p->video_width);
    memset(row + p->video_width, (int)p->video_blank_value, r->work_w - p->video_width);
    if (p->video_delay_mob_in_exposed != 0u) {
      ivs_stic_rows_mob_margin(r, row, y, (int32_t)p->video_width, (int32_t)p->video_width);
    }
    if (r->ext != 0u && p->video_border_follows_delay == 0u) {
      ivs_stic_rows_strips(r, row, y);
    }
  } else {
    uint32_t span = p->video_card_h * p->video_row_lines; /* the television lines of one card row in the buffer */
    if (ivs_stic_rows_compose_to(r, (uint32_t)sy / span) == 0u) {
      return NULL;
    }
    row = r->buf + (size_t)((uint32_t)sy % span) * r->work_w;
    if (r->ext != 0u && p->video_border_follows_delay != 0u) {
      ivs_stic_rows_strips(r, row, (uint32_t)sy); /* a strip that follows the delay is painted on the undelayed row and moves with it */
    }
    if (r->sh != 0) {
      ivs_stic_rows_shift(r, row, &lo, &hi);
      if (p->video_delay_mob_in_exposed != 0u) {
        ivs_stic_rows_mob_margin(r, row, y, lo, hi);
      }
    }
    if (r->ext != 0u && p->video_border_follows_delay == 0u) {
      ivs_stic_rows_strips(r, row, y);
    }
  }
  r->y = y + 1u;
  return row;
}

uint32_t ivs_stic_render_plane_cs(const ivs_stic_params *p, const ivs_stic_state *s, const ivs_memsys *mem, uint32_t displayed, uint8_t *plane,
                                  uint32_t *cs_final)
{
  uint8_t buf[IVS_STIC_CARDROW_MAX];
  ivs_stic_rows rows;
  uint32_t work_w = p->video_card_columns * p->video_card_w;
  uint32_t pos = 0u;
  uint32_t y;
  if ((uint64_t)p->video_height * work_w > IVS_STIC_PLANE_MAX ||
      (uint64_t)p->video_card_h * p->video_row_lines * work_w > IVS_STIC_CARDROW_MAX) {
    return 0u;
  }
  ivs_stic_rows_init(&rows, p, s, mem, displayed, &pos, NULL, buf);
  for (y = 0u; y < rows.height; y++) {
    const uint8_t *src = ivs_stic_rows_next(&rows);
    if (src == NULL) {
      return 0u;
    }
    memcpy(plane + (size_t)y * rows.work_w, src, rows.work_w);
  }
  if (ivs_stic_rows_next(&rows) != NULL || rows.failed != 0u) {
    return 0u;
  }
  if (cs_final != NULL) {
    *cs_final = pos;
  }
  return rows.height * rows.work_w; /* the whole working plane: 160 x 192 = 30,720 for the first profile */
}

uint32_t ivs_stic_render_plane(const ivs_stic_params *p, const ivs_stic_state *s, const ivs_memsys *mem, uint32_t displayed, uint8_t *plane)
{
  return ivs_stic_render_plane_cs(p, s, mem, displayed, plane, NULL);
}

/* Writes v big-endian into n bytes at out, one byte at a time. */
static void ivs_frame_be(uint8_t *out, uint32_t n, uint64_t v)
{
  uint32_t i;
  for (i = 0u; i < n; i++) {
    out[i] = (uint8_t)((v >> (8u * (n - 1u - i))) & 0xFFu);
  }
}

void ivs_stic_frame_deliver(const ivs_stic_params *p, ivs_stic_state *s, ivs_memsys *mem, ivs_stic_video_row *row, ivs_stic_sink *sink,
                            uint64_t end_tick)
{
  uint8_t cardrow[IVS_STIC_CARDROW_MAX];
  uint8_t header[IVS_FRAME_HEADER_BYTES];
  uint32_t hit[IVS_STIC_MOBS]; /* plan 08-05: the collision of this frame, bit j of hit[i] = MOB i and MOB j share a position */
  ivs_sha256 ctx;
  ivs_stic_rows rows;
  ivs_stic_geom g = ivs_stic_geom_derive(p);
  uint32_t work_w = p->video_card_columns * p->video_card_w;
  uint32_t displayed = s->windows_active != 0u ? 1u : 0u;
  uint32_t i;
  uint32_t y = 0u;
  uint32_t cs_pos = 0u; /* the color-stack pointer restarts at 0 for every frame render (D-06) */
  uint32_t deliver;
  uint8_t *out = NULL;
  if (g.width > work_w || g.header_bytes != IVS_FRAME_HEADER_BYTES || p->video_card_h * p->video_row_lines * work_w > IVS_STIC_CARDROW_MAX) {
    /* A geometry the card-row working buffer cannot hold: no frame is produced. The generator refuses such a profile
     * (cmake/IvsSticTable.cmake), so this is never reached; if it ever is, the run ends INTERNAL through video_overflow
     * instead of letting frame_index advance with no frame (Phase 6 review WR-03). */
#ifndef IVS_FAULT_VIDEO_GEOMETRY_SKIP_SILENT
    if (sink != NULL) {
      sink->video_overflow = 1u;
    }
#endif
    return;
  }
  memset(header, 0, sizeof header);
  memset(hit, 0, sizeof hit);
  ivs_frame_be(header + 0u, 8u, end_tick);
  ivs_frame_be(header + 8u, 8u, row->count);
  ivs_frame_be(header + 16u, 4u, g.width);
  ivs_frame_be(header + 20u, 4u, g.height);
  ivs_frame_be(header + 24u, 4u, displayed != 0u ? IVS_FRAME_F_DISPLAYED : 0u);
  ivs_frame_be(header + 28u, 4u, 0u);
#ifdef IVS_FAULT_VIDEO_STATE_DEPENDS_ON_BUFFER
  if (sink == NULL || sink->video == NULL) {
    return; /* named fault: with no buffer the chain and the count do not advance */
  }
#endif
  deliver = 0u;
  if (sink != NULL && sink->video != NULL) {
    if (sink->video_cap - sink->video_written >= (uint64_t)g.slot_bytes) {
      deliver = 1u;
      out = sink->video + sink->video_written;
      memcpy(out, header, sizeof header);
    } else {
      sink->video_overflow = 1u; /* never expected: the capacity rule of the run call proves the room */
    }
  }
  ivs_sha256_init(&ctx);
  ivs_sha256_update(&ctx, row->chain, 32u);
#ifdef IVS_FAULT_VIDEO_CHAIN_FRAMING_STRUCT_HASH
  {
    /* named fault: the chain hashes an image of a struct (host byte order and padding) instead of the framed header */
    struct {
      uint32_t flags;
      uint64_t tick;
      uint32_t width;
      uint64_t index;
      uint32_t height;
    } image;
    memset(&image, 0, sizeof image);
    image.flags = displayed != 0u ? IVS_FRAME_F_DISPLAYED : 0u;
    image.tick = end_tick;
    image.width = g.width;
    image.index = row->count;
    image.height = g.height;
    ivs_sha256_update(&ctx, (const uint8_t *)&image, sizeof image);
  }
#else
  ivs_sha256_update(&ctx, header, sizeof header);
#endif
  ivs_stic_rows_init(&rows, p, s, mem, displayed, &cs_pos, hit, cardrow);
  for (y = 0u; y < g.height; y++) {
    const uint8_t *src = ivs_stic_rows_next(&rows);
    if (src == NULL) {
      if (sink != NULL) {
        sink->video_overflow = 1u; /* unreachable for a generated profile (see above): a short frame is an INTERNAL stop, never a quiet one */
      }
      break;
    }
    ivs_sha256_update(&ctx, src, g.width);
    if (deliver != 0u) {
      memcpy(out + g.header_bytes + (size_t)y * g.stride, src, g.width);
    }
  }
  (void)ivs_stic_rows_next(&rows); /* every row is out: this call composes whatever card rows are left (collision and the color-stack pointer cover the frame) */
  ivs_sha256_final(&ctx, row->chain);
  row->count += 1u;
  if (displayed != 0u) {
    s->cs_ptr = cs_pos & 3u; /* the final pointer of the frame just rendered; a display-off frame leaves it as it was */
  }
  /* The grid lines that no card row owns (above and below the plane) take part in collision too (R45, pinned: the border bit and the off-screen
   * MOB against MOB bits); a frame with the display off evaluates nothing unless video_collision_display_off asks for it, and then over the whole
   * grid with no card layer. */
  if (displayed != 0u && ivs_stic_cards_drawable(p, 0u) != 0u) {
    ivs_stic_collide_edges(p, mem, s->mode, 0u, hit);
  } else if (displayed == 0u && p->video_collision_display_off != 0u) {
    ivs_stic_collide_edges(p, mem, s->mode, 1u, hit);
  }
  /* The collision of the frame goes into the register file here, at the end of the frame, whatever the sink is (D-06): the OR is not
   * conditional on a buffer, so the machine state does not depend on one. The picture above was a function of the registers as they were
   * before this OR, and a CPU read stamped inside the frame never saw these bits (the register window closes long before the frame end). */
#ifdef IVS_FAULT_COLLISION_NOT_STICKY
  /* named fault COLLISION_NOT_STICKY: the write-back assigns the frame's bits to the registers instead of ORing them in, so a frame in which nothing
   * overlaps clears every bit and nothing is sticky */
  for (i = 0u; i < IVS_STIC_MOBS; i++) {
    mem->stic_reg[IVS_MEMSYS_STIC_COLLISION_FIRST + i] = (uint16_t)(hit[i] & 0x03FFu);
  }
#else
  for (i = 0u; i < IVS_STIC_MOBS; i++) {
    if (hit[i] != 0u) {
      ivs_memsys_stic_collision_or_internal(mem, i, hit[i]);
    }
  }
#endif
  if (sink != NULL) {
    sink->video_frames += 1u;
    if (deliver != 0u) {
      sink->video_written += (uint64_t)g.slot_bytes;
    }
  }
}
