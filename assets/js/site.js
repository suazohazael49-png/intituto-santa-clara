'use strict';

(() => {
  const $ = (selector, root = document) => (root ?? document).querySelector(selector);
  const $$ = (selector, root = document) => [...(root ?? document).querySelectorAll(selector)];
  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');

  function initNavigation() {
    const header = $('#siteHeader');
    const toggle = $('#menuToggle');
    const nav = $('#primaryNav');
    const goTop = $('.back-to-top');

    function closeMenu(returnFocus = false) {
      if (!nav || !toggle) return;
      nav.classList.remove('open');
      toggle.setAttribute('aria-expanded', 'false');
      toggle.setAttribute('aria-label', 'Abrir menú');
      toggle.textContent = '☰';
      if (returnFocus) toggle.focus();
    }

    function onScroll() {
      header?.classList.toggle('is-scrolled', window.scrollY > 32);
      goTop?.classList.toggle('show', window.scrollY > 500);
    }

    window.addEventListener('scroll', onScroll, { passive: true });
    onScroll();

    toggle?.addEventListener('click', () => {
      const open = nav?.classList.toggle('open') ?? false;
      toggle.setAttribute('aria-expanded', String(open));
      toggle.setAttribute('aria-label', open ? 'Cerrar menú' : 'Abrir menú');
      toggle.textContent = open ? '✕' : '☰';
      if (open) $('a', nav)?.focus();
    });

    nav?.addEventListener('keydown', event => {
      if (event.key === 'Escape') closeMenu(true);
    });
    toggle?.addEventListener('keydown', event => {
      if (event.key === 'Escape' && nav?.classList.contains('open')) closeMenu(true);
    });
    $$('.nav-link', nav).forEach(link => link.addEventListener('click', () => closeMenu()));
    goTop?.addEventListener('click', () => window.scrollTo({ top: 0, behavior: 'smooth' }));
  }

  function initReveals() {
    const items = $$('[data-reveal]');
    if (!('IntersectionObserver' in window)) {
      items.forEach(item => item.classList.add('is-visible'));
      return;
    }
    const observer = new IntersectionObserver((entries, currentObserver) => {
      entries.forEach(entry => {
        if (!entry.isIntersecting) return;
        entry.target.classList.add('is-visible');
        currentObserver.unobserve(entry.target);
      });
    }, { threshold: 0.07 });
    items.forEach(item => observer.observe(item));
  }

  function initTimeline() {
    const section = $('#historia');
    if (!section) return;

    const events = [
      { year: '1977', imgs: ['historia-bandera-estudiantes.webp', 'historia-entrada-anterior.webp'], title: 'La solicitud de fundación', desc: 'El padre Pedro Zavala solicitó a la madre regional Matilde Tapia Cervantes la presencia de hermanas para fundar el Instituto, a petición de las familias de la Escuela Nuestra Señora de La Merced.' },
      { year: 'EVOLUCIÓN', imgs: ['historia-encuentro-gimnasio.webp'], title: 'Inicio de las clases', desc: 'En 1978 se aprobó la solicitud mediante el acuerdo N° 136. Las clases comenzaron el 3 de febrero con 36 estudiantes de primer curso, en jornada vespertina y en el edificio de la Escuela Nuestra Señora de La Merced.' },
      { year: 'CRECIMIENTO', imgs: ['historia-actividad-gimnasio.webp'], title: 'Primera piedra', desc: 'El 19 de marzo de 1979 se colocó la primera piedra del edificio del Instituto Santa Clara. El acto fue realizado por el padre Pedro Zavala.' },
      { year: 'ACTUALIDAD', imgs: ['gimnasio-formacion.webp', 'campus-patio-soleado.webp', 'parque-verde.webp', 'campus-aulas.webp', 'campus-piscina-academia.webp', 'campus-patio-bancos.webp'], title: 'Formación integral', desc: 'La web institucional describe aulas, laboratorios, taller de actividades prácticas, sala audiovisual, biblioteca, salón de usos múltiples, capilla y áreas verdes.' }
    ];
    const photoDescriptions = {
      'historia-entrada-anterior.webp': 'Antigua entrada del Instituto Santa Clara.',
      'historia-bandera-estudiantes.webp': 'Estudiantes sosteniendo la bandera del Instituto Santa Clara.',
      'historia-encuentro-gimnasio.webp': 'Encuentro estudiantil en el gimnasio del Instituto Santa Clara.',
      'historia-actividad-gimnasio.webp': 'Actividad de estudiantes en el gimnasio del Instituto Santa Clara.',
      'gimnasio-formacion.webp': 'Estudiantes reunidos en el gimnasio del Instituto Santa Clara.',
      'campus-patio-soleado.webp': 'Patio soleado del Instituto Santa Clara.',
      'parque-verde.webp': 'Área verde del Instituto Santa Clara.',
      'campus-aulas.webp': 'Aulas de clase del Instituto Santa Clara.',
      'campus-piscina-academia.webp': 'Piscina de la Academia de Deportes ISC.',
      'campus-patio-bancos.webp': 'Patio con bancas del Instituto Santa Clara.'
    };
    const year = $('#timelineYear');
    const title = $('#timelineTitle');
    const description = $('#timelineDesc');
    const progress = $('#timelineProgress');
    const dots = $('#timelineDots');
    const stack = $('#timelineStack');
    const photoSlot = $('.timeline-photo-slot');
    let index = 0;
    let changing = false;
    let photoTimer;
    let touchStart = 0;

    function showPhotos(eventIndex) {
      window.clearInterval(photoTimer);
      if (!stack) return;
      const images = events[eventIndex].imgs;
      stack.replaceChildren();
      photoSlot?.classList.toggle('is-hidden', images.length > 0);
      images.forEach((filename, imageIndex) => {
        const image = document.createElement('img');
        image.className = `timeline-img${imageIndex === 0 ? ' is-on' : ''}`;
        image.src = `assets/img/${filename}`;
        image.alt = photoDescriptions[filename] ?? `Fotografía del Instituto Santa Clara: ${filename.replace('.webp', '').replaceAll('-', ' ')}`;
        image.loading = 'lazy';
        image.setAttribute('aria-hidden', String(imageIndex !== 0));
        stack.appendChild(image);
      });
      if (images.length < 2 || reducedMotion.matches) return;
      let active = 0;
      photoTimer = window.setInterval(() => {
        const layers = $$('.timeline-img', stack);
        layers[active].classList.remove('is-on');
        layers[active].setAttribute('aria-hidden', 'true');
        active = (active + 1) % layers.length;
        layers[active].classList.add('is-on');
        layers[active].setAttribute('aria-hidden', 'false');
      }, 4000);
    }

    function setEvent(nextIndex) {
      const next = Math.max(0, Math.min(events.length - 1, nextIndex));
      if (next === index || changing) return;
      index = next;
      changing = true;
      year?.classList.add('is-switching');
      window.setTimeout(() => {
        const event = events[index];
        if (year) year.textContent = event.year;
        if (title) title.textContent = event.title;
        if (description) description.textContent = event.desc;
        if (progress) progress.textContent = `${String(index + 1).padStart(2, '0')} / ${String(events.length).padStart(2, '0')}`;
        $$('button', dots).forEach((button, buttonIndex) => {
          button.classList.toggle('active', buttonIndex === index);
          button.setAttribute('aria-current', String(buttonIndex === index));
        });
        showPhotos(index);
        year?.classList.remove('is-switching');
        changing = false;
      }, reducedMotion.matches ? 0 : 180);
    }

    events.forEach((event, eventIndex) => {
      const button = document.createElement('button');
      button.type = 'button';
      button.setAttribute('aria-label', `Ir a ${event.year}`);
      button.addEventListener('click', () => setEvent(eventIndex));
      dots?.appendChild(button);
    });
    $$('button', dots)[0]?.classList.add('active');
    $$('button', dots)[0]?.setAttribute('aria-current', 'true');
    $('#prevEvent')?.addEventListener('click', () => setEvent(index - 1));
    $('#nextEvent')?.addEventListener('click', () => setEvent(index + 1));

    let queued = false;
    function updateOnScroll() {
      if (queued) return;
      queued = true;
      window.requestAnimationFrame(() => {
        const bounds = section.getBoundingClientRect();
        const available = Math.max(1, section.offsetHeight - window.innerHeight);
        if (bounds.top <= 0 && bounds.bottom >= window.innerHeight) {
          const fraction = Math.max(0, Math.min(1, -bounds.top / available));
          setEvent(Math.min(events.length - 1, Math.floor(fraction * events.length)));
        }
        queued = false;
      });
    }
    window.addEventListener('scroll', updateOnScroll, { passive: true });
    section.addEventListener('touchstart', event => {
      touchStart = event.touches[0]?.clientY ?? 0;
    }, { passive: true });
    section.addEventListener('touchend', event => {
      const delta = touchStart - (event.changedTouches[0]?.clientY ?? 0);
      if (Math.abs(delta) > 35) setEvent(index + (delta > 0 ? 1 : -1));
    }, { passive: true });
    showPhotos(0);
    updateOnScroll();
  }

  function initRotatingPhotos() {
    $$('.rot').forEach((container, containerIndex) => {
      const images = $$('.rot-img', container);
      if (images.length < 2) return;
      let active = Math.max(0, images.findIndex(image => image.classList.contains('is-on')));
      images.forEach((image, index) => {
        image.setAttribute('aria-hidden', String(index !== active));
      });
      if (reducedMotion.matches) return;
      window.setTimeout(() => {
        window.setInterval(() => {
          images[active].classList.remove('is-on');
          images[active].setAttribute('aria-hidden', 'true');
          active = (active + 1) % images.length;
          images[active].classList.add('is-on');
          images[active].setAttribute('aria-hidden', 'false');
        }, 4200);
      }, containerIndex * 450 % 2600);
    });
  }

  function initCampusLoop() {
    const loop = $('#campusLoop');
    if (!loop) return;
    const slides = $$('.campus-slide', loop);
    const dots = $('#campusDots');
    if (!slides.length) return;
    let active = 0;
    let timer;

    function go(next) {
      slides[active].classList.remove('is-on');
      slides[active].setAttribute('aria-hidden', 'true');
      buttons[active]?.classList.remove('is-on');
      active = next;
      slides[active].classList.add('is-on');
      slides[active].setAttribute('aria-hidden', 'false');
      buttons[active]?.classList.add('is-on');
    }
    function start() {
      window.clearInterval(timer);
      if (!reducedMotion.matches && slides.length > 1) {
        timer = window.setInterval(() => go((active + 1) % slides.length), 4500);
      }
    }

    const buttons = slides.map((slide, slideIndex) => {
      const button = document.createElement('button');
      button.type = 'button';
      button.setAttribute('aria-label', `Mostrar foto ${slideIndex + 1}`);
      button.setAttribute('aria-pressed', 'false');
      button.addEventListener('click', () => {
        go(slideIndex);
        buttons.forEach((item, index) => item.setAttribute('aria-pressed', String(index === active)));
        start();
      });
      dots?.appendChild(button);
      return button;
    });
    buttons[0]?.setAttribute('aria-pressed', 'true');
    slides.forEach((slide, index) => {
      slide.setAttribute('aria-hidden', String(index !== 0));
    });
    go(0);
    start();
    loop.addEventListener('mouseenter', () => window.clearInterval(timer));
    loop.addEventListener('mouseleave', start);
    loop.addEventListener('focusin', () => window.clearInterval(timer));
    loop.addEventListener('focusout', start);
  }

  function initScrollTour() {
    const tour = $('#recorrido');
    if (!tour) return;
    const slides = $$('.tour-slide', tour);
    const progress = $('.tour-progress i', tour);
    if (!slides.length) return;
    let current = -1;
    let queued = false;

    function update() {
      if (queued) return;
      queued = true;
      window.requestAnimationFrame(() => {
        const bounds = tour.getBoundingClientRect();
        const available = Math.max(1, tour.offsetHeight - window.innerHeight);
        const fraction = Math.min(1, Math.max(0, -bounds.top / available));
        const frame = fraction * slides.length;
        const next = Math.min(slides.length - 1, Math.floor(frame));
        if (next !== current) {
          if (current >= 0) slides[current].classList.remove('is-on');
          if (current >= 0) slides[current].setAttribute('aria-hidden', 'true');
          slides[next].classList.add('is-on');
          slides[next].setAttribute('aria-hidden', 'false');
          current = next;
        }
        slides[next].style.setProperty('--p', (frame - next).toFixed(3));
        if (progress) progress.style.width = `${fraction * 100}%`;
        queued = false;
      });
    }

    window.addEventListener('scroll', update, { passive: true });
    window.addEventListener('resize', update);
    update();
  }

  function initCounter() {
    const counter = $('#foundingCounter');
    const foundingYear = 1978;
    const currentYear = new Date().getFullYear();
    if (!counter || foundingYear > currentYear) return;
    counter.textContent = String(foundingYear);

    function animate() {
      if (reducedMotion.matches) {
        counter.textContent = String(currentYear);
        return;
      }
      const started = performance.now();
      const duration = 2300;
      function frame(now) {
        const progress = Math.min(1, (now - started) / duration);
        counter.textContent = String(Math.round(foundingYear + (currentYear - foundingYear) * (1 - (1 - progress) ** 3)));
        if (progress < 1) window.requestAnimationFrame(frame);
      }
      window.requestAnimationFrame(frame);
    }

    if (!('IntersectionObserver' in window)) {
      animate();
      return;
    }
    const observer = new IntersectionObserver(entries => {
      if (!entries.some(entry => entry.isIntersecting)) return;
      observer.disconnect();
      animate();
    });
    observer.observe(counter);
  }

  function initDemoForm() {
    const form = $('#prematriculaForm');
    if (!form) return;
    const status = $('#formStatus');
    const fields = $$('input, select, textarea', form);
    const phone = $('#phone', form);
    form.querySelector('button[type=submit]').disabled = false;

    function validatePhone() {
      if (!phone || !phone.value.trim()) {
        phone?.setCustomValidity('');
        return;
      }
      phone.setCustomValidity(/^[+0-9()\s-]{7,20}$/.test(phone.value.trim())
        ? ''
        : 'Ingresa un número de teléfono válido.');
    }

    function clearError(field) {
      const error = $(`#${field.id}-error`, form);
      error?.remove();
      field.removeAttribute('aria-invalid');
      const describedBy = (field.getAttribute('aria-describedby') ?? '').split(/\s+/).filter(id => id && id !== `${field.id}-error`);
      if (describedBy.length) field.setAttribute('aria-describedby', describedBy.join(' '));
      else field.removeAttribute('aria-describedby');
    }

    function showError(field) {
      clearError(field);
      field.setAttribute('aria-invalid', 'true');
      const error = document.createElement('span');
      error.className = 'field-error';
      error.id = `${field.id}-error`;
      error.textContent = field.validity.valueMissing
        ? 'Este campo es obligatorio.'
        : field.validity.customError
          ? field.validationMessage
        : field.validity.typeMismatch
          ? field.validationMessage
          : `Ingresa al menos ${field.minLength} caracteres.`;
      field.insertAdjacentElement('afterend', error);
      field.setAttribute('aria-describedby', error.id);
    }

    fields.forEach(field => field.addEventListener('input', () => {
      if (field === phone) validatePhone();
      if (field.checkValidity()) clearError(field);
    }));

    form.addEventListener('submit', event => {
      event.preventDefault();
      validatePhone();
      fields.forEach(clearError);
      const invalidFields = fields.filter(field => !field.checkValidity());
      if (invalidFields.length) {
        invalidFields.forEach(showError);
        if (status) {
          status.textContent = `Revisa los ${invalidFields.length} campos marcados. Verifica los datos antes de continuar.`;
          status.className = 'form-notice bad';
        }
        invalidFields[0].focus();
        return;
      }
      const data = new FormData(form);
      const lines = ['Hola, Instituto Santa Clara. Deseo solicitar información de prematrícula.', 'Estudiante: ' + data.get('student'), 'Padre, madre o encargado: ' + data.get('guardian'), 'Teléfono: ' + data.get('phone'), 'Grado o carrera: ' + data.get('career')];
      if (data.get('message')) lines.push('Consulta: ' + data.get('message'));
      if (data.get('partida_nacimiento')) lines.push('Tengo disponible el número de partida de nacimiento para presentarlo por el medio seguro que indique el Instituto.');
      if (status) { status.textContent = 'Revisa y envía el mensaje en WhatsApp.'; status.className = 'form-notice good'; }
      window.location.href = 'https://wa.me/50499390738?text=' + encodeURIComponent(lines.join('\n'));
    });
  }

  function initVideo() {
    const video = $('.hero-video');
    if (!video) return;
    if (reducedMotion.matches) {
      video.pause();
      video.removeAttribute('autoplay');
      return;
    }
    video.play().catch(() => {
      video.removeAttribute('autoplay');
    });
  }

  function initOlympiadGallery() {
    const gallery = $('#olympiadGallery');
    if (!gallery) return;
    const images = $$('.olympiad-slide', gallery);
    const dots = $('#olympiadDots', gallery);
    if (!images.length) return;

    let active = 0;
    let timer;
    gallery.classList.add('has-photos');

    function show(next) {
      const buttons = $$('button', dots);
      active = ((next % images.length) + images.length) % images.length;
      images.forEach((image, index) => {
        image.classList.toggle('is-on', index === active);
        image.setAttribute('aria-hidden', String(index !== active));
      });
      buttons.forEach((button, index) => {
        button.classList.toggle('is-on', index === active);
        button.setAttribute('aria-pressed', String(index === active));
      });
    }

    images.forEach((image, index) => {
      image.setAttribute('aria-hidden', String(index !== active));
      const button = document.createElement('button');
      button.type = 'button';
      button.setAttribute('aria-label', `Mostrar fotografía ${index + 1}`);
      button.setAttribute('aria-pressed', String(index === active));
      button.classList.toggle('is-on', index === active);
      button.addEventListener('click', () => {
        show(index);
        start();
      });
      dots?.appendChild(button);
    });

    function start() {
      window.clearInterval(timer);
      if (reducedMotion.matches) return;
      timer = window.setInterval(() => show(active + 1), 4200);
    }

    gallery.addEventListener('mouseenter', () => window.clearInterval(timer));
    gallery.addEventListener('mouseleave', start);
    gallery.addEventListener('focusin', () => window.clearInterval(timer));
    gallery.addEventListener('focusout', start);
    start();
  }

  function init() {
    initNavigation();
    initReveals();
    initTimeline();
    initRotatingPhotos();
    initCampusLoop();
    initScrollTour();
    initCounter();
    initDemoForm();
    initVideo();
    initOlympiadGallery();
    $$('[data-year]').forEach(element => {
      element.textContent = String(new Date().getFullYear());
    });
  }

  init();
})();


/* Pantalla de carga: se muestra una vez por visita */
(function () {
  var root = document.documentElement, loader = document.getElementById('loader');
  if (!loader) return;
  if (!root.classList.contains('is-loading')) { loader.remove(); return; }
  var key = root.getAttribute('data-loader-key') || 'isc-loaded';
  try { sessionStorage.setItem(key, '1'); } catch (e) {}
  try { if (window.parent !== window) { window.parent.__iscSeen = window.parent.__iscSeen || {}; window.parent.__iscSeen[key] = true; } } catch (e) {}
  var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var minTime = reduce ? 500 : (parseInt(loader.getAttribute('data-min'), 10) || 2600), started = Date.now(), done = false;
  function finish() {
    if (done) return; done = true;
    loader.classList.add('is-leaving');
    setTimeout(function () { root.classList.remove('is-loading'); loader.remove(); }, reduce ? 50 : 750);
  }
  function ready() { setTimeout(finish, Math.max(0, minTime - (Date.now() - started))); }
  if (document.readyState === 'complete') ready(); else window.addEventListener('load', ready);
  setTimeout(finish, 6500);
})();
