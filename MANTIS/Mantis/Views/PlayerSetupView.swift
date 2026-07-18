import SwiftUI

struct PlayerSetupView: View {
    let onDone: ([String]) -> Void

    @State private var names: [String] = ["", ""]
    @FocusState private var focusedIndex: Int?

    private var canStart: Bool {
        names.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.count >= 2
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Add players")
                .font(.title.bold())
                .foregroundStyle(.white)
                .padding(.top, 40)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(names.indices, id: \.self) { i in
                        HStack {
                            TextField("Player \(i + 1) name", text: $names[i])
                                .textFieldStyle(.plain)
                                .padding()
                                .background(Color.white.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .foregroundStyle(.white)
                                .focused($focusedIndex, equals: i)

                            if names.count > 2 {
                                Button {
                                    names.remove(at: i)
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundStyle(.red)
                                }
                            }
                        }
                    }

                    Button {
                        names.append("")
                    } label: {
                        Label("Add player", systemImage: "plus.circle.fill")
                            .foregroundStyle(.green)
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 24)
            }

            Spacer()

            Button {
                onDone(names)
            } label: {
                Text("LET'S GO")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(canStart ? Color.green : Color.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .disabled(!canStart)
            .padding(.horizontal, 32)
            .padding(.bottom, 24)
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        PlayerSetupView(onDone: { _ in })
    }
}
