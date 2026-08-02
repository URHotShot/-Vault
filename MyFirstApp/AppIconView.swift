import SwiftUI

// App 圖示設計稿（僅供 Canvas 預覽參考，實際圖示已存入 Assets.xcassets）
#if DEBUG
struct AppIconView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.06, blue: 0.14),
                    Color(red: 0.07, green: 0.14, blue: 0.26)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [Color(red: 0.10, green: 0.36, blue: 0.60).opacity(0.22), .clear],
                center: .center, startRadius: 40, endRadius: 480
            )

            ZStack {
                Circle()
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color(red: 0.97, green: 0.82, blue: 0.34),
                                     Color(red: 0.74, green: 0.54, blue: 0.14)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ), lineWidth: 20
                    )
                    .frame(width: 710, height: 710)

                Circle()
                    .fill(Color(red: 0.05, green: 0.08, blue: 0.17))
                    .frame(width: 670, height: 670)

                ForEach(0..<4) { i in
                    Capsule()
                        .fill(LinearGradient(
                            colors: [Color(red: 0.97, green: 0.82, blue: 0.34),
                                     Color(red: 0.74, green: 0.54, blue: 0.14)],
                            startPoint: .top, endPoint: .bottom
                        ))
                        .frame(width: 20, height: 248)
                        .rotationEffect(.degrees(Double(i) * 45))
                }

                Circle()
                    .strokeBorder(
                        Color(red: 0.97, green: 0.82, blue: 0.34).opacity(0.45),
                        lineWidth: 7
                    )
                    .frame(width: 440, height: 440)

                Circle()
                    .fill(Color(red: 0.05, green: 0.08, blue: 0.17))
                    .frame(width: 426, height: 426)

                Circle()
                    .fill(RadialGradient(
                        colors: [Color(red: 1.00, green: 0.90, blue: 0.44),
                                 Color(red: 0.80, green: 0.56, blue: 0.14)],
                        center: UnitPoint(x: 0.35, y: 0.60),
                        startRadius: 0, endRadius: 130
                    ))
                    .frame(width: 248, height: 248)
                    .shadow(color: Color(red: 0.97, green: 0.82, blue: 0.34).opacity(0.55), radius: 32)

                Text("V")
                    .font(.system(size: 166, weight: .black, design: .rounded))
                    .foregroundStyle(Color(red: 0.04, green: 0.06, blue: 0.14))
            }
        }
        .frame(width: 1024, height: 1024)
    }
}

#Preview {
    AppIconView()
        .frame(width: 300, height: 300)
        .clipShape(RoundedRectangle(cornerRadius: 66))
        .padding()
}
#endif
