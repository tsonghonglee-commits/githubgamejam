(() => {
  function makePlayer() {
    const player = new Audio();
    player.loop = true;
    player.preload = "auto";
    return player;
  }

  window.SlayWebMusic = {
    create() {
      const voices = [makePlayer(), makePlayer()];
      const levels = [0, 0];
      const wantsPlay = [false, false];
      let track = "";
      let current = -1;
      let paused = false;
      let volume = 1;

      function play() {
        if (paused) return;
        for (const [index, player] of voices.entries()) {
          if (!wantsPlay[index] || !player.paused) continue;
          // Browsers may defer the first track until a gesture inside the game.
          player.play().catch(error => {
            if (error.name !== "NotAllowedError" && error.name !== "AbortError") {
              console.warn("Slay the highway: music playback failed", error);
            }
          });
        }
      }

      function clear(index) {
        const player = voices[index];
        wantsPlay[index] = false;
        levels[index] = 0;
        player.pause();
        player.removeAttribute("src");
        player.load();
      }

      window.addEventListener("pointerdown", play, true);
      window.addEventListener("keydown", play, true);

      return {
        select(name, shouldPause) {
          if (name !== track) {
            track = name;
            if (track) {
              current = current === 0 ? 1 : 0;
              clear(current);
              const player = voices[current];
              player.volume = 0;
              player.src = new URL(`music/${track}.ogg`, document.baseURI).href;
              wantsPlay[current] = true;
            } else {
              current = -1;
            }
          }
          paused = shouldPause;
          if (paused) {
            for (const player of voices) player.pause();
          } else {
            play();
          }
        },
        update(delta, masterVolume) {
          volume = Math.min(1, Math.max(0, masterVolume));
          for (const [index, player] of voices.entries()) {
            if (!wantsPlay[index]) continue;
            if (!paused) {
              const step = delta / 0.45;
              levels[index] = index === current
                ? Math.min(1, levels[index] + step)
                : Math.max(0, levels[index] - step);
              if (index !== current && levels[index] === 0) {
                clear(index);
                continue;
              }
            }
            player.volume = levels[index] * volume;
          }
        },
        dispose() {
          window.removeEventListener("pointerdown", play, true);
          window.removeEventListener("keydown", play, true);
          for (const index of voices.keys()) clear(index);
        },
      };
    },
  };
})();
