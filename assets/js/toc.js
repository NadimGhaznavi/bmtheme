const toc = document.getElementById("toc");
const headings = document.querySelectorAll("main h2[id], main h3[id]");
if (headings.length) {
  const list = document.createElement("ul");
  for (const heading of headings) {
    const item = document.createElement("li");
    const link = document.createElement("a");
    link.href = "#" + heading.id;
    link.textContent = heading.textContent;
    item.append(link);
    list.append(item);
  }
  toc.append(list);
  toc.hidden = false;
}
