import SwiftUI

/// Contenu du popover : en-tête, sélecteur Entrée/Sortie, contrôle de volume,
/// liste réordonnable, section des ignorés, pied (mode auto + lancement login).
struct RootView: View {
    @EnvironmentObject var state: AppState
    @State private var ignoredExpanded = false

    var body: some View {
        VStack(spacing: 0) {
            header
            modePicker
            controls
            DeviceListView(mode: state.selectedMode)
                .frame(minHeight: 180, maxHeight: 360)
            ignoredSection
            footer
        }
        .frame(width: 320)
    }

    private var header: some View {
        HStack {
            Image(systemName: "slider.horizontal.3")
                .foregroundColor(.accentColor)
            Text("AudioPilote").font(.headline)
            if isDevBuild {
                Text("dev")
                    .font(.system(size: 9, weight: .bold))
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1)
                    .background(Capsule().fill(Color.orange.opacity(0.25)))
                    .foregroundColor(.orange)
            }
            Spacer()
            Link(destination: URL(string: "https://hugo-thiphaine.fr")!) {
                Image(systemName: "questionmark.circle")
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
            .help(L("help.contact"))
            .accessibilityLabel(L("help.contact"))
            Button {
                NSApp.terminate(nil)
            } label: {
                Image(systemName: "power")
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
            .help(L("quit"))
            .accessibilityLabel(L("quit"))
        }
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var modePicker: some View {
        Picker("", selection: $state.selectedMode) {
            Label(L("tab.input"), systemImage: "mic").tag(AudioMode.input)
            Label(L("tab.output"), systemImage: "speaker.wave.2").tag(AudioMode.output)
        }
        .modifier(ModePickerStyle())
        .labelsHidden()
        .padding(.horizontal, 14)
        .padding(.bottom, 10)
    }

    private var controls: some View {
        HStack(spacing: 8) {
            Image(systemName: state.selectedMode == .input ? "mic.fill" : "speaker.wave.2.fill")
                .foregroundColor(.secondary)
                .frame(width: 16)
            Slider(value: Binding(get: { state.volume }, set: { state.setVolume($0) }), in: 0...1)
                .disabled(!state.volumeSupported)
                .help(state.volumeSupported ? L("volume") : L("volume.unsupported"))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .modifier(SectionBackground())
        .padding(.horizontal, 12)
        .padding(.top, 2)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private var ignoredSection: some View {
        let rows = state.ignoredRows(for: state.selectedMode)
        if !rows.isEmpty {
            DisclosureGroup(isExpanded: $ignoredExpanded) {
                ForEach(rows) { row in
                    HStack(spacing: 8) {
                        Image(systemName: "eye.slash")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                        Text(row.name)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                        Spacer()
                        Button { state.unignore(row) } label: {
                            Image(systemName: "arrow.uturn.backward").font(.system(size: 11))
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(.secondary)
                        .help(L("row.restore"))
                        .accessibilityLabel(L("row.restore"))
                    }
                    .padding(.vertical, 2)
                }
            } label: {
                Text(String(format: L("ignored.count"), rows.count))
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 6)
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Image(systemName: autoIcon).foregroundColor(autoIconColor)
                    Text(L("auto.title")).font(.system(size: 12, weight: .medium))
                    Spacer(minLength: 8)
                    Picker("", selection: Binding(get: { state.autoMode(for: state.selectedMode) },
                                                  set: { state.setAutoMode($0, for: state.selectedMode) })) {
                        Text(L("auto.off")).tag(AutoSwitchMode.off)
                        Text(L("auto.fallback")).tag(AutoSwitchMode.fallback)
                        Text(L("auto.forcetop")).tag(AutoSwitchMode.forceTop)
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                    .fixedSize()
                }
                Text(autoDescription)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Toggle(isOn: Binding(get: { state.loginEnabled }, set: { state.setLogin($0) })) {
                HStack(spacing: 6) {
                    Image(systemName: "power")
                        .foregroundColor(.secondary)
                    Text(L("login.toggle")).font(.system(size: 12))
                }
            }
            .toggleStyle(.switch)
            .controlSize(.small)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .modifier(SectionBackground())
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
    }

    private var isDevBuild: Bool {
        !Bundle.main.bundlePath.contains("/Applications/")
    }

    private var autoDescription: String {
        switch state.autoMode(for: state.selectedMode) {
        case .off: return L("auto.off.desc")
        case .fallback: return L("auto.fallback.desc")
        case .forceTop: return L("auto.forcetop.desc")
        }
    }

    private var autoIcon: String {
        switch state.autoMode(for: state.selectedMode) {
        case .off: return "exclamationmark.triangle.fill"
        case .fallback: return "arrow.uturn.down.circle.fill"
        case .forceTop: return "checkmark.circle.fill"
        }
    }

    private var autoIconColor: Color {
        switch state.autoMode(for: state.selectedMode) {
        case .off: return .orange
        case .fallback: return .blue
        case .forceTop: return .green
        }
    }
}

/// Sélecteur Entrée/Sortie : c'est une navigation entre deux vues, pas un choix
/// de valeur. macOS 27 a un style dédié (onglets segmentés, annoncés comme
/// onglets par VoiceOver) ; avant, le segmenté classique.
private struct ModePickerStyle: ViewModifier {
    func body(content: Content) -> some View {
        if #available(macOS 27.0, *) {
            content.pickerStyle(.tabs)
        } else {
            content.pickerStyle(.segmented)
        }
    }
}

/// Fond des blocs (volume, réglages). Depuis macOS 26 le popover est lui-même
/// en Liquid Glass : pas de matériau par-dessus (verre sur verre) mais un
/// remplissage système discret, aux coins concentriques à ceux du popover.
/// Avant macOS 26 : le matériau fin d'origine.
private struct SectionBackground: ViewModifier {
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content.background {
                ConcentricRectangle(corners: .concentric(minimum: .fixed(12)), isUniform: true)
                    .fill(.fill.quaternary)
            }
        } else {
            content
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(.white.opacity(0.08), lineWidth: 1)
                )
        }
    }
}
