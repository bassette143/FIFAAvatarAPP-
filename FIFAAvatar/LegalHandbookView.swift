//
//  LegalHandbookView.swift
//  FIFAAvatar
//
//  Created by Griselda Bassette on 11/19/25.
//
import SwiftUI
import PDFKit

struct LegalHandbookView: View {
    var body: some View {
        PDFViewerView(pdfName: "FIFA Legal Handbook 2025_EN")
            .navigationTitle("FIFA Legal Handbook")
            .navigationBarTitleDisplayMode(.inline)
    }
}

struct PDFViewerView: UIViewRepresentable {
    let pdfName: String

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true

        if let url = Bundle.main.url(forResource: pdfName, withExtension: "pdf"),
           let document = PDFDocument(url: url) {
            pdfView.document = document
        }

        return pdfView
    }

    func updateUIView(_ uiView: PDFView, context: Context) {}
}

