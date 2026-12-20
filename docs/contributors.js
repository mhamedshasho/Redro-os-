(() => {
  const status = document.getElementById("contributorsStatus");
  const list = document.getElementById("contributorsList");
  if (!status || !list) return;
  const endpoint = "https://api.github.com/repos/mhamedshasho/Redro-os-/contributors?per_page=12";
  fetch(endpoint, { headers: { Accept: "application/vnd.github+json" } })
    .then(response => {
      if (!response.ok) throw new Error("GitHub API unavailable");
      return response.json();
    })
    .then(contributors => {
      if (!Array.isArray(contributors) || contributors.length === 0) {
        status.textContent = "لا توجد مساهمات عامة قابلة للعرض حتى الآن.";
        return;
      }
      status.textContent = "أسماء مستمدة مباشرة من سجل المساهمات العام في GitHub.";
      contributors.forEach(person => {
        const card = document.createElement("article");
        card.className = "page-card";
        const link = document.createElement("a");
        link.href = person.html_url;
        link.target = "_blank";
        link.rel = "noopener noreferrer";
        link.className = "contributor-link";
        const avatar = document.createElement("img");
        avatar.src = person.avatar_url;
        avatar.alt = "";
        avatar.width = 52;
        avatar.height = 52;
        avatar.loading = "lazy";
        avatar.style.cssText = "width:52px;height:52px;border-radius:50%;object-fit:cover;vertical-align:middle;margin-inline-end:12px";
        const name = document.createElement("strong");
        name.textContent = person.login;
        const count = document.createElement("p");
        count.textContent = Number(person.contributions).toLocaleString("ar") + " مساهمة عامة";
        link.append(avatar, name);
        card.append(link, count);
        list.append(card);
      });
    })
    .catch(() => {
      status.textContent = "تعذّر تحميل القائمة الآن. يمكنك مشاهدة سجل المساهمات مباشرة على GitHub.";
    });
})();