import Foundation
import Security

public struct CodeSignatureMetadata: Equatable, Sendable {
    public let publisher: String?
    public let teamIdentifier: String?
    public let isSigned: Bool

    public init(publisher: String?, teamIdentifier: String?, isSigned: Bool) {
        self.publisher = publisher
        self.teamIdentifier = teamIdentifier
        self.isSigned = isSigned
    }
}

public protocol CodeSignatureProviding: Sendable {
    func signatureMetadata(for url: URL) async -> CodeSignatureMetadata
}

public final class CodeSignatureProvider: CodeSignatureProviding, @unchecked Sendable {
    public init() {}

    public func signatureMetadata(for url: URL) async -> CodeSignatureMetadata {
        await Task.detached(priority: .utility) {
            var staticCode: SecStaticCode?
            let createStatus = SecStaticCodeCreateWithPath(url as CFURL, SecCSFlags(), &staticCode)
            guard createStatus == errSecSuccess, let staticCode else {
                return CodeSignatureMetadata(publisher: nil, teamIdentifier: nil, isSigned: false)
            }

            var signingInformation: CFDictionary?
            let infoStatus = SecCodeCopySigningInformation(
                staticCode,
                SecCSFlags(rawValue: kSecCSSigningInformation),
                &signingInformation
            )
            guard infoStatus == errSecSuccess,
                  let dictionary = signingInformation as? [String: Any] else {
                return CodeSignatureMetadata(publisher: nil, teamIdentifier: nil, isSigned: false)
            }

            let teamIdentifier = dictionary[kSecCodeInfoTeamIdentifier as String] as? String
            let certificates = dictionary[kSecCodeInfoCertificates as String] as? [SecCertificate]
            let publisher = certificates?
                .compactMap { SecCertificateCopySubjectSummary($0) as String? }
                .first

            return CodeSignatureMetadata(
                publisher: publisher,
                teamIdentifier: teamIdentifier,
                isSigned: true
            )
        }.value
    }
}
