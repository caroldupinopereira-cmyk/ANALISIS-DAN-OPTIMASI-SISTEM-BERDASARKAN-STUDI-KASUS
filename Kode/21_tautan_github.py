"""Buat indeks tautan GitHub untuk data dan seluruh skrip R yang dipublikasikan."""
from pathlib import Path
import subprocess,json
from urllib.parse import quote
root=Path.cwd();repo='https://github.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS'
tracked=subprocess.check_output(['git','ls-files','-z']).decode().split('\0')
entries=[]
for path in sorted(p for p in tracked if p and (p.startswith('Data/') or (p.startswith('Kode/') and p.endswith('.R')))):
 assert (root/path).is_file()
 entries.append({'path':path,'jenis':'Skrip R' if path.endswith('.R') else 'Data/dokumen','lihat':repo+'/blob/main/'+quote(path,safe='/'),'unduh':'https://raw.githubusercontent.com/caroldupinopereira-cmyk/ANALISIS-DAN-OPTIMASI-SISTEM-BERDASARKAN-STUDI-KASUS/main/'+quote(path,safe='/')})
manifest={'repositori':repo,'branch':'main','entries':entries}
(root/'Laporan/tautan_github.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
md=['# Tautan dataset dan seluruh skrip R','',f'[Buka repositori GitHub]({repo})','', 'Klik **Lihat** untuk halaman berkas di GitHub atau **Unduh** untuk berkas asli. CSV kecil dapat dipratinjau; JSON/CSV besar dan RDS mungkin harus diunduh. RDS dibuka di R dengan `readRDS()`. Log bank mentah yang memuat identitas tidak dipublikasikan.','']
for kind,title in [('Data/dokumen','Dataset dan dokumen pendukung'),('Skrip R','Seluruh skrip R')]:
 md += ['## '+title,'','| Berkas | Lihat | Unduh |','| --- | --- | --- |']
 for e in entries:
  if e['jenis']==kind:md.append(f"| {e['path']} | [Lihat]({e['lihat']}) | [Unduh]({e['unduh']}) |")
 md.append('')
(root/'Laporan/TAUTAN_GITHUB.md').write_text('\n'.join(md),encoding='utf8')
print('Indeks:',sum(e['jenis']=='Data/dokumen' for e in entries),'data/dokumen;',sum(e['jenis']=='Skrip R' for e in entries),'skrip R.')

readme=root/'README.md'
text=readme.read_text(encoding='utf8')
start='<!-- BEGIN GITHUB LINKS -->';end='<!-- END GITHUB LINKS -->'
index='\n'.join(md[2:])
block=start+'\n## Tautan GitHub dataset dan skrip R\n\n'+index+'\n'+end
if start in text:
 a=text.index(start);b=text.index(end,a)+len(end);text=text[:a]+block+text[b:]
else:text+='\n\n'+block+'\n'
readme.write_text(text,encoding='utf8')
