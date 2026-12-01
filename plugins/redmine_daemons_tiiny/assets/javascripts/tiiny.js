// THE TIINY (T-661): start an asking, then come back for it every few seconds until the Tiiny is done.
window.Tiiny = {
  csrf: function () { var m = document.querySelector('meta[name=csrf-token]'); return m ? m.content : ''; },
  start: function (url, body, jobUrl, status, done) {
    fetch(url, { method: 'POST', credentials: 'same-origin',
                 headers: { 'X-CSRF-Token': Tiiny.csrf(), 'Accept': 'application/json', 'Content-Type': 'application/json' },
                 body: JSON.stringify(body || {}) })
      .then(function (r) { return r.json().then(function (v) { return { ok: r.ok, v: v }; }); })
      .then(function (x) {
        if (!x.ok || !x.v.job) return done(x.v.error || status.dataset.failed);
        var began = Date.now();
        var look = function () {
          fetch(jobUrl.replace('JOB', x.v.job), { credentials: 'same-origin', headers: { 'Accept': 'application/json' } })
            .then(function (r) { return r.json(); })
            .then(function (j) {
              if (j.state === 'thinking') {
                status.textContent = status.dataset.thinking + ' ' + Math.round((Date.now() - began) / 1000) + 's';
                return setTimeout(look, 4000);
              }
              if (j.state === 'done') return done(null, j.result, j.links || {});
              done(j.error || status.dataset.failed);
            })
            .catch(function () { setTimeout(look, 8000); });
        };
        setTimeout(look, 3000);
      })
      .catch(function () { done(status.dataset.failed); });
  }
};
