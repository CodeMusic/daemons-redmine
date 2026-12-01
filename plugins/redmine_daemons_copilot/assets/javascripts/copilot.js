// THE COPILOT (T-662): a pane at the right where the reader talks with one daemon about the page they are on. Every
// word is EUDAIMONIA's; this only shows it.
(function () {
  function ready(f) { if (document.readyState !== 'loading') f(); else document.addEventListener('DOMContentLoaded', f); }
  ready(function () {
    var pane = document.getElementById('copilot-pane'), opener = document.getElementById('copilot-open');
    if (!pane || !opener) return;
    var $ = function (id) { return document.getElementById(id); };
    var d = pane.dataset, team = JSON.parse(d.team || '[]'), roster = null, talk = null, busy = false;
    var pick = $('copilot-daemon'), number = $('copilot-number'), talks = $('copilot-talks'), lines = $('copilot-lines'),
        text = $('copilot-text'), send = $('copilot-send'), sprite = $('copilot-sprite');
    var csrf = function () { var m = document.querySelector('meta[name=csrf-token]'); return m ? m.content : ''; };
    var withIssue = function (u) { return d.issue ? u + (u.indexOf('?') < 0 ? '?' : '&') + 'issue_id=' + d.issue : u; };
    var store = function (k, v) { try { if (v === undefined) return localStorage.getItem(k); localStorage.setItem(k, v); } catch (e) { return null; } };
    var getJSON = function (u) { return fetch(u, { credentials: 'same-origin', headers: { Accept: 'application/json' } })
      .then(function (r) { return r.json().then(function (v) { if (!r.ok) throw new Error(v.error || d.failed); return v; }); }); };

    // the daemon: one of the team's, or any by its number
    team.forEach(function (t) {
      var o = document.createElement('option'); o.value = t.id; o.textContent = t.name + ' (' + t.user + ')'; o.dataset.name = t.name; pick.appendChild(o);
    });
    var byNumber = document.createElement('option'); byNumber.value = 'number'; byNumber.textContent = d.number; pick.appendChild(byNumber);
    var species = function () { return pick.value === 'number' ? parseInt(number.value, 10) || 0 : parseInt(pick.value, 10) || 0; };
    var nameOf = function (id) {
      var t = team.filter(function (x) { return x.id === id; })[0]; if (t) return t.name;
      if (roster) for (var g = 0; g < roster.length; g++) for (var i = 0; i < roster[g].daemons.length; i++)
        if (roster[g].daemons[i].id === id) return roster[g].daemons[i].name;
      return '#' + id;
    };
    var showSprite = function () {
      var id = species();
      [sprite, $('copilot-open-sprite')].forEach(function (img) {
        if (!id) { img.hidden = true; return; }
        img.hidden = false; img.onerror = function () { img.hidden = true; }; img.src = d.sprite.replace('ID', id);
      });
    };
    var chosen = store('copilot.daemon');
    if (chosen && /^\d+$/.test(chosen)) {
      if (team.some(function (t) { return String(t.id) === chosen; })) pick.value = chosen;
      else { pick.value = 'number'; number.hidden = false; number.value = chosen; }
    }
    showSprite();
    var choose = function () { number.hidden = pick.value !== 'number'; if (species()) store('copilot.daemon', String(species())); showSprite(); };
    pick.addEventListener('change', function () {
      choose();
      if (pick.value === 'number' && !roster) getJSON(d.roster).then(function (v) { roster = v.groups || []; }).catch(function () {});
    });
    number.addEventListener('input', choose);

    // the lines of a talk
    var line = function (who, words, name) {
      var b = document.createElement('div'); b.className = 'copilot-line copilot-' + who;
      if (who === 'daemon') { var n = document.createElement('div'); n.className = 'copilot-name'; n.textContent = name; b.appendChild(n); }
      var p = document.createElement('div'); p.className = 'copilot-words'; p.textContent = words; b.appendChild(p);
      lines.appendChild(b); lines.scrollTop = lines.scrollHeight; return b;
    };
    var lockPicker = function (on) { pick.disabled = on; number.disabled = on; };
    var fill = function (list) {
      talks.innerHTML = '';
      var o = document.createElement('option'); o.value = ''; o.textContent = d['new']; talks.appendChild(o);
      list.forEach(function (t) {
        var x = document.createElement('option'); x.value = t.id;
        x.textContent = (t.nickname || nameOf(t.species)) + ', ' + new Date(t.last).toLocaleString() + ' (' + t.lines + ')';
        talks.appendChild(x);
      });
      talks.value = talk || '';
    };
    var loadTalks = function () { getJSON(withIssue(d.talks)).then(function (v) { fill(v.talks || []); }).catch(function () { fill([]); }); };
    talks.addEventListener('change', function () {
      lines.innerHTML = ''; talk = talks.value || null; lockPicker(!!talk);
      if (!talk) return;
      getJSON(d.talk.replace('TALKID', talk)).then(function (v) {
        var sp = v.talk.species, nm = v.talk.nickname || nameOf(sp);
        if (team.some(function (t) { return t.id === sp; })) pick.value = String(sp); else { pick.value = 'number'; number.value = sp; }
        showSprite();
        v.lines.forEach(function (l) { line(l.who, l.text, nm); });
      }).catch(function (e) { line('error', e.message, ''); });
    });

    // saying something
    $('copilot-form').addEventListener('submit', function (e) {
      e.preventDefault();
      var words = text.value.trim(), sp = species();
      if (!words || busy) return;
      if (!sp) { pick.focus(); return; }
      var nm = pick.value === 'number' ? nameOf(sp) : (pick.selectedOptions[0] || {}).dataset.name || nameOf(sp);
      line('you', words, ''); text.value = ''; busy = true; send.disabled = true;
      var wait = line('daemon', d.thinking, nm); wait.classList.add('copilot-waiting');
      var body = { species: sp, nickname: nm, text: words };
      if (talk) body.talk = talk;
      if (d.issue) body.issue_id = d.issue;
      fetch(d.say, { method: 'POST', credentials: 'same-origin', body: JSON.stringify(body),
                     headers: { 'Content-Type': 'application/json', Accept: 'application/json', 'X-CSRF-Token': csrf() } })
        .then(function (r) { return r.json().then(function (v) { if (!r.ok) throw new Error(v.error || d.failed); return v; }); })
        .then(function (v) {
          wait.classList.remove('copilot-waiting'); wait.querySelector('.copilot-words').textContent = v.reply;
          if (!talk) { talk = v.talk; lockPicker(true); loadTalks(); }
        })
        .catch(function (err) { wait.className = 'copilot-line copilot-error'; wait.querySelector('.copilot-words').textContent = err.message; })
        .then(function () { busy = false; send.disabled = false; text.focus(); lines.scrollTop = lines.scrollHeight; });
    });
    text.addEventListener('keydown', function (e) {
      if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); $('copilot-form').requestSubmit(); }
    });

    // open and close; it stays open across pages until closed
    var open = function (on) {
      pane.hidden = !on; opener.hidden = on; document.body.classList.toggle('copilot-on', on); store('copilot.open', on ? '1' : '0');
      if (on) { loadTalks(); text.focus(); }
    };
    opener.addEventListener('click', function () { open(true); });
    $('copilot-close').addEventListener('click', function () { open(false); });
    if (store('copilot.open') === '1') open(true);
  });
})();
