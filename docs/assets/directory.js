const search = document.querySelector("#resource-search");
const clear = document.querySelector("#clear-search");
const status = document.querySelector("#search-status");
const empty = document.querySelector("#empty-results");
const topics = document.querySelector("#contents");
const topicLinks = [...topics.querySelectorAll("a[href^='#']")];
const normalize = value => value.toLowerCase().normalize("NFKD").replace(/\p{Diacritic}/gu, "");
const categories = Array.from(document.querySelectorAll(".resource-group"), section => {
  const leaves = ":scope > p, :scope > blockquote, :scope > ul > li, :scope > ol > li, :scope > table > tbody > tr";
  return {
    section,
    heading: normalize(section.querySelector("h2").textContent),
    items: Array.from(section.querySelectorAll(leaves), element => ({ element, text: normalize(element.textContent) })),
    collections: Array.from(section.children).filter(element => element.matches("ul, ol, table"))
  };
});

function filterResources() {
  const words = normalize(search.value.trim()).split(/\s+/u).filter(Boolean);
  let visible = 0;
  for (const category of categories) {
    const headingMatches = words.every(word => category.heading.includes(word));
    let hasMatch = headingMatches;
    for (const item of category.items) {
      item.element.hidden = !headingMatches && !words.every(word => category.heading.includes(word) || item.text.includes(word));
      hasMatch ||= !item.element.hidden;
    }
    for (const collection of category.collections) {
      collection.hidden = !collection.querySelector("li:not([hidden]), tbody > tr:not([hidden])");
    }
    category.section.hidden = !hasMatch;
    visible += Number(hasMatch);
  }
  clear.hidden = !search.value;
  empty.hidden = visible !== 0;
  status.textContent = words.length ? `${visible} matching ${visible === 1 ? "topic" : "topics"}` : "";
}

function updateCurrentTopic() {
  for (const link of topicLinks) {
    if (link.hash === location.hash) link.setAttribute("aria-current", "location");
    else link.removeAttribute("aria-current");
  }
}

const compact = matchMedia("(max-width: 800px)");
topics.open = !compact.matches;
compact.addEventListener("change", event => { topics.open = !event.matches; });
document.addEventListener("click", event => {
  const link = event.target.closest("a[href^='#']");
  if (!link) return;
  const topic = topics.contains(link);
  const target = document.getElementById(link.hash.slice(1));
  if (target?.closest(".resource-group")?.hidden || (topic && search.value)) {
    search.value = "";
    filterResources();
  }
  if (topic && compact.matches) topics.open = false;
});
search.addEventListener("input", filterResources);
clear.addEventListener("click", () => {
  search.value = "";
  filterResources();
  search.focus();
});
window.addEventListener("hashchange", () => {
  const target = document.getElementById(location.hash.slice(1));
  if (target?.closest(".resource-group")?.hidden) {
    search.value = "";
    filterResources();
    target.scrollIntoView();
  }
  updateCurrentTopic();
});
updateCurrentTopic();
filterResources();
search.closest(".directory-search").hidden = false;
