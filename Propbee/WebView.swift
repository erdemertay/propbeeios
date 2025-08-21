//
//  WebView.swift
//  Propbee
//
//  Created by Sinan Uçar on 19.06.2025.
//

import SwiftUI
import WebKit

struct WebView: UIViewRepresentable {
    let urlString: String
    @Binding var reloadTrigger: UUID
    
    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            if message.name == "excelGenerated", let base64 = message.body as? String {
                saveAndShareExcel(base64: base64, fileName: "generated_excel.xls")
            }
            else if message.name == "pdfGenerated", let base64 = message.body as? String {
                saveAndShareExcel(base64: base64, fileName: "generated_pdf.pdf")
            }
        }
        
        private func saveAndShareExcel(base64: String, fileName: String) {
            guard let data = Data(base64Encoded: base64) else { return }
            
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
            
            do {
                try data.write(to: tempURL)
                
                DispatchQueue.main.async {
                    let activityVC = UIActivityViewController(activityItems: [tempURL], applicationActivities: nil)
                    // iPad için popover presentation controller ayarları
                    if UIDevice.current.userInterfaceIdiom == .pad {
                        if let popover = activityVC.popoverPresentationController {
                            popover.sourceView = UIApplication.shared.connectedScenes
                                .compactMap { $0 as? UIWindowScene }
                                .first?.windows.first?.rootViewController?.view
                            popover.sourceRect = CGRect(
                                x: UIScreen.main.bounds.width / 2,
                                y: UIScreen.main.bounds.height / 2,
                                width: 1,
                                height: 1
                            )
                            popover.permittedArrowDirections = []
                        }
                    }
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let rootVC = scene.windows.first?.rootViewController {
                        rootVC.present(activityVC, animated: true)
                    }
                }
            } catch {
                print("File save failed: \(error)")
            }
        }
        
        func webView(_ webView: WKWebView,
                     decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {

            if let url = navigationAction.request.url,
               url.path.contains("Files/Download") == true {
            
                decisionHandler(.cancel)

                // İndir ve paylaş
                downloadFileRespectingContentDisposition(from: url)
                return
            }
            
            if let url = navigationAction.request.url {
                let fileExtensions = ["pdf", "zip", "docx", "xlsx", "csv"]
                if fileExtensions.contains(url.pathExtension) {
                  
                    UIApplication.shared.open(url)
                    decisionHandler(.cancel)
                    return
                }
            }
            decisionHandler(.allow)
        }
        
        func downloadFileRespectingContentDisposition(from url: URL) {
            let task = URLSession.shared.downloadTask(with: url) { tempURL, response, error in
                guard let tempURL = tempURL, let httpResponse = response as? HTTPURLResponse else {
                    print("İndirme hatası: \(error?.localizedDescription ?? "bilinmiyor")")
                    return
                }

                // Content-Disposition başlığı
                var suggestedFileName = "dosya"

                if let contentDisposition = httpResponse.allHeaderFields["Content-Disposition"] as? String,
                   let filename = self.filenameFromContentDisposition(contentDisposition) {
                    suggestedFileName = filename
                }

                // Dosyayı kalıcı/isimli kopyala
                let destinationURL = FileManager.default.temporaryDirectory.appendingPathComponent(suggestedFileName)
                try? FileManager.default.removeItem(at: destinationURL) // aynı isim varsa sil
                do {
                    try FileManager.default.copyItem(at: tempURL, to: destinationURL)
                } catch {
                    print("Kopyalama hatası: \(error)")
                    return
                }

                // Paylaşım
                DispatchQueue.main.async {
                    let activityVC = UIActivityViewController(activityItems: [destinationURL], applicationActivities: nil)
                    // iPad için popover presentation controller ayarları
                    if UIDevice.current.userInterfaceIdiom == .pad {
                        if let popover = activityVC.popoverPresentationController {
                            popover.sourceView = UIApplication.shared.connectedScenes
                                .compactMap { $0 as? UIWindowScene }
                                .first?.windows.first?.rootViewController?.view
                            popover.sourceRect = CGRect(
                                x: UIScreen.main.bounds.width / 2,
                                y: UIScreen.main.bounds.height / 2,
                                width: 1,
                                height: 1
                            )
                            popover.permittedArrowDirections = []
                        }
                    }
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let rootVC = scene.windows.first?.rootViewController {
                        rootVC.present(activityVC, animated: true)
                    }
                }
            }

            task.resume()
        }
        func filenameFromContentDisposition(_ header: String) -> String? {
            // örnek: attachment; filename="report_2025.xlsx"
            let regex = try! NSRegularExpression(pattern: #"filename="?([^"]+)"?"#)
            if let match = regex.firstMatch(in: header, options: [], range: NSRange(header.startIndex..., in: header)),
               let range = Range(match.range(at: 1), in: header) {
                return String(header[range])
            }
            return nil
        }
        
        var parent: WebView
        
        init(parent: WebView) {
            self.parent = parent
        }
    }
    
    
    
    
    func downloadFile(from url: URL) {
        let task = URLSession.shared.downloadTask(with: url) { tempURL, _, _ in
            guard let tempURL = tempURL else { return }
            DispatchQueue.main.async {
                let activityVC = UIActivityViewController(activityItems: [tempURL], applicationActivities: nil)
                if UIDevice.current.userInterfaceIdiom == .pad {
                    if let popover = activityVC.popoverPresentationController {
                        popover.sourceView = UIApplication.shared.connectedScenes
                            .compactMap { $0 as? UIWindowScene }
                            .first?.windows.first?.rootViewController?.view
                        popover.sourceRect = CGRect(
                            x: UIScreen.main.bounds.width / 2,
                            y: UIScreen.main.bounds.height / 2,
                            width: 1,
                            height: 1
                        )
                        popover.permittedArrowDirections = []
                    }
                }
                if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let rootVC = scene.windows.first?.rootViewController {
                    rootVC.present(activityVC, animated: true)
                }
            }
        }
        task.resume()
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let contentController = WKUserContentController()
        contentController.add(context.coordinator, name: "pdfGenerated")
        contentController.add(context.coordinator, name: "excelGenerated")
        
        let config = WKWebViewConfiguration()
        config.userContentController = contentController
        
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.customUserAgent = "PropBeeMobileApp"
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        if let url = URL(string: urlString) {
            let request = URLRequest(url: url)
            webView.load(request)
        }
    }
    
}
