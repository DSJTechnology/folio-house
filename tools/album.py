"""Publish the local Folio House restoration album from matched gameplay captures.

From the project root, run python tools/album.py review/integrated Gallery.
Only the Python standard library is used. No external assets or requests are made.
"""
import argparse
from html import escape
import json
from pathlib import Path
import re
import shutil
import struct

ROOT = Path(__file__).resolve().parents[1]
DESCRIPTIONS = [
    ("A wall of arched windows lights the first hall. Brass rails trace the gallery above the empty cases.", "Match the ticket on each book to its brass shelf tag. File twenty objects to earn the next key."),
    ("Two tall windows flank a clock and a stone hearth. The stairs lead to a narrow walk above the reading tables.", "Find twenty volumes from the same series among the paperbacks. Complete the run and file forty-eight objects in all."),
    ("Daylight pours through a glazed roof onto striped runners. Green cubbies face the walls of coloured skeins.", "Wind loose strands at the bench. Sort twenty-eight bundles by dye lot and file thirty-five objects in all."),
    ("Brass chandeliers hang from a coffered ceiling. The club tables face rows of shallow, velvet-lined drawers.", "Check under the tables for the Tuesday club’s missing dice. File thirty-five objects, including twenty-one dice."),
    ("Timber ribs cross the pale barrel vault. A tiled aisle leads past ranks of little drawers to the arched window.", "Press two loose bindings before they return to the shelves. File seventy objects to continue upstairs."),
    ("The gallery turns under a great glazed arch. Brass rings hang against the evening sky above the reading floor.", "Carry eight books up to the gallery cases. File eighty pieces across the two levels."),
    ("A round iron vault door stands beyond a chequered floor. A long roof light picks out the brass on the cases.", "Reunite three complete sets and put eighty-four objects in their places. The last key opens the reading room."),
    ("A sunburst window crowns the hearth. Across the gallery, the long table waits for the first reader.", "Return to any room with an unfinished shelf. Once every item is home, open the doors of Folio House."),
]
SYMBOLS = {
    "book": '<path d="M13 8c-3-3-6-3-10-3v14q7 0 10 3 3-3 10-3V5q-7 0-10 3v14M6 9l4 1M6 12l4 1m6-3 4-1m-4 4 4-1"/>',
    "yarn": '<circle cx="13" cy="13" r="10"/><path d="M4 10q7 0 15 11M6 6q10 3 16 11M9 4q10 4 14 10M5 18l4-5m-1 8 4-6m-1 7 3-5M19 5l-2 3m4-1-2 3"/>',
    "die": '<path d="m13 1 11 7-2 12-9 5-9-5L2 8zm0 0-6 16h12L13 1M2 8l5 9-3 3m18 0-3-3 5-9M7 17l6 8 6-8M2 8l9-1m4 0 9 1"/>',
    "play": '<circle cx="13" cy="13" r="11"/><path d="M10 7.5 19 13l-9 5.5z"/>',
    "left": '<path d="M23 13H3m8-8-8 8 8 8"/>',
    "right": '<path d="M3 13h20m-8-8 8 8-8 8"/>',
    "split": '<path d="M13 2v22M9 8l-5 5 5 5m8-10 5 5-5 5"/>',
    "zoom": '<path d="M3 10V3h7m6 0h7v7m0 6v7h-7m-6 0H3v-7"/>',
    "close": '<path d="m6 6 14 14M6 20 20 6"/>',
    "key": '<circle cx="7" cy="9" r="5"/><circle cx="7" cy="9" r="1.2"/><path d="m11 12 11 11m-5-5 4-4 3 3-4 4"/>',
    "quill": '<path d="M2 24 19 7M5 21C5 9 15 3 24 2l-3 8-6 3h3c-2 4-7 7-13 8Zm6-6 1-5"/>',
}
CREST = """<svg viewBox="0 0 66 58" class="crest" fill="none" stroke="currentColor" stroke-width="1.4" aria-hidden="true">
<path d="M13 37V23a20 20 0 0 1 40 0v14M17 36V23a16 16 0 0 1 32 0v13M17 24h32M33 7v29M17 23l16 1-11-12m22 0L33 24l9-16m-18 1 9 15"/>
<path d="M5 31q18-1 28 9 10-10 28-9v17q-17-1-28 7Q22 47 5 48Zm28 9v15M9 36q12 0 20 6m-20-2q12 0 20 6m-20-2q12 0 20 6m28-14q-12 0-20 6m20-2q-12 0-20 6m20-2q-12 0-20 6"/>
<path d="M1 37v15q14-1 25 4m39-19v15q-14-1-25 4"/></svg>"""


def icon(name):
    return (f'<svg aria-hidden="true" class="icon" viewBox="0 0 26 26" fill="none" stroke="currentColor" '
            f'stroke-width="1.45" stroke-linecap="round" stroke-linejoin="round">{SYMBOLS[name]}</svg>')


def source_array(filename, symbol):
    src = (ROOT / 'game' / filename).read_text(encoding='utf-8-sig')
    start = re.search(r'\bconst\s+' + symbol + r'\s*=\s*', src)
    if start is None:
        raise ValueError(f"Missing {symbol} in {filename}")
    return json.JSONDecoder().raw_decode(src[start.end():])[0]


def size_of_jpeg(path):
    # Read the SOF header without re-encoding or decoding the photograph.
    with path.open('rb') as stream:
        if stream.read(2) != b'\xff\xd8':
            raise ValueError(f"Expected a JPEG file at {path}")
        while stream.read(1) == b'\xff':
            marker = stream.read(1)
            while marker == b'\xff':
                marker = stream.read(1)
            length, = struct.unpack('>H', stream.read(2))
            if marker in (b'\xc0', b'\xc1', b'\xc2'):
                _, height, width = struct.unpack('>BHH', stream.read(5))
                return width, height
            if length < 2:
                break
            stream.seek(length-2, 1)
    raise ValueError(f"Unreadable JPEG frame in {path}")


def read_records(src):
    names = source_array("deeds.gd", "NAMES")
    groups = source_array("stock.gd", "GROUPS")
    per = source_array("stock.gd", "PER")
    kinds = source_array("stock.gd", "KINDS")
    if not len(names) == len(groups) == len(DESCRIPTIONS) == 8:
        raise ValueError("Expected eight projects")
    report = src / 'journey.json'
    recorded = {}
    if report.exists():
        recorded = {r['room']: r['kinds'] for r in json.loads(report.read_text(encoding='utf-8-sig'))['records']}
    rows = []
    for i, name in enumerate(names):
        counts = {kind: n*each*6 for kind, n, each in zip(kinds, groups[i], per)}
        if i in recorded and recorded[i] != counts:
            raise ValueError(f"Capture counts differ from game source for {name}")
        pair = [src / f'room{i}-{s}.jpg' for s in ('before', 'after')]
        w, h = size_of_jpeg(pair[0])
        if (w, h) != size_of_jpeg(pair[1]) or w <= h:
            raise ValueError(f"Need equal landscape dimensions for {name}")
        if pair[0].read_bytes() == pair[1].read_bytes():
            raise ValueError(f"Identical before and after photographs for {name}")
        rows.append((name, counts, w, h, pair))
    return rows


def inventory(counts):
    lines = []
    for key, what in [('book', 'Books'), ('yarn', 'Yarn bundles'), ('die', 'Dice')]:
        if counts[key]:
            lines.append(f'<div><dt>{icon(key)}{what}</dt><dd>{counts[key]:,}</dd></div>')
    return '<dl class="items">' + ''.join(lines) + '</dl>'


def panel(i, record):
    name, counts, w, h, pair = record
    name = escape(name)
    caption, task = map(escape, DESCRIPTIONS[i])
    before, after = ('Plates/' + x.name for x in pair)
    loading = 'loading="lazy"' if i else 'fetchpriority="high"'
    hidden = ' hidden' if i else ''
    return f"""
    <section id="room{i}" class="room" role="tabpanel" aria-labelledby="tab{i}"{hidden}>
      <div class="viewer">
        <div class="mount">
          <div class="compare" style="aspect-ratio:{w}/{h}">
            <img class="after" src="{after}" width="{w}" height="{h}" alt="{name} after restoration. {caption}" {loading} draggable="false">
            <img class="before" src="{before}" width="{w}" height="{h}" alt="{name} before restoration, with the collection scattered across the room." {loading} draggable="false">
            <span class="flag was" aria-hidden="true">Before</span><span class="flag now" aria-hidden="true">After</span>
            <span class="divider" aria-hidden="true"><span>{icon('split')}</span></span>
            <input class="slider" type="range" min="0" max="100" step="1" value="50"
              aria-label="{name}, portion showing the original room" aria-describedby="how{i}" aria-valuetext="50 percent before, 50 percent after">
          </div>
        </div>
        <div class="tools">
          <div class="modes" role="group" aria-label="Comparison views">
            <button type="button" data-to="100" aria-pressed="false" aria-label="Show whole room before restoration">Before</button>
            <button type="button" data-to="50" aria-pressed="true">{icon('split')}Compare</button>
            <button type="button" data-to="0" aria-pressed="false" aria-label="Show whole room after restoration">After</button>
          </div>
          <span class="hint" id="how{i}">Drag the line or use the arrow keys</span>
          <button type="button" class="zoom" aria-label="View comparison full screen" title="Full screen">{icon('zoom')}{icon('close')}</button>
        </div>
      </div>
      <article class="ticket">
        <div class="stamp"><span>Plate {i+1:02d}</span><i></i><span>{sum(counts.values()):,} objects</span></div>
        <h2>{name}</h2>
        <p>{caption}</p>
        {inventory(counts)}
        <div class="challenge"><h3>{icon('key')}Restoration</h3><p>{task}</p></div>
        <nav class="turn" aria-label="Change project">
          <button data-step="-1" type="button">{icon('left')}Previous</button>
          <span>{i+1} / 8</span>
          <button data-step="1" type="button">Next{icon('right')}</button>
        </nav>
      </article>
    </section>"""


def tab(i, record):
    name = escape(record[0])
    return f"""<a id="tab{i}" href="#room{i}" role="tab" aria-controls="room{i}"
    aria-selected="{'false' if i else 'true'}" tabindex="{'-1' if i else '0'}">
      <span class="thumb"><img alt="" src="Plates/room{i}-after.jpg" width="{record[2]}" height="{record[3]}">
      <b>{i+1:02d}</b></span><span class="name">{name}</span></a>"""


CSS = """
:root{
 --ink:#25372e;--claret:#7c3524;--gold:#e3bc78;--cream:#f9e9c5;
 --line:rgba(212,169,101,.43);--brass:#a7814d;--dark:#170e0b;
 --type:Georgia,"Times New Roman",serif;--label:"Segoe UI",Arial,sans-serif;
 color-scheme:dark;scrollbar-color:#98764a #231710;
}
*{box-sizing:border-box}
body{margin:0;min-height:100vh;color:var(--cream);font:17px/1.4 var(--type);
 background:
 radial-gradient(ellipse 86% 62% at 51% -10%,#89522c42,transparent),
 radial-gradient(ellipse 100% 94% at 50% 42%,transparent 43%,#0e080570),
 repeating-linear-gradient(176deg,#2c1b13 0,#311d14 4px,#2a1810 7px,#2b1a13 10px,#321f16 16px,#2a1811 22px);
}
body::before,.ticket::after{content:"";position:absolute;inset:0;pointer-events:none;background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='256' height='256'%3E%3Cfilter id='a'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='.68' numOctaves='3' stitchTiles='stitch'/%3E%3C/filter%3E%3Cpath fill='%23fff' filter='url(%23a)' d='M0 0h256v256H0z'/%3E%3C/svg%3E");opacity:.13;mix-blend-mode:soft-light}
body::before{position:fixed}
h1,h2,h3,p,dl,dd{margin:0}button,a,input{font:inherit;color:inherit}
button,a{background:none;border:0;text-decoration:none;cursor:pointer;padding:0}
button,a,.icon,.thumb,.name{transition:color .16s,background-color .16s,opacity .16s,border-color .16s}
button:focus-visible,a:focus-visible,.compare:has(input:focus-visible){outline:3px solid #ffdc85;outline-offset:4px}
.ticket button:focus-visible{outline-color:#733a19}
button:focus-visible,a:focus-visible{z-index:2}
.icon{width:1.24em;height:1.24em;flex:none;vertical-align:middle}
.skip{position:fixed;top:-100px;left:3rem;color:white;background:#064634;padding:.6rem;z-index:10}
.skip:focus{top:.5rem}
.shell{width:min(94%,1580px);margin:auto}
.mast,.brand,.wordmark,.trailer,.stamp,.turn,.tools,.modes,.zoom,.turn button,.items div,.items dt,.challenge h3,.ledger,.ledger h2{display:flex;align-items:center}
.mast{gap:clamp(18px,2.6vw,52px);padding:clamp(13px,1.5vw,26px) 0;justify-content:space-between}
.brand{gap:14px;flex:none}
.wordmark{gap:clamp(18px,2vw,32px)}
.crest{display:block;width:clamp(46px,4vw,66px);color:var(--gold);filter:drop-shadow(0 2px 1px #190b04)}
h1{font-weight:400;letter-spacing:-.032em;font-size:clamp(32px,2.8vw,50px);line-height:1;text-shadow:0 1px 4px #0d0906}
.kicker,.stamp,.challenge h3,.flag,.sum{font:600 .71rem/1.4 var(--label);letter-spacing:.17em;text-transform:uppercase}
.kicker{color:var(--gold);padding-left:clamp(18px,2vw,32px);border-left:1px solid var(--line)}
.flourish{height:1px;background:var(--line);flex:1;position:relative}
.flourish::before,.flourish::after{content:"";position:absolute;width:5px;height:5px;background:#c4995e;transform:rotate(45deg);top:-2px}
.flourish::after{right:0}
.trailer{gap:.68em;font-size:1.05rem;color:var(--gold);padding:.55em .94em;border:1px solid var(--line);box-shadow:inset 0 0 0 3px #24150fb0, inset 0 0 0 4px #c295562b;background:#130c093d}
.trailer:hover{color:#fff1c5;background:#483428;border-color:var(--gold)}
main{display:grid;grid-template-areas:"plate" "tabs" "story";row-gap:clamp(18px,1.65vw,30px)}
.room:not([hidden]){display:grid;grid-template-columns:minmax(0,1fr) clamp(310px,25vw,400px);gap:clamp(18px,1.7vw,32px);grid-area:plate}
.viewer{min-width:0;align-self:center}
.mount{padding:7px;border:1px solid #a47744;box-shadow:0 9px 23px #10060270,0 0 0 3px #0b060535,inset 0 0 0 2px #140b07,inset 0 0 0 3px #88532b;background:#251509;position:relative}
.compare{--cut:50%;position:relative;isolation:isolate;overflow:hidden;background:var(--dark);user-select:none;touch-action:pan-y}
.compare img,.slider{position:absolute;display:block;inset:0;width:100%;height:100%;object-fit:contain}
.before{clip-path:inset(0 calc(100% - var(--cut)) 0 0)}
.flag{position:absolute;top:4%;background:#182f28f2;color:#ffe7b7;padding:.48em .92em .52em;box-shadow:0 1px 4px #170c065e;border:1px solid #cdad70b0;font-size:clamp(10px,.8vw,13px);pointer-events:none}
.was{left:2.4%;background:#522719ef}.now{right:2.4%}
.slider{appearance:none;opacity:0;cursor:ew-resize;outline:none;margin:0;background:none;touch-action:pan-y;z-index:4}
.slider::-webkit-slider-runnable-track{height:100%;background:none}
.slider::-webkit-slider-thumb{appearance:none;width:1px;height:100%}
.slider::-moz-range-thumb{border:0;width:1px;height:100%}
.divider{position:absolute;top:0;bottom:0;width:2px;left:var(--cut);transform:translateX(-50%);background:#ffe7ad;box-shadow:0 0 5px #29160a9e;pointer-events:none}
.divider span{display:grid;place-items:center;position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);width:44px;height:44px;background:#15382d;color:#ffe7ad;border:1px solid #ffe4a3;box-shadow:inset 0 0 0 3px #15382d,inset 0 0 0 4px #d6ae67bb,0 2px 7px #28160899;border-radius:50%}
.divider .icon{width:25px;height:25px}
.compare:has(.slider:focus-visible) .divider span,.compare:hover .divider span{background:#315548;color:#fff7de}
.tools{gap:16px;padding-top:13px;align-items:center}
.modes{border:1px solid var(--line)}
.modes button,.zoom{height:39px;display:flex;align-items:center;gap:8px;font-size:16px;padding:0 1.12em;justify-content:center;color:#e9d3b2;background:#140b0847}
.modes button+button{border-left:1px solid var(--line)}
.modes button[aria-pressed="true"]{background:#184135;color:#ffdfa0;box-shadow:inset 0 -2px #b88d53}
.modes button:hover,.zoom:hover{background:#533826;color:#fff6df}
.zoom{margin-left:auto;padding:0;width:42px;flex:none;border:1px solid var(--line);color:var(--gold)}
.zoom .icon:nth-child(2),.viewer.enlarged .zoom .icon:first-child,.viewer:fullscreen .zoom .icon:first-child{display:none}
.viewer:fullscreen .zoom .icon:nth-child(2),.viewer.enlarged .zoom .icon:nth-child(2){display:inline}
.hint{color:#d5bca0;font-style:italic;font-size:15px}
.ticket{background:linear-gradient(95deg,#e3c99e,transparent 4%,transparent 91%,#b2824336),radial-gradient(ellipse at 43% 26%,#fbefd2,#edd6ac 87%);
 position:relative;display:flex;flex-direction:column;color:var(--ink);padding:clamp(25px,2.48vw,45px);box-shadow:0 9px 23px #10060270,inset 0 0 24px #7043103b}
.ticket::before{content:"";inset:8px;border:1px solid #906f4880;position:absolute;box-shadow:0 0 0 3px #edddc143;pointer-events:none}
.ticket::after{mix-blend-mode:multiply;opacity:.19}
.stamp{gap:12px;justify-content:space-between;color:var(--claret);letter-spacing:.125em;font-size:clamp(.62rem,.78vw,.76rem)}
.stamp i{height:1px;flex:1;background:#8c532960}
h2{font-size:clamp(2rem,2.7vw,3rem);font-weight:400;line-height:1.03;letter-spacing:-.038em}
.ticket h2{margin:.46em 0 .32em}
.ticket p{font-size:clamp(1rem,1.2vw,1.23rem);line-height:1.41;color:#4b3928}
.items{font-size:clamp(16px,1.18vw,21px);display:grid;gap:.47em;margin:auto 0;padding:1.2em 0;color:#293d34}
.items div{justify-content:space-between;gap:.72em}
.items dt{gap:.68em;order:0}
.items .icon{color:#834e22;width:1.35em;height:1.35em}
.items div::after{content:"";height:1px;border-bottom:1px dotted #947551a8;flex:1;order:1;align-self:flex-end;margin-bottom:.31em}
.items dd{order:2;font-variant-numeric:tabular-nums}
.challenge h3{color:var(--claret);gap:.59em;margin-bottom:.5em}
.challenge .icon{width:1.53em;height:1.53em}
.turn{gap:8px;justify-content:space-between;border-top:1px solid #a98a59a0;margin-top:1.28em;padding-top:.77em;color:var(--claret);font-size:1rem}
.turn span{font:600 .68rem var(--label);letter-spacing:.08em;color:#765c3b}
.turn button{gap:.46em;min-height:30px}
.turn button:hover{color:#142f23;text-decoration:underline;text-underline-offset:5px}
.turn .icon{width:1.04em;height:1.04em}
.tabs{display:grid;grid-template-columns:repeat(8,minmax(0,1fr));grid-area:tabs;gap:clamp(6px,1vw,18px);padding:16px 0 0;border-top:1px solid var(--line)}
.tabs a{display:block;color:#e4cdb2;position:relative;text-align:center}
.thumb{position:relative;display:block;padding:3px;border:1px solid #85694b91;background:#21130c;box-shadow:0 4px 9px #0a04044a}
.thumb img{display:block;width:100%;height:auto;aspect-ratio:2.16;object-fit:cover;opacity:.77}
.thumb b{position:absolute;left:3px;top:3px;display:block;background:#1a100ce6;padding:4px 8px 5px;font:500 .77rem var(--label);letter-spacing:.06em;color:#ffebc3}
.name{display:block;font-size:clamp(14px,1.12vw,19px);line-height:1.18;margin-top:9px}
.tabs a[aria-selected=true] .thumb{border-color:#f2cd8d;box-shadow:inset 0 0 0 2px #af7f3e}
.tabs a[aria-selected=true] .name,.tabs a:hover .name{color:#ffd68d}
.tabs a[aria-selected=true] b{background:#e6c082;color:#23170f}
.tabs a[aria-selected=true] img,.tabs a:hover img{opacity:1}
.tabs a:hover .thumb{border-color:#ddb36d}
.ledger{grid-area:story;gap:clamp(22px,3vw,54px);margin-top:.2em;border-top:1px solid var(--line);padding:2.25em 0 2.75em;color:#d8c1a6}
.ledger h2{font-size:clamp(24px,2vw,32px);font-style:italic;letter-spacing:-.02em;color:#f2ce91;gap:.53em;white-space:nowrap}
.ledger p{max-width:66ch;font-size:clamp(16px,1.2vw,20px);line-height:1.52}
.ledger .items{flex:1;min-width:212px;padding:0;color:#ebd9be;gap:.3em}
.ledger .items div::after{border-color:#ad8a61}
.ledger .items .icon{color:var(--gold)}
.viewer:fullscreen,.viewer.enlarged{position:fixed;inset:0;z-index:20;display:grid;place-content:center;grid-template-columns:min(98vw,calc((100dvh - 95px)*1.777));background:#100b09;align-self:auto}
.viewer:fullscreen .tools,.viewer.enlarged .tools{padding:14px 6px 0}
body:has(.enlarged){overflow:hidden}
[hidden]{display:none!important}
@media(max-width:1230px){
 .room:not([hidden]){grid-template-columns:minmax(0,1fr) 285px;gap:17px}
 .ticket{padding:23px}.ticket p{font-size:15.5px}.items{padding:.82em 0}.turn{margin-top:.9em;padding-top:.55em}
}
@media(max-width:1020px){
 .mast{padding:17px 0}.kicker{letter-spacing:.12em}.room:not([hidden]){grid-template-columns:1fr}
 .ticket{display:grid;grid-template-columns:1.4fr 1fr;gap:0 28px;padding:28px}
 .stamp,.ticket h2,.ticket p:not(.challenge p){grid-column:1}
 .ticket .items{grid-column:2;grid-row:1/4}
 .ticket .challenge,.ticket .turn{grid-column:1/-1}
 .challenge{margin-top:20px}.tabs{grid-template-columns:repeat(4,1fr);gap:18px 12px}
 .thumb img{aspect-ratio:2.7}.name{font-size:16px}
 .ledger{align-items:flex-start;flex-wrap:wrap}.ledger p{max-width:72ch;width:100%}
}
@media(max-width:730px){
 .mast{gap:12px}.brand{gap:8px}.wordmark{display:block}.crest{width:38px}
 h1{font-size:29px}.kicker{display:block;border:0;margin-top:6px;padding:0;font-size:9px}
 .trailer{font-size:15px;padding:.58em .71em;gap:.35em}.trailer .icon{width:1.05em;height:1.05em}
 .hint{position:absolute;width:1px;height:1px;clip-path:inset(50%);overflow:hidden}
 .tools{gap:6px;padding-top:12px}.modes button{font-size:15px;height:40px;padding:0 .94em}
 .modes button .icon{display:none}.divider span{width:36px;height:36px}
 .ticket{display:flex;padding:26px 25px}.ticket p{font-size:17px}.ticket .items{padding:1em 0}
 .challenge{margin:0}.turn{margin-top:1em;padding-top:.72em}
 .room:not([hidden]){gap:19px}.mount{padding:4px}.flag{padding:4px 7px;top:5%}
 .ledger{padding:1.45em 0 2.25em;gap:18px}.ledger .items{flex-basis:100%}
 .thumb b{padding:2px 5px;font-size:.69rem}.thumb img{aspect-ratio:1.54}
 .tabs{gap:13px 7px}.name{font-size:14px}
}
@media(max-width:435px){
 .flourish{display:none}.trailer span em{display:none}.trailer span::first-letter{text-transform:uppercase}
 .shell{width:94%}.mast{padding:15px 0}.thumb{padding:2px}.name{font-size:13px}
 .modes button{padding:0 .77em}.trailer{font-size:14px}
}
@media(max-width:355px){.crest{display:none}.modes button{padding:0 .62em}.modes{min-width:0}}
@media(prefers-reduced-motion:reduce){*{transition:none!important}}
@media print{
 @page{size:landscape;margin:12mm}
 body{background:white;color:#2a211e}.shell{width:100%}main{display:block}
 .mast,.tabs,.ledger,.tools,.slider,.divider,.flag,.turn{display:none!important}
 .room,.room[hidden]{display:block!important;break-after:page}
 .mount{background:none;border:0;padding:0;box-shadow:none}
 .compare{display:flex;gap:2%;height:auto;aspect-ratio:auto!important;background:none}
 .compare img{position:static;width:49%;height:auto;clip-path:none}
 .before{order:-1}.ticket{min-height:auto;box-shadow:none;background:none;padding:1.4em 0;display:block}
 .ticket::before,.ticket::after{display:none}.stamp{margin:0}.ticket h2{font-size:24pt}
 .ticket .items{display:flex;gap:36px;padding:.7em 0}.challenge{margin:0}
}
"""

JS = r"""
(() => {
  'use strict';
  const rooms = Array.from(document.querySelectorAll('.room'));
  const tabs = Array.from(document.querySelectorAll('[role=tab]'));
  const status = document.getElementById('announcement');
  let current = 0;
  function choose(i, focus) {
    current = (i + rooms.length) % rooms.length;
    rooms.forEach((room,n) => {
      room.hidden = n !== current;
      tabs[n].setAttribute('aria-selected', String(n === current));
      tabs[n].tabIndex = n === current ? 0 : -1;
    });
    const active = rooms[current];
    if (focus === 'tab') tabs[current].focus({preventScroll:true});
    if (focus === 'previous' || focus === 'next') {
      active.querySelector('[data-step="' + (focus==='next' ? 1 : -1) + '"]').focus({preventScroll:true});
    }
    if (focus) {
      status.textContent = 'Project '+ (current+1) +' of eight. '+active.querySelector('h2').textContent;
      if (active.getBoundingClientRect().top < -80) active.scrollIntoView({block:'start'});
    }
    if (focus) try { history.replaceState(null,'','?room='+(current+1)); } catch (_) { /* file URLs may be opaque */ }
  }
  tabs.forEach((tab,i) => {
    tab.addEventListener('click', e => { e.preventDefault(); choose(i,'tab'); });
    tab.addEventListener('keydown', e => {
      const opts = {ArrowRight:i+1,ArrowLeft:i-1,Home:0,End:rooms.length-1};
      if (Object.prototype.hasOwnProperty.call(opts,e.key)) {
        e.preventDefault(); choose(opts[e.key],'tab');
      }
    });
  });
  let expanded = null;
  function mode(viewer, full) {
    const btn = viewer.querySelector('.zoom');
    const label = full ? 'Exit full screen' : 'View comparison full screen';
    btn.setAttribute('aria-label',label); btn.title=label;
    expanded = full ? viewer : null;
    viewer.classList.toggle('enlarged', full);
    for (const el of document.querySelectorAll('.mast,.tabs,.ticket,.ledger,.skip')) el.inert = full;
  }
  document.addEventListener('fullscreenchange', () => {
    if (!document.fullscreenElement && expanded) mode(expanded,false);
  });
  document.addEventListener('keydown', e => {
    if (e.key === 'Escape' && expanded && !document.fullscreenElement) {
      const btn=expanded.querySelector('.zoom'); mode(expanded,false); btn.focus();
    }
  });
  rooms.forEach((room,i) => {
    const viewer = room.querySelector('.viewer');
    const compare = room.querySelector('.compare');
    const range = room.querySelector('.slider');
    const controls = room.querySelectorAll('[data-to]');
    function reveal(n) {
      n = Math.min(100,Math.max(0,Math.round(n)));
      range.value = n;
      range.setAttribute('aria-valuetext', n===100 ? 'Entire view before restoration' :
        !n ? 'Entire view after restoration' : n+' percent before, '+(100-n)+' percent after');
      compare.style.setProperty('--cut', n+'%');
      compare.querySelector('.was').hidden = n < 22;
      compare.querySelector('.now').hidden = n > 78;
      compare.querySelector('.divider').hidden = n === 0 || n === 100;
      controls.forEach(b => b.setAttribute('aria-pressed', String(
        b.dataset.to==='50' ? n>0 && n<100 : n===Number(b.dataset.to))));
    }
    range.addEventListener('input', () => reveal(+range.value));
    range.addEventListener('keydown', e => {
      if (e.key==='ArrowLeft' || e.key==='ArrowRight') {
        e.preventDefault(); reveal(+range.value+(e.key==='ArrowRight'?1:-1)*(e.shiftKey?1:5));
      }
    });
    controls.forEach(btn => btn.addEventListener('click',()=>reveal(+btn.dataset.to)));
    room.querySelectorAll('[data-step]').forEach(btn => btn.addEventListener('click',()=>{
      choose(i+Number(btn.dataset.step),Number(btn.dataset.step)>0?'next':'previous');
    }));
    room.querySelector('.zoom').addEventListener('click',async () => {
      if (expanded) {
        if (document.fullscreenElement) await document.exitFullscreen();
        else mode(viewer,false);
      } else {
        mode(viewer,true);
        if (viewer.requestFullscreen) {
          try { await viewer.requestFullscreen(); } catch (_) { /* inline enlarged view stays available */ }
        }
      }
    });
    reveal(+range.value);
  });
  const query=Number(new URLSearchParams(location.search).get('room'));
  const initial = query>=1 && query<=rooms.length && Number.isInteger(query) ? query-1 : rooms.findIndex(r => '#'+r.id===location.hash);
  choose(initial<0 ? 0 : initial);
  window.addEventListener('hashchange', () => {
    const i=rooms.findIndex(r=> '#'+r.id===location.hash);
    if (i>=0 && !expanded) choose(i,'tab');
  });
  window.addEventListener('beforeprint', () => document.querySelectorAll('img').forEach(img=>img.loading='eager'));
})();
"""


def build(src, dst):
    records = read_records(src)
    totals = {key: sum(row[1][key] for row in records) for key in ('book', 'yarn', 'die')}
    panels = ''.join(panel(i, row) for i, row in enumerate(records))
    tabs = ''.join(tab(i, row) for i, row in enumerate(records))
    text = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="theme-color" content="#2a1911">
<meta name="description" content="Explore eight matched before and after views of the collection at Folio House.">
<title>Folio House • Restoration album</title>
<style>{CSS}
.sr{{position:absolute;width:1px;height:1px;clip-path:inset(50%);overflow:hidden}}
</style>
<noscript><style>
main{{display:block}}.tabs,.tools,.slider,.divider,.flag,.turn{{display:none!important}}
section.room,section.room[hidden]{{display:block!important;margin:1.5em 0}}
.compare{{display:flex;aspect-ratio:auto!important;gap:2%}}.compare img{{position:static;width:49%;height:auto;clip-path:none}}.before{{order:-1}}
</style></noscript>
</head>
<body>
<a class="skip" href="#projects">Go to the eight projects</a>
<div class="shell">
  <header class="mast">
    <div class="brand">{CREST}<div class="wordmark"><h1>Folio House</h1><p class="kicker">Restoration album</p></div></div>
    <div class="flourish" aria-hidden="true"></div>
    <a class="trailer" href="../Folio House.mp4" aria-label="Watch the Folio House trailer">{icon('play')}<span><em style="font-style:normal">Watch </em>trailer</span></a>
  </header>
  <main>
    <p id="announcement" aria-live="polite" aria-atomic="true" class="sr"></p>
    <div class="tabs" id="projects" role="tablist" tabindex="-1" aria-label="Restoration projects">{tabs}</div>
    {panels}
    <section class="ledger" aria-label="Campaign overview">
      <h2>{icon('quill')}Nell’s bequest</h2>
      <p>When the tide rose over the quay, the neighbours carried Nell’s collection to safety. Now you’re Kit, the new keeper of Folio House. Follow your great-aunt’s letters through eight rooms and find a home for all {sum(totals.values()):,} objects before the first readers arrive.</p>
      {inventory(totals)}
    </section>
  </main>
</div>
<script>{JS}</script>
</body></html>
"""
    plates = dst / 'Plates'
    plates.mkdir(parents=True, exist_ok=True)
    for *_, pair in records:
        for photo in pair:
            if photo.resolve() != (plates / photo.name).resolve():
                shutil.copyfile(photo, plates / photo.name)
    result = dst / 'index.html'
    result.write_text(text, encoding='utf-8')
    print(f"{result} · 8 matched pairs · {sum(totals.values()):,} objects")


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('captures', type=Path, help='Directory containing the original room0-before.jpg through room7-after.jpg')
    cli.add_argument('gallery', type=Path, help='Output gallery directory next to Folio House.mp4')
    args = cli.parse_args()
    build(args.captures, args.gallery)



