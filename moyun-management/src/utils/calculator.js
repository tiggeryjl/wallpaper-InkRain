import { computed, ref } from "vue";

export const calcKeys = [
  "C",
  "⌫",
  "%",
  "÷",
  "7",
  "8",
  "9",
  "×",
  "4",
  "5",
  "6",
  "−",
  "1",
  "2",
  "3",
  "+",
  "±",
  "0",
  ".",
  "=",
];

export const scientificKeys = [
  { label: "sin", value: "sin" },
  { label: "cos", value: "cos" },
  { label: "tan", value: "tan" },
  { label: "ln", value: "ln" },
  { label: "log", value: "log" },
  { label: "√", value: "sqrt" },
  { label: "x²", value: "square" },
  { label: "xʸ", value: "^" },
  { label: "1/x", value: "reciprocal" },
  { label: "n!", value: "factorial" },
  { label: "π", value: "pi" },
  { label: "e", value: "euler" },
  { label: "|x|", value: "abs" },
  { label: "10ˣ", value: "pow10" },
  { label: "EXP", value: "exp" },
];

export const calcOperatorKeys = ["÷", "×", "−", "+", "^"];

export const formatCalc = (value) => {
  if (!Number.isFinite(value)) return "错误";
  return String(Number.parseFloat(value.toFixed(10)));
};

export const calcValues = (a, b, operator) => {
  if (operator === "+") return a + b;
  if (operator === "−") return a - b;
  if (operator === "×") return a * b;
  if (operator === "^") return Math.pow(a, b);
  return b === 0 ? Number.NaN : a / b;
};

export const useCalculator = () => {
  const display = ref("0");
  const previous = ref(null);
  const operator = ref("");
  const waiting = ref(false);
  const expression = ref("");
  const mode = ref("scientific");
  const angleMode = ref("DEG");

  const clear = () => {
    display.value = "0";
    previous.value = null;
    operator.value = "";
    waiting.value = false;
    expression.value = "";
  };

  const setOperator = (nextOperator) => {
    const input = Number(display.value);
    if (!Number.isFinite(input)) return;

    if (operator.value && waiting.value) {
      operator.value = nextOperator;
      expression.value = `${previous.value} ${nextOperator}`;
      return;
    }

    if (previous.value === null) {
      previous.value = input;
    } else if (operator.value) {
      const result = calcValues(previous.value, input, operator.value);
      display.value = formatCalc(result);
      previous.value = result;
    }

    operator.value = nextOperator;
    waiting.value = true;
    expression.value = `${formatCalc(previous.value)} ${nextOperator}`;
  };

  const finish = () => {
    if (!operator.value || previous.value === null) return;
    const current = Number(display.value);
    const result = calcValues(previous.value, current, operator.value);
    expression.value = `${previous.value} ${operator.value} ${current} =`;
    display.value = formatCalc(result);
    previous.value = null;
    operator.value = "";
    waiting.value = true;
  };

  const handleKey = (key) => {
    if (/^\d$/.test(key)) {
      if (waiting.value || display.value === "错误") {
        display.value = key;
        waiting.value = false;
      } else {
        display.value =
          display.value === "0"
            ? key
            : (display.value + key).slice(0, 16);
      }
      return;
    }

    if (key === ".") {
      if (waiting.value || display.value === "错误") {
        display.value = "0.";
        waiting.value = false;
      } else if (!display.value.includes(".")) {
        display.value += ".";
      }
      return;
    }

    if (key === "C") return clear();
    if (key === "⌫") {
      if (!waiting.value && display.value !== "错误") {
        display.value =
          display.value.length > 1 ? display.value.slice(0, -1) : "0";
      }
      return;
    }
    if (key === "±") {
      if (display.value !== "0" && display.value !== "错误") {
        display.value = display.value.startsWith("-")
          ? display.value.slice(1)
          : `-${display.value}`;
      }
      return;
    }
    if (key === "%") {
      display.value = formatCalc(Number(display.value) / 100);
      waiting.value = false;
      return;
    }
    if (key === "=") return finish();
    setOperator(key);
  };

  const applyScientific = (key) => {
    if (key === "^") return setOperator("^");
    if (key === "pi" || key === "euler") {
      display.value = String(key === "pi" ? Math.PI : Math.E);
      expression.value = key === "pi" ? "π" : "e";
      waiting.value = false;
      return;
    }

    const value = Number(display.value);
    if (!Number.isFinite(value)) return;

    const angle =
      angleMode.value === "DEG" ? (value * Math.PI) / 180 : value;
    let result = Number.NaN;
    let nextExpression = `${key}(${display.value}) =`;

    if (key === "sin") result = Math.sin(angle);
    else if (key === "cos") result = Math.cos(angle);
    else if (key === "tan") result = Math.tan(angle);
    else if (key === "ln") result = value > 0 ? Math.log(value) : Number.NaN;
    else if (key === "log") result = value > 0 ? Math.log10(value) : Number.NaN;
    else if (key === "sqrt") {
      result = value >= 0 ? Math.sqrt(value) : Number.NaN;
    } else if (key === "square") result = value * value;
    else if (key === "reciprocal") result = value === 0 ? Number.NaN : 1 / value;
    else if (key === "abs") result = Math.abs(value);
    else if (key === "pow10") result = Math.pow(10, value);
    else if (key === "exp") result = Math.exp(value);
    else if (
      key === "factorial" &&
      Number.isInteger(value) &&
      value >= 0 &&
      value <= 170
    ) {
      result = 1;
      for (let index = 2; index <= value; index++) result *= index;
      nextExpression = `${value}! =`;
    }

    expression.value = nextExpression;
    display.value = formatCalc(result);
    waiting.value = false;
  };

  return {
    display,
    expression,
    mode,
    angleMode,
    keys: calcKeys,
    scientificKeys,
    operatorKeys: calcOperatorKeys,
    clear,
    handleKey,
    applyScientific,
  };
};

export const unitDefinitions = {
  length: {
    label: "长度",
    units: [
      { key: "m", label: "米", factor: 1 },
      { key: "km", label: "千米", factor: 1000 },
      { key: "cm", label: "厘米", factor: 0.01 },
      { key: "mm", label: "毫米", factor: 0.001 },
      { key: "mile", label: "英里", factor: 1609.344 },
      { key: "ft", label: "英尺", factor: 0.3048 },
      { key: "in", label: "英寸", factor: 0.0254 },
    ],
  },
  weight: {
    label: "重量",
    units: [
      { key: "kg", label: "千克", factor: 1 },
      { key: "g", label: "克", factor: 0.001 },
      { key: "mg", label: "毫克", factor: 0.000001 },
      { key: "t", label: "吨", factor: 1000 },
      { key: "lb", label: "磅", factor: 0.45359237 },
      { key: "oz", label: "盎司", factor: 0.028349523125 },
    ],
  },
  area: {
    label: "面积",
    units: [
      { key: "m2", label: "平方米", factor: 1 },
      { key: "km2", label: "平方千米", factor: 1000000 },
      { key: "cm2", label: "平方厘米", factor: 0.0001 },
      { key: "ha", label: "公顷", factor: 10000 },
      { key: "mu", label: "亩", factor: 2000 / 3 },
      { key: "ft2", label: "平方英尺", factor: 0.09290304 },
    ],
  },
  temperature: {
    label: "温度",
    units: [
      { key: "c", label: "摄氏度" },
      { key: "f", label: "华氏度" },
      { key: "k", label: "开尔文" },
    ],
  },
  time: {
    label: "时间",
    units: [
      { key: "s", label: "秒", factor: 1 },
      { key: "min", label: "分钟", factor: 60 },
      { key: "h", label: "小时", factor: 3600 },
      { key: "day", label: "天", factor: 86400 },
      { key: "week", label: "周", factor: 604800 },
    ],
  },
  data: {
    label: "数据",
    units: [
      { key: "b", label: "字节", factor: 1 },
      { key: "kb", label: "KB", factor: 1024 },
      { key: "mb", label: "MB", factor: 1024 ** 2 },
      { key: "gb", label: "GB", factor: 1024 ** 3 },
      { key: "tb", label: "TB", factor: 1024 ** 4 },
    ],
  },
  speed: {
    label: "速度",
    units: [
      { key: "ms", label: "米/秒", factor: 1 },
      { key: "kmh", label: "千米/时", factor: 1 / 3.6 },
      { key: "mph", label: "英里/时", factor: 0.44704 },
      { key: "knot", label: "节", factor: 0.514444 },
    ],
  },
  volume: {
    label: "容积",
    units: [
      { key: "l", label: "升", factor: 1 },
      { key: "ml", label: "毫升", factor: 0.001 },
      { key: "m3", label: "立方米", factor: 1000 },
      { key: "gal", label: "加仑", factor: 3.785411784 },
    ],
  },
};

export const formatUnit = (value) => {
  if (!Number.isFinite(value)) return "—";
  if (value === 0) return "0";
  const absolute = Math.abs(value);
  if (absolute >= 1e12 || absolute < 1e-8) return value.toExponential(6);
  return Number.parseFloat(value.toFixed(10)).toLocaleString("zh-CN", {
    maximumFractionDigits: 10,
  });
};

export const convertUnit = (value, category, fromKey, toKey) => {
  if (category === "temperature") {
    const celsius =
      fromKey === "c"
        ? value
        : fromKey === "f"
          ? ((value - 32) * 5) / 9
          : value - 273.15;
    return toKey === "c"
      ? celsius
      : toKey === "f"
        ? (celsius * 9) / 5 + 32
        : celsius + 273.15;
  }

  const units = unitDefinitions[category].units;
  const from = units.find((unit) => unit.key === fromKey);
  const to = units.find((unit) => unit.key === toKey);
  return (value * from.factor) / to.factor;
};

export const useUnitConverter = () => {
  const category = ref("length");
  const value = ref("1");
  const from = ref("m");
  const to = ref("km");

  const currentUnits = computed(
    () => unitDefinitions[category.value].units,
  );

  const result = computed(() => {
    if (!String(value.value).trim()) return "—";
    const number = Number(value.value);
    return Number.isFinite(number)
      ? formatUnit(convertUnit(number, category.value, from.value, to.value))
      : "—";
  });

  const targetLabel = computed(
    () => currentUnits.value.find((unit) => unit.key === to.value)?.label || "",
  );

  const formula = computed(() => {
    const fromUnit = currentUnits.value.find((unit) => unit.key === from.value);
    const toUnit = currentUnits.value.find((unit) => unit.key === to.value);
    const valueText = formatUnit(
      convertUnit(1, category.value, from.value, to.value),
    );
    return `1 ${fromUnit.label} = ${valueText} ${toUnit.label}`;
  });

  const changeCategory = () => {
    from.value = currentUnits.value[0].key;
    to.value = currentUnits.value[1]?.key || currentUnits.value[0].key;
  };

  const swap = () => {
    [from.value, to.value] = [to.value, from.value];
  };

  return {
    category,
    value,
    from,
    to,
    definitions: unitDefinitions,
    currentUnits,
    result,
    targetLabel,
    formula,
    changeCategory,
    swap,
  };
};
