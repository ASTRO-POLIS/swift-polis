//===----------------------------------------------------------------------===//
//  PolisManufacturer.swift
//===----------------------------------------------------------------------===//
//
// This source file is part of the ASTRO-POLIS open source project
//
// Copyright (c) 2021-2026 Tuparev Technologies and the ASTRO-POLIS project
// authors.
// Licensed under MIT License Modern Variant
//
// See LICENSE for license information
// See CONTRIBUTORS.md for the list of ASTRO-POLIS project authors
//
// SPDX-License-Identifier: MIT-Modern-Variant
//
//===----------------------------------------------------------------------===//


import Foundation

/// A type that encapsulates basic information about the manufacturer.
///
/// Every provider is free to implement it's own handling of lists of manufacturers, but we highly recommend that all manufacturer information is managed in a single,
/// possibly manually maintained, cache. This will help client applications to display unique information and avoid "almost the same" information being found multiple
/// times. It is preferable and better for the community as a whole if manufacturers maintain their product catalogues themselves.
///
/// It is important that POLIS Providers guarantee the uniqueness of manufacturers and their products. This is not required by the standard, but it is strongly
/// recommended and makes the experience better for everyone.
public struct PolisManufacturer: Codable, Identifiable, Equatable, Sendable {
    /// Makes `PolisManufacturer` uniquely identifiable.
    public var identity: PolisIdentity

    public var id: UUID { identity.id }

    /// The fully qualified URL of the service provider, e.g. https://www.celestron.com
    public var url: URL?

    /// The point-of-contact for the manufacturer.
    public var contact: PolisPerson?

    public var addresses: [PolisPlaceOnEarth]?

    public var communication: PolisCommunicationChannel?

    public init(identity: PolisIdentity,
                url: URL?                                 = nil,
                contact: PolisPerson?                     = nil,
                addresses: [PolisPlaceOnEarth]?           = nil,
                communication: PolisCommunicationChannel? = nil) {
        self.identity      = identity
        self.url           = url
        self.contact       = contact
        self.addresses     = addresses
        self.communication = communication
    }
}

//MARK: - Manufacturer information
extension PolisManufacturer {
    enum CodingKeys: String, CodingKey {
        case identity
        case url
        case contact
        case addresses
        case communication
    }
}
