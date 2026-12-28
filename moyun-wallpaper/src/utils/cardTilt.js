export const createCardTiltHandlers = ({
  maxRotateX = 10,
  maxRotateY = 14,
  moveDistance = 22,
} = {}) => {
  const handleCardMove = (event) => {
    if (event.pointerType === "touch") return;

    const card = event.currentTarget;
    const rect = card.getBoundingClientRect();
    const x = (event.clientX - rect.left) / rect.width;
    const y = (event.clientY - rect.top) / rect.height;

    card.style.setProperty("--mx", x.toFixed(3));
    card.style.setProperty("--my", y.toFixed(3));
    card.style.setProperty(
      "--ry",
      `${((x - 0.5) * maxRotateY).toFixed(2)}deg`,
    );
    card.style.setProperty(
      "--rx",
      `${((0.5 - y) * maxRotateX).toFixed(2)}deg`,
    );
    card.style.setProperty(
      "--shift-x",
      `${((x - 0.5) * moveDistance * 2).toFixed(2)}px`,
    );
    card.style.setProperty(
      "--shift-y",
      `${((y - 0.5) * moveDistance * 2).toFixed(2)}px`,
    );
  };

  const resetCardTilt = (event) => {
    const card = event.currentTarget;
    card.style.setProperty("--rx", "0deg");
    card.style.setProperty("--ry", "0deg");
    card.style.setProperty("--mx", "0.5");
    card.style.setProperty("--my", "0.5");
    card.style.setProperty("--shift-x", "0px");
    card.style.setProperty("--shift-y", "0px");
  };

  return {
    handleCardMove,
    resetCardTilt,
  };
};
