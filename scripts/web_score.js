// Native media decoding keeps the score off the single-threaded Godot Web mixer.
(() => {
  let current, retiring, primed, file, edition, target = 0, timer;
  const url = (name, full) => new URL((full ? 'music/' : 'retro/') + name, document.baseURI).href;
  function stream(src) {
    const a = new Audio();
    a.volume = 0;
    a.loop = true;
    a.preload = 'auto';
    a.src = src;
    return a;
  }
  function release(a) {
    if (!a) return;
    a.onerror = null;
    a.pause();
    a.removeAttribute('src');
    a.load();
  }
  function play() {
    if (current && current.paused && target) current.play().catch(() => {});
  }
  for (const event of ['keydown','pointerdown']) window.addEventListener(event, play, true);
  function mix() {
    if (current && current.readyState >= 2) {
      const d = target - current.volume;
      current.volume = Math.abs(d) < .055 ? target : current.volume + .055 * Math.sign(d);
    }
    if (retiring && (!current || current.readyState >= 2)) {
      if (retiring.volume <= .065) {
        release(retiring);
        retiring = null;
      } else retiring.volume -= .065;
    }
    if (!retiring && (!current || current.volume === target || current.error)) {
      clearInterval(timer);
      timer = null;
    }
  }
  function fade() {
    if (!timer) timer = setInterval(mix, 24);
  }
  window.lanternScore = {
    fallback: false,
    start(name, full, volume, chase) {
      target = volume;
      const previous = current;
      const resume = file === name && previous;
      const src = url(name, full);
      file = name;
      edition = full;
      this.fallback = false;
      if (target) {
        current = primed && primed.src === src ? primed : stream(src);
        if (primed !== current) release(primed);
        primed = chase ? stream(url(chase, edition)) : null;
        const a = current;
        a.onerror = () => {
          if (current !== a || !full || this.fallback) return;
          this.fallback = true;
          a.src = url(name, false);
          play();
        };
        if (resume) {
          const align = () => { if (current === a) a.currentTime = previous.currentTime || 0; };
          if (a.readyState) align();
          else a.addEventListener('loadedmetadata', align, {once:true});
        }
        play();
      } else {
        release(primed);
        current = primed = null;
      }
      release(retiring);
      retiring = previous;
      fade();
    },
    volume(v) { target = v; fade(); },
    position() { return current?.currentTime || 0; },
    duration() { return current?.duration || 1; },
    seek(t) { if (current?.readyState) current.currentTime = t; }
  };
})();
