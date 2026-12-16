const ZODIAC = ["鼠", "牛", "虎", "兔", "龙", "蛇", "马", "羊", "猴", "鸡", "狗", "猪"];
const DAY_TEXT = [
  "初一",
  "初二",
  "初三",
  "初四",
  "初五",
  "初六",
  "初七",
  "初八",
  "初九",
  "初十",
  "十一",
  "十二",
  "十三",
  "十四",
  "十五",
  "十六",
  "十七",
  "十八",
  "十九",
  "二十",
  "廿一",
  "廿二",
  "廿三",
  "廿四",
  "廿五",
  "廿六",
  "廿七",
  "廿八",
  "廿九",
  "三十",
];

const lunarDayText = (day) => DAY_TEXT[Math.max(0, Math.min(29, day - 1))];

export const solar2lunar = (date) => {
  const parts = new Intl.DateTimeFormat("zh-CN-u-ca-chinese", {
    year: "numeric",
    month: "long",
    day: "numeric",
  }).formatToParts(date);
  const partOf = (type) => parts.find((item) => item.type === type)?.value || "";
  const year = Number(partOf("relatedYear")) || date.getFullYear();
  const yearName = partOf("yearName");
  const monthText = partOf("month");
  const day = Number(partOf("day")) || 1;
  const zodiac = ZODIAC[((year - 4) % 12 + 12) % 12];

  return {
    lunarYear: year,
    lunarMonth: 0,
    lunarDay: day,
    monthText,
    dayText: lunarDayText(day),
    eraText: `${yearName}${zodiac}年`,
  };
};
