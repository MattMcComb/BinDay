import SwiftUI

struct BinCardView: View {
    let binType: BinType
    var size: CGFloat = 60

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(binType.color)
                    .frame(width: size, height: size)

                Image(systemName: binType.iconName)
                    .font(.system(size: size * 0.4))
                    .foregroundColor(.white)
            }

            Text(binType.displayName)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(width: size + 20)
        }
    }
}

struct BinRowView: View {
    let bins: [BinType]

    var body: some View {
        HStack(spacing: 20) {
            ForEach(bins) { bin in
                BinCardView(binType: bin)
            }
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        BinRowView(bins: [.black, .brown])
        BinRowView(bins: [.blue])
    }
    .padding()
}
