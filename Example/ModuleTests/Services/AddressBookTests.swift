//
//  AddressBookTests.swift
//  ExampleServicesTests
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

import ExampleServices
import ExampleStore
import ExampleTestSupport
import Testing

// The reader's saved addresses: an edit replaces the address where it stands, and a deleted one
// stays deleted.
struct AddressBookTests {
    @Test("An edited address keeps its place in the list")
    func editedAddressKeepsItsPlace() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let book = AddressBook(store: store)
        let home = try #require(book.addresses.first)
        let moved = Address(
            id: home.id,
            label: home.label,
            street: "14 Orbit Way",
            city: home.city,
            postcode: home.postcode
        )

        book.update(moved)

        #expect(book.addresses.first == moved)
        #expect(book.addresses.count == Address.samples.count)
    }

    @Test("A deleted address is still gone after the next launch")
    func deletedAddressStaysDeleted() throws {
        let store = TestStore.make()
        defer {
            store.clearAll()
        }
        let book = AddressBook(store: store)
        let home = try #require(book.addresses.first)

        book.delete(home)

        #expect(!book.addresses.contains(home))
        #expect(!AddressBook(store: store).addresses.contains(home))
    }
}
