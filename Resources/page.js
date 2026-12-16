// Turns Markdown into the page. Called from Swift: setStyle(css) and render(markdown, folder).
const md = markdownit({
  html: true, linkify: true, typographer: false,
  highlight: (code, lang) => lang && hljs.getLanguage(lang)
    ? hljs.highlight(code, { language: lang, ignoreIllegals: true }).value : '',
}).use(markdownitFootnote).use(markdownitTaskLists, { enabled: true });  // enabled: not greyed out; the stylesheet stops clicks
md.linkify.set({ fuzzyLink: false });  // so README.md is not taken for a web address

const content = document.getElementById('content');

function setStyle(css) { document.getElementById('style').textContent = css; }

function render(text, folder) {
  if (text.charCodeAt(0) === 0xFEFF) text = text.slice(1);
  let front = '';
  const m = text.match(/^---\r?\n([\s\S]*?)\r?\n---[ \t]*(?:\r?\n|$)/);
  if (m) { front = m[1]; text = text.slice(m[0].length); }
  // Built off the page, so nothing loads until its address is right.
  const template = document.createElement('template');
  template.innerHTML = md.render(text);
  const page = template.content;

  if (front) {
    const box = document.createElement('details');
    box.className = 'front-matter';
    const label = document.createElement('summary'), pre = document.createElement('pre');
    label.textContent = 'Front matter'; pre.textContent = front;
    box.append(label, pre); page.prepend(box);
  }

  // Heading ids, made the way GitHub makes them, so #links work.
  const seen = {};
  for (const h of page.querySelectorAll('h1,h2,h3,h4,h5,h6')) {
    if (h.id) continue;
    const slug = h.textContent.trim().toLowerCase().replace(/[^\p{L}\p{N}\s_-]/gu, '').replace(/\s/g, '-');
    h.id = Object.hasOwn(seen, slug) ? `${slug}-${++seen[slug]}` : (seen[slug] = 0, slug);
  }
  // Wide tables scroll on their own rather than widening the page.
  for (const t of page.querySelectorAll('table')) {
    const wrap = document.createElement('div');
    wrap.className = 'table-scroll'; t.replaceWith(wrap); wrap.append(t);
  }
  // Local images and video are served by the app, relative to the document's folder.
  for (const el of page.querySelectorAll('[src]')) el.setAttribute('src', served(el.getAttribute('src'), folder));
  for (const el of page.querySelectorAll('[poster]')) el.setAttribute('poster', served(el.getAttribute('poster'), folder));
  for (const el of page.querySelectorAll('[srcset]')) {  // "a.png 1x, b.png 2x"
    el.setAttribute('srcset', el.getAttribute('srcset').trim().split(/,\s+/).map(part => {
      const [url, ...size] = part.trim().split(/\s+/);
      return [served(url, folder), ...size].join(' ');
    }).join(', '));
  }
  content.replaceChildren(page);
}

// The address the app serves a document's image at. Web addresses stay as they are.
function served(src, folder) {
  if (/^(https?:|data:|\/\/)/i.test(src)) return src;
  let path = src.replace(/^file:\/\//i, '').split(/[?#]/)[0];
  try { path = decodeURIComponent(path); } catch {}
  if (!path.startsWith('/')) path = folder + '/' + path;
  return 'mdview://file' + path.split('/').map(encodeURIComponent).join('/');
}

document.addEventListener('click', e => {
  const a = e.target.closest('a[href]');
  if (!a) return;
  e.preventDefault();
  const href = a.getAttribute('href');
  if (href.startsWith('#')) {
    let id = href.slice(1);
    try { id = decodeURIComponent(id); } catch {}
    document.getElementById(id)?.scrollIntoView({ behavior: 'smooth' });
  } else {
    webkit.messageHandlers.link.postMessage(href);
  }
});
