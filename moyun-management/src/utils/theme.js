const THEME_STORAGE_KEY = "theme";
const SWITCHING_CLASS = "theme-switching";
const TRANSITION_ATTR = "data-theme-transition";

let transitionId = 0;

const normalizeTheme = (theme) => (theme === "light" ? "light" : "dark");

const applyDocumentTheme = (theme) => {
  const root = document.documentElement;
  root.setAttribute("data-theme", theme);
  root.classList.toggle("dark", theme === "dark");
  root.style.colorScheme = theme;
  return theme;
};

const getTransitionOrigin = (origin) => {
  const rect = origin?.getBoundingClientRect?.();
  const x = rect ? rect.left + rect.width / 2 : window.innerWidth / 2;
  const y = rect ? rect.top + rect.height / 2 : window.innerHeight / 2;
  const radius = Math.hypot(
    Math.max(x, window.innerWidth - x),
    Math.max(y, window.innerHeight - y),
  );

  return { x, y, radius };
};

const clearTransitionState = (root) => {
  root.classList.remove(SWITCHING_CLASS);
  root.removeAttribute(TRANSITION_ATTR);
  root.style.removeProperty("--theme-origin-x");
  root.style.removeProperty("--theme-origin-y");
  root.style.removeProperty("--theme-radius");
};

export const setTheme = (theme, options = {}) => {
  const nextTheme = normalizeTheme(theme);
  const root = document.documentElement;
  const canAnimate =
    options.origin &&
    typeof document.startViewTransition === "function" &&
    !window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;

  const commitTheme = () => {
    options.onApply?.();
    root.classList.add(SWITCHING_CLASS);
    applyDocumentTheme(nextTheme);
    localStorage.setItem(THEME_STORAGE_KEY, nextTheme);
  };

  if (!canAnimate) {
    commitTheme();
    requestAnimationFrame(() => {
      requestAnimationFrame(() => root.classList.remove(SWITCHING_CLASS));
    });
    return nextTheme;
  }

  const { x, y, radius } = getTransitionOrigin(options.origin);
  const currentTransition = ++transitionId;

  root.style.setProperty("--theme-origin-x", `${x}px`);
  root.style.setProperty("--theme-origin-y", `${y}px`);
  root.style.setProperty("--theme-radius", `${radius}px`);
  root.setAttribute(
    TRANSITION_ATTR,
    nextTheme === "light" ? "expand" : "shrink",
  );

  const transition = document.startViewTransition(commitTheme);

  transition.finished
    .catch(() => {})
    .finally(() => {
      if (currentTransition === transitionId) clearTransitionState(root);
    });

  return nextTheme;
};

export const getTheme = () => {
  return normalizeTheme(localStorage.getItem(THEME_STORAGE_KEY));
};

export const initTheme = () => {
  applyDocumentTheme(getTheme());
};
