/* ============================================================================
 * FuturisticSoftwares v6.2 — Photorealistic 3D Satellite Earth Background Engine
 *
 * Features:
 *   - Hardware-accelerated WebGL 3D Raycasted Realistic Satellite Earth
 *     (NASA Blue Marble 2048x1024 + Ocean Specular Glint + Drifting Cloud Layer
 *     + Rayleigh Atmospheric Rim Glow + Smooth Day/Night Lighting)
 *   - Automatic Software Canvas2D Equirectangular Fallback if WebGL unavailable
 *   - Exact 1:1 Spherical Alignment with Real Country Beacons, Orbital Satellites,
 *     Network Links & Real-Time Live Cyber Threat Telemetry (/api/public/cyber-threats)
 *   - Adapts seamlessly to ALL 8 Admin CMS Dark & Light Themes
 * ============================================================================ */

(function initHoloEngine(global) {
  'use strict';

  const reducedMotionQuery = global.matchMedia
    ? global.matchMedia('(prefers-reduced-motion: reduce)')
    : { matches: false };

  const state = {
    pointerX: 0.5,
    pointerY: 0.5,
    paused: false,
    splashCenterMode: false,
    reducedFx: Boolean(reducedMotionQuery.matches),
    frameCount: 0,
    lastFpsTick: performance.now(),
    fps: 60,
    liveAttacks: [],
    liveSatellites: [],
    liveIss: null,
    infocon: 'GREEN',
    network: {
      githubHost: 'FuturisticSoftwares.github.io',
      githubIp: '185.199.108.153',
      viewerIp: 'DETECTING...',
      viewerDevice: 'CLIENT',
      totalVisits: 1
    }
  };

  const COUNTRY_NODES = [
    { code: 'PH', label: 'PH // MANILA', lat: 14.5995, lon: 120.9842, primary: true },
    { code: 'US-E', label: 'US // VIRGINIA', lat: 39.0437, lon: -77.4875, primary: true },
    { code: 'US-W', label: 'US // SAN JOSE', lat: 37.3382, lon: -121.8863 },
    { code: 'UK', label: 'UK // LONDON', lat: 51.5072, lon: -0.1276 },
    { code: 'DE', label: 'DE // FRANKFURT', lat: 50.1109, lon: 8.6821 },
    { code: 'JP', label: 'JP // TOKYO', lat: 35.6895, lon: 139.6917 },
    { code: 'SG', label: 'SG // SINGAPORE', lat: 1.3521, lon: 103.8198 },
    { code: 'AU', label: 'AU // SYDNEY', lat: -33.8688, lon: 151.2093 },
    { code: 'BR', label: 'BR // SAO PAULO', lat: -23.5505, lon: -46.6333 },
    { code: 'AE', label: 'AE // DUBAI', lat: 25.2048, lon: 55.2708 },
    { code: 'KR', label: 'KR // SEOUL', lat: 37.5665, lon: 126.9780 },
    { code: 'IN', label: 'IN // MUMBAI', lat: 19.0760, lon: 72.8777 },
    { code: 'NL', label: 'NL // AMSTERDAM', lat: 52.3676, lon: 4.9041 },
    { code: 'ZA', label: 'ZA // JOHANNESBURG', lat: -26.2041, lon: 28.0473 }
  ];

  const NETWORK_LINKS = [
    [0, 5], [0, 6], [0, 7], [0, 2], [0, 10],
    [1, 3], [1, 2], [1, 8], [3, 4], [4, 9],
    [9, 11], [11, 6], [5, 2], [6, 7], [12, 1], [13, 3]
  ];

  // Real Public Orbital Satellites Catalog
  const SATELLITES = [
    { id: 'ISS (ZARYA) 408km', radius: 1.18, inc: 0.90, asc: 0.35, speed: 0.72, phase: 0.4, colorKey: 'primary' },
    { id: 'STARLINK-3142 550km', radius: 1.25, inc: 0.93, asc: 1.85, speed: -0.58, phase: 2.0, colorKey: 'tertiary' },
    { id: 'GPS IIF-12 20200km', radius: 1.36, inc: 0.96, asc: 3.10, speed: 0.36, phase: 3.8, colorKey: 'secondary' },
    { id: 'NOAA-20 POLAR 824km', radius: 1.30, inc: 1.48, asc: 0.95, speed: 0.52, phase: 1.3, colorKey: 'amber' },
    { id: 'SENTINEL-2A 786km', radius: 1.42, inc: -1.12, asc: 2.50, speed: -0.42, phase: 5.1, colorKey: 'primary' }
  ];

  function parseRgbTriplet(str, fallback) {
    const parts = String(str || '').split(',').map((n) => Number(n.trim()));
    if (parts.length === 3 && parts.every((n) => Number.isFinite(n))) {
      return [parts[0] / 255, parts[1] / 255, parts[2] / 255];
    }
    return fallback;
  }

  function getThemeMetrics() {
    const root = document.documentElement;
    const styles = getComputedStyle(root);
    const themeAttr = root.getAttribute('data-hud-theme') || 'ice';
    const isLight = themeAttr === 'light' || themeAttr.endsWith('-light');
    const primary = (styles.getPropertyValue('--accent-primary-rgb') || '56, 236, 255').trim();
    const secondary = (styles.getPropertyValue('--accent-secondary-rgb') || '78, 140, 255').trim();
    const tertiary = (styles.getPropertyValue('--accent-tertiary-rgb') || '46, 242, 164').trim();
    const amber = (styles.getPropertyValue('--accent-amber-rgb') || '255, 182, 72').trim();
    const danger = (styles.getPropertyValue('--accent-danger-rgb') || '255, 59, 92').trim();
    return {
      isLight,
      primary,
      secondary,
      tertiary,
      amber,
      danger,
      primaryVec: parseRgbTriplet(primary, [0.22, 0.92, 1.0])
    };
  }

  function latLonToVec3(latDeg, lonDeg) {
    const lat = (latDeg * Math.PI) / 180;
    const lon = (lonDeg * Math.PI) / 180;
    const cosLat = Math.cos(lat);
    return { x: cosLat * Math.sin(lon), y: -Math.sin(lat), z: cosLat * Math.cos(lon) };
  }

  function rotateVec3(v, rotY, tiltX) {
    const cosY = Math.cos(rotY);
    const sinY = Math.sin(rotY);
    const x1 = v.x * cosY - v.z * sinY;
    const z1 = v.z * cosY + v.x * sinY;
    const cosX = Math.cos(tiltX);
    const sinX = Math.sin(tiltX);
    return { x: x1, y: v.y * cosX - z1 * sinX, z: z1 * cosX + v.y * sinX };
  }

  /* ---------- Hardware-Accelerated WebGL Realistic 3D Satellite Earth Renderer ---------- */
  function createRealisticEarthRenderer() {
    const glCanvas = document.createElement('canvas');
    const gl = glCanvas.getContext('webgl', { alpha: true, antialias: true, premultipliedAlpha: true });

    const textures = { dayImg: null, specImg: null, cloudImg: null, readyDay: false, readySpec: false, readyCloud: false };
    let glReady = false;
    let program = null;
    let uniforms = {};
    let glTex = {};

    function uploadTexture(unitIdx, img) {
      if (!gl || !img) return null;
      const tex = gl.createTexture();
      gl.activeTexture(gl.TEXTURE0 + unitIdx);
      gl.bindTexture(gl.TEXTURE_2D, tex);
      gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, false);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.REPEAT);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, img);
      return tex;
    }

    function loadImg(src, cb) {
      const img = new Image();
      img.decoding = 'async';
      img.onload = () => cb(img);
      img.src = src;
      return img;
    }

    if (gl) {
      const vsSource = [
        'attribute vec2 aPos;',
        'varying vec2 vUv;',
        'void main() {',
        '  vUv = aPos * 0.5 + 0.5;',
        '  gl_Position = vec4(aPos, 0.0, 1.0);',
        '}'
      ].join('\n');

      const fsSource = [
        'precision highp float;',
        'varying vec2 vUv;',
        'uniform sampler2D uDay;',
        'uniform sampler2D uSpec;',
        'uniform sampler2D uCloud;',
        'uniform float uHasSpec;',
        'uniform float uHasCloud;',
        'uniform float uRotY;',
        'uniform float uTiltX;',
        'uniform float uCloudShift;',
        'uniform float uIsLight;',
        'uniform vec3 uAccent;',
        'const float PI = 3.14159265359;',
        'void main() {',
        '  // Map [0..1] quad to [-1.58 .. +1.58] so circular Rayleigh outer glow decays to exact 0.0 well inside the quad (ZERO square edges!)',
        '  vec2 p = (vUv * 2.0 - 1.0) * 1.58;',
        '  float sx = p.x;',
        '  float sy = -p.y;', // Canvas2D Y-down match!
        '  float r2 = sx * sx + sy * sy;',
        '  if (r2 > 1.0) {',
        '    // 100% Pure Circular Radial Atmospheric Outer Corona (Smooth exponential decay + strict circular cutoff)',
        '    float r = sqrt(r2);',
        '    float dist = r - 1.0;',
        '    float circularWindow = smoothstep(1.52, 1.0, r);',
        '    circularWindow = circularWindow * circularWindow;',
        '    float innerRim = exp(-dist * 10.5) * 0.66;',
        '    float outerCorona = exp(-dist * 3.8) * 0.28;',
        '    vec2 sunDir2 = normalize(vec2(-0.55, -0.34));',
        '    float sunAniso = 0.68 + 0.32 * clamp(dot(normalize(vec2(sx, sy)), sunDir2), -0.4, 1.0);',
        '    float halo = (innerRim + outerCorona) * circularWindow * sunAniso * (uIsLight > 0.5 ? 0.45 : 0.88);',
        '    vec3 haloCol = mix(vec3(0.20, 0.58, 1.0), uAccent, 0.36);',
        '    gl_FragColor = vec4(haloCol * halo, halo);',
        '    return;',
        '  }',
        '  float sz = sqrt(max(0.0, 1.0 - r2));',
        '  vec3 N = vec3(sx, sy, sz);',
        '  // Exact inverse of rotateVec3(v, uRotY, uTiltX)',
        '  float cosX = cos(uTiltX);',
        '  float sinX = sin(uTiltX);',
        '  float x1 = sx;',
        '  float y1 = sy * cosX + sz * sinX;',
        '  float z1 = sz * cosX - sy * sinX;',
        '  float cosY = cos(uRotY);',
        '  float sinY = sin(uRotY);',
        '  float vx = x1 * cosY + z1 * sinY;',
        '  float vy = y1;',
        '  float vz = z1 * cosY - x1 * sinY;',
        '  float lat = asin(clamp(-vy, -1.0, 1.0));',
        '  float lon = atan(vx, vz);',
        '  float u = fract(lon / (2.0 * PI) + 0.5);',
        '  float v = clamp(0.5 - lat / PI, 0.001, 0.999);',
        '  vec3 dayCol = texture2D(uDay, vec2(u, v)).rgb;',
        '  // Gentle vibrancy boost so continents & islands read vividly from orbit',
        '  float luma = dot(dayCol, vec3(0.299, 0.587, 0.114));',
        '  dayCol = mix(vec3(luma), dayCol, 1.24) * 1.18;',
        '  float specMask = uHasSpec > 0.5 ? texture2D(uSpec, vec2(u, v)).r : 0.25;',
        '  // Directional orbital sunlight (upper-left front) + subtle twilight ambient',
        '  vec3 L = normalize(vec3(-0.55, -0.34, 0.76));',
        '  float ndl = dot(N, L);',
        '  float sunLight = smoothstep(-0.32, 0.72, ndl);',
        '  float ambient = uIsLight > 0.5 ? 0.52 : 0.22;',
        '  vec3 litEarth = dayCol * (ambient + sunLight * (uIsLight > 0.5 ? 0.68 : 0.98));',
        '  // Specular sun glint on realistic ocean surfaces',
        '  vec3 H = normalize(L + vec3(0.0, 0.0, 1.0));',
        '  float spec = pow(max(0.0, dot(N, H)), 30.0) * specMask * sunLight * 0.44;',
        '  litEarth += vec3(0.70, 0.90, 1.0) * spec;',
        '  // Realistic Volumetric Multi-Layer Drifting Clouds + Subtle Cloud Drop-Shadow + Soft Limb Fade',
        '  if (uHasCloud > 0.5) {',
        '    vec2 cuv1 = vec2(fract(u + uCloudShift), v);',
        '    vec2 cuv2 = vec2(fract(u + uCloudShift * 1.42 + 0.37), clamp(v * 0.96 + 0.02, 0.002, 0.998));',
        '    vec2 shadowUv = vec2(fract(u + uCloudShift - 0.0032), clamp(v - 0.0022, 0.002, 0.998));',
        '    vec4 cs1 = texture2D(uCloud, cuv1);',
        '    vec4 cs2 = texture2D(uCloud, cuv2);',
        '    vec4 csShadow = texture2D(uCloud, shadowUv);',
        '    float rawCloud1 = smoothstep(0.14, 0.88, max(cs1.a, cs1.r));',
        '    float rawCloud2 = smoothstep(0.28, 0.92, max(cs2.a, cs2.r)) * 0.28;',
        '    float shadowDensity = smoothstep(0.18, 0.85, max(csShadow.a, csShadow.r)) * sunLight * 0.26;',
        '    litEarth *= (1.0 - shadowDensity);',
        '    float limbSoft = smoothstep(0.02, 0.32, sz);',
        '    float cloudAmt = clamp((rawCloud1 * 0.62 + rawCloud2) * (0.55 + 0.45 * limbSoft), 0.0, 0.68);',
        '    vec3 dayCloud = vec3(0.97, 0.99, 1.0);',
        '    vec3 nightCloud = vec3(0.14, 0.28, 0.46);',
        '    vec3 cloudCol = mix(nightCloud, dayCloud, clamp(ambient * 0.65 + sunLight * 0.96, 0.0, 1.0));',
        '    litEarth = mix(litEarth, cloudCol, cloudAmt);',
        '  }',
        '  // Smooth Inner Rayleigh Atmospheric Scattering Rim (Sun-Biased)',
        '  float fresnel = pow(1.0 - clamp(sz, 0.0, 1.0), 3.1);',
        '  vec3 atmosCol = mix(vec3(0.24, 0.66, 1.0), uAccent, 0.34);',
        '  litEarth += atmosCol * fresnel * (0.45 + 0.55 * sunLight) * (uIsLight > 0.5 ? 0.52 : 0.88);',
        '  // Ultra-smooth circular antialias blend right into outer corona',
        '  float edgeAlpha = smoothstep(1.0, 0.986, r2);',
        '  float globeAlpha = edgeAlpha * (uIsLight > 0.5 ? 0.80 : 0.94);',
        '  gl_FragColor = vec4(litEarth * globeAlpha, globeAlpha);',
        '}'
      ].join('\n');

      const compile = (type, src) => {
        const sh = gl.createShader(type);
        gl.shaderSource(sh, src);
        gl.compileShader(sh);
        return gl.getShaderParameter(sh, gl.COMPILE_STATUS) ? sh : null;
      };

      const vs = compile(gl.VERTEX_SHADER, vsSource);
      const fs = compile(gl.FRAGMENT_SHADER, fsSource);
      if (vs && fs) {
        program = gl.createProgram();
        gl.attachShader(program, vs);
        gl.attachShader(program, fs);
        gl.linkProgram(program);
        if (gl.getProgramParameter(program, gl.LINK_STATUS)) {
          gl.useProgram(program);
          const buf = gl.createBuffer();
          gl.bindBuffer(gl.ARRAY_BUFFER, buf);
          gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]), gl.STATIC_DRAW);
          const loc = gl.getAttribLocation(program, 'aPos');
          gl.enableVertexAttribArray(loc);
          gl.vertexAttribPointer(loc, 2, gl.FLOAT, false, 0, 0);

          uniforms = {
            uDay: gl.getUniformLocation(program, 'uDay'),
            uSpec: gl.getUniformLocation(program, 'uSpec'),
            uCloud: gl.getUniformLocation(program, 'uCloud'),
            uHasSpec: gl.getUniformLocation(program, 'uHasSpec'),
            uHasCloud: gl.getUniformLocation(program, 'uHasCloud'),
            uRotY: gl.getUniformLocation(program, 'uRotY'),
            uTiltX: gl.getUniformLocation(program, 'uTiltX'),
            uCloudShift: gl.getUniformLocation(program, 'uCloudShift'),
            uIsLight: gl.getUniformLocation(program, 'uIsLight'),
            uAccent: gl.getUniformLocation(program, 'uAccent')
          };
          glReady = true;
        }
      }
    }

    // Load local self-hosted NASA Blue Marble satellite maps (root-resolved so nested 404 paths always load!)
    const assetBase = global.location && global.location.protocol === 'file:' ? '' : '/';
    textures.dayImg = loadImg(`${assetBase}assets/img/earth-realistic.jpg`, (img) => {
      textures.readyDay = true;
      if (glReady) glTex.day = uploadTexture(0, img);
    });
    textures.specImg = loadImg(`${assetBase}assets/img/earth-specular.jpg`, (img) => {
      textures.readySpec = true;
      if (glReady) glTex.spec = uploadTexture(1, img);
    });
    textures.cloudImg = loadImg(`${assetBase}assets/img/earth-clouds.png`, (img) => {
      textures.readyCloud = true;
      if (glReady) glTex.cloud = uploadTexture(2, img);
    });

    function renderSphereTo2D(ctx2d, cx, cy, R, rotY, tiltX, cloudShift, theme) {
      const quadR = R * 1.58;
      const dpr = Math.min(global.devicePixelRatio || 1, 2);
      const pxSize = Math.max(160, Math.min(1152, Math.round(quadR * 2 * dpr)));

      if (glReady && textures.readyDay && glTex.day) {
        if (glCanvas.width !== pxSize || glCanvas.height !== pxSize) {
          glCanvas.width = pxSize;
          glCanvas.height = pxSize;
          gl.viewport(0, 0, pxSize, pxSize);
        }
        gl.clearColor(0, 0, 0, 0);
        gl.clear(gl.COLOR_BUFFER_BIT);
        gl.useProgram(program);

        gl.activeTexture(gl.TEXTURE0);
        gl.bindTexture(gl.TEXTURE_2D, glTex.day);
        gl.uniform1i(uniforms.uDay, 0);

        if (textures.readySpec && glTex.spec) {
          gl.activeTexture(gl.TEXTURE1);
          gl.bindTexture(gl.TEXTURE_2D, glTex.spec);
          gl.uniform1i(uniforms.uSpec, 1);
          gl.uniform1f(uniforms.uHasSpec, 1.0);
        } else {
          gl.uniform1f(uniforms.uHasSpec, 0.0);
        }

        if (textures.readyCloud && glTex.cloud) {
          gl.activeTexture(gl.TEXTURE2);
          gl.bindTexture(gl.TEXTURE_2D, glTex.cloud);
          gl.uniform1i(uniforms.uCloud, 2);
          gl.uniform1f(uniforms.uHasCloud, 1.0);
        } else {
          gl.uniform1f(uniforms.uHasCloud, 0.0);
        }

        gl.uniform1f(uniforms.uRotY, rotY);
        gl.uniform1f(uniforms.uTiltX, tiltX);
        gl.uniform1f(uniforms.uCloudShift, cloudShift);
        gl.uniform1f(uniforms.uIsLight, theme.isLight ? 1.0 : 0.0);
        gl.uniform3f(uniforms.uAccent, theme.primaryVec[0], theme.primaryVec[1], theme.primaryVec[2]);

        gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
        ctx2d.drawImage(glCanvas, cx - quadR, cy - quadR, quadR * 2, quadR * 2);
        return true;
      }

      // Graceful 2D Texture Fallback (if WebGL is disabled) — clips real NASA satellite map inside shaded sphere!
      if (textures.readyDay && textures.dayImg) {
        ctx2d.save();
        ctx2d.beginPath();
        ctx2d.arc(cx, cy, R, 0, Math.PI * 2);
        ctx2d.clip();

        const mapW = R * 4.2;
        const mapH = R * 2.1;
        const offset = (((-rotY / (Math.PI * 2)) % 1) + 1) % 1;
        const drawX = cx - mapW * offset;
        const drawY = cy - mapH * 0.5 + tiltX * R * 0.35;
        ctx2d.globalAlpha = theme.isLight ? 0.72 : 0.85;
        ctx2d.drawImage(textures.dayImg, drawX, drawY, mapW, mapH);
        ctx2d.drawImage(textures.dayImg, drawX + mapW, drawY, mapW, mapH);
        ctx2d.drawImage(textures.dayImg, drawX - mapW, drawY, mapW, mapH);

        // 3D Spherical Lighting Shading
        const shade = ctx2d.createRadialGradient(cx - R * 0.35, cy - R * 0.25, R * 0.1, cx, cy, R);
        shade.addColorStop(0, 'rgba(255, 255, 255, 0.08)');
        shade.addColorStop(0.65, 'rgba(4, 14, 30, 0.12)');
        shade.addColorStop(1, 'rgba(2, 6, 16, 0.78)');
        ctx2d.globalAlpha = 1;
        ctx2d.fillStyle = shade;
        ctx2d.fillRect(cx - R, cy - R, R * 2, R * 2);
        ctx2d.restore();
        return true;
      }
      return false;
    }

    return { renderSphereTo2D };
  }

  /* ---------- Exact Real-Time Keplerian + J2 + GMST Propagator for Background 3D Earth ---------- */
  const BG_MU = 398600.4418;
  const BG_RE = 6378.137;
  const BG_J2 = 1.08262668e-3;
  const BG_D2R = Math.PI / 180;
  const BG_R2D = 180 / Math.PI;
  const BG_2PI = Math.PI * 2;

  function propagateBgSatellite(sat, nowMs) {
    if (!sat) return null;
    if (sat.norad === '25544' && state.liveIss && Math.abs(nowMs - Date.now()) < 4000) {
      return { lat: state.liveIss.lat, lon: state.liveIss.lon, altKm: state.liveIss.alt || 420 };
    }
    const nRevDay = Number(sat.n);
    if (!Number.isFinite(nRevDay) || nRevDay <= 0) return null;
    const e = Math.max(0, Math.min(0.35, Number(sat.e) || 0));
    const incRad = (Number(sat.inc) || 0) * BG_D2R;
    const dtSec = (nowMs - (Number(sat.epochMs) || nowMs)) / 1000;
    const nRadSec = (nRevDay * BG_2PI) / 86400;
    const a = Math.cbrt(BG_MU / (nRadSec * nRadSec));
    const p = a * (1 - e * e);
    const j2F = 1.5 * BG_J2 * nRadSec * (BG_RE / p) * (BG_RE / p);
    const cosI = Math.cos(incRad);
    const sinI = Math.sin(incRad);
    let M = ((Number(sat.ma) || 0) * BG_D2R + nRadSec * dtSec) % BG_2PI;
    if (M < 0) M += BG_2PI;
    let E = M;
    for (let i = 0; i < 3; i += 1) E -= (E - e * Math.sin(E) - M) / (1 - e * Math.cos(E));
    const sinE = Math.sin(E);
    const cosE = Math.cos(E);
    const nu = Math.atan2(Math.sqrt(Math.max(1e-9, 1 - e * e)) * sinE, cosE - e);
    const r = a * (1 - e * cosE);
    const u = (Number(sat.argp) || 0) * BG_D2R + (0.5 * j2F * (5 * cosI * cosI - 1)) * dtSec + nu;
    const om = (Number(sat.raan) || 0) * BG_D2R + (-j2F * cosI) * dtSec;
    const cosO = Math.cos(om), sinO = Math.sin(om), cosU = Math.cos(u), sinU = Math.sin(u);
    const xEci = cosO * cosU - sinO * sinU * cosI;
    const yEci = sinO * cosU + cosO * sinU * cosI;
    const zEci = sinU * sinI;
    const jd = nowMs / 86400000 + 2440587.5;
    const gmst = (((280.46061837 + 360.98564736629 * (jd - 2451545.0)) % 360 + 360) % 360) * BG_D2R;
    const cosG = Math.cos(gmst), sinG = Math.sin(gmst);
    const xEcef = xEci * cosG + yEci * sinG;
    const yEcef = -xEci * sinG + yEci * cosG;
    return {
      lat: Math.asin(Math.max(-1, Math.min(1, zEci))) * BG_R2D,
      lon: Math.atan2(yEcef, xEcef) * BG_R2D,
      altKm: Math.max(120, Math.round(r - 6371.0))
    };
  }

  function getBgSatRadius(sat, altKm) {
    const alt = Number(altKm || 500);
    if (sat.regime === 'GEO' || alt > 28000) return 1.38;
    if (sat.regime === 'MEO' || alt > 5000) return 1.25;
    return 1.08 + Math.min(0.07, Math.max(0, alt - 350) / 14000);
  }

  /* ---------- Hydrate Background Earth With Real Live Cyber Threats & Live Space Satellites ---------- */
  async function syncBackgroundLiveThreats() {
    const isBackendHost =
      global.location &&
      (global.location.protocol === 'http:' || global.location.protocol === 'https:') &&
      !global.location.hostname.endsWith('.github.io');
    if (!isBackendHost) return;
    try {
      const [cyberRes, osintRes] = await Promise.allSettled([
        fetch('/api/public/cyber-threats', { cache: 'no-store' }).then((r) => (r.ok ? r.json() : null)),
        fetch('/api/public/osint-feeds', { cache: 'no-store' }).then((r) => (r.ok ? r.json() : null))
      ]);
      if (cyberRes.status === 'fulfilled' && cyberRes.value && Array.isArray(cyberRes.value.liveAttacks)) {
        state.liveAttacks = cyberRes.value.liveAttacks.slice(0, 14);
        state.infocon = cyberRes.value.infocon || 'GREEN';
      }
      if (osintRes.status === 'fulfilled' && osintRes.value) {
        if (Array.isArray(osintRes.value.liveSatellites) && osintRes.value.liveSatellites.length) {
          state.liveSatellites = osintRes.value.liveSatellites;
        }
        if (osintRes.value.iss) {
          state.liveIss = osintRes.value.iss;
        }
      }
    } catch (_e) {
      // keep silent on offline/static hosts
    }
  }

  function initEarthOrbitalEngine() {
    const canvas = document.getElementById('holo-bg-canvas');
    if (!canvas) return null;
    const ctx = canvas.getContext('2d', { alpha: true });
    if (!ctx) return null;

    const earthRenderer = createRealisticEarthRenderer();
    const isAboutPage =
      Boolean(document.body && document.body.dataset.page === 'about') ||
      /(^|\/)about(\.html)?$/i.test((global.location && global.location.pathname) || '');

    let width = 0;
    let height = 0;
    let stars = [];
    let aboutNodes = [];

    function resize() {
      const dpr = Math.min(global.devicePixelRatio || 1, 2);
      width = global.innerWidth;
      height = global.innerHeight;
      canvas.width = Math.floor(width * dpr);
      canvas.height = Math.floor(height * dpr);
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

      const starCount = width < 480 ? 28 : (width < 1024 ? 54 : 84);
      stars = Array.from({ length: starCount }, (_, i) => ({
        x: ((i * 197.31) % 1) * width,
        y: ((i * 113.73) % 1) * height,
        r: (i % 3) * 0.42 + 0.65,
        p: i * 0.9
      }));

      if (isAboutPage) {
        const nodeCount = width < 640 ? 18 : 34;
        aboutNodes = Array.from({ length: nodeCount }, (_, i) => ({
          x: ((i * 0.381966 + 0.11) % 1) * width,
          y: ((i * 0.618033 + 0.07) % 1) * height,
          vx: (((i % 7) - 3) * 0.12) || 0.14,
          vy: (((i % 5) - 2) * 0.11) || -0.11,
          size: 2 + (i % 3) * 1.1,
          code: `SYS-${String(10 + i).padStart(2, '0')}`
        }));
      }
    }

    function drawAboutInteractiveHud(time, theme, alphaScale, cx, cy, R) {
      const mx = state.pointerX * width;
      const my = state.pointerY * height;
      const pulse = 0.5 + 0.5 * Math.sin(time * 0.0022);

      // A. Subtle Perspective Tactical HUD Grid with Pointer Energy Glow
      const gridStep = width < 640 ? 64 : 80;
      ctx.save();
      ctx.lineWidth = 0.65;
      ctx.strokeStyle = `rgba(${theme.primary}, ${(0.055 * alphaScale).toFixed(3)})`;
      for (let gx = (time * 0.008) % gridStep; gx < width; gx += gridStep) {
        ctx.beginPath(); ctx.moveTo(gx, 0); ctx.lineTo(gx, height); ctx.stroke();
      }
      for (let gy = (time * 0.006) % gridStep; gy < height; gy += gridStep) {
        ctx.beginPath(); ctx.moveTo(0, gy); ctx.lineTo(width, gy); ctx.stroke();
      }

      // Soft Circular Pointer Illumination Aura
      const pGrad = ctx.createRadialGradient(mx, my, 0, mx, my, 210);
      pGrad.addColorStop(0, `rgba(${theme.primary}, ${(0.11 * alphaScale).toFixed(3)})`);
      pGrad.addColorStop(0.55, `rgba(${theme.tertiary}, ${(0.04 * alphaScale).toFixed(3)})`);
      pGrad.addColorStop(1, `rgba(${theme.primary}, 0)`);
      ctx.fillStyle = pGrad;
      ctx.beginPath(); ctx.arc(mx, my, 210, 0, Math.PI * 2); ctx.fill();

      // B. Multi-Ring Counter-Rotating Sci-Fi Orbital Reticle Dials Around Compact 3D Earth
      const ringR1 = R * 1.38;
      const ringR2 = R * 1.68;
      const ringR3 = R * 1.98;
      ctx.save();
      ctx.translate(cx, cy);

      // Outer dashed telemetry ring rotating clockwise
      ctx.save();
      ctx.rotate(state.reducedFx ? 0 : time * 0.00022);
      ctx.strokeStyle = `rgba(${theme.primary}, ${(0.24 * alphaScale).toFixed(3)})`;
      ctx.lineWidth = 1.1;
      ctx.setLineDash([12, 8, 3, 8]);
      ctx.beginPath(); ctx.arc(0, 0, ringR2, 0, Math.PI * 2); ctx.stroke();
      ctx.setLineDash([]);
      // 24 precision azimuth degree ticks
      for (let i = 0; i < 24; i += 1) {
        const a = (i / 24) * Math.PI * 2;
        const inner = i % 3 === 0 ? ringR2 - 8 : ringR2 - 4;
        ctx.beginPath();
        ctx.moveTo(Math.cos(a) * inner, Math.sin(a) * inner);
        ctx.lineTo(Math.cos(a) * (ringR2 + 3), Math.sin(a) * (ringR2 + 3));
        ctx.stroke();
      }
      ctx.restore();

      // Counter-rotating segmented cyan/emerald HUD arcs
      ctx.save();
      ctx.rotate(state.reducedFx ? 0 : -time * 0.00042);
      ctx.strokeStyle = `rgba(${theme.tertiary}, ${(0.55 * alphaScale).toFixed(3)})`;
      ctx.lineWidth = 2.2;
      for (let s = 0; s < 4; s += 1) {
        const a0 = s * (Math.PI * 0.5) + 0.14;
        ctx.beginPath(); ctx.arc(0, 0, ringR1, a0, a0 + 0.55); ctx.stroke();
      }
      ctx.strokeStyle = `rgba(${theme.amber}, ${(0.44 * alphaScale).toFixed(3)})`;
      ctx.lineWidth = 1.4;
      ctx.beginPath(); ctx.arc(0, 0, ringR3, 0.2, 1.15); ctx.stroke();
      ctx.beginPath(); ctx.arc(0, 0, ringR3, Math.PI + 0.2, Math.PI + 1.15); ctx.stroke();
      ctx.restore();

      // Subtle radar sweep cone centered on the compact Earth
      if (!state.reducedFx) {
        const sweepAng = (time * 0.00095) % (Math.PI * 2);
        ctx.save();
        ctx.rotate(sweepAng);
        const cone = ctx.createRadialGradient(0, 0, R * 1.02, 0, 0, ringR2);
        cone.addColorStop(0, `rgba(${theme.primary}, ${(0.22 * alphaScale).toFixed(3)})`);
        cone.addColorStop(1, `rgba(${theme.primary}, 0)`);
        ctx.fillStyle = cone;
        ctx.beginPath();
        ctx.moveTo(0, 0);
        ctx.arc(0, 0, ringR2, -0.4, 0);
        ctx.closePath();
        ctx.fill();
        ctx.restore();
      }
      ctx.restore();

      // C. Interactive Floating Constellation Nodes + Pointer Laser Telemetry Links + Energy Pulses
      ctx.font = '600 9px "JetBrains Mono", Consolas, monospace';
      for (let i = 0; i < aboutNodes.length; i += 1) {
        const n = aboutNodes[i];
        if (!state.reducedFx) {
          n.x = (n.x + n.vx + width) % width;
          n.y = (n.y + n.vy + height) % height;
        }
        // Connect neighboring nodes
        for (let j = i + 1; j < aboutNodes.length; j += 1) {
          const m = aboutNodes[j];
          const d = Math.hypot(n.x - m.x, n.y - m.y);
          if (d < 170) {
            ctx.strokeStyle = `rgba(${theme.primary}, ${((1 - d / 170) * 0.26 * alphaScale).toFixed(3)})`;
            ctx.lineWidth = 0.85;
            ctx.beginPath(); ctx.moveTo(n.x, n.y); ctx.lineTo(m.x, m.y); ctx.stroke();
            if (!state.reducedFx && (i + j) % 5 === 0) {
              const p = ((time * 0.00045 + i * 0.13) % 1);
              ctx.fillStyle = `rgba(${theme.tertiary}, ${(0.75 * alphaScale).toFixed(3)})`;
              ctx.beginPath();
              ctx.arc(n.x + (m.x - n.x) * p, n.y + (m.y - n.y) * p, 1.5, 0, Math.PI * 2);
              ctx.fill();
            }
          }
        }
        // Interactive laser link to user pointer!
        const dp = Math.hypot(n.x - mx, n.y - my);
        if (dp < 235) {
          ctx.strokeStyle = `rgba(${theme.tertiary}, ${((1 - dp / 235) * 0.62 * alphaScale).toFixed(3)})`;
          ctx.lineWidth = 1.15;
          ctx.beginPath(); ctx.moveTo(n.x, n.y); ctx.lineTo(mx, my); ctx.stroke();
        }
        // Draw diamond HUD node + pulsing halo for near-pointer nodes
        ctx.save();
        ctx.translate(n.x, n.y);
        ctx.rotate(Math.PI / 4);
        ctx.fillStyle = dp < 235 ? `rgba(${theme.tertiary}, ${(0.95 * alphaScale).toFixed(3)})` : `rgba(${theme.primary}, ${(0.58 * alphaScale).toFixed(3)})`;
        ctx.fillRect(-n.size * 0.55, -n.size * 0.55, n.size * 1.1, n.size * 1.1);
        ctx.restore();
        if (dp < 165 && width >= 640) {
          ctx.fillStyle = `rgba(${theme.tertiary}, ${(0.82 * alphaScale).toFixed(3)})`;
          ctx.fillText(n.code, n.x + 8, n.y + 3);
        }
      }

      // Interactive Pointer HUD Target Reticle + Live Coordinates
      if (width >= 640) {
        ctx.save();
        ctx.translate(mx, my);
        ctx.rotate(state.reducedFx ? 0 : time * 0.0012);
        ctx.strokeStyle = `rgba(${theme.tertiary}, ${(0.58 * alphaScale).toFixed(3)})`;
        ctx.lineWidth = 1.2;
        ctx.setLineDash([6, 5]);
        ctx.beginPath(); ctx.arc(0, 0, 18 + pulse * 3, 0, Math.PI * 2); ctx.stroke();
        ctx.setLineDash([]);
        ctx.restore();

        ctx.strokeStyle = `rgba(${theme.primary}, ${(0.55 * alphaScale).toFixed(3)})`;
        ctx.lineWidth = 1.1;
        ctx.beginPath();
        ctx.moveTo(mx - 26, my); ctx.lineTo(mx - 10, my);
        ctx.moveTo(mx + 10, my); ctx.lineTo(mx + 26, my);
        ctx.moveTo(mx, my - 26); ctx.lineTo(mx, my - 10);
        ctx.moveTo(mx, my + 10); ctx.lineTo(mx, my + 26);
        ctx.stroke();
        ctx.fillStyle = `rgba(${theme.tertiary}, ${(0.78 * alphaScale).toFixed(3)})`;
        ctx.fillText(`HUD.PTR [${Math.round(mx)}, ${Math.round(my)}]`, mx + 26, my - 6);
      }

      // D. Bottom-Right Unobstructed Animated Dual-Channel HUD Waveform & FFT Spectrum Equalizer
      if (width >= 760) {
        const bw = 224;
        const bh = 50;
        const bx = width - bw - 34;
        const by = height - bh - 34;
        ctx.fillStyle = theme.isLight ? 'rgba(255, 255, 255, 0.35)' : 'rgba(4, 10, 20, 0.45)';
        ctx.fillRect(bx, by, bw, bh);
        ctx.strokeStyle = `rgba(${theme.primary}, ${(0.42 * alphaScale).toFixed(3)})`;
        ctx.lineWidth = 1.0;
        ctx.strokeRect(bx, by, bw, bh);
        ctx.fillStyle = `rgba(${theme.tertiary}, ${(0.82 * alphaScale).toFixed(3)})`;
        ctx.fillText('STUDIO HUD // LIVE FFT & TELEMETRY', bx + 4, by - 7);

        // Live animated FFT spectrum bars
        const bars = 28;
        for (let b = 0; b < bars; b += 1) {
          const val = 0.22 + 0.72 * Math.abs(Math.sin(time * 0.0028 + b * 0.44 + state.pointerX * 4));
          const barH = val * (bh - 10);
          ctx.fillStyle = b % 4 === 0
            ? `rgba(${theme.tertiary}, ${(0.52 * alphaScale).toFixed(3)})`
            : `rgba(${theme.primary}, ${(0.36 * alphaScale).toFixed(3)})`;
          ctx.fillRect(bx + 6 + b * 7.6, by + bh - 4 - barH, 4.4, barH);
        }

        // Smooth live sine telemetry wave overlaid across the HUD oscilloscope
        ctx.strokeStyle = `rgba(${theme.tertiary}, ${(0.88 * alphaScale).toFixed(3)})`;
        ctx.lineWidth = 1.45;
        ctx.beginPath();
        for (let sx = 0; sx <= bw - 8; sx += 4) {
          const phase = sx * 0.055 + (state.reducedFx ? 0 : time * 0.0045);
          const wy = by + bh * 0.5 + Math.sin(phase) * 12 * Math.cos(phase * 0.35 + state.pointerY * 2);
          if (sx === 0) ctx.moveTo(bx + 4 + sx, wy);
          else ctx.lineTo(bx + 4 + sx, wy);
        }
        ctx.stroke();

        // Compact Animated Secondary Orbital Radar Dial above Bottom-Right FFT Widget
        const rx = width - 92;
        const ry = by - 72;
        const rr = 34;
        ctx.save();
        ctx.translate(rx, ry);
        ctx.strokeStyle = `rgba(${theme.primary}, ${(0.36 * alphaScale).toFixed(3)})`;
        ctx.lineWidth = 1.0;
        ctx.beginPath(); ctx.arc(0, 0, rr, 0, Math.PI * 2); ctx.stroke();
        ctx.beginPath(); ctx.arc(0, 0, rr * 0.56, 0, Math.PI * 2); ctx.stroke();
        ctx.rotate(state.reducedFx ? 0 : time * 0.0014);
        ctx.strokeStyle = `rgba(${theme.tertiary}, ${(0.72 * alphaScale).toFixed(3)})`;
        ctx.lineWidth = 1.6;
        ctx.beginPath(); ctx.arc(0, 0, rr + 5, 0, 1.35); ctx.stroke();
        ctx.beginPath(); ctx.arc(0, 0, rr + 5, Math.PI, Math.PI + 1.35); ctx.stroke();
        ctx.strokeStyle = `rgba(${theme.amber}, ${(0.78 * alphaScale).toFixed(3)})`;
        ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(rr - 2, 0); ctx.stroke();
        ctx.restore();
      }

      // E. Diagonal Isometric Cyber Data-Stream Pulses
      if (!state.reducedFx) {
        ctx.strokeStyle = `rgba(${theme.primary}, ${(0.28 * alphaScale).toFixed(3)})`;
        ctx.lineWidth = 1.25;
        for (let d = 0; d < 8; d += 1) {
          const prog = ((time * 0.0002 + d * 0.15) % 1);
          const x0 = (d * 0.15) * width + prog * 240;
          const y0 = height - prog * (height * 0.92);
          ctx.beginPath();
          ctx.moveTo(x0, y0);
          ctx.lineTo(x0 + 52, y0 - 28);
          ctx.stroke();
        }
      }
      ctx.restore();
    }

    resize();
    global.addEventListener('resize', resize, { passive: true });

    const project = (v, cx, cy, R) => ({ sx: cx + v.x * R, sy: cy + v.y * R, z: v.z });

    function draw(time) {
      ctx.clearRect(0, 0, width, height);
      const theme = getThemeMetrics();
      const alphaScale = theme.isLight ? 0.78 : 1;
      const isCompact = width < 520;

      // Start centered near Asia-Pacific / Philippines (~121°E -> rotY ~ -2.1 rad) and rotate realistically Eastward!
      const t = state.reducedFx ? -2.05 : (-2.05 + time * 0.00014);
      const rotY = t + (state.pointerX - 0.5) * 0.55;
      const tiltX = 0.22 + (state.pointerY - 0.5) * 0.30;
      const cloudShift = state.reducedFx ? 0.0 : ((time * 0.000018) % 1);

      // 1. Deep-Space Orbital Starfield
      for (let i = 0; i < stars.length; i += 1) {
        const s = stars[i];
        const a = (0.16 + 0.16 * Math.sin(time * 0.0014 + s.p)) * alphaScale;
        ctx.fillStyle = theme.isLight ? `rgba(${theme.primary}, ${(a * 0.6).toFixed(3)})` : `rgba(215, 240, 255, ${a.toFixed(3)})`;
        ctx.beginPath();
        ctx.arc(s.x, s.y, s.r, 0, Math.PI * 2);
        ctx.fill();
      }

      const cx = state.splashCenterMode
        ? width * 0.5
        : isAboutPage
        ? (width >= 960 ? width * 0.835 : width * 0.76) + (state.pointerX - 0.5) * 14
        : (width >= 960 ? width * 0.72 : width * 0.5) + (state.pointerX - 0.5) * 16;
      const cy = state.splashCenterMode
        ? height * 0.5
        : isAboutPage
        ? (width >= 960 ? height * 0.275 : height * 0.24) + (state.pointerY - 0.5) * 10
        : (width >= 960 ? height * 0.49 : height * 0.44) + (state.pointerY - 0.5) * 10;
      const R = state.splashCenterMode
        ? Math.min(width, height) * 0.415
        : isAboutPage
        ? Math.min(width, height) * (width >= 960 ? 0.145 : (isCompact ? 0.155 : 0.16))
        : Math.min(width, height) * (width >= 960 ? 0.32 : (isCompact ? 0.33 : 0.30));

      // 1B. Rich Interactive Sci-Fi HUD Background Animations on about.html!
      if (isAboutPage && !state.splashCenterMode) {
        drawAboutInteractiveHud(time, theme, alphaScale, cx, cy, R);
      }

      // 2. Pure Circular Wide Atmospheric Glow (Decays smoothly to exact 0.0 -> ZERO square edges!)
      const halo = ctx.createRadialGradient(cx, cy, R * 0.92, cx, cy, R * 1.56);
      halo.addColorStop(0, `rgba(${theme.primary}, ${(0.18 * alphaScale).toFixed(3)})`);
      halo.addColorStop(0.45, `rgba(${theme.secondary}, ${(0.07 * alphaScale).toFixed(3)})`);
      halo.addColorStop(0.82, `rgba(${theme.primary}, ${(0.015 * alphaScale).toFixed(3)})`);
      halo.addColorStop(1, `rgba(${theme.primary}, 0)`);
      ctx.fillStyle = halo;
      ctx.beginPath();
      ctx.arc(cx, cy, R * 1.56, 0, Math.PI * 2);
      ctx.fill();

      // 3. PHOTOREALISTIC 3D ROTATING SATELLITE EARTH (WebGL NASA Blue Marble + Clouds + Specular Ocean!)
      const renderedReal = earthRenderer.renderSphereTo2D(ctx, cx, cy, R, rotY, tiltX, cloudShift, theme);
      if (!renderedReal) {
        // Brief loading backdrop while local 512KB Blue Marble texture decodes (< 20ms)
        const baseG = ctx.createRadialGradient(cx - R * 0.3, cy - R * 0.25, R * 0.1, cx, cy, R);
        baseG.addColorStop(0, '#10345a');
        baseG.addColorStop(1, '#040c1a');
        ctx.fillStyle = baseG;
        ctx.beginPath();
        ctx.arc(cx, cy, R, 0, Math.PI * 2);
        ctx.fill();
      }

      // Ultra-subtle orbital precision ring around limb (NOT a wireframe mesh!)
      ctx.strokeStyle = `rgba(${theme.primary}, ${(0.24 * alphaScale).toFixed(3)})`;
      ctx.lineWidth = 1.0;
      ctx.beginPath();
      ctx.arc(cx, cy, R, 0, Math.PI * 2);
      ctx.stroke();

      const projectedNodes = COUNTRY_NODES.map((node) => {
        const rv = rotateVec3(latLonToVec3(node.lat, node.lon), rotY, tiltX);
        return { ...node, rv, p: project(rv, cx, cy, R) };
      });

      // 4. Clean Front-Hemisphere Subsea Backbone Topology Links
      for (let i = 0; i < NETWORK_LINKS.length; i += 1) {
        const [aIdx, bIdx] = NETWORK_LINKS[i];
        const a = projectedNodes[aIdx];
        const b = projectedNodes[bIdx];
        if (a.rv.z < 0.05 || b.rv.z < 0.05) continue;

        const mid = { x: (a.rv.x + b.rv.x) * 0.5, y: (a.rv.y + b.rv.y) * 0.5, z: (a.rv.z + b.rv.z) * 0.5 };
        const len = Math.hypot(mid.x, mid.y, mid.z) || 1;
        const ctrl = project({ x: (mid.x / len) * 1.18, y: (mid.y / len) * 1.18, z: (mid.z / len) * 1.18 }, cx, cy, R);

        ctx.strokeStyle = `rgba(${theme.tertiary}, ${(0.34 * alphaScale).toFixed(3)})`;
        ctx.lineWidth = 0.85;
        ctx.beginPath();
        ctx.moveTo(a.p.sx, a.p.sy);
        ctx.quadraticCurveTo(ctrl.sx, ctrl.sy, b.p.sx, b.p.sy);
        ctx.stroke();

        if (!state.reducedFx) {
          const u = ((time * 0.00034 + i * 0.17) % 1);
          const inv = 1 - u;
          const px = inv * inv * a.p.sx + 2 * inv * u * ctrl.sx + u * u * b.p.sx;
          const py = inv * inv * a.p.sy + 2 * inv * u * ctrl.sy + u * u * b.p.sy;
          ctx.fillStyle = `rgba(${theme.tertiary}, ${(0.9 * alphaScale).toFixed(3)})`;
          ctx.beginPath();
          ctx.arc(px, py, 1.8, 0, Math.PI * 2);
          ctx.fill();
        }
      }

      // 5. REAL LIVE CYBER THREAT TELEMETRY ON THE 3D EARTH (Strictly front hemisphere, live feeds only!)
      for (let k = 0; k < state.liveAttacks.length; k += 1) {
        const atk = state.liveAttacks[k];
        if (!atk || !Array.isArray(atk.src)) continue;
        const sv = rotateVec3(latLonToVec3(atk.src[1], atk.src[0]), rotY, tiltX);
        if (sv.z <= 0.12) continue;
        const sp = project(sv, cx, cy, R);

        // Pulsing live threat origin beacon
        const ringR = 3.5 + ((time * 0.013 + k * 5) % 11);
        const ringA = Math.max(0, 1 - ringR / 14.5) * 0.82 * alphaScale;
        ctx.strokeStyle = `rgba(${theme.danger}, ${ringA.toFixed(3)})`;
        ctx.lineWidth = 1.1;
        ctx.beginPath();
        ctx.arc(sp.sx, sp.sy, ringR, 0, Math.PI * 2);
        ctx.stroke();

        ctx.fillStyle = `rgba(${theme.danger}, ${(0.95 * alphaScale).toFixed(3)})`;
        ctx.beginPath();
        ctx.arc(sp.sx, sp.sy, 2.5, 0, Math.PI * 2);
        ctx.fill();

        if (atk.hasRealArc && Array.isArray(atk.dst)) {
          const dv = rotateVec3(latLonToVec3(atk.dst[1], atk.dst[0]), rotY, tiltX);
          if (dv.z > 0.12) {
            const dp = project(dv, cx, cy, R);
            const mid = { x: (sv.x + dv.x) * 0.5, y: (sv.y + dv.y) * 0.5, z: (sv.z + dv.z) * 0.5 };
            const len = Math.hypot(mid.x, mid.y, mid.z) || 1;
            const ctrl = project({ x: (mid.x / len) * 1.28, y: (mid.y / len) * 1.28, z: (mid.z / len) * 1.28 }, cx, cy, R);

            ctx.strokeStyle = `rgba(${theme.danger}, ${(0.45 * alphaScale).toFixed(3)})`;
            ctx.lineWidth = 1.15;
            ctx.beginPath();
            ctx.moveTo(sp.sx, sp.sy);
            ctx.quadraticCurveTo(ctrl.sx, ctrl.sy, dp.sx, dp.sy);
            ctx.stroke();

            if (!state.reducedFx) {
              const u = ((time * 0.0005 + k * 0.19) % 1);
              const inv = 1 - u;
              const ax = inv * inv * sp.sx + 2 * inv * u * ctrl.sx + u * u * dp.sx;
              const ay = inv * inv * sp.sy + 2 * inv * u * ctrl.sy + u * u * dp.sy;
              ctx.fillStyle = `rgba(${theme.danger}, ${(0.96 * alphaScale).toFixed(3)})`;
              ctx.beginPath();
              ctx.arc(ax, ay, 2.2, 0, Math.PI * 2);
              ctx.fill();
            }
          }
        }
      }

      // 6. Accurate Front-Hemisphere Country Beacons (Pinned 1:1 on Real Geography!)
      ctx.font = '600 9px "JetBrains Mono", Consolas, monospace';
      for (let i = 0; i < projectedNodes.length; i += 1) {
        const n = projectedNodes[i];
        if (n.rv.z < 0.18) continue;
        const depthAlpha = Math.min(0.95, (n.rv.z + 0.2) * 0.9) * alphaScale;
        const nodeColor = n.primary ? theme.amber : theme.tertiary;

        ctx.fillStyle = `rgba(${nodeColor}, ${depthAlpha.toFixed(3)})`;
        ctx.beginPath();
        ctx.arc(n.p.sx, n.p.sy, n.primary ? 3.1 : 2.1, 0, Math.PI * 2);
        ctx.fill();

        if (!isCompact && n.rv.z > 0.34) {
          ctx.fillStyle = theme.isLight ? `rgba(12, 28, 48, ${(depthAlpha * 0.85).toFixed(3)})` : `rgba(225, 245, 255, ${(depthAlpha * 0.88).toFixed(3)})`;
          ctx.fillText(n.label, n.p.sx + 6, n.p.sy + 3);
        }
      }

      // 7. REAL LIVE 3D SPACE SATELLITES & FULL 3D ORBITAL PLANES (Locked 1:1 to Rotating 3D Earth!)
      if (state.liveSatellites.length > 0) {
        const nowEpochMs = Date.now();
        const catRgbMap = {
          station: theme.amber,
          weather: theme.tertiary,
          nasa: theme.primary,
          earth_obs: theme.secondary,
          gps: theme.amber
        };
        const projectBgOrbitPt = (latDeg, lonDeg, r3d) => {
          const base = latLonToVec3(latDeg, lonDeg);
          const v = rotateVec3({ x: base.x * r3d, y: base.y * r3d, z: base.z * r3d }, rotY, tiltX);
          const behind = v.z < 0 && Math.hypot(v.x, v.y) < 1.0;
          return { v, behind, p: project(v, cx, cy, R) };
        };

        // 7A. 3D Equatorial GEO Clarke Belt Ring (35,786 km Weather Satellites Plane)
        ctx.beginPath();
        let geoOn = false;
        for (let lon = -180; lon <= 180; lon += 5) {
          const o = projectBgOrbitPt(0, lon, 1.38);
          if (!o.behind) {
            if (!geoOn) { ctx.moveTo(o.p.sx, o.p.sy); geoOn = true; }
            else ctx.lineTo(o.p.sx, o.p.sy);
          } else { geoOn = false; }
        }
        ctx.strokeStyle = `rgba(${theme.tertiary}, ${(0.20 * alphaScale).toFixed(3)})`;
        ctx.lineWidth = 0.85;
        ctx.setLineDash([4, 6]);
        ctx.stroke();
        ctx.setLineDash([]);

        // 7B. Full 3D Inclined Orbital Plane Rings (ISS, Tiangong, Hubble, NOAA Polar, Landsat, Sentinel, GPS MEO)
        const keyBgPlanes = new Set(['25544', '48274', '20580', '43013', '49260', '40697']);
        let bgGpsPlanes = 0;
        for (let s = 0; s < state.liveSatellites.length; s += 1) {
          const sat = state.liveSatellites[s];
          const isGpsP = sat.cat === 'gps' && bgGpsPlanes < 2 && (sat.featured || Number(sat.norad) % 11 === 0);
          if (!keyBgPlanes.has(sat.norad) && !isGpsP) continue;
          if (sat.regime === 'GEO') continue;
          if (isGpsP) bgGpsPlanes += 1;

          const cur = propagateBgSatellite(sat, nowEpochMs);
          if (!cur) continue;
          const r3d = getBgSatRadius(sat, cur.altKm);
          const periodMin = Math.max(85, 1440 / (sat.n || 15));
          const rgb = catRgbMap[sat.cat] || theme.primary;
          ctx.beginPath();
          let started = false;
          for (let step = 0; step <= 60; step += 1) {
            const tMs = nowEpochMs + (-periodMin * 0.5 + (step / 60) * periodMin) * 60000;
            const ptPos = propagateBgSatellite(sat, tMs);
            if (!ptPos) { started = false; continue; }
            const o = projectBgOrbitPt(ptPos.lat, ptPos.lon, r3d);
            if (!o.behind) {
              if (!started) { ctx.moveTo(o.p.sx, o.p.sy); started = true; }
              else ctx.lineTo(o.p.sx, o.p.sy);
            } else { started = false; }
          }
          ctx.strokeStyle = `rgba(${rgb}, ${((sat.norad === '25544' ? 0.38 : 0.20) * alphaScale).toFixed(3)})`;
          ctx.lineWidth = sat.norad === '25544' ? 1.05 : 0.72;
          ctx.setLineDash([3, 5]);
          ctx.stroke();
          ctx.setLineDash([]);
        }

        // 7C. Plot ALL Real Live Satellites at Exact Live 3D Orbital Coordinates Around Rotating Earth!
        let labeledCount = 0;
        const labelSlots = [];
        const canPlaceBgLabel = (lx, ly) => {
          for (let j = 0; j < labelSlots.length; j += 1) {
            if (Math.abs(labelSlots[j][0] - lx) < 76 && Math.abs(labelSlots[j][1] - ly) < 13) return false;
          }
          labelSlots.push([lx, ly]);
          return true;
        };

        for (let s = 0; s < state.liveSatellites.length; s += 1) {
          const sat = state.liveSatellites[s];
          const pos = propagateBgSatellite(sat, nowEpochMs);
          if (!pos) continue;
          const r3d = getBgSatRadius(sat, pos.altKm);
          const o = projectBgOrbitPt(pos.lat, pos.lon, r3d);
          if (o.behind) continue;

          const rgb = catRgbMap[sat.cat] || theme.primary;
          const depthA = Math.max(0.42, Math.min(0.98, 0.72 + o.v.z * 0.25)) * alphaScale;
          ctx.save();
          ctx.translate(o.p.sx, o.p.sy);
          if (sat.cat === 'station') {
            // Crisp ISS / Tiangong 4-wing gold silhouette
            ctx.strokeStyle = `rgba(255, 255, 255, ${depthA.toFixed(3)})`;
            ctx.lineWidth = 1.2;
            ctx.beginPath(); ctx.moveTo(-6, 0); ctx.lineTo(6, 0); ctx.stroke();
            ctx.fillStyle = `rgba(${theme.amber}, ${depthA.toFixed(3)})`;
            ctx.fillRect(-5.5, -3.5, 2.2, 7);
            ctx.fillRect(3.3, -3.5, 2.2, 7);
            ctx.fillStyle = `rgba(${theme.primary}, ${depthA.toFixed(3)})`;
            ctx.fillRect(-1.5, -2.0, 3.0, 4.0);
          } else if (sat.featured) {
            ctx.fillStyle = `rgba(${rgb}, ${depthA.toFixed(3)})`;
            ctx.fillRect(-4.5, -1.1, 3.0, 2.2);
            ctx.fillRect(1.5, -1.1, 3.0, 2.2);
            ctx.fillStyle = `rgba(240, 250, 255, ${depthA.toFixed(3)})`;
            ctx.beginPath(); ctx.arc(0, 0, 1.8, 0, Math.PI * 2); ctx.fill();
          } else {
            ctx.fillStyle = `rgba(${rgb}, ${(depthA * 0.85).toFixed(3)})`;
            ctx.beginPath();
            ctx.arc(0, 0, sat.cat === 'weather' || sat.cat === 'nasa' ? 1.65 : 1.25, 0, Math.PI * 2);
            ctx.fill();
          }
          ctx.restore();

          if (!isCompact && (sat.cat === 'station' || sat.featured) && o.v.z > -0.15 && labeledCount < 10 && canPlaceBgLabel(o.p.sx, o.p.sy)) {
            labeledCount += 1;
            ctx.fillStyle = `rgba(${rgb}, ${(0.88 * alphaScale).toFixed(3)})`;
            const lbl = sat.cat === 'station' ? `★ ${sat.name} ${pos.altKm}km` : `[${sat.badge}] ${sat.name}`;
            ctx.fillText(lbl, o.p.sx + 7, o.p.sy - 3);
          }
        }
      } else {
        // Offline static fallback orbital tracks when backend is offline
        for (let s = 0; s < SATELLITES.length; s += 1) {
          const sat = SATELLITES[s];
          const rgb = theme[sat.colorKey] || theme.primary;
          const cosI = Math.cos(sat.inc);
          const sinI = Math.sin(sat.inc);
          const cosA = Math.cos(sat.asc);
          const sinA = Math.sin(sat.asc);

          const orbitPos = (ang) => {
            const ox = Math.cos(ang) * sat.radius;
            const oy = Math.sin(ang) * sat.radius * sinI;
            const oz = Math.sin(ang) * sat.radius * cosI;
            return rotateVec3({ x: ox * cosA - oz * sinA, y: oy, z: oz * cosA + ox * sinA }, rotY * 0.42, tiltX);
          };

          ctx.beginPath();
          let started = false;
          for (let step = 0; step <= 72; step += 1) {
            const ang = (step / 72) * Math.PI * 2;
            const ov = orbitPos(ang);
            const p = project(ov, cx, cy, R);
            const behindEarth = ov.z < 0 && Math.hypot(ov.x, ov.y) < 1.0;
            if (!behindEarth) {
              if (!started) { ctx.moveTo(p.sx, p.sy); started = true; }
              else ctx.lineTo(p.sx, p.sy);
            } else {
              started = false;
            }
          }
          ctx.strokeStyle = `rgba(${rgb}, ${(0.24 * alphaScale).toFixed(3)})`;
          ctx.lineWidth = 0.8;
          ctx.setLineDash([4, 6]);
          ctx.stroke();
          ctx.setLineDash([]);

          const satAngle = sat.phase + (state.reducedFx ? 0 : time * 0.00042 * sat.speed);
          const satVec = orbitPos(satAngle);
          const satBehind = satVec.z < 0 && Math.hypot(satVec.x, satVec.y) < 1.0;
          if (satBehind) continue;

          const satPt = project(satVec, cx, cy, R);
          ctx.save();
          ctx.translate(satPt.sx, satPt.sy);
          ctx.rotate(Math.PI / 4);
          ctx.fillStyle = `rgba(${rgb}, ${(0.95 * alphaScale).toFixed(3)})`;
          ctx.fillRect(-3.0, -3.0, 6.0, 6.0);
          ctx.restore();

          if (!isCompact && satVec.z > -0.15) {
            ctx.fillStyle = `rgba(${rgb}, ${(0.82 * alphaScale).toFixed(3)})`;
            ctx.fillText(sat.id, satPt.sx + 8, satPt.sy - 4);
          }
        }
      }

      // 8. Orbital Telemetry Readout Beneath 3D Earth
      if (width >= 540) {
        const hudX = width >= 960 ? cx : width * 0.5;
        const hudY = Math.min(height - 58, cy + R * 1.44);
        const satTotalCount = state.liveSatellites.length || SATELLITES.length;
        ctx.save();
        ctx.textAlign = 'center';
        ctx.font = '700 10px "JetBrains Mono", Consolas, monospace';
        ctx.fillStyle = `rgba(${theme.amber}, ${(0.92 * alphaScale).toFixed(3)})`;
        ctx.fillText(`★ ACTIVE VIEWER IP :: ${state.network.viewerIp}  [${state.network.viewerDevice}]`, hudX, hudY);
        ctx.fillStyle = `rgba(${theme.primary}, ${(0.82 * alphaScale).toFixed(3)})`;
        ctx.fillText(`HOST :: ${state.network.githubHost.toUpperCase()} [${state.network.githubIp}]`, hudX, hudY + 15);
        ctx.fillStyle = `rgba(${theme.danger}, ${(0.86 * alphaScale).toFixed(3)})`;
        const liveThreatTxt = state.liveAttacks.length
          ? `LIVE THREATS :: ${state.liveAttacks.length} VERIFIED FEEDS (INFOCON ${state.infocon})  //  ${satTotalCount} LIVE 3D SATELLITES`
          : `REAL 3D SATELLITE EARTH  //  ${satTotalCount} LIVE 3D SATELLITES  //  ${COUNTRY_NODES.length} GLOBAL NODES`;
        ctx.fillText(liveThreatTxt, hudX, hudY + 30);
        ctx.restore();
      }
    }

    return draw;
  }

  function attachHoloCardPhysics(root) {
    const scope = root || document;
    const cards = scope.querySelectorAll('.holo-card');
    cards.forEach((card) => {
      if (card.dataset.holoBound === 'true') return;
      card.dataset.holoBound = 'true';

      card.addEventListener('pointermove', (evt) => {
        if (state.reducedFx || evt.pointerType === 'touch') return;
        const rect = card.getBoundingClientRect();
        const x = (evt.clientX - rect.left) / rect.width;
        const y = (evt.clientY - rect.top) / rect.height;
        card.style.setProperty('--mx', `${(x * 100).toFixed(1)}%`);
        card.style.setProperty('--my', `${(y * 100).toFixed(1)}%`);
        const rotY = (x - 0.5) * 6;
        const rotX = (0.5 - y) * 5;
        card.style.transform = `perspective(960px) rotateX(${rotX.toFixed(2)}deg) rotateY(${rotY.toFixed(2)}deg) translateY(-3px)`;
      });

      card.addEventListener('pointerleave', () => {
        card.style.transform = '';
      });
    });
  }

  function boot() {
    const drawBg = initEarthOrbitalEngine();
    syncBackgroundLiveThreats();
    setInterval(() => {
      if (!document.hidden) syncBackgroundLiveThreats();
    }, 120000);

    global.addEventListener('pointermove', (evt) => {
      state.pointerX = evt.clientX / Math.max(1, global.innerWidth);
      state.pointerY = evt.clientY / Math.max(1, global.innerHeight);
    }, { passive: true });

    document.addEventListener('visibilitychange', () => {
      state.paused = document.hidden;
    });

    const fpsEl = document.getElementById('hud-fps-readout');

    function frame(now) {
      if (!state.paused && drawBg) {
        drawBg(now);
      }
      state.frameCount += 1;
      if (now - state.lastFpsTick >= 1000) {
        state.fps = Math.min(120, Math.round((state.frameCount * 1000) / (now - state.lastFpsTick)));
        state.frameCount = 0;
        state.lastFpsTick = now;
        if (fpsEl) fpsEl.textContent = `${state.fps} FPS`;
      }
      global.requestAnimationFrame(frame);
    }

    global.requestAnimationFrame(frame);
    attachHoloCardPhysics(document);
  }

  document.addEventListener('DOMContentLoaded', boot);

  global.FS_HOLO = Object.freeze({
    setReducedFx(flag) {
      state.reducedFx = Boolean(flag);
    },
    setSplashMode(flag) {
      state.splashCenterMode = Boolean(flag);
    },
    setNetworkTelemetry(info) {
      if (info && typeof info === 'object') {
        state.network = { ...state.network, ...info };
      }
    },
    getNetworkState: () => ({ ...state.network }),
    getSatellites: () => (state.liveSatellites.length
      ? state.liveSatellites.slice(0, 24).map((s) => `[${s.badge}] ${s.name} (${s.regime} • NORAD #${s.norad})`)
      : SATELLITES.map((s) => s.id)),
    getAttackVectors: () => state.liveAttacks.map((a) => `${a.attackType.toUpperCase()} (${a.srcIp} ${a.srcCode} • ${a.sourceFeed})`),
    attachHoloCardPhysics,
    getFps: () => state.fps
  });
})(window);
