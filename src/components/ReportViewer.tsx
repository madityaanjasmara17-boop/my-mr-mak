import { useEffect, useRef, useState } from 'react'
import { api, desktopState, isDesktop } from '../desktop/client'
import type { Preview } from '../desktop/types'
import MarkdownDocument, { MarkdownView } from './MarkdownDocument'
import { ZoomImage } from './ImagePreview'
import { downloadImage } from '../lib/download'
import ReportFrame from './ReportFrame'

export default function ReportViewer({ url, title, relativePath }: { url: string; title: string; relativePath: string }) {
  const cleanPath = relativePath.split(/[?#]/)[0]
  const markdown = /\.md$/i.test(cleanPath)
  const image = /\.(png|jpe?g|gif|webp|svg|bmp)$/i.test(cleanPath)
  const pdf = /\.pdf$/i.test(cleanPath)
  const [file, setFile] = useState<Preview | null>(null)
  const [error, setError] = useState('')
  const [available, setAvailable] = useState(false)
  const [loaded, setLoaded] = useState(false)
  const [liveVersion, setLiveVersion] = useState(0)
  const paint = useRef(0)

  const reveal = () => {
    cancelAnimationFrame(paint.current)
    paint.current = requestAnimationFrame(() => { paint.current = requestAnimationFrame(() => setLoaded(true)) })
  }

  // Realtime file watcher sync: if an agent updates this tab's file on disk
  // (e.g. execution-log.md, execution-plan.md, gdd.html), reload immediately.
  useEffect(() => {
    const normalized = cleanPath.replace(/\\/g, '/').toLowerCase()
    const onFileChanged = (event: Event) => {
      const changed = String((event as CustomEvent<{ path?: string }>).detail?.path || '').replace(/\\/g, '/').toLowerCase()
      if (!changed || changed === normalized || normalized.endsWith('/' + changed)) {
        setLiveVersion(v => v + 1)
      }
    }
    window.addEventListener('mrmak-workspace-file-changed', onFileChanged)
    return () => window.removeEventListener('mrmak-workspace-file-changed', onFileChanged)
  }, [cleanPath])

  const versionedUrl = liveVersion > 0
    ? `${url}${url.includes('?') ? '&' : '?'}v=${liveVersion}`
    : url

  useEffect(() => {
    const controller = new AbortController()
    if (markdown && isDesktop) {
      api<Preview>(`/preview?path=${encodeURIComponent(`${desktopState().repo}/${cleanPath}`)}`)
        .then(value => { if (!controller.signal.aborted) { setError(''); setFile(value) } })
        .catch(reason => { if (!controller.signal.aborted) setError(String(reason.message || reason)) })
    } else {
      fetch(versionedUrl, { method: markdown ? 'GET' : 'HEAD', cache: 'no-store', signal: controller.signal }).then(async response => {
        if (!response.ok) throw new Error(`Page unavailable (${response.status}).`)
        if (controller.signal.aborted) return
        setError('')
        setAvailable(true)
        if (markdown) setFile({ name: title, path: cleanPath, kind: 'text', size: 0, text: await response.text(), url: versionedUrl })
      }).catch(reason => { if (!controller.signal.aborted) setError(String(reason.message || reason)) })
    }
    return () => { controller.abort(); cancelAnimationFrame(paint.current) }
  }, [versionedUrl, title, cleanPath, markdown])

  if (error) return <div className="report-error"><strong>{title}</strong><p>{error}</p><a href={url} target="_blank" rel="noreferrer">Open source file</a></div>
  if (markdown) return file ? isDesktop ? <MarkdownDocument key={`${file.path}:${file.revision ?? liveVersion}`} file={file} /> : <div className="markdown-reader"><MarkdownView text={file.text || ''} baseUrl={versionedUrl} /></div> : <div className="report-loading">Opening document…</div>
  if (image) return <div className="report-image"><nav><span>{title}</span><a href={url} target="_blank" rel="noreferrer">Open original</a><a href={url} onClick={event => { event.preventDefault(); void downloadImage(url).catch(reason => setError(reason.message)) }}>Download</a></nav><ZoomImage src={versionedUrl} alt={title} /></div>
  if (pdf) {
    const fileName = cleanPath.split('/').pop() || 'gdd.pdf'
    return <div className="report-pdf" aria-busy={!available}>
      <nav className="report-pdf-bar">
        <span className="report-pdf-title"><strong>{title}</strong><code>{fileName}</code></span>
        <div className="report-pdf-actions">
          <a href={url} target="_blank" rel="noreferrer">Open in new tab</a>
          <a href={url} download={fileName}>Download PDF</a>
        </div>
      </nav>
      {available ? (
        <iframe
          key={versionedUrl}
          src={versionedUrl}
          title={title}
          className="report-pdf-frame"
          onError={() => setError('This PDF could not be displayed inline.')}
        />
      ) : (
        <div className="report-loading" role="status">Opening PDF…</div>
      )}
    </div>
  }
  const ready = available && loaded
  return <div className="report-document" aria-busy={!ready}>
    <ReportFrame url={versionedUrl} title={title} className={`report-frame${ready ? ' loaded' : ''}`} sandbox={isDesktop ? 'allow-scripts allow-same-origin allow-forms allow-popups allow-downloads' : undefined} onLoad={reveal} onError={() => setError('This page could not be loaded.')} />
    {!ready && <div className="report-loading" role="status">Opening report…</div>}
  </div>
}
