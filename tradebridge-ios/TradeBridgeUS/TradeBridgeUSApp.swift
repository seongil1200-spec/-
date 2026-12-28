import SwiftUI
import SafariServices
import UIKit

@main
struct TradeBridgeUSApp: App {
    var body: some Scene { WindowGroup { RootView() } }
}

enum Language: String, CaseIterable, Identifiable {
    case en, ko, es
    var id: String { rawValue }
    var label: String {
        switch self { case .en: return "English"; case .ko: return "한국어"; case .es: return "Español" }
    }
    static var system: Language {
        Language(rawValue: Locale.current.language.languageCode?.identifier ?? "en") ?? .en
    }
    func t(_ en: String, _ ko: String, _ es: String) -> String {
        switch self { case .en: return en; case .ko: return ko; case .es: return es }
    }
}

enum TradeBridgeLink {
    static let host = "tradebridge-us-preview.noba-llc-1293.chatgpt.site"
    static func page(_ path: String = "/", language: Language) -> URL {
        var parts = URLComponents()
        parts.scheme = "https"
        parts.host = host
        parts.path = path
        parts.queryItems = [URLQueryItem(name: "lang", value: language.rawValue)]
        return parts.url!
    }
    static var signIn: URL {
        var parts = URLComponents()
        parts.scheme = "https"
        parts.host = host
        parts.path = "/signin-with-chatgpt"
        parts.queryItems = [URLQueryItem(name: "return_to", value: "/")]
        return parts.url!
    }
}

private let forest = Color(red: 0.055, green: 0.23, blue: 0.19)
private let lime = Color(red: 0.79, green: 0.91, blue: 0.39)

struct BrowserDestination: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

struct SystemBrowser: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controller = SFSafariViewController(url: url)
        controller.preferredControlTintColor = UIColor(red: 0.055, green: 0.23, blue: 0.19, alpha: 1)
        controller.dismissButtonStyle = .done
        return controller
    }
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}

struct RootView: View {
    @AppStorage("language") private var languageCode = Language.system.rawValue
    @State private var browser: BrowserDestination?
    @State private var tab = 0
    @Environment(\.openURL) private var openURL
    private var lang: Language { Language(rawValue: languageCode) ?? .en }

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack { home }
                .tabItem { Label(lang.t("Jobs", "일자리", "Empleos"), systemImage: "briefcase") }
                .tag(0)
            NavigationStack { Workbench(lang: lang, browse: { show(TradeBridgeLink.page(language: lang)) }) }
                .tabItem { Label(lang.t("My tools", "구직 도구", "Mis herramientas"), systemImage: "wrench.and.screwdriver") }
                .tag(1)
            NavigationStack { account }
                .tabItem { Label(lang.t("Account", "계정", "Cuenta"), systemImage: "person.crop.circle") }
                .tag(2)
        }
        .tint(forest)
        .preferredColorScheme(.light)
        .sheet(item: $browser) { destination in
            SystemBrowser(url: destination.url).ignoresSafeArea()
        }
    }

    private func show(_ url: URL) { browser = BrowserDestination(url: url) }

    private var home: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 14) {
                    Image(systemName: "hammer.fill").font(.title2).foregroundStyle(lime)
                    Text(lang.t("Find your next opportunity.", "다음 일자리를 찾아보세요.", "Encuentra tu próxima oportunidad."))
                        .font(.largeTitle.bold()).foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(lang.t("Construction and skilled trades across the United States.",
                                "미국 전역의 건설 및 숙련 기술직 구인구직.",
                                "Construcción y oficios especializados en Estados Unidos."))
                        .font(.body).foregroundStyle(.white.opacity(0.85))
                    Button { show(TradeBridgeLink.page(language: lang)) } label: {
                        HStack {
                            Text(lang.t("Browse real jobs", "채용 정보 찾기", "Buscar empleos")).font(.headline)
                            Spacer()
                            Image(systemName: "arrow.right")
                        }.frame(maxWidth: .infinity).padding(16).foregroundStyle(forest)
                            .background(lime, in: RoundedRectangle(cornerRadius: 14))
                    }.buttonStyle(.plain)
                }
                .padding(22)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(forest, in: RoundedRectangle(cornerRadius: 26))

                Text(lang.t("Get started", "시작하기", "Comenzar")).font(.headline)
                VStack(spacing: 12) {
                    actionRow(lang.t("Sign in or create an account", "로그인 / 회원가입", "Iniciar sesión o crear cuenta"),
                              detail: lang.t("Use your existing TradeBridge account", "기존 TradeBridge 계정 사용", "Usa tu cuenta de TradeBridge"),
                              icon: "person.crop.circle.badge.checkmark") { show(TradeBridgeLink.signIn) }
                    actionRow(lang.t("Hire talent", "기업 채용", "Contratar personal"),
                              detail: lang.t("Open marketplace to post and manage jobs", "사이트에서 채용공고 등록 및 관리", "Publica y gestiona ofertas en la plataforma"),
                              icon: "building.2") { show(TradeBridgeLink.page(language: lang)) }
                    actionRow(lang.t("Plan your next job", "구직 계획 세우기", "Planifica tu empleo"),
                              detail: lang.t("Offline notes and weekly pay estimate", "오프라인 메모 및 주급 계산", "Notas sin conexión y cálculo semanal"),
                              icon: "list.bullet.clipboard") { tab = 1 }
                }
            }
            .padding(20)
        }
        .navigationTitle("TradeBridge US").navigationBarTitleDisplayMode(.inline)
    }

    private func actionRow(_ title: String, detail: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 14) {
                Image(systemName: icon).font(.title2).foregroundStyle(forest)
                    .frame(width: 42, height: 42)
                    .background(lime.opacity(0.3), in: RoundedRectangle(cornerRadius: 13))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headline).foregroundStyle(.primary)
                    Text(detail).font(.subheadline).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
            }
            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 17))
        }.buttonStyle(.plain)
    }

    private var account: some View {
        List {
            Section(lang.t("Language", "언어", "Idioma")) {
                Picker(lang.t("App language", "앱 언어", "Idioma de la app"), selection: $languageCode) {
                    ForEach(Language.allCases) { Text($0.label).tag($0.rawValue) }
                }
            }
            Section(lang.t("Marketplace account", "구인구직 계정", "Cuenta de la plataforma")) {
                Button { show(TradeBridgeLink.signIn) } label: {
                    Label(lang.t("Sign in / Register", "로그인 / 회원가입", "Entrar / Registrarse"), systemImage: "person.crop.circle")
                }
                Button { show(TradeBridgeLink.page(language: lang)) } label: {
                    Label(lang.t("Open TradeBridge marketplace", "TradeBridge 구인구직 사이트", "Abrir plataforma TradeBridge"), systemImage: "globe")
                }
                Button { openURL(TradeBridgeLink.page(language: lang)) } label: {
                    Label(lang.t("Open in default browser", "기본 브라우저에서 열기", "Abrir en navegador predeterminado"), systemImage: "safari")
                }
            }
            Section(lang.t("Support & privacy", "지원 및 개인정보", "Ayuda y privacidad")) {
                webRow(lang.t("Help & support", "고객지원", "Ayuda"), icon: "questionmark.circle", path: "/support")
                webRow(lang.t("Privacy policy", "개인정보처리방침", "Política de privacidad"), icon: "hand.raised", path: "/privacy")
                webRow(lang.t("Terms of use", "이용약관", "Términos de uso"), icon: "doc.text", path: "/terms")
                webRow(lang.t("Delete TradeBridge account", "TradeBridge 계정 삭제", "Eliminar cuenta TradeBridge"), icon: "person.crop.circle.badge.minus", path: "/delete-account")
            }
        }.navigationTitle(lang.t("Account", "계정", "Cuenta"))
    }

    private func webRow(_ title: String, icon: String, path: String) -> some View {
        Button { show(TradeBridgeLink.page(path, language: lang)) } label: { Label(title, systemImage: icon) }
    }
}

struct Workbench: View {
    let lang: Language
    let browse: () -> Void
    @AppStorage("tradePreference") private var trade = ""
    @AppStorage("statePreference") private var state = ""
    @AppStorage("jobNotes") private var notes = ""
    @AppStorage("resumeReady") private var resumeReady = false
    @AppStorage("availabilityReady") private var availabilityReady = false
    @AppStorage("contactReady") private var contactReady = false
    @AppStorage("hourlyRate") private var rate = 30.0
    @AppStorage("regularHours") private var regular = 40.0
    @AppStorage("overtimeHours") private var overtime = 0.0
    @AppStorage("overtimeMultiplier") private var multiplier = 1.5
    @State private var confirmReset = false
    private enum Field: Hashable { case trade, state, notes, rate, regular, overtime, multiplier }
    @FocusState private var writing: Field?
    private var estimate: Double { PayMath.weekly(rate: rate, regular: regular, overtime: overtime, multiplier: multiplier) }

    var body: some View {
        Form {
            Section {
                Text(lang.t("Keep a private job-search plan on this device. Your notes are not sent to TradeBridge.",
                            "이 기기에 구직 계획을 저장합니다. 메모는 TradeBridge 서버에 전송하지 않습니다.",
                            "Guarda un plan de búsqueda privado en este dispositivo. Las notas no se envían a TradeBridge."))
                    .font(.footnote).foregroundStyle(.secondary)
                TextField(lang.t("Trade or role", "직종 / 희망 업무", "Oficio o puesto"), text: $trade).focused($writing, equals: .trade)
                TextField(lang.t("Preferred state", "희망 근무 지역", "Estado preferido"), text: $state).focused($writing, equals: .state)
                TextEditor(text: $notes)
                    .frame(minHeight: 100)
                    .focused($writing, equals: .notes)
                    .accessibilityLabel(lang.t("Private job notes", "개인 구직 메모", "Notas privadas"))
                Button { browse() } label: {
                    Label(lang.t("Go to job marketplace", "구인구직 사이트 열기", "Ir a la plataforma"), systemImage: "arrow.up.right")
                }
            } header: { Text(lang.t("Job-search plan", "구직 계획", "Plan de búsqueda")) }
            Section(lang.t("Before applying", "지원 준비", "Antes de postular")) {
                Toggle(lang.t("Résumé ready", "이력서 준비", "Currículum listo"), isOn: $resumeReady)
                Toggle(lang.t("Availability confirmed", "근무 가능 일정 확인", "Disponibilidad confirmada"), isOn: $availabilityReady)
                Toggle(lang.t("Contact information checked", "연락처 확인", "Datos de contacto revisados"), isOn: $contactReady)
            }
            Section {
                numberRow(lang.t("Hourly pay ($)", "시간당 급여 ($)", "Pago por hora ($)"), value: $rate, field: .rate)
                numberRow(lang.t("Regular hours", "일반 근무시간", "Horas normales"), value: $regular, field: .regular)
                numberRow(lang.t("Overtime hours", "초과 근무시간", "Horas extra"), value: $overtime, field: .overtime)
                numberRow(lang.t("Overtime multiplier", "초과근무 배율", "Multiplicador de horas extra"), value: $multiplier, field: .multiplier)
                VStack(alignment: .leading, spacing: 8) {
                    Text(lang.t("Estimated gross weekly pay", "예상 주급 (세전)", "Pago bruto semanal estimado"))
                        .font(.subheadline).foregroundStyle(.secondary)
                    Text(estimate, format: .currency(code: "USD")).font(.system(.largeTitle, design: .rounded).bold())
                        .foregroundStyle(forest)
                    Text(lang.t("Illustrative estimate only. Enter the rate and overtime terms agreed with your employer.",
                                "참고용 계산입니다. 실제 고용 조건에 맞는 급여 및 초과근무 배율을 입력하세요.",
                                "Solo una estimación. Introduce la tarifa y las condiciones de horas extra acordadas."))
                        .font(.footnote).foregroundStyle(.secondary)
                }.padding(.vertical, 8)
            } header: { Text(lang.t("Weekly pay calculator", "주급 계산기", "Calculadora de pago semanal")) }
            Section {
                Button(role: .destructive) { confirmReset = true } label: {
                    Text(lang.t("Clear local plan", "기기 내 구직 계획 삭제", "Borrar el plan local"))
                }
            }
        }
        .navigationTitle(lang.t("My tools", "구직 도구", "Mis herramientas"))
        .scrollDismissesKeyboard(.interactively)
        .toolbar { ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button(lang.t("Done", "완료", "Listo")) { writing = nil }
        } }
        .confirmationDialog(lang.t("Clear saved job notes and checklist?", "저장한 메모와 준비 목록을 삭제할까요?", "¿Borrar notas y lista guardadas?"), isPresented: $confirmReset, titleVisibility: .visible) {
            Button(lang.t("Clear local plan", "기기 내 구직 계획 삭제", "Borrar plan local"), role: .destructive) {
                trade = ""; state = ""; notes = ""; resumeReady = false; availabilityReady = false; contactReady = false
            }
            Button(lang.t("Cancel", "취소", "Cancelar"), role: .cancel) {}
        }
    }

    private func numberRow(_ title: String, value: Binding<Double>, field: Field) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField(title, value: value, format: .number)
                .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                .frame(minWidth: 65, maxWidth: 95)
                .focused($writing, equals: field)
        }
    }
}
