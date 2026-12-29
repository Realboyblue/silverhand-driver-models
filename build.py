"""Assemble CET source using only the three tracked Lua modules."""
from pathlib import Path
from zipfile import ZipFile,ZipInfo,ZIP_DEFLATED
from hashlib import sha256
import argparse
ROOT=Path(__file__).resolve().parent
FILE=Path("bin/x64/plugins/cyber_engine_tweaks/mods/SilverhandDriverModels/init.lua")
VERSION='0.1.0'
def source():
    return ('\n'.join((ROOT/'src'/(n+'.lua')).read_text() for n in ('registry','visuals','runtime'))).encode()
def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--stage',type=Path)
    opt=parser.parse_args()
    if opt.stage:
        target=opt.stage/FILE
        target.parent.mkdir(parents=True,exist_ok=True)
        with target.open('xb') as f:f.write(source())
        return
    path=ROOT/f'dist/Whos-Driving-{VERSION}.zip'
    path.parent.mkdir(exist_ok=True)
    with ZipFile(path,'w') as z:
        info=ZipInfo(FILE.as_posix(),(2026,12,29,0,0,0))
        info.external_attr=0o100644<<16
        z.writestr(info,source(),compress_type=ZIP_DEFLATED)
    with ZipFile(path) as z:
        assert z.namelist()==[FILE.as_posix()] and z.read(FILE.as_posix())==source()
    digest=sha256(path.read_bytes()).hexdigest()
    path.with_suffix('.zip.sha256').write_text(f'{digest}  {path.name}\n')
    print(path,digest)
if __name__=='__main__':main()
