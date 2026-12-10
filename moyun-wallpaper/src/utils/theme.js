const THEME_STORAGE_KEY = "theme";

const normalizeTheme = (theme) => (theme === "light" ? "light" : "dark");

export const setTheme = (theme) => {
  const nextTheme = normalizeTheme(theme);
  document.documentElement.setAttribute("data-theme", nextTheme);
  localStorage.setItem(THEME_STORAGE_KEY, nextTheme);
  return nextTheme;
};

export const getTheme = () => {
  return normalizeTheme(localStorage.getItem(THEME_STORAGE_KEY));
};

export const initTheme = () => {
  setTheme(getTheme());
};
