import ComposableArchitecture
import Foundation

@Reducer
struct AccountFeature {
    @ObservableState
    struct State: Equatable {
        var name: String = ""
        var email: String = ""
        var password: String = ""
        var currentUser: AppUser?
        var phase: ViewPhase = .idle
        var message: String?
    }

    enum Action: Equatable {
        case onAppear
        case nameChanged(String)
        case emailChanged(String)
        case passwordChanged(String)
        case registerTapped
        case loginTapped
        case logoutTapped
        case authResponse(Result<AppUser, ServiceError>)
        case meResponse(Result<AppUser, ServiceError>)
    }

    @Dependency(\.marketplaceClient) var marketplaceClient

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                state.phase = .loading
                return .run { send in
                    do {
                        let me = try await marketplaceClient.me()
                        await send(.meResponse(.success(me)))
                    } catch let error as ServiceError {
                        await send(.meResponse(.failure(error)))
                    } catch {
                        await send(.meResponse(.failure(.networkError("Belum login."))))
                    }
                }

            case let .nameChanged(value):
                state.name = value
                return .none

            case let .emailChanged(value):
                state.email = value
                return .none

            case let .passwordChanged(value):
                state.password = value
                return .none

            case .registerTapped:
                state.phase = .loading
                return .run { [name = state.name, email = state.email, password = state.password] send in
                    do {
                        let user = try await marketplaceClient.register(name, email, password)
                        await send(.authResponse(.success(user)))
                    } catch let error as ServiceError {
                        await send(.authResponse(.failure(error)))
                    } catch {
                        await send(.authResponse(.failure(.networkError("Register gagal."))))
                    }
                }

            case .loginTapped:
                state.phase = .loading
                return .run { [email = state.email, password = state.password] send in
                    do {
                        let user = try await marketplaceClient.login(email, password)
                        await send(.authResponse(.success(user)))
                    } catch let error as ServiceError {
                        await send(.authResponse(.failure(error)))
                    } catch {
                        await send(.authResponse(.failure(.networkError("Login gagal."))))
                    }
                }

            case .logoutTapped:
                marketplaceClient.logout()
                state.currentUser = nil
                state.phase = .loaded
                state.message = "Logout berhasil."
                return .none

            case let .authResponse(.success(user)):
                state.currentUser = user
                state.phase = .loaded
                state.message = "Selamat datang, \(user.name)."
                return .none

            case let .authResponse(.failure(error)):
                state.phase = .failed(error.localizedDescription)
                state.message = error.localizedDescription
                return .none

            case let .meResponse(.success(user)):
                state.currentUser = user
                state.phase = .loaded
                return .none

            case .meResponse(.failure):
                state.phase = .loaded
                if state.currentUser == nil {
                    state.message = "Belum login."
                }
                return .none
            }
        }
    }
}
