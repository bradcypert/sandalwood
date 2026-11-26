const article = document.querySelector('.post-cover');
const copy = article.querySelector('.post-cover-copy');
const desktopNav = article.querySelector('.post-cover-toc-desktop nav');
const headings = copy.querySelectorAll('h2[id], h3[id], h4[id]');
const sectionsById = new Map(Array.from(headings, heading => [heading.id, { heading, links: [] }]));

function decodeFragment(fragment) {
  try {
    return decodeURIComponent(fragment);
  } catch {
    return fragment;
  }
}

for (const link of article.querySelectorAll('.post-cover-toc nav a[href^="#"]')) {
  const fragment = link.getAttribute('href').slice(1);
  const section = sectionsById.get(fragment) ?? sectionsById.get(decodeFragment(fragment));
  section?.links.push(link);
}

const sections = Array.from(sectionsById.values()).filter(section => section.links.length);
const sectionsFromEnd = [...sections].reverse();
let currentSection;
let updatePending = false;

function revealCurrentLink() {
  const link = currentSection?.links.find(link => desktopNav.contains(link));
  if (!link || !desktopNav.clientHeight) return;

  const linkBounds = link.getBoundingClientRect();
  const navBounds = desktopNav.getBoundingClientRect();
  if (linkBounds.top < navBounds.top) {
    desktopNav.scrollTop += linkBounds.top - navBounds.top;
  } else if (linkBounds.bottom > navBounds.bottom) {
    desktopNav.scrollTop += linkBounds.bottom - navBounds.bottom;
  }
}

function updateCurrentSection() {
  updatePending = false;

  const { scrollTop, scrollHeight, clientHeight } = document.scrollingElement;
  const readingLine = Math.min(144, clientHeight * 0.2);
  const atPageEnd = scrollTop > 0 && scrollHeight - scrollTop - clientHeight <= 1;
  const nextSection = atPageEnd
    ? sectionsFromEnd[0]
    : sectionsFromEnd.find(section => section.heading.getBoundingClientRect().top <= readingLine);

  if (nextSection === currentSection) return;

  currentSection?.links.forEach(link => link.removeAttribute('aria-current'));
  currentSection = nextSection;
  currentSection?.links.forEach(link => link.setAttribute('aria-current', 'location'));
  revealCurrentLink();
}

function scheduleUpdate() {
  if (updatePending) return;
  updatePending = true;
  requestAnimationFrame(updateCurrentSection);
}

window.addEventListener('scroll', scheduleUpdate, { passive: true });
window.addEventListener('resize', scheduleUpdate);
window.addEventListener('pageshow', scheduleUpdate);
new ResizeObserver(scheduleUpdate).observe(article);
new ResizeObserver(revealCurrentLink).observe(desktopNav);
scheduleUpdate();
