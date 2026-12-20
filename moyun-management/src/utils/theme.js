const THEME_STORAGE_KEY = "theme";
const SWITCHING_CLASS = "theme-switching";

const normalizeTheme = (theme) => (theme === "light" ? "light" : "dark");

const applyDocumentTheme = (theme) => {
  const root = document.documentElement;
  root.setAttribute("data-theme", theme);
  root.classList.toggle("dark", theme === "dark");
  root.style.colorScheme = theme;
  return theme;
};

export const setTheme = (theme) => {
  const nextTheme = normalizeTheme(theme);
  const root = document.documentElement;
  root.classList.add(SWITCHING_CLASS);
  applyDocumentTheme(nextTheme);
  localStorage.setItem(THEME_STORAGE_KEY, nextTheme);
  requestAnimationFrame(() => {
    requestAnimationFrame(() => root.classList.remove(SWITCHING_CLASS));
  });
  return nextTheme;
};

export const getTheme = () => {
  return normalizeTheme(localStorage.getItem(THEME_STORAGE_KEY));
};

export const initTheme = () => {
  setTheme(getTheme());
};
