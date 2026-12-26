"""Bundle known project files only. Run from the root after the release tests."""
from pathlib import Path
import zipfile,json,sys,hashlib,shutil
def pack(stem,files):
    name='FolioHouse-'+stem+'.zip'
    with zipfile.ZipFile(name,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=5,allowZip64=True) as z:
        for f in sorted(set(Path(i) for i in files)):
            if f.is_dir(): continue
            if f.suffix.lower() in ('.dat','.avi') or '.godot' in f.parts or '__pycache__' in f.parts:continue
            assert f.is_file(),f
            z.write(f,f.as_posix(),compress_type=zipfile.ZIP_STORED if f.suffix.lower() in ('.mp4','.jpg','.png','.ogg') else zipfile.ZIP_DEFLATED)
    with zipfile.ZipFile(name) as z:
        assert z.testzip() is None
        print(name,Path(name).stat().st_size,len(z.namelist()))
def digest(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def collect(root,patterns):
    paths=[]
    for pattern in patterns:paths.extend(Path(root).glob(pattern))
    return paths
if 'player' in sys.argv:
    plates=Path('Gallery/Studies')
    plates.mkdir(exist_ok=True)
    for file,label in [('pair11-pair','Needle gauge'),('post11-first','Visitors post'),('pins11-close','Needle roll'),('table11-loaded','Trestle'),('hands11-cards','Choosing from a tray'),('readerback11-paper','Port Kit'),('hallway11-doors','Link Gallery'),('thread11-detail2','Dye Loft wall'),('thread11-close3','Tuesday club'),('thread11-close7','A finished shelf'),('letters11-paper','Found papers'),('rumble11-during','Stack in motion'),('woolkey11-loaded12','Carrying tray'),('woolkey11-inspection','Fibre inspection')]:
        shutil.copyfile('review/'+file+'.jpg',plates/(label+'.jpg'))
    shutil.copyfile('review/needles/guide-posted.pdf','Guide.pdf')
    player=['Guide.pdf','Guide.html','Folio House.mp4','README.txt','Release notes.txt']+collect('.',['Windows/*','Gallery/**/*'])
    pack('Windows',player)
if 'source' in sys.argv:
    base=['BUILD.md','DIRECTION.md','README.txt','Release notes.txt','engine/windows_release_x86_64.exe','Windows/Credits.txt','Windows/Godot-Notices.txt']
    base+=collect('.',['game/**/*','recordings/*.wav','tools/*.*','art/*.md','art/journal_craft.*','art/Folio.ico','art/Folio.png','art/collection_audit.txt','art/house/*.md','art/house/Wings.png','art/house/Joinery.png','art/baskets/*.md','art/baskets/cambric.png','art/Cabinetry.png','art/collection_plate.png'])
    pack('Source',base)
if 'review' in sys.argv:
    log=json.loads(Path('review/log.json').read_text('utf8'))
    records=['Quality.md','DIRECTION.md','review/review.html','review/log.json','review/target.png','review/alternate.png']
    for c in log['cycles']:
        records+=['review/'+c[k] for k in ('after','before','proof')]
    # Keep the report's original directory structure, along with the input traces.
    current=['keeper','woolkey','thread','work','rumble','rail','lift','pair','pads','due','reed','hallway','letters','tour','full','finish','post','readerback','options','pins','index','table','hands','book','perf','stress','actual','resume','rebuild','packperf']
    records+=collect('review',[name+'11*.*' for name in current]+['finish11/*','keeper11-footage/contact-sheet.png','woolkey11-footage/contact-sheet.png','movie11/contact-sheet.png','stills11/*.jpg','shelf.mp4','firstlook/REVIEW.md','visitor/notes.md','reader11/*.png','reader11/*.md','reader11.log','specimen*.jpg','specimen*.log','c2[234]*-trace.txt','prints/*.jpg','prints/*.html','prints/critique.md','prints/after.log','needles/audit.log','repile.log','cue-sheet.txt','integrity11.txt','source-import11.log','source-export11.log','variants.txt','c25b-*.jpg','c22-*.jpg','c23-*.jpg','c24-*.jpg','repile.log','post2-*.jpg','v11Journey/room*.jpg','v11Pads-*.jpg','woolverb-trace.txt','woolnew.err','woolverb.log','batch11.log','batch11.err','reader11*.log'])
    records+=collect('tools/dressing_work',['fittings.jpg','salons.jpg','overhead.jpg'])
    records+=collect('tools',['*.gd','publish_checks.py','trailer.py','log.py'])
    pack('Review',records)
if 'manifest' in sys.argv:
    Path('SHA256.txt').write_text(''.join(digest(f)+'  '+f.as_posix()+'\n' for f in sorted(collect('.',['FolioHouse-*.zip','Windows/*','Folio House.mp4','Guide.html','Guide.pdf','Quality.md']))),encoding='utf8')

