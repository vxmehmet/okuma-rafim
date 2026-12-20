// HTML elemanları
const menuToggle = document.getElementById("menuToggle");
const navLinks = document.getElementById("navLinks");
const themeToggle = document.getElementById("themeToggle");
const root = document.documentElement;

// =========================
// Mobil navigasyon menüsü
// =========================

function closeMenu() {
  navLinks.classList.remove("active");
  menuToggle.textContent = "☰";
  menuToggle.setAttribute("aria-expanded", "false");
  menuToggle.setAttribute("aria-label", "Menüyü aç");
}

menuToggle.addEventListener("click", () => {
  const isOpen = navLinks.classList.toggle("active");

  menuToggle.textContent = isOpen ? "✕" : "☰";
  menuToggle.setAttribute("aria-expanded", String(isOpen));
  menuToggle.setAttribute("aria-label", isOpen ? "Menüyü kapat" : "Menüyü aç");
});

// Bağlantıya tıklandığında menüyü kapat
navLinks.querySelectorAll("a").forEach((link) => {
  link.addEventListener("click", closeMenu);
});

// Menü dışına tıklandığında kapat
document.addEventListener("click", (event) => {
  if (!navLinks.contains(event.target) && !menuToggle.contains(event.target)) {
    closeMenu();
  }
});

// Escape tuşuyla menüyü kapat
document.addEventListener("keydown", (event) => {
  if (event.key === "Escape" && navLinks.classList.contains("active")) {
    closeMenu();
    menuToggle.focus();
  }
});

// Masaüstü boyutuna geçildiğinde mobil menüyü sıfırla
window.addEventListener("resize", () => {
  if (window.innerWidth >= 768) {
    closeMenu();
  }
});

// =========================
// Açık ve koyu tema
// =========================

const themeKey = "okuma-rafim-theme";

function applyTheme(theme) {
  const isDark = theme === "dark";

  root.setAttribute("data-theme", theme);

  themeToggle.textContent = isDark ? "☀" : "☾";

  themeToggle.setAttribute(
    "aria-label",
    isDark ? "Açık temaya geç" : "Koyu temaya geç",
  );

  themeToggle.setAttribute("aria-pressed", String(isDark));
}

// Kaydedilmiş tema tercihini yükle
let savedTheme = null;

try {
  savedTheme = localStorage.getItem(themeKey);
} catch (error) {
  console.warn("Tema tercihi okunamadı.", error);
}

applyTheme(savedTheme === "dark" ? "dark" : "light");

// Tema değiştirme
themeToggle.addEventListener("click", () => {
  const currentTheme = root.getAttribute("data-theme");

  const newTheme = currentTheme === "dark" ? "light" : "dark";

  applyTheme(newTheme);

  try {
    localStorage.setItem(themeKey, newTheme);
  } catch (error) {
    console.warn("Tema tercihi kaydedilemedi.", error);
  }
});
