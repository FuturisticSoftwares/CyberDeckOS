import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    property string activeScene: wallpaper.configuration.Scene || "gauge-rotator"
    property string primaryHex: wallpaper.configuration.PrimaryColor || "#38ecff"
    property string secondaryHex: wallpaper.configuration.SecondaryColor || "#6aff9c"
    property string bgHex: wallpaper.configuration.BackgroundColor || "#020712"
    property real animSpeed: wallpaper.configuration.Speed > 0 ? wallpaper.configuration.Speed : 1.0
    property bool autoCycle: Boolean(wallpaper.configuration.AutoCycle)

    property var scenesList: [
        "gauge-rotator", "orbital-earth", "matrix-rain", "neon-horizon", "neural-mesh",
        "hex-reactor", "warp-hyperdrive", "cyber-warfare", "plasma-waves", "circuit-pulses"
    ]
    property int cycleIdx: 0
    property real tickVal: 0.0
    property var particles: []
    property var drops: []
    property var stars: []
    property var pulses: []

    readonly property var matrixWords: [
        "Futuristic Softwares", "Team White Hat Dev", "White Hat Dev", "PinoyUnknown", "127.0.0.1"
    ]

    function hexToRgba(hex, alpha) {
        var h = String(hex || "#38ecff").replace("#", "");
        if (h.length === 3) h = h[0]+h[0]+h[1]+h[1]+h[2]+h[2];
        var n = parseInt(h, 16);
        if (isNaN(n)) return "rgba(56,236,255," + alpha + ")";
        var r = (n >> 16) & 255;
        var g = (n >> 8) & 255;
        var b = n & 255;
        return "rgba(" + r + "," + g + "," + b + "," + alpha + ")";
    }

    function initSeeds(w, h) {
        var pts = [];
        for (var i = 0; i < 48; i++) {
            pts.push({
                x: Math.random() * w, y: Math.random() * h,
                vx: (Math.random() - 0.5) * 1.1, vy: (Math.random() - 0.5) * 1.1,
                r: 1.5 + Math.random() * 2.2
            });
        }
        particles = pts;

        var dr = [];
        var cols = Math.max(24, Math.min(72, Math.floor(w / 24)));
        for (var c = 0; c < cols; c++) {
            dr.push({
                x: c * (w / cols) + 6,
                y: Math.random() * h,
                spd: 3.5 + Math.random() * 6.5,
                word: (c % 5 === 0) ? matrixWords[c % matrixWords.length] : ""
            });
        }
        drops = dr;

        var st = [];
        for (var s = 0; s < 140; s++) {
            st.push({
                x: (Math.random() - 0.5) * 2.0,
                y: (Math.random() - 0.5) * 2.0,
                z: Math.random()
            });
        }
        stars = st;

        var pl = [];
        for (var p = 0; p < 16; p++) {
            pl.push({
                x1: Math.random() * w, y1: h * (0.2 + Math.random() * 0.6),
                x2: Math.random() * w, y2: h * (0.2 + Math.random() * 0.6),
                prog: Math.random(), spd: 0.008 + Math.random() * 0.014
            });
        }
        pulses = pl;
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgHex
    }

    Canvas {
        id: holoCanvas
        anchors.fill: parent
        renderStrategy: Canvas.Cooperative

        onWidthChanged: if (width > 64 && height > 64) root.initSeeds(width, height)
        onHeightChanged: if (width > 64 && height > 64) root.initSeeds(width, height)

        onPaint: {
            var ctx = getContext("2d");
            var w = width;
            var h = height;
            if (w < 64 || h < 64) return;
            if (root.particles.length === 0) root.initSeeds(w, h);

            var t = root.tickVal;
            var c1 = root.primaryHex;
            var c2 = root.secondaryHex;
            var sc = root.autoCycle ? root.scenesList[root.cycleIdx % root.scenesList.length] : root.activeScene;

            // Background clear with subtle radial glow
            var bgGrad = ctx.createRadialGradient(w * 0.5, h * 0.45, 30, w * 0.5, h * 0.5, Math.max(w, h) * 0.72);
            bgGrad.addColorStop(0, root.hexToRgba(c1, 0.14));
            bgGrad.addColorStop(0.45, root.bgHex);
            bgGrad.addColorStop(1, "#010308");
            ctx.fillStyle = bgGrad;
            ctx.fillRect(0, 0, w, h);

            var cx = w * 0.5;
            var cy = h * 0.5;

            if (sc === "gauge-rotator") {
                // SIGNATURE CYBERDECKOS COUNTER-ROTATING CIRCULAR GAUGE RING (Cyan-Left -> Emerald-Right Dual-Tone Halo!)
                var R = Math.min(w, h) * 0.34;
                // Subtle cosmic dust starfield matching signature sleep wallpaper
                for (var gsi = 0; gsi < root.stars.length; gsi++) {
                    var gst = root.stars[gsi];
                    var gsx = (gst.x * 0.5 + 0.5) * w;
                    var gsy = (gst.y * 0.5 + 0.5) * h;
                    var tw = 0.20 + 0.25 * Math.sin(t * 1.4 + gsi);
                    ctx.fillStyle = root.hexToRgba(gsi % 2 === 0 ? c1 : c2, tw);
                    ctx.fillRect(gsx, gsy, 1.5, 1.5);
                }

                // Dual-tone left/right ambient glow gradient (Cyan left -> Emerald right)
                var ringGrad = ctx.createLinearGradient(cx - R * 1.2, cy, cx + R * 1.2, cy);
                ringGrad.addColorStop(0.0, c1);
                ringGrad.addColorStop(0.5, root.hexToRgba(c1, 0.85));
                ringGrad.addColorStop(1.0, c2);

                // Soft glowing aura halo behind the gauge assembly
                var halo = ctx.createRadialGradient(cx, cy, R * 0.55, cx, cy, R * 1.25);
                halo.addColorStop(0.0, root.hexToRgba(c1, 0.0));
                halo.addColorStop(0.62, root.hexToRgba(c1, 0.18));
                halo.addColorStop(0.76, root.hexToRgba(c2, 0.14));
                halo.addColorStop(1.0, "rgba(0,0,0,0)");
                ctx.fillStyle = halo;
                ctx.beginPath();
                ctx.arc(cx, cy, R * 1.25, 0, Math.PI * 2);
                ctx.fill();

                var sp = root.animSpeed;

                // RING 1 (OUTERMOST): Cardinal Crosshairs + Slow CW Double-Bevel Segmented Arcs
                ctx.save();
                ctx.translate(cx, cy);
                // Fixed cardinal reticle needles (N, S, E, W)
                ctx.strokeStyle = ringGrad;
                ctx.lineWidth = 1.6;
                var cardAngles = [0, Math.PI * 0.5, Math.PI, Math.PI * 1.5];
                for (var ca = 0; ca < 4; ca++) {
                    var angC = cardAngles[ca];
                    ctx.beginPath();
                    ctx.moveTo(Math.cos(angC) * (R * 1.01), Math.sin(angC) * (R * 1.01));
                    ctx.lineTo(Math.cos(angC) * (R * 1.15), Math.sin(angC) * (R * 1.15));
                    ctx.stroke();
                }
                // Counter-rotating Ring 1A (CW)
                ctx.rotate(t * 0.22 * sp);
                ctx.strokeStyle = ringGrad;
                ctx.lineWidth = 2.0;
                for (var b1 = 0; b1 < 4; b1++) {
                    var ba1 = b1 * Math.PI * 0.5 + 0.14;
                    ctx.beginPath();
                    ctx.arc(0, 0, R * 1.06, ba1, ba1 + Math.PI * 0.34);
                    ctx.stroke();
                }
                ctx.setLineDash([4, 7]);
                ctx.lineWidth = 1.1;
                ctx.strokeStyle = root.hexToRgba(c1, 0.45);
                ctx.beginPath();
                ctx.arc(0, 0, R * 1.11, 0, Math.PI * 2);
                ctx.stroke();
                ctx.setLineDash([]);
                ctx.restore();

                // RING 2 (CCW): 72 Precision Outer Vernier Caliper Degree Ticks
                ctx.save();
                ctx.translate(cx, cy);
                ctx.rotate(-t * 0.38 * sp);
                for (var tk = 0; tk < 72; tk++) {
                    var ta = (tk / 72.0) * Math.PI * 2;
                    var major = (tk % 6 === 0);
                    var rIn = R * (major ? 0.93 : 0.96);
                    var rOut = R * 1.01;
                    ctx.strokeStyle = major ? c2 : root.hexToRgba(c1, 0.65);
                    ctx.lineWidth = major ? 2.0 : 1.0;
                    ctx.beginPath();
                    ctx.moveTo(Math.cos(ta) * rIn, Math.sin(ta) * rIn);
                    ctx.lineTo(Math.cos(ta) * rOut, Math.sin(ta) * rOut);
                    ctx.stroke();
                }
                ctx.restore();

                // RING 3 (CW): Signature Heavy Split Energy Ring + Twin Luminous Glow Arcs
                ctx.save();
                ctx.translate(cx, cy);
                ctx.rotate(t * 0.46 * sp);
                ctx.strokeStyle = root.hexToRgba(c1, 0.22);
                ctx.lineWidth = 10.0;
                ctx.beginPath();
                ctx.arc(0, 0, R * 0.88, 0, Math.PI * 2);
                ctx.stroke();
                ctx.strokeStyle = ringGrad;
                ctx.lineWidth = 4.2;
                ctx.beginPath();
                ctx.arc(0, 0, R * 0.88, 0.12, Math.PI - 0.12);
                ctx.stroke();
                ctx.beginPath();
                ctx.arc(0, 0, R * 0.88, Math.PI + 0.12, Math.PI * 2 - 0.12);
                ctx.stroke();
                ctx.restore();

                // RING 4 (CCW): 24 Segmented Circular Gauge Meter Blocks (Pulsing Live Telemetry Pattern!)
                ctx.save();
                ctx.translate(cx, cy);
                ctx.rotate(-t * 0.62 * sp);
                var segCount = 24;
                var segSpan = (Math.PI * 2) / segCount;
                for (var sg = 0; sg < segCount; sg++) {
                    var a0 = sg * segSpan + 0.04;
                    var a1 = (sg + 1) * segSpan - 0.04;
                    var pulseV = 0.4 + 0.6 * Math.abs(Math.sin(t * 1.8 + sg * 0.45));
                    ctx.strokeStyle = root.hexToRgba(sg % 2 === 0 ? c1 : c2, 0.25 + pulseV * 0.68);
                    ctx.lineWidth = 5.5;
                    ctx.beginPath();
                    ctx.arc(0, 0, R * 0.79, a0, a1);
                    ctx.stroke();
                }
                ctx.restore();

                // RING 5 (CW): Circular Precision Live Seconds & Telemetry Gauge Track
                ctx.save();
                ctx.translate(cx, cy);
                var nowD = new Date();
                var secFrac = (nowD.getSeconds() + nowD.getMilliseconds() / 1000.0) / 60.0;
                ctx.strokeStyle = root.hexToRgba(c1, 0.22);
                ctx.lineWidth = 2.6;
                ctx.beginPath();
                ctx.arc(0, 0, R * 0.71, 0, Math.PI * 2);
                ctx.stroke();
                ctx.strokeStyle = c2;
                ctx.lineWidth = 3.2;
                ctx.beginPath();
                ctx.arc(0, 0, R * 0.71, -Math.PI * 0.5, -Math.PI * 0.5 + secFrac * Math.PI * 2);
                ctx.stroke();
                // Glowing tip bead on Seconds Gauge
                var tipA = -Math.PI * 0.5 + secFrac * Math.PI * 2;
                ctx.fillStyle = "#ffffff";
                ctx.beginPath();
                ctx.arc(Math.cos(tipA) * R * 0.71, Math.sin(tipA) * R * 0.71, 3.6, 0, Math.PI * 2);
                ctx.fill();
                ctx.restore();

                // RING 6 (CCW Fast): 120 Ultra-Fine Watchmaker Gauge Micro-Ticks
                ctx.save();
                ctx.translate(cx, cy);
                ctx.rotate(-t * 0.85 * sp);
                for (var mt = 0; mt < 120; mt++) {
                    var ma = (mt / 120.0) * Math.PI * 2;
                    var isM = (mt % 10 === 0);
                    ctx.strokeStyle = root.hexToRgba(isM ? c2 : c1, isM ? 0.85 : 0.34);
                    ctx.lineWidth = isM ? 1.6 : 0.8;
                    ctx.beginPath();
                    ctx.moveTo(Math.cos(ma) * R * (isM ? 0.61 : 0.635), Math.sin(ma) * R * (isM ? 0.61 : 0.635));
                    ctx.lineTo(Math.cos(ma) * R * 0.67, Math.sin(ma) * R * 0.67);
                    ctx.stroke();
                }
                ctx.restore();

                // RING 7 (CW): Geometric HUD Chevron & Bead Pattern Ring
                ctx.save();
                ctx.translate(cx, cy);
                ctx.rotate(t * 0.54 * sp);
                ctx.strokeStyle = ringGrad;
                ctx.lineWidth = 2.0;
                for (var chv = 0; chv < 6; chv++) {
                    var ca0 = chv * (Math.PI / 3) + 0.1;
                    ctx.beginPath();
                    ctx.arc(0, 0, R * 0.55, ca0, ca0 + 0.58);
                    ctx.stroke();
                    ctx.fillStyle = chv % 2 === 0 ? c1 : c2;
                    ctx.beginPath();
                    ctx.arc(Math.cos(ca0 - 0.06) * R * 0.55, Math.sin(ca0 - 0.06) * R * 0.55, 2.5, 0, Math.PI * 2);
                    ctx.fill();
                }
                ctx.restore();

                // RING 8 (CCW) + INNER CORE RETICLE (CW): Framing Center Core
                ctx.save();
                ctx.translate(cx, cy);
                ctx.rotate(-t * 0.42 * sp);
                ctx.strokeStyle = root.hexToRgba(c1, 0.72);
                ctx.lineWidth = 1.6;
                ctx.setLineDash([12, 8, 3, 8]);
                ctx.beginPath();
                ctx.arc(0, 0, R * 0.47, 0, Math.PI * 2);
                ctx.stroke();
                ctx.setLineDash([]);
                // Dual-opposed faint optical scanner glints
                ctx.fillStyle = root.hexToRgba(c2, 0.08);
                ctx.beginPath();
                ctx.moveTo(0, 0);
                ctx.arc(0, 0, R * 0.87, 0, 0.34);
                ctx.closePath();
                ctx.fill();
                ctx.fillStyle = root.hexToRgba(c1, 0.08);
                ctx.beginPath();
                ctx.moveTo(0, 0);
                ctx.arc(0, 0, R * 0.87, Math.PI, Math.PI + 0.34);
                ctx.closePath();
                ctx.fill();
                ctx.restore();
            } else if (sc === "matrix-rain") {
                ctx.font = "bold 13px monospace";
                var chars = "0123456789ABCDEF◈◎⬡";
                for (var i = 0; i < root.drops.length; i++) {
                    var d = root.drops[i];
                    d.y += d.spd * root.animSpeed;
                    if (d.y > h + 260) d.y = -40;
                    if (d.word) {
                        for (var wi = 0; wi < d.word.length; wi++) {
                            var wy = d.y - wi * 15;
                            if (wy < -15 || wy > h + 15) continue;
                            ctx.fillStyle = wi === 0 ? "#ffffff" : "rgba(255,255,255," + Math.max(0.25, 0.92 - wi * 0.04) + ")";
                            ctx.fillText(d.word[d.word.length - 1 - wi], d.x, wy);
                        }
                    } else {
                        for (var k = 0; k < 10; k++) {
                            var cy2 = d.y - k * 15;
                            if (cy2 < -15 || cy2 > h + 15) continue;
                            ctx.fillStyle = k === 0 ? "#ffffff" : root.hexToRgba(i % 2 === 0 ? c1 : c2, (1.0 - k / 10.0) * 0.78);
                            ctx.fillText(chars[(Math.floor(t * 20) + i * 7 + k * 3) % chars.length], d.x, cy2);
                        }
                    }
                }
            } else if (sc === "neon-horizon") {
                var hy = h * 0.56;
                var sunR = Math.min(w, h) * 0.19;
                var sunGrad = ctx.createLinearGradient(cx, hy - sunR, cx, hy + 20);
                sunGrad.addColorStop(0, c2);
                sunGrad.addColorStop(0.55, c1);
                sunGrad.addColorStop(1, root.hexToRgba(c1, 0.05));
                ctx.fillStyle = sunGrad;
                ctx.beginPath();
                ctx.arc(cx, hy - sunR * 0.25, sunR, Math.PI, 0);
                ctx.fill();

                ctx.strokeStyle = root.hexToRgba(c1, 0.28);
                ctx.lineWidth = 1.2;
                for (var g = -18; g <= 18; g++) {
                    ctx.beginPath();
                    ctx.moveTo(cx + g * 28, hy);
                    ctx.lineTo(cx + g * 195, h + 20);
                    ctx.stroke();
                }
                var shift = (t * 48 * root.animSpeed) % 44;
                for (var row = 0; row < 14; row++) {
                    var pr = (row * 44 + shift) / (14 * 44);
                    var ry = hy + Math.pow(pr, 1.95) * (h - hy + 30);
                    ctx.strokeStyle = root.hexToRgba(row % 3 === 0 ? c2 : c1, 0.1 + pr * 0.45);
                    ctx.beginPath();
                    ctx.moveTo(0, ry);
                    ctx.lineTo(w, ry);
                    ctx.stroke();
                }
                ctx.strokeStyle = c2;
                ctx.lineWidth = 2.2;
                ctx.beginPath();
                ctx.moveTo(0, hy);
                ctx.lineTo(w, hy);
                ctx.stroke();
            } else if (sc === "neural-mesh") {
                for (var ni = 0; ni < root.particles.length; ni++) {
                    var n = root.particles[ni];
                    n.x = (n.x + n.vx * root.animSpeed + w) % w;
                    n.y = (n.y + n.vy * root.animSpeed + h) % h;
                    ctx.fillStyle = ni % 3 === 0 ? c2 : c1;
                    ctx.beginPath();
                    ctx.arc(n.x, n.y, n.r + 0.8, 0, Math.PI * 2);
                    ctx.fill();
                    for (var nj = ni + 1; nj < root.particles.length; nj++) {
                        var m = root.particles[nj];
                        var dx = n.x - m.x;
                        var dy = n.y - m.y;
                        var dist = Math.sqrt(dx * dx + dy * dy);
                        if (dist < 175) {
                            ctx.strokeStyle = root.hexToRgba(ni % 4 === 0 ? c2 : c1, (1 - dist / 175) * 0.42);
                            ctx.lineWidth = 1.1;
                            ctx.beginPath();
                            ctx.moveTo(n.x, n.y);
                            ctx.lineTo(m.x, m.y);
                            ctx.stroke();
                        }
                    }
                }
            } else if (sc === "hex-reactor") {
                var hexR = 38;
                var dxH = hexR * 1.5;
                var dyH = hexR * Math.sqrt(3);
                ctx.lineWidth = 1;
                for (var hx = 0; hx < w + hexR; hx += dxH) {
                    var colIdx = Math.round(hx / dxH);
                    for (var hy2 = (colIdx % 2) * (dyH * 0.5); hy2 < h + hexR; hy2 += dyH) {
                        var distC = Math.sqrt((hx - cx)*(hx - cx) + (hy2 - cy)*(hy2 - cy));
                        var wave = 0.5 + 0.5 * Math.sin(distC * 0.02 - t * 2.4 * root.animSpeed);
                        ctx.strokeStyle = root.hexToRgba(wave > 0.7 ? c2 : c1, 0.06 + wave * 0.22);
                        ctx.beginPath();
                        for (var side = 0; side < 6; side++) {
                            var a = side * Math.PI / 3;
                            var px = hx + hexR * 0.88 * Math.cos(a);
                            var py = hy2 + hexR * 0.88 * Math.sin(a);
                            if (side === 0) ctx.moveTo(px, py); else ctx.lineTo(px, py);
                        }
                        ctx.closePath();
                        ctx.stroke();
                    }
                }
                for (var ring = 0; ring < 4; ring++) {
                    var rr = 90 + ring * 58;
                    ctx.strokeStyle = root.hexToRgba(ring % 2 === 0 ? c1 : c2, 0.65 - ring * 0.1);
                    ctx.lineWidth = 2.4 - ring * 0.35;
                    var a0 = t * (ring % 2 === 0 ? 0.9 : -0.7) * root.animSpeed + ring;
                    ctx.beginPath();
                    ctx.arc(cx, cy, rr, a0, a0 + Math.PI * 1.25);
                    ctx.stroke();
                }
            } else if (sc === "warp-hyperdrive") {
                for (var si = 0; si < root.stars.length; si++) {
                    var st = root.stars[si];
                    st.z -= 0.012 * root.animSpeed;
                    if (st.z <= 0.02) {
                        st.x = (Math.random() - 0.5) * 2.0;
                        st.y = (Math.random() - 0.5) * 2.0;
                        st.z = 1.0;
                    }
                    var sx = cx + (st.x / st.z) * (w * 0.45);
                    var sy = cy + (st.y / st.z) * (h * 0.45);
                    var px2 = cx + (st.x / (st.z + 0.04)) * (w * 0.45);
                    var py2 = cy + (st.y / (st.z + 0.04)) * (h * 0.45);
                    var br = Math.min(1.0, (1.0 - st.z) * 1.2);
                    ctx.strokeStyle = si % 4 === 0 ? root.hexToRgba(c2, br) : root.hexToRgba(c1, br);
                    ctx.lineWidth = 0.8 + br * 2.0;
                    ctx.beginPath();
                    ctx.moveTo(px2, py2);
                    ctx.lineTo(sx, sy);
                    ctx.stroke();
                }
            } else if (sc === "cyber-warfare") {
                // Tactical grid + curved glowing live cyber-defense arcs
                ctx.strokeStyle = root.hexToRgba(c1, 0.09);
                ctx.lineWidth = 1;
                for (var gx = 0; gx < w; gx += 64) { ctx.beginPath(); ctx.moveTo(gx, 0); ctx.lineTo(gx, h); ctx.stroke(); }
                for (var gy = 0; gy < h; gy += 64) { ctx.beginPath(); ctx.moveTo(0, gy); ctx.lineTo(w, gy); ctx.stroke(); }
                for (var pi = 0; pi < root.pulses.length; pi++) {
                    var p = root.pulses[pi];
                    p.prog += p.spd * root.animSpeed;
                    if (p.prog > 1.25) {
                        p.prog = 0;
                        p.x1 = Math.random() * w; p.y1 = h * (0.15 + Math.random() * 0.7);
                        p.x2 = Math.random() * w; p.y2 = h * (0.15 + Math.random() * 0.7);
                    }
                    var mx = (p.x1 + p.x2) * 0.5;
                    var my = Math.min(p.y1, p.y2) - 110;
                    ctx.strokeStyle = root.hexToRgba(pi % 3 === 0 ? "#ff2a5f" : (pi % 2 === 0 ? c1 : c2), 0.35);
                    ctx.lineWidth = 1.4;
                    ctx.beginPath();
                    ctx.moveTo(p.x1, p.y1);
                    ctx.quadraticCurveTo(mx, my, p.x2, p.y2);
                    ctx.stroke();
                    var u = Math.min(1.0, p.prog);
                    var bx = (1-u)*(1-u)*p.x1 + 2*(1-u)*u*mx + u*u*p.x2;
                    var by = (1-u)*(1-u)*p.y1 + 2*(1-u)*u*my + u*u*p.y2;
                    ctx.fillStyle = pi % 3 === 0 ? "#ff2a5f" : c2;
                    ctx.beginPath();
                    ctx.arc(bx, by, 3.6, 0, Math.PI * 2);
                    ctx.fill();
                }
            } else if (sc === "plasma-waves") {
                for (var wv = 0; wv < 6; wv++) {
                    ctx.strokeStyle = root.hexToRgba(wv % 2 === 0 ? c1 : c2, 0.25 + wv * 0.1);
                    ctx.lineWidth = 1.8;
                    ctx.beginPath();
                    for (var x = 0; x <= w; x += 14) {
                        var y = cy + Math.sin(x * 0.008 + t * (1.2 + wv * 0.22) * root.animSpeed + wv) * (42 + wv * 18)
                                   + Math.cos(x * 0.015 - t * 0.9 * root.animSpeed) * 24;
                        if (x === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
                    }
                    ctx.stroke();
                }
            } else if (sc === "circuit-pulses") {
                var step = 64;
                ctx.strokeStyle = root.hexToRgba(c1, 0.14);
                ctx.lineWidth = 1.2;
                for (var cx2 = step; cx2 < w; cx2 += step * 2) {
                    ctx.beginPath();
                    ctx.moveTo(cx2, 0);
                    ctx.lineTo(cx2, h * 0.4);
                    ctx.lineTo(cx2 + step, h * 0.4 + step);
                    ctx.lineTo(cx2 + step, h);
                    ctx.stroke();
                    var py3 = ((t * 110 * root.animSpeed + cx2 * 3) % (h + 80)) - 40;
                    var px3 = py3 < h * 0.4 ? cx2 : (py3 < h * 0.4 + step ? cx2 + (py3 - h * 0.4) : cx2 + step);
                    ctx.fillStyle = (cx2 / step) % 4 === 0 ? c2 : c1;
                    ctx.beginPath();
                    ctx.arc(px3, py3, 3.5, 0, Math.PI * 2);
                    ctx.fill();
                }
            } else {
                // Default: orbital-earth — 3D Wireframe Rotating Globe + Counter-Rotating Holographic HUD Rings + Radar Sweep
                var R = Math.min(w, h) * 0.27;
                // Subtle stars
                for (var bs = 0; bs < root.particles.length; bs++) {
                    var bsp = root.particles[bs];
                    ctx.fillStyle = root.hexToRgba(bs % 2 === 0 ? c1 : c2, 0.45);
                    ctx.fillRect(bsp.x, bsp.y, bsp.r, bsp.r);
                }
                // Globe latitude rings
                ctx.strokeStyle = root.hexToRgba(c1, 0.34);
                ctx.lineWidth = 1.1;
                ctx.beginPath();
                ctx.arc(cx, cy, R, 0, Math.PI * 2);
                ctx.stroke();
                for (var lat = -60; lat <= 60; lat += 30) {
                    var yr = cy + R * Math.sin(lat * Math.PI / 180);
                    var rx = R * Math.cos(lat * Math.PI / 180);
                    ctx.beginPath();
                    ctx.ellipse(cx, yr, rx, rx * 0.22, 0, 0, Math.PI * 2);
                    ctx.stroke();
                }
                // Rotating globe meridians
                for (var lon = 0; lon < 6; lon++) {
                    var ang = (t * 0.55 * root.animSpeed + lon * Math.PI / 6) % Math.PI;
                    var mx2 = Math.abs(Math.cos(ang)) * R;
                    ctx.strokeStyle = root.hexToRgba(lon % 2 === 0 ? c1 : c2, 0.28);
                    ctx.beginPath();
                    ctx.ellipse(cx, cy, Math.max(4, mx2), R, 0, 0, Math.PI * 2);
                    ctx.stroke();
                }
                // Dual counter-rotating outer HUD Gyro Rings
                ctx.strokeStyle = root.hexToRgba(c1, 0.75);
                ctx.lineWidth = 2.6;
                ctx.beginPath();
                ctx.arc(cx, cy, R * 1.24, t * 0.7 * root.animSpeed, t * 0.7 * root.animSpeed + Math.PI * 1.3);
                ctx.stroke();

                ctx.strokeStyle = root.hexToRgba(c2, 0.72);
                ctx.lineWidth = 2.0;
                ctx.beginPath();
                ctx.arc(cx, cy, R * 1.38, -t * 0.55 * root.animSpeed, -t * 0.55 * root.animSpeed + Math.PI * 1.15);
                ctx.stroke();

                // Rotating Radar Sweep Cone
                var sweep = t * 1.1 * root.animSpeed;
                ctx.fillStyle = root.hexToRgba(c2, 0.10);
                ctx.beginPath();
                ctx.moveTo(cx, cy);
                ctx.arc(cx, cy, R * 1.36, sweep, sweep + 0.42);
                ctx.closePath();
                ctx.fill();
            }
        }
    }

    Timer {
        interval: 66
        running: root.visible && holoCanvas.visible
        repeat: true
        onTriggered: {
            root.tickVal += 0.066;
            holoCanvas.requestPaint();
        }
    }

    Timer {
        interval: 28000
        running: root.autoCycle
        repeat: true
        onTriggered: root.cycleIdx = (root.cycleIdx + 1) % root.scenesList.length
    }
}
