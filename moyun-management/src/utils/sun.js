const DEG = Math.PI / 180;

export const getSunTimes = (date = new Date(), opts = {}) => {
  const lat = opts.lat ?? 39.9042;
  const lng = opts.lng ?? 116.4074;
  const timezone = opts.timezone ?? 8;
  const start = new Date(date.getFullYear(), 0, 0);
  const dayOfYear = Math.floor((date - start) / 86400000);
  const decl = 23.45 * Math.sin(DEG * (360 / 365) * (dayOfYear - 81));
  const cosH = -Math.tan(DEG * lat) * Math.tan(DEG * decl);

  let halfDay;
  if (cosH > 1) halfDay = 0;
  else if (cosH < -1) halfDay = 180;
  else halfDay = Math.acos(cosH) / DEG;

  const lngOffset = (lng - 15 * timezone) * 4;
  const solarNoon = 12 * 60 - lngOffset;
  const sunriseMin = solarNoon - halfDay * 4;
  const sunsetMin = solarNoon + halfDay * 4;

  const createTime = (minutes) => {
    const result = new Date(date);
    result.setHours(0, 0, 0, 0);
    result.setMinutes(minutes);
    return result;
  };

  return {
    sunrise: createTime(sunriseMin),
    sunset: createTime(sunsetMin),
  };
};

export const fmtTime = (date) => {
  const hours = String(date.getHours()).padStart(2, "0");
  const minutes = String(date.getMinutes()).padStart(2, "0");
  return `${hours}:${minutes}`;
};

export const getDayPhase = (now, sunrise, sunset) => {
  const toHour = (date) =>
    date.getHours() + date.getMinutes() / 60 + date.getSeconds() / 3600;
  const current = toHour(now);
  const sunrisHour = toHour(sunrise);
  const sunsetHour = toHour(sunset);

  if (current < sunrisHour - 1) {
    return { key: "night", label: "夜深", greeting: "夜深了", isDay: false };
  }
  if (current < sunrisHour + 1) {
    return {
      key: "sunrise",
      label: "日出时分",
      greeting: "清晨好",
      isDay: true,
    };
  }
  if (current < 11) {
    return { key: "morning", label: "上午", greeting: "上午好", isDay: true };
  }
  if (current < 13) {
    return { key: "noon", label: "正午", greeting: "中午好", isDay: true };
  }
  if (current < sunsetHour - 1) {
    return {
      key: "afternoon",
      label: "下午",
      greeting: "下午好",
      isDay: true,
    };
  }
  if (current < sunsetHour + 1) {
    return { key: "sunset", label: "黄昏", greeting: "黄昏好", isDay: true };
  }
  return { key: "night", label: "夜晚", greeting: "晚上好", isDay: false };
};
