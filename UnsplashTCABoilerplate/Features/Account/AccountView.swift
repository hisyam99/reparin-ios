import ComposableArchitecture
import SwiftUI

struct AccountView: View {
    let store: StoreOf<AccountFeature>
    var enableAutoLoad: Bool = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile") {
                    if let user = store.currentUser {
                        LabeledContent("Name", value: user.name)
                        LabeledContent("Email", value: user.email)
                    } else {
                        Text("Belum login.")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Authentication") {
                    TextField(
                        "Nama",
                        text: Binding(
                            get: { store.name },
                            set: { store.send(.nameChanged($0)) }
                        )
                    )
                    TextField(
                        "Email",
                        text: Binding(
                            get: { store.email },
                            set: { store.send(.emailChanged($0)) }
                        )
                    )
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    SecureField(
                        "Password",
                        text: Binding(
                            get: { store.password },
                            set: { store.send(.passwordChanged($0)) }
                        )
                    )

                    Button("Register") { store.send(.registerTapped) }
                    Button("Login") { store.send(.loginTapped) }
                    Button("Logout", role: .destructive) { store.send(.logoutTapped) }
                }

                if let message = store.message {
                    Section("Info") {
                        Text(message)
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle("Account")
            .task {
                guard enableAutoLoad else { return }
                store.send(.onAppear)
            }
        }
    }
}

#Preview("Account - Logged In") {
    var state = AccountFeature.State()
    state.currentUser = PreviewFixtures.user
    state.phase = .loaded
    state.message = "Selamat datang, \(PreviewFixtures.user.name)."

    let store = Store(initialState: state) {
        AccountFeature()
    }
    return AccountView(store: store, enableAutoLoad: false)
}
