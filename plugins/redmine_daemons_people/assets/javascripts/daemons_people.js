/* CodeMusic Daemons: people (T-671, DRAFT). A user's picture on its form: a daemon picked from pictures grouped by
   type, in place of the Daemon field's list of names, or a picture of its own taken with the camera or chosen from a
   file. The daemon is saved with the form (it is the Daemon field); a picture of one's own is kept the moment it is
   taken, made SIDE by SIDE here so that only a small picture ever leaves the browser. */
(function () {
  'use strict';

  var SIDE = 256;

  function make(tag, attrs, kids) {
    var node = document.createElement(tag);
    Object.keys(attrs || {}).forEach(function (key) {
      if (key === 'text') node.textContent = attrs[key];
      else node.setAttribute(key, attrs[key]);
    });
    (kids || []).forEach(function (kid) { if (kid) node.appendChild(kid); });
    return node;
  }

  function token() {
    var meta = document.querySelector('meta[name="csrf-token"]');
    return meta ? meta.getAttribute('content') : '';
  }

  // the middle square of a picture or a video frame, SIDE by SIDE, on white
  function square(source, width, height) {
    var side = Math.min(width, height);
    var canvas = document.createElement('canvas');
    canvas.width = canvas.height = SIDE;
    var pen = canvas.getContext('2d');
    pen.fillStyle = '#fff';
    pen.fillRect(0, 0, SIDE, SIDE);
    pen.drawImage(source, (width - side) / 2, (height - side) / 2, side, side, 0, 0, SIDE, SIDE);
    return canvas;
  }

  function build(root) {
    var words = JSON.parse(root.dataset.words || '{}');
    var select = root.dataset.field ? document.getElementById(root.dataset.field) : null;
    var uploadTo = root.dataset.upload || '';
    var own = root.dataset.picture || '';
    var sprites = {};   // a daemon's name -> its sprite's address
    var buttons = [];
    var stream = null;

    var face = make('img', { class: 'dp-face', alt: '' });
    var name = make('strong', { class: 'dp-name' });
    var shown = make('span', { class: 'dp-shown' });
    var status = make('div', { class: 'dp-status', role: 'status', 'aria-live': 'polite' });
    var removeButton = make('button', { type: 'button', class: 'dp-remove', text: words.remove });
    var box = make('fieldset', { class: 'dp-box' }, [
      make('legend', { text: words.picture }),
      make('div', { class: 'dp-now' }, [face, make('div', {}, [name, shown])])
    ]);

    function say(text, bad) {
      status.textContent = text || '';
      status.className = 'dp-status' + (bad ? ' dp-bad' : '');
    }

    function show() {
      var daemon = select ? select.value : '';
      if (own) {
        face.src = own;
        face.className = 'dp-face';
      } else if (daemon && sprites[daemon]) {
        face.src = sprites[daemon];
        face.className = 'dp-face dp-sprite';
      } else {
        face.removeAttribute('src');
        face.className = 'dp-face dp-empty';
      }
      name.textContent = daemon || (own ? '' : words.none_yet);
      shown.textContent = own ? words.own_shown : '';
      removeButton.hidden = !own;
      buttons.forEach(function (button) {
        button.setAttribute('aria-pressed', button.dataset.name === daemon ? 'true' : 'false');
      });
    }

    function pick(daemon) {
      if (!select) return;
      select.value = daemon;
      select.dispatchEvent(new Event('change', { bubbles: true }));
      show();
    }

    // ---- the daemons, when the form has the Daemon field ----
    function daemons(groups) {
      var offered = {};
      Array.prototype.forEach.call(select.options, function (option) { offered[option.value] = true; });
      var find = make('input', { type: 'search', class: 'dp-find', placeholder: words.find, 'aria-label': words.find });
      var list = make('div', { class: 'dp-groups' });
      var sections = [];
      if (offered['']) {
        var none = make('button', { type: 'button', class: 'dp-none', text: words.no_daemon });
        none.addEventListener('click', function () { pick(''); });
        list.appendChild(none);
      }
      groups.forEach(function (group) {
        var grid = make('div', { class: 'dp-grid' });
        group.daemons.forEach(function (daemon) {
          if (!offered[daemon.name]) return;   // only what the Daemon field itself offers
          sprites[daemon.name] = daemon.sprite;
          var button = make('button', { type: 'button', class: 'dp-daemon', title: daemon.number + ' ' + daemon.name,
                                        'data-name': daemon.name, 'aria-pressed': 'false' }, [
            make('img', { src: daemon.sprite, alt: '', loading: 'lazy', width: 48, height: 48 }),
            make('span', { text: daemon.name })
          ]);
          button.addEventListener('click', function () { pick(daemon.name); });
          buttons.push(button);
          grid.appendChild(button);
        });
        if (!grid.children.length) return;
        var section = make('section', {}, [
          make('div', { class: 'dp-type', role: 'heading', 'aria-level': '4', style: 'background:' + group.colour, text: group.type }), grid
        ]);
        sections.push(section);
        list.appendChild(section);
      });
      find.addEventListener('input', function () {
        var wanted = find.value.trim().toUpperCase();
        buttons.forEach(function (button) { button.hidden = wanted && button.dataset.name.indexOf(wanted) < 0; });
        sections.forEach(function (section) {
          section.hidden = !section.querySelector('.dp-daemon:not([hidden])');
        });
      });
      box.insertBefore(make('div', { class: 'dp-daemons' }, [make('div', { class: 'dp-hint', text: words.pick }), find, list]),
                       box.querySelector('.dp-own'));
      // the picker stands where the list of names stood
      var row = select.closest('p');
      if (row) {
        row.parentNode.insertBefore(root, row.nextSibling);
        row.style.display = 'none';
      }
      show();
    }

    // ---- a picture of one's own ----
    function keep(canvas) {
      canvas.toBlob(function (blob) {
        if (!blob) return say(words.read_error, true);
        var body = new FormData();
        body.append('picture', blob, 'picture.jpg');
        say(words.working);
        ask('POST', body).then(function (answer) {
          if (!answer.ok) return say(answer.said.error || words.failed, true);
          own = answer.said.src;
          show();
          say(answer.said.notice);
        });
      }, 'image/jpeg', 0.9);
    }

    function ask(method, body) {
      return fetch(uploadTo, { method: method, body: body, credentials: 'same-origin',
                               headers: { 'X-CSRF-Token': token(), 'Accept': 'application/json',
                                          'X-Requested-With': 'XMLHttpRequest' } })
        .then(function (reply) {
          return reply.json().catch(function () { return {}; }).then(function (said) {
            return { ok: reply.ok && said.ok, said: said };
          });
        })
        .catch(function () { return { ok: false, said: {} }; });
    }

    function fromFile(file) {
      if (!file) return;
      var address = URL.createObjectURL(file);
      var picture = new Image();
      picture.onload = function () {
        keep(square(picture, picture.naturalWidth, picture.naturalHeight));
        URL.revokeObjectURL(address);
      };
      picture.onerror = function () {
        URL.revokeObjectURL(address);
        say(words.read_error, true);
      };
      picture.src = address;
    }

    // A file input is made when it is first asked for and kept out of the form: a theme may dress every file input
    // it finds on the page, and this one is only ever opened from its button.
    function chooser(capture) {
      var input = null;
      return function () {
        if (!input) {
          input = make('input', { type: 'file', accept: 'image/*', class: 'dp-file-input', tabindex: '-1',
                                  'aria-hidden': 'true' });
          input.style.setProperty('display', 'none', 'important');
          if (capture) input.setAttribute('capture', 'user');
          input.addEventListener('change', function () {
            fromFile(input.files[0]);
            input.value = '';
          });
          document.body.appendChild(input);
        }
        input.click();
      };
    }

    function ownPicture() {
      var section = make('div', { class: 'dp-own' }, [make('h4', { text: words.own })]);
      box.appendChild(section);
      if (!uploadTo) {
        if (root.dataset.saved !== 'true') section.appendChild(make('div', { class: 'dp-note', text: words.save_first }));
        else section.hidden = true;
        return;
      }
      var row = make('div', { class: 'dp-buttons' });
      var live = window.isSecureContext && navigator.mediaDevices && navigator.mediaDevices.getUserMedia;
      var phone = window.matchMedia && window.matchMedia('(pointer: coarse)').matches;

      var fileButton = make('button', { type: 'button', text: words.file });
      fileButton.addEventListener('click', chooser(false));

      if (live) {
        var video = make('video', { autoplay: 'autoplay', playsinline: 'playsinline' });
        video.muted = true;
        var take = make('button', { type: 'button', text: words.take });
        var cancel = make('button', { type: 'button', text: words.cancel });
        var camera = make('div', { class: 'dp-camera', hidden: 'hidden' }, [video, make('div', { class: 'dp-buttons' }, [take, cancel])]);
        var close = function () {
          if (stream) stream.getTracks().forEach(function (track) { track.stop(); });
          stream = null;
          camera.hidden = true;
        };
        var open = make('button', { type: 'button', text: words.camera });
        open.addEventListener('click', function () {
          navigator.mediaDevices.getUserMedia({ video: { facingMode: 'user' }, audio: false }).then(function (got) {
            stream = got;
            video.srcObject = got;
            camera.hidden = false;
          }).catch(function () { say(words.camera_error, true); });
        });
        take.addEventListener('click', function () {
          if (video.videoWidth) keep(square(video, video.videoWidth, video.videoHeight));
          close();
        });
        cancel.addEventListener('click', close);
        row.appendChild(open);
        section.appendChild(row);
        section.appendChild(camera);
      } else if (phone) {
        var cameraButton = make('button', { type: 'button', text: words.camera });
        cameraButton.addEventListener('click', chooser(true));
        row.appendChild(cameraButton);
        section.appendChild(row);
      } else {
        section.appendChild(row);
        section.appendChild(make('div', { class: 'dp-note', text: words.camera_where }));
      }
      row.appendChild(fileButton);
      row.appendChild(removeButton);
      removeButton.addEventListener('click', function () {
        ask('DELETE').then(function (answer) {
          if (!answer.ok) return say(answer.said.error || words.failed, true);
          own = '';
          show();
          say(answer.said.notice);
        });
      });
      section.appendChild(make('div', { class: 'dp-note', text: words.kept_how }));
      section.appendChild(status);
    }

    root.appendChild(box);
    ownPicture();
    show();
    if (select) {
      select.addEventListener('change', show);
      fetch(root.dataset.roster, { credentials: 'same-origin', headers: { 'Accept': 'application/json' } })
        .then(function (reply) { return reply.json(); })
        .then(function (roster) { if (roster.groups && roster.groups.length) daemons(roster.groups); })
        .catch(function () { /* the list of names is still there */ });
    }
  }

  function start() {
    var root = document.getElementById('daemons-people');
    if (!root || root.dataset.built) return;
    root.dataset.built = '1';
    build(root);
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start);
  else start();
})();
