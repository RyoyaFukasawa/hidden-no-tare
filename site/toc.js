const links = [...document.querySelectorAll(".toc a")];
const idOf = (link) => decodeURIComponent(link.hash.slice(1));
const pairs = links.map((link) => ({ link, target: document.getElementById(idOf(link)) })).filter((p) => p.target);

const isShown = (el) => el.getClientRects().length > 0;

const update = () => {
  const shown = pairs.filter((p) => isShown(p.target));
  if (shown.length === 0) return;
  const atBottom = window.innerHeight + window.scrollY >= document.documentElement.scrollHeight - 2;
  const line = atBottom ? window.innerHeight : window.innerHeight * 0.25;
  let current = shown[0];
  for (const pair of shown) {
    if (pair.target.getBoundingClientRect().top <= line) current = pair;
  }
  pairs.forEach(({ link }) => {
    const active = link === current.link;
    link.classList.toggle("is-current", active);
    if (active) link.setAttribute("aria-current", "location");
    else link.removeAttribute("aria-current");
  });
};

pairs.forEach(({ link, target }) => {
  link.addEventListener("click", () => {
    const details = target.closest("details");
    if (details && !details.open) details.open = true;
  });
});

let queued = false;
const schedule = () => {
  if (queued) return;
  queued = true;
  requestAnimationFrame(() => {
    queued = false;
    update();
  });
};

window.addEventListener("scroll", schedule, { passive: true });
window.addEventListener("resize", schedule);
document.querySelectorAll("details").forEach((d) => d.addEventListener("toggle", schedule));
update();
