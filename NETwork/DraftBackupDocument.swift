import SwiftUI
import UniformTypeIdentifiers

struct DraftBackupDocument: FileDocument {
    static var readableContentTypes: [UTType] {
        [.json]
    }

    var drafts: [Draft]

    init(drafts: [Draft] = []) {
        self.drafts = drafts
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            drafts = []
            return
        }

        drafts = try JSONDecoder().decode([Draft].self, from: data)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(drafts)
        return FileWrapper(regularFileWithContents: data)
    }
}
