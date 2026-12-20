/* SPDX-License-Identifier: MIT */
/* ivs-present: the project's build-only presentation limb (Phase 23, plan 23-02, TOOL-10, D23-01). One
 * binary, six options, no window, never installed, driven by an operator from a shell and by nothing
 * else. The frozen contract is docs/presenting.md: this file implements its `## Command surface` (the six
 * options, `--help`, the three exit statuses), its `## Refusal tokens` (the three refusals and the CI
 * refusal that precedes them all) and the output policy of its `## Rights`. Where this file's prose and
 * that page disagree, the page wins.
 *
 * The output policy, decided before anything is created, in the order the frozen page states: the
 * physical parent of the output is compared with the physical work-tree root (IVS_PRESENT_TREE_ROOT,
 * resolved at run time) and refused when it is inside and not under refs/; then the name's extension is
 * refused when it does not end in `.ppm` or `.wav`; then an existing path is refused, a dangling symlink
 * included; only then is the file created exclusively. Both outputs are checked before either is created,
 * so a refusal never leaves the first file behind. The core never sees a path: the tool opens and writes
 * its own files, and no core file is edited by this phase.
 *
 * Exit statuses, and only three: 0 the work is done (both outputs exist and are closed), 1 a named
 * refusal (one stderr line `ivs-present: <token>: <detail>`, nothing on stdout, no output file left),
 * 2 a usage, bound or file error (one stderr line, no token). Each refusal token is a standalone
 * double-quoted literal in this file, because the coverage id extracts them from every source in this
 * directory with `grep -h -o -E '"present-[a-z-]+"'`, and a token assembled from fragments would read as
 * an unreachable refusal.
 *
 * The palette label travels with the picture and with this file's header: the palette is
 * `project-chosen approximate colours` (docs/presentation.md clause 2, cited by number and not
 * restated). A picture or a sound a person judges is never evidence (clause 5): nothing in this limb
 * reads a pixel, a sample or a digest of either output.
 *
 * Naming discipline (GUARDRAILS-v0.5 W3, tools/check/rights-lib.cmake's naming limb): this directory is
 * inside the naming limb's scope, so the two spellings the presentation-output ledger row refuses never
 * appear here. The artifact is named "a presented picture or sound" in prose; the row in data/rights/
 * carries the refused spellings, and tools/check/controls/rights-presented-owner-art proves both refused.
 *
 * The containment decision and the create are the SAME decision, held across the run (F-01, T-23-04). The
 * physical parent that containment approved is opened once, as an O_DIRECTORY descriptor, before the
 * machine runs, and each output is created with `openat` on that descriptor rather than with a fresh open
 * of the path string: a concurrent writer that replaces the path component during the 3.43 s of a
 * 2596-frame run cannot redirect the create, because the descriptor pins the directory object and not its
 * name. The identity is also re-checked immediately before the create -- `fstat` of the held descriptor
 * against `stat` of the physical parent the path resolves to now -- so a swap is a NAMED refusal
 * (`present-output-tree`, exit 1, one stderr line, no file) rather than a silent success in a directory
 * the operator will not find. Recorded deviation from the frozen page: a parent whose identity changes
 * during the run is refused even when the new parent is also outside the tree, which the page's "an output
 * outside the tree is accepted" does not describe; the page describes a path, and a path that changes
 * identity mid-run is not the path that was accepted.
 *
 * Bounds (D23-09): a cap that is reached is a harness failure, never a truncation. The frame count and
 * the projected sound are checked before the machine runs (present_run.c) and the measured picture and
 * sound are checked again here, before the first write. A partial file this invocation created is removed
 * only when its device and inode pair still matches the pair kept from the create, so a file someone else
 * put at that path is never deleted by this limb; a file whose identity was never read is never removed.
 *
 * Stated limit of the containment rule (WR-01). "The work tree" in the frozen page means the tree this
 * BINARY was configured against: IVS_PRESENT_TREE_ROOT is ${PROJECT_SOURCE_DIR} baked in at configure
 * time (tools/present/CMakeLists.txt), not a property of the invocation. Within that tree the rule is
 * exact for every spelling, and it fails closed when the root no longer resolves, but a second checkout
 * of this repository -- a second clone, a `git worktree`, or a copy taken with `git archive` -- is
 * physically outside that directory and is therefore accepted. Resolving the root at run time from the
 * binary's own location would only move the boundary (a copy of the binary carries no tree with it), so
 * the limit is stated here rather than traded for a resolution that can fail on a PATH invocation. */

/* The feature macros precede the first include here and nowhere else in this limb, the same rule
 * runner/hostio.c and tools/bench/bench_host.c follow. The Apple define is tools/bench/bench_host.c:10's
 * precedent: Apple libc hides O_NOFOLLOW -- the create's final-component half -- under a strict
 * _POSIX_C_SOURCE, and O_NOFOLLOW is what names, at the create, the refusal O_EXCL already gives. */
/* glibc declares realpath only under __USE_XOPEN_EXTENDED; name the X/Open level too so a
 * strict -std=c17 clang build on Linux sees the declaration. */
#define _XOPEN_SOURCE 700
#define _POSIX_C_SOURCE 200809L
#ifdef __APPLE__
#define _DARWIN_C_SOURCE 1
#endif

#include <errno.h>
#include <fcntl.h>
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#include "ivs/ivs.h"
#include "ivs_refpcm.h"

#include "present.h"

/* The frozen page's two refusal tokens plus the third, each one standalone double-quoted literal: the
 * coverage id extracts the tool's token set from every source in this directory with
 * `grep -h -o -E '"present-[a-z-]+"'`, so a token assembled from fragments would read as a page line the
 * tool cannot print. */
static const char pr_tok_output_tree[] = "present-output-tree";
static const char pr_tok_output_exists[] = "present-output-exists";
static const char pr_tok_output_extension[] = "present-output-extension";

/* One output's approved directory, held as a descriptor across the machine run (F-01). `dir_fd` is an
 * O_DIRECTORY descriptor on the physical parent the containment decision approved, and it is the only
 * handle the create uses; `dir_phys` is that parent's resolved spelling, kept for the re-check's detail
 * and for the identity comparison. */
typedef struct pr_out_target {
  int dir_fd;                 /* -1 when no descriptor is held */
  char dir_phys[PR_PATH_MAX]; /* the physical parent containment approved */
} pr_out_target;

/* The outcome of the output policy, in the frozen order: containment, extension, existence. */
#define PR_OPEN_OK 0
#define PR_OPEN_REFUSED_TREE 1
#define PR_OPEN_REFUSED_EXTENSION 2
#define PR_OPEN_REFUSED_EXISTS 3
#define PR_OPEN_ERROR 4

/* ---- the command surface ---- */

static const char *const pr_help_lines[] = {
  "ivs-present, the project's build-only presentation limb: one picture and one sound of an owner run.\n",
  "usage:\n",
  "  ivs-present --exec <path> --grom <path> [--cart <path>] --frames <n>\n",
  "              --frame-out <path.ppm> --audio-out <path.wav>\n",
  "exit: 0 the work is done, 1 a named refusal, 2 a usage, bound or file error.\n",
};

static int pr_help(void)
{
  size_t i;
  for (i = 0u; i < sizeof pr_help_lines / sizeof pr_help_lines[0]; i++) {
    (void)fputs(pr_help_lines[i], stdout);
  }
  return PR_EXIT_OK;
}

/* One stderr line beginning `ivs-present: usage error`, no token and nothing on stdout. Exactly one
 * line, unlike tools/inspect's usage text: the frozen page allows one stderr line for a usage error and
 * `--help` is where the surface is documented. */
static int pr_usage(const char *what)
{
  (void)fprintf(stderr, "ivs-present: usage error: %s\n", what);
  return PR_EXIT_ERROR;
}

/* One stderr line, prefixed and carrying the token; nothing on stdout. */
static int pr_refuse(const char *token, const char *detail)
{
  (void)fprintf(stderr, "ivs-present: %s: %s\n", token, detail);
  return PR_EXIT_REFUSED;
}

/* One stderr line with no token, for the classes the page says carry none. */
static int pr_error(const char *detail)
{
  (void)fprintf(stderr, "ivs-present: %s\n", detail);
  return PR_EXIT_ERROR;
}

/* A frame count of decimal digits only, at least 1 and at most PR_FRAMES_MAX. Anything else -- a sign, a
 * letter, a trailing byte, zero, or a count above the cap -- is a usage error before any run. */
static int pr_parse_frames(const char *a, uint32_t *out)
{
  uint64_t v = 0u;
  size_t k;
  if (a[0] == '\0') {
    return 0;
  }
  for (k = 0u; a[k] != '\0'; k++) {
    if (a[k] < '0' || a[k] > '9') {
      return 0;
    }
    v = v * 10u + (uint64_t)(a[k] - '0');
    if (v > 100000000u) {
      return 0;
    }
  }
  if (v == 0u || v > (uint64_t)PR_FRAMES_MAX) {
    return 0;
  }
  *out = (uint32_t)v;
  return 1;
}

/* ---- the output policy ---- */

/* Fills `detail` with `lead` followed by `path`, into at most `cap` bytes and never one byte past them.
 * This is a BOUNDED WRITER, not a silenced warning: the four details that name a PR_PATH_MAX (4096) byte
 * directory -- `cannot resolve the output directory ...`, `cannot open ...`, `cannot stat ...` -- write
 * into a PR_DETAIL_MAX (320) byte line, and GCC 13's -Wformat-truncation is right that a `%s` of a 4096
 * byte array into a 320 byte buffer may be cut. The cut is intended and reachable; what must not happen is
 * an unbounded format writing past the line. Here the copy stops at the destination's own end, so the
 * truncation is impossible to get wrong rather than merely unreported.
 *
 * The bytes produced are identical to those of the `snprintf(detail, cap, "<lead>%s", path)` it replaces:
 * `lead` whole when it fits, then as much of `path` as the room before the terminating NUL allows, and a
 * NUL always. The longest lead at the four sites is 36 bytes (`cannot resolve the output directory `), so a
 * maximal path leaves 283 of its bytes in the line -- a detail line names the path, it does not have to
 * carry the whole of it, and `pr_refuse` prints the one line whatever its length. `cap` is 0 is not a
 * shape any caller has (every one passes sizeof a PR_DETAIL_MAX buffer) and is handled so the writer is
 * total: no byte is written and the caller still holds a zero-length line. */
static void pr_detail_lead_path(char *detail, size_t cap, const char *lead, const char *path)
{
  size_t leadlen;
  size_t pathlen;
  size_t room;

  if (cap == 0u) {
    return;
  }
  leadlen = strlen(lead);
  if (leadlen > cap - 1u) {
    leadlen = cap - 1u;
  }
  (void)memcpy(detail, lead, leadlen);
  room = cap - 1u - leadlen;
  pathlen = strlen(path);
  if (pathlen > room) {
    pathlen = room;
  }
  if (pathlen > 0u) {
    (void)memcpy(detail + leadlen, path, pathlen);
  }
  detail[leadlen + pathlen] = '\0';
}

/* Fills dir with the parent component of out -- everything before its last `/`, `.` when the path carries
 * none, and `/` when the parent is the root -- and returns 0, or -1 when the path does not fit `cap`. One
 * implementation, because the containment decision and the create-time identity re-check must split the
 * path the same way: two splitters would be two answers to one question. */
static int pr_parent_of(const char *out, char *dir, size_t cap)
{
  const char *slash;
  size_t n;

  if (strlen(out) >= cap) {
    return -1;
  }
  slash = strrchr(out, '/');
  if (slash == NULL) {
    (void)memcpy(dir, ".", 2u);
    return 0;
  }
  n = (size_t)(slash - out);
  if (n == 0u) {
    dir[0] = '/';
    dir[1] = '\0';
    return 0;
  }
  (void)memcpy(dir, out, n);
  dir[n] = '\0';
  return 0;
}

/* 1 when the physical parent directory of out lies inside the work tree and is not under refs/, 0 when it
 * is outside or under refs/, -1 when the question cannot be answered (detail is then filled). The parent
 * is resolved physically, so a spelling through `..` or through a symlink to a directory inside the tree
 * gets the same answer as the literal path: tools/inspect/inspect.c:296-340's technique, copied verbatim
 * in behaviour with `ix_` -> `pr_`, and the one the frozen page's three spellings require. An
 * unresolvable parent is a refusal, never a blind write. `parent` receives that resolved spelling, which
 * is the directory the caller then holds open (F-01). */
static int pr_inside_tree(const char *out, char *parent, size_t pcap, char *detail, size_t cap)
{
  char root[PR_PATH_MAX];
  char dir[PR_PATH_MAX];
  char phys[PR_PATH_MAX];
  size_t rootlen;

  if (realpath(IVS_PRESENT_TREE_ROOT, root) == NULL) {
    (void)snprintf(detail, cap, "cannot resolve the work-tree root %s", IVS_PRESENT_TREE_ROOT);
    return -1;
  }
  if (pr_parent_of(out, dir, sizeof dir) != 0) {
    (void)snprintf(detail, cap, "the output path is too long");
    return -1;
  }
  if (realpath(dir, phys) == NULL) {
    pr_detail_lead_path(detail, cap, "cannot resolve the output directory ", dir);
    return -1;
  }
  if (strlen(phys) >= pcap) {
    (void)snprintf(detail, cap, "the output path is too long");
    return -1;
  }
  (void)memcpy(parent, phys, strlen(phys) + 1u);
  rootlen = strlen(root);
  if (strcmp(phys, root) != 0 && !(strncmp(phys, root, rootlen) == 0 && phys[rootlen] == '/')) {
    return 0;
  }
  if (strcmp(phys + rootlen, "/refs") == 0 || strncmp(phys + rootlen, "/refs/", 6u) == 0) {
    return 0;
  }
  return 1;
}

/* 1 when the last `.` of the output's base name yields exactly `ppm` or `wav`, case-sensitively: `.PPM`
 * and a name with no dot are both refusals, which is what stops an output being given a text extension
 * and staged as text (T-23-04). */
static int pr_extension_ok(const char *out)
{
  const char *base = strrchr(out, '/');
  const char *dot;
  base = base == NULL ? out : base + 1;
  dot = strrchr(base, '.');
  if (dot == NULL) {
    return 0;
  }
  dot++;
  return strcmp(dot, "ppm") == 0 || strcmp(dot, "wav") == 0;
}

/* The frozen page's output policy, decided before anything is created, in its own order: the physical
 * tree check, then the extension, then existence (a dangling symlink included). The exclusive create
 * itself happens later, in main, because the two outputs are checked before either is created. The
 * approved directory is opened here, ONCE, and kept in `t`: this is the object the create is made
 * against, so the decision and the write are one decision rather than two (F-01). */
static int pr_check_output(const char *out, pr_out_target *t, char *detail, size_t cap)
{
  struct stat sb;
  int inside;

  t->dir_fd = -1;
  t->dir_phys[0] = '\0';
  inside = pr_inside_tree(out, t->dir_phys, sizeof t->dir_phys, detail, cap);

  /* An unanswered containment question is a REFUSAL and never a blind write (CR-01):
   * docs/presenting.md:94 places the unresolvable parent inside the `present-output-tree` block, and the
   * page defines a refusal at :62 as exit 1 with one tokened stderr line. The detail pr_inside_tree filled
   * is kept verbatim, so the operator still reads which directory or root could not be resolved. */
  if (inside < 0) {
    return PR_OPEN_REFUSED_TREE;
  }
  if (inside != 0) {
    (void)snprintf(detail, cap, "the output %s is inside the work tree outside refs/", out);
    return PR_OPEN_REFUSED_TREE;
  }
  if (!pr_extension_ok(out)) {
    (void)snprintf(detail, cap, "the output %s does not end in .ppm or .wav", out);
    return PR_OPEN_REFUSED_EXTENSION;
  }
  /* lstat, not stat: a dangling symlink is a path that exists, and the page refuses it. */
  if (lstat(out, &sb) == 0) {
    (void)snprintf(detail, cap, "the output %s already exists", out);
    return PR_OPEN_REFUSED_EXISTS;
  }
  /* The approved directory, held from here to the create. A directory that cannot be opened as a
   * directory is a refusal with the tree token and never a blind write: an output whose parent cannot be
   * pinned is an output whose containment cannot be held, which is the same answer the page gives an
   * unresolvable parent (CR-01). */
  do {
    t->dir_fd = open(t->dir_phys, O_RDONLY | O_DIRECTORY | O_CLOEXEC);
  } while (t->dir_fd < 0 && errno == EINTR);
  if (t->dir_fd < 0) {
    pr_detail_lead_path(detail, cap, "cannot open the output directory ", t->dir_phys);
    return PR_OPEN_REFUSED_TREE;
  }
  return PR_OPEN_OK;
}

/* Creates one output INSIDE the directory containment approved, and only there. `*fd_out` receives the
 * descriptor on PR_OPEN_OK; every other return is a refusal or an error with `detail` filled. Two guards,
 * one object: the identity re-check (`fstat` of the held descriptor against `stat` of the physical parent
 * the path resolves to now) makes a parent replaced during the run a NAMED refusal instead of a success in
 * a directory nobody will look in, and `openat` on the descriptor makes the window between that check and
 * the create harmless -- the create cannot leave the approved directory even if the path is swapped in
 * between. O_NOFOLLOW is the final component's half, kept explicit beside O_EXCL. */
static int pr_create_at(const char *out, const pr_out_target *t, int *fd_out, char *detail, size_t cap)
{
  struct stat held;
  struct stat now;
  char dir[PR_PATH_MAX];
  char phys[PR_PATH_MAX];
  const char *base;
  int fd;

  if (t->dir_fd < 0 || fstat(t->dir_fd, &held) != 0) {
    (void)snprintf(detail, cap, "the output directory of %s is no longer held", out);
    return PR_OPEN_REFUSED_TREE;
  }
  if (pr_parent_of(out, dir, sizeof dir) != 0) {
    (void)snprintf(detail, cap, "the output path is too long");
    return PR_OPEN_REFUSED_TREE;
  }
  if (realpath(dir, phys) == NULL) {
    pr_detail_lead_path(detail, cap, "cannot resolve the output directory ", dir);
    return PR_OPEN_REFUSED_TREE;
  }
  if (stat(phys, &now) != 0) {
    pr_detail_lead_path(detail, cap, "cannot stat the output directory ", phys);
    return PR_OPEN_REFUSED_TREE;
  }
  if (now.st_dev != held.st_dev || now.st_ino != held.st_ino) {
    (void)snprintf(detail, cap, "the output directory of %s changed during the run", out);
    return PR_OPEN_REFUSED_TREE;
  }
  base = strrchr(out, '/');
  base = base == NULL ? out : base + 1;
  do {
    fd = openat(t->dir_fd, base, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW | O_CLOEXEC, 0666);
  } while (fd < 0 && errno == EINTR);
  if (fd < 0) {
    /* O_EXCL refuses a symlink planted at the output path, and O_NOFOLLOW names the same refusal where a
     * platform reports it as ELOOP instead: both keep T-23-07's answer -- the exists token, exit 1. */
    if (errno == EEXIST || errno == ELOOP) {
      (void)snprintf(detail, cap, "the output %s already exists", out);
      return PR_OPEN_REFUSED_EXISTS;
    }
    (void)snprintf(detail, cap, "cannot create the output %s", out);
    return PR_OPEN_ERROR;
  }
  *fd_out = fd;
  return PR_OPEN_OK;
}

/* Creates one output inside its approved directory and hands back a FILE* with its identity read from this
 * invocation's own descriptor. `*created` is set only once the pair is known, so cleanup removes only a
 * file whose identity it holds (WR-02) -- including the one whose fdopen failed, which is this
 * invocation's own create and would otherwise be left empty behind a refusal. */
static int pr_open_output(const char *out, const pr_out_target *t, const char *what, FILE **fp,
                          struct stat *st, int *created, char *detail, size_t cap)
{
  int fd = -1;
  int r = pr_create_at(out, t, &fd, detail, cap);

  if (r != PR_OPEN_OK) {
    return r;
  }
  if (fstat(fd, st) != 0) {
    (void)close(fd);
    (void)snprintf(detail, cap, "cannot stat %s's file", what);
    return PR_OPEN_ERROR;
  }
  *fp = fdopen(fd, "wb");
  if (*fp == NULL) {
    (void)close(fd);
    *created = 1;
    (void)snprintf(detail, cap, "cannot open %s's file for writing", what);
    return PR_OPEN_ERROR;
  }
  *created = 1;
  return PR_OPEN_OK;
}

/* Removes a file this invocation created, and only that file: the path is stat-ed again and unlinked only
 * when its device and inode pair still matches the pair kept from the create, so a file someone else put
 * at that path is never deleted by this limb (D23-09). */
static void pr_remove_identity(const char *path, const struct stat *want)
{
  struct stat sb;
  if (lstat(path, &sb) != 0) {
    return;
  }
  if (sb.st_dev == want->st_dev && sb.st_ino == want->st_ino) {
    (void)unlink(path);
  }
}

int main(int argc, char **argv)
{
  const char *exec_path = NULL;
  const char *grom_path = NULL;
  const char *cart_path = NULL;
  const char *frame_out = NULL;
  const char *audio_out = NULL;
  uint32_t frames = 0u;
  int have_frames = 0;
  char detail[PR_DETAIL_MAX];
  char msg[PR_DETAIL_MAX];
  pr_run_request req;
  pr_capture_result res;
  uint8_t wav_header[IVS_REFPCM_WAV_HEADER_BYTES];
  /* Zeroed, and read only after the fstat that fills them has succeeded (WR-02): an identity that was
   * never observed is never compared and never unlinked, so a failed fstat cannot remove a file this
   * invocation did not create. */
  struct stat ff_st;
  struct stat af_st;
  /* One held directory descriptor per output, opened by the containment decision and kept across the
   * machine run: the create is `openat` on it, so the swap F-01 reproduced cannot redirect it. */
  pr_out_target ff_dir = {-1, ""};
  pr_out_target af_dir = {-1, ""};
  FILE *ff = NULL;
  FILE *af = NULL;
  int ff_created = 0;
  int af_created = 0;
  int rc = PR_EXIT_OK;
  int i;

  /* The CI refusal comes first, before any other getenv and before any argument is read: owner images are
   * never used in CI, so a run that reaches a container is a mistake worth stopping rather than a case
   * worth supporting. The predicate is "non-empty", not "set", exactly as tools/disc-sweep.sh:46's
   * `[ -z "${CI:-}" ]` treats it: the committed cases invoke this tool as `env "CI=" "GITHUB_ACTIONS="`,
   * and a rule that refused on a set-but-empty variable would refuse every local invocation while reading
   * as a CI refusal. */
  {
    const char *ci = getenv("CI");
    const char *gha = getenv("GITHUB_ACTIONS");
    if ((ci != NULL && ci[0] != '\0') || (gha != NULL && gha[0] != '\0')) {
      return pr_error("refusing to run in CI (CI or GITHUB_ACTIONS is set): owner images are never used there");
    }
  }

  for (i = 1; i < argc; i++) {
    const char *a = argv[i];
    const char *v = (i + 1 < argc) ? argv[i + 1] : NULL;
    if (strcmp(a, "--help") == 0) {
      return pr_help();
    }
    if (strcmp(a, "--exec") == 0) {
      if (exec_path != NULL || v == NULL) {
        return pr_usage("--exec takes one path");
      }
      exec_path = v;
      i++;
    } else if (strcmp(a, "--grom") == 0) {
      if (grom_path != NULL || v == NULL) {
        return pr_usage("--grom takes one path");
      }
      grom_path = v;
      i++;
    } else if (strcmp(a, "--cart") == 0) {
      if (cart_path != NULL || v == NULL) {
        return pr_usage("--cart takes one path");
      }
      cart_path = v;
      i++;
    } else if (strcmp(a, "--frames") == 0) {
      if (have_frames != 0 || v == NULL) {
        return pr_usage("--frames takes one count");
      }
      if (!pr_parse_frames(v, &frames)) {
        /* The bound is printed FROM the macro, like the byte cap below: a literal here would let the tool
         * print a bound it does not enforce and no id would notice (IN-02). */
        (void)snprintf(msg, sizeof msg, "--frames must be a whole count from 1 to %u", PR_FRAMES_MAX);
        return pr_usage(msg);
      }
      have_frames = 1;
      i++;
    } else if (strcmp(a, "--frame-out") == 0) {
      if (frame_out != NULL || v == NULL) {
        return pr_usage("--frame-out takes one path");
      }
      frame_out = v;
      i++;
    } else if (strcmp(a, "--audio-out") == 0) {
      if (audio_out != NULL || v == NULL) {
        return pr_usage("--audio-out takes one path");
      }
      audio_out = v;
      i++;
    } else if (a[0] == '-' && a[1] != '\0') {
      return pr_usage("an option this limb does not take");
    } else {
      /* No scenario grammar, no positional argument, no quiet input: the page says a positional argument
       * is a usage error and never a quiet input. */
      return pr_usage("a positional argument is not accepted");
    }
  }
  if (exec_path == NULL || grom_path == NULL || have_frames == 0 || frame_out == NULL || audio_out == NULL) {
    return pr_usage("--exec, --grom, --frames, --frame-out and --audio-out are required");
  }
  if (strcmp(frame_out, audio_out) == 0) {
    return pr_usage("--frame-out and --audio-out name the same path");
  }

  /* Both outputs, before either is created, each with its approved directory held. */
  switch (pr_check_output(frame_out, &ff_dir, detail, sizeof detail)) {
    case PR_OPEN_OK:
      break;
    case PR_OPEN_REFUSED_TREE:
      return pr_refuse(pr_tok_output_tree, detail);
    case PR_OPEN_REFUSED_EXTENSION:
      return pr_refuse(pr_tok_output_extension, detail);
    case PR_OPEN_REFUSED_EXISTS:
      return pr_refuse(pr_tok_output_exists, detail);
    default:
      return pr_error(detail);
  }
  switch (pr_check_output(audio_out, &af_dir, detail, sizeof detail)) {
    case PR_OPEN_OK:
      break;
    case PR_OPEN_REFUSED_TREE:
      return pr_refuse(pr_tok_output_tree, detail);
    case PR_OPEN_REFUSED_EXTENSION:
      return pr_refuse(pr_tok_output_extension, detail);
    case PR_OPEN_REFUSED_EXISTS:
      return pr_refuse(pr_tok_output_exists, detail);
    default:
      return pr_error(detail);
  }

  memset(&req, 0, sizeof req);
  req.exec_path = exec_path;
  req.grom_path = grom_path;
  req.cart_path = cart_path;
  req.frames = frames;
  memset(&res, 0, sizeof res);
  if (pr_capture(&req, &res) != PR_EXIT_OK) {
    (void)snprintf(detail, sizeof detail, "%s", res.detail);
    free(res.ppm);
    free(res.pcm);
    return pr_error(detail);
  }

  /* The two measured caps, before the first write: a passing cap is a harness failure and never a
   * truncation (D23-09). The sound's own length is the 44-byte header plus two bytes per frame, the same
   * unit the pre-flight test in present_run.c uses. */
  if (res.ppm_bytes > (size_t)PR_BYTES_MAX) {
    (void)snprintf(detail, sizeof detail, "the picture is %zu bytes, above the %u-byte cap", res.ppm_bytes, PR_BYTES_MAX);
    free(res.ppm);
    free(res.pcm);
    return pr_error(detail);
  }
  if ((uint64_t)res.pcm_frames * 2u + (uint64_t)IVS_REFPCM_WAV_HEADER_BYTES > (uint64_t)PR_BYTES_MAX) {
    (void)snprintf(detail, sizeof detail, "the sound is %" PRIu64 " bytes, above the %u-byte cap",
                   (uint64_t)res.pcm_frames * 2u + (uint64_t)IVS_REFPCM_WAV_HEADER_BYTES, PR_BYTES_MAX);
    free(res.ppm);
    free(res.pcm);
    return pr_error(detail);
  }
  if (ivs_refpcm_wav_header(wav_header, IVS_REFPCM_RATE_48000, (uint64_t)res.pcm_frames) != IVS_REFPCM_OK) {
    free(res.ppm);
    free(res.pcm);
    return pr_error("the sound's declared length does not fit a WAV header");
  }

  memset(&ff_st, 0, sizeof ff_st);
  memset(&af_st, 0, sizeof af_st);

  /* ---- the two files, written once, at the end: no write_at, no seek, no read-back hash ---- */
  switch (pr_open_output(frame_out, &ff_dir, "the picture", &ff, &ff_st, &ff_created, detail, sizeof detail)) {
    case PR_OPEN_OK:
      break;
    case PR_OPEN_REFUSED_TREE:
      rc = pr_refuse(pr_tok_output_tree, detail);
      goto cleanup;
    case PR_OPEN_REFUSED_EXTENSION:
      rc = pr_refuse(pr_tok_output_extension, detail);
      goto cleanup;
    case PR_OPEN_REFUSED_EXISTS:
      rc = pr_refuse(pr_tok_output_exists, detail);
      goto cleanup;
    default:
      rc = pr_error(detail);
      goto cleanup;
  }
  if (fwrite(res.ppm, 1u, res.ppm_bytes, ff) != res.ppm_bytes) {
    rc = pr_error("cannot write the picture's file");
    goto cleanup;
  }
  {
    FILE *closing = ff;
    ff = NULL;
    if (fclose(closing) != 0) {
      rc = pr_error("cannot close the picture's file");
      goto cleanup;
    }
  }

  switch (pr_open_output(audio_out, &af_dir, "the sound", &af, &af_st, &af_created, detail, sizeof detail)) {
    case PR_OPEN_OK:
      break;
    case PR_OPEN_REFUSED_TREE:
      rc = pr_refuse(pr_tok_output_tree, detail);
      goto cleanup;
    case PR_OPEN_REFUSED_EXTENSION:
      rc = pr_refuse(pr_tok_output_extension, detail);
      goto cleanup;
    case PR_OPEN_REFUSED_EXISTS:
      rc = pr_refuse(pr_tok_output_exists, detail);
      goto cleanup;
    default:
      rc = pr_error(detail);
      goto cleanup;
  }
  if (fwrite(wav_header, 1u, sizeof wav_header, af) != sizeof wav_header) {
    rc = pr_error("cannot write the sound's header");
    goto cleanup;
  }
  if (fwrite(res.pcm, sizeof res.pcm[0], res.pcm_frames, af) != res.pcm_frames) {
    rc = pr_error("cannot write the sound's file");
    goto cleanup;
  }
  {
    FILE *closing = af;
    af = NULL;
    if (fclose(closing) != 0) {
      rc = pr_error("cannot close the sound's file");
      goto cleanup;
    }
  }

cleanup:
  if (ff != NULL) {
    (void)fclose(ff);
  }
  if (af != NULL) {
    (void)fclose(af);
  }
  /* The held directories are dropped last, after the writes and the removals that use them. */
  if (ff_dir.dir_fd >= 0) {
    (void)close(ff_dir.dir_fd);
  }
  if (af_dir.dir_fd >= 0) {
    (void)close(af_dir.dir_fd);
  }
  if (rc != PR_EXIT_OK) {
    if (ff_created != 0) {
      pr_remove_identity(frame_out, &ff_st);
    }
    if (af_created != 0) {
      pr_remove_identity(audio_out, &af_st);
    }
  }
  free(res.ppm);
  free(res.pcm);
  return rc;
}
