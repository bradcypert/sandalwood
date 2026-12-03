// Credits to search implementation: https://gist.github.com/cmod/5410eae147e4318164258742dd053993
;(() => {
  const search = document.querySelector('.search-ui');
  const openButton = document.querySelector('.open-search');
  const input = search.querySelector('input');
  const list = search.querySelector('.search-list');
  const resultsHeading = search.querySelector('.search-results');
  const noResults = search.querySelector('.no-results');
  const status = search.querySelector('.search-status');

  let posts = [];
  let fuse;
  let loading = false;

  function setStatus(message) {
    status.textContent = message;
    status.classList.toggle('hidden', !message);
  }

  function renderResult(post) {
    const row = document.createElement('li');
    const link = document.createElement('a');
    link.href = post.permalink;
    row.append(link);

    const title = document.createElement('div');
    title.className = 'search-result-title';
    title.textContent = post.title;
    link.append(title);

    if (post.date) {
      const date = document.createElement('time');
      date.className = 'search-result-date';
      date.dateTime = post.date;
      date.textContent = new Date(post.date).toUTCString().slice(5, 16);
      link.append(date);
    }

    if (post.contents) {
      const summary = document.createElement('div');
      summary.className = 'search-result-summary';
      summary.textContent = post.contents;
      link.append(summary);
    }

    return row;
  }

  function findPosts(query) {
    const fuzzy = fuse.search(query, { limit: 5 }).map(({ item }) => item);
    if (query.length < 3) return fuzzy;

    const term = query.toLowerCase();
    const exact = fuzzy.filter(post => {
      const fields = [post.title, post.contents, ...(post.headings ?? []), ...(post.tags ?? [])];
      return fields.some(field => field?.toLowerCase().includes(term));
    });
    // Keep fuzzy matching on short fields. Literal body matches handle names in code and prose.
    const fullText = posts.filter(post => post.body.includes(term));
    return [...new Set([...exact, ...fullText, ...fuzzy])].slice(0, 5);
  }

  function updateResults() {
    const query = input.value.trim();
    const results = fuse && query ? findPosts(query) : [];
    list.replaceChildren(...results.map(renderResult));
    resultsHeading.classList.toggle('hidden', results.length === 0);
    noResults.classList.toggle('hidden', !fuse || !query || results.length > 0);
  }

  async function loadSearch() {
    loading = true;
    setStatus('Loading search…');

    try {
      const language = document.querySelector('head > meta[name="lang"]')?.content;
      const response = await fetch(language ? `/${language}/index.json` : '/index.json');
      if (!response.ok) throw new Error('Search index request failed');

      posts = (await response.json()).map(post => ({
        ...post,
        body: (post.body ?? '').toLowerCase(),
      }));
      fuse = new Fuse(posts, {
        ignoreLocation: true,
        threshold: 0.3,
        minMatchCharLength: 2,
        keys: [
          { name: 'title', weight: 5 },
          { name: 'headings', weight: 3 },
          { name: 'tags', weight: 3 },
          { name: 'contents', weight: 2 },
          { name: 'permalink', weight: 1 },
        ],
      });

      setStatus('');
      updateResults();
    } catch {
      setStatus('Search couldn’t load. Reopen search to try again.');
    } finally {
      loading = false;
    }
  }

  function openSearch() {
    setMobileMenu(false);
    search.classList.remove('hidden');
    openButton.setAttribute('aria-expanded', 'true');
    input.focus();

    // Fetch the index only when a reader opens search.
    if (!fuse && !loading) loadSearch();
  }

  function closeSearch() {
    search.classList.add('hidden');
    openButton.setAttribute('aria-expanded', 'false');

    if (openButton.getClientRects().length) {
      openButton.focus();
    } else {
      document.querySelector('.mobile-menu-button').focus();
    }
  }

  openButton.addEventListener('click', openSearch);
  search.querySelector('.close-search').addEventListener('click', closeSearch);
  input.addEventListener('input', updateResults);

  document.addEventListener('keydown', event => {
    if ((event.metaKey || event.ctrlKey) && event.key === '/') {
      event.preventDefault();
      openSearch();
    } else if (event.key === 'Escape' && !search.classList.contains('hidden')) {
      event.preventDefault();
      closeSearch();
    }
  });

  search.addEventListener('keydown', event => {
    if (event.key !== 'ArrowDown' && event.key !== 'ArrowUp') return;

    const links = Array.from(list.querySelectorAll('a'));
    const current = links.indexOf(document.activeElement);
    if (!links.length || (current === -1 && document.activeElement !== input)) return;

    event.preventDefault();
    if (event.key === 'ArrowDown') {
      links[Math.min(current + 1, links.length - 1)].focus();
    } else {
      (links[current - 1] ?? input).focus();
    }
  });
})();
