import Foundation
import UIKit

enum PDFExporter {
    static func export(report: WorkReport) -> URL? {
        let pageWidth: CGFloat = 595
        let pageHeight: CGFloat = 842
        let margin: CGFloat = 32
        let printableWidth = pageWidth - margin * 2

        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("RapportoFibra-\(UUID().uuidString).pdf")

        do {
            try renderer.writePDF(to: url) { context in
                var currentY: CGFloat = margin
                context.beginPage()

                let titleAttributes: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 20)]
                let bodyAttributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 12)]

                func newPageIfNeeded(_ requiredHeight: CGFloat) {
                    if currentY + requiredHeight > pageHeight - margin {
                        context.beginPage()
                        currentY = margin
                    }
                }

                let title = "Rapporto Lavorativo Posa Fibra"
                title.draw(in: CGRect(x: margin, y: currentY, width: printableWidth, height: 28), withAttributes: titleAttributes)
                currentY += 34

                let lines = report.summaryText.components(separatedBy: "\n")
                for line in lines {
                    newPageIfNeeded(18)
                    let attributed = NSAttributedString(string: line, attributes: bodyAttributes)
                    let rect = attributed.boundingRect(with: CGSize(width: printableWidth, height: .greatestFiniteMagnitude), options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
                    attributed.draw(in: CGRect(x: margin, y: currentY, width: printableWidth, height: ceil(rect.height)))
                    currentY += max(18, ceil(rect.height) + 2)
                }
            }
            return url
        } catch {
            print("Errore esportazione PDF: \(error)")
            return nil
        }
    }
}
