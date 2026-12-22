"""Bangun notebook R terisi output dan HTML mandiri dari eksekusi aktual."""
from pathlib import Path
import json,base64,html
root=Path.cwd();out=root/'Laporan'
results=json.loads((out/'output_cells_R.json').read_text(encoding='utf8'))
identity=json.loads((out/'identitas.json').read_text(encoding='utf8'))
intro=f"# Notebook Operasi Riset\n\n{identity['nama']} — NIM {identity['nim']}\n\n{identity['institusi']}\n\nDosen: {identity['dosen']}\n\nKode R dan output aktual. Parameter tugas, data sekunder, dan asumsi armada tetap dibedakan. Jalankan dari folder utama proyek. Notebook ini memerlukan kernel R jika dieksekusi melalui Jupyter; kode juga dapat dijalankan di RStudio. HTML dapat dibuka langsung tanpa kernel."
cells=[dict(cell_type='markdown',metadata={},source=intro)]
body=[f'<h1>Notebook Operasi Riset</h1><p>{html.escape(identity["nama"])} · {identity["nim"]}</p><p>{html.escape(identity["institusi"])}<br>Dosen: {html.escape(identity["dosen"])}</p><p>Kode R dan output aktual. Parameter tugas, data sekunder, dan asumsi armada dibedakan. Urutan tampilan menurut metode; hasil direkam dari eksekusi skrip. Fungsi pendukung dimuat oleh skrip terkait. Baris panjang dapat digulir pada layar.</p>']
links=json.loads((out/'tautan_github.json').read_text(encoding='utf8'))
link_md=['## Tautan GitHub',f"[Repositori proyek]({links['repositori']})",'']
link_html=['<nav><h2>Tautan dataset dan seluruh skrip R</h2><p><a href="'+links['repositori']+'">Buka repositori proyek</a></p><p>Lihat membuka GitHub; Unduh membuka berkas asli. Berkas besar dan RDS mungkin harus diunduh.</p><ul>']
for e in links['entries']:
 link_md.append(f"- [{e['path']}]({e['lihat']}) · [Unduh]({e['unduh']})")
 link_html.append('<li><a href="'+e['lihat']+'">'+html.escape(e['path'])+'</a> · <a href="'+e['unduh']+'">Unduh</a></li>')
link_html.append('</ul></nav>');body += link_html
cells.append(dict(cell_type='markdown',metadata={},source='\n'.join(link_md)))
for path,res in results.items():
 n=res['execution_count'];source=(root/path).read_text(encoding='utf-8-sig').rstrip();outputs=[]
 if res['text']:outputs.append(dict(output_type='stream',name='stdout',text=res['text']+'\n'))
 images=[]
 for im in res['images']:
  data=base64.b64encode((root/im).read_bytes()).decode()
  outputs.append(dict(output_type='display_data',metadata={},data={'image/png':data,'text/plain':[Path(im).name]}))
  images.append(f'<figure><img src="data:image/png;base64,{data}" alt="{html.escape(im)}"><figcaption>{html.escape(im)}</figcaption></figure>')
 if not outputs:outputs=[dict(output_type='stream',name='stdout',text='Selesai tanpa output teks; fungsi/objek telah tersedia.\n')]
 cells += [dict(cell_type='markdown',metadata={},source='## ['+path+']('+links['repositori']+'/blob/main/'+path+')'),dict(cell_type='code',execution_count=n,metadata={},source=source,outputs=outputs)]
 body += [f'<section id="cell-{n}"><h2><a href="{links['repositori']+'/blob/main/'+path}">{html.escape(path)}</a></h2><div class="label">In [{n}] · R</div><details open><summary>Kode — klik untuk melipat/membuka</summary><pre class="input"><code>{html.escape(source)}</code></pre></details><div class="label out">Out [{n}]</div><pre class="output">{html.escape(res["text"] or "Selesai tanpa output teks; fungsi/objek telah tersedia.")}</pre>'+''.join(images)+'</section>']
nb=dict(nbformat=4,nbformat_minor=5,metadata={'kernelspec':{'display_name':'R','language':'R','name':'ir'},'language_info':{'name':'R','version':'4.5.2'},'execution_note':'Output direkam melalui source() pada Rscript dari folder proyek, bukan kernel Jupyter.'},cells=cells)
(out/'Notebook_Operasi_Riset.ipynb').write_text(json.dumps(nb,ensure_ascii=False,indent=1),encoding='utf8')
style='''body{font:16px/1.55 system-ui,sans-serif;max-width:1100px;margin:40px auto;padding:0 24px;color:#183049;background:#fff}h1{font-size:32px}h2{font-size:19px;overflow-wrap:anywhere}section{margin:42px 0;border-top:1px solid #d5dde5;padding-top:14px}.label{font:600 14px monospace;color:#245879;margin:10px 0}.out{color:#875319}pre{font:13px/1.55 Consolas,monospace;padding:16px;border:1px solid #d2dbe4;border-radius:5px;overflow:auto;tab-size:2}.input{background:#f3f6fa;max-height:600px}.output{background:#fff}summary{cursor:pointer;color:#245879}img{max-width:100%;height:auto;max-height:780px;object-fit:contain}figure{margin:24px 0;padding:12px;border:1px solid #e0e5ea}figcaption{font-size:12px;overflow-wrap:anywhere;color:#536575}@media print{body{max-width:none;margin:0}pre{white-space:pre-wrap;overflow-wrap:anywhere;max-height:none!important}details{display:block}section{break-before:page}}'''
(out/'Notebook_Operasi_Riset.html').write_text('<!doctype html><html lang="id"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Notebook Operasi Riset — Carol Dupino Pereira</title><style>'+style+'</style>'+''.join(body)+'</html>',encoding='utf8')
assert len([c for c in cells if c['cell_type']=='code'])==16
print('Notebook HTML dan IPYNB: 16 cell dengan output aktual.')
