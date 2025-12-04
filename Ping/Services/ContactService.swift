import Contacts

class ContactService {
    private let store = CNContactStore()
    
    func requestAccess() async -> Bool {
        await withCheckedContinuation { continuation in
            store.requestAccess(for: .contacts) { granted, _ in
                continuation.resume(returning: granted)
            }
        }
    }
    
    func fetchContacts() async -> [Contact] {
        return await Task.detached(priority: .userInitiated) { [store] in
            
            let keys: [CNKeyDescriptor] = [
                CNContactGivenNameKey as CNKeyDescriptor,
                CNContactFamilyNameKey as CNKeyDescriptor,
                CNContactPhoneNumbersKey as CNKeyDescriptor
            ]
            
            let request = CNContactFetchRequest(keysToFetch: keys)
            
            var results: [Contact] = []
            
            var index = 0
            
            do {
                try store.enumerateContacts(with: request) { contact, _ in
                    for number in contact.phoneNumbers {
                        let raw = number.value.stringValue
                        let normalized = normalizePhone(raw)
                        let id = "\(normalized)-\(index)"
                        index += 1
                        
                        results.append(
                            Contact(
                                id: id,
                                phone: normalized,
                                givenName: contact.givenName,
                                familyName: contact.familyName,
                                isOnPing: false // TEMP: until Firebase matching exists
                            )
                        )
                    }
                }
            } catch {
                print("Error fetching contacts: \(error)")
            }
            
            return results
            
        }.value
    }
}

private func normalizePhone(_ number: String) -> String {
    let allowed = "+0123456789"
    return number.filter { allowed.contains($0) }
}

