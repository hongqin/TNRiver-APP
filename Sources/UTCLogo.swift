import SwiftUI

struct UTCLogo: View {
    var height: CGFloat = 28

    var body: some View {
        Image("UTCLogo")
            .renderingMode(.original)
            .resizable()
            .scaledToFit()
            .frame(height: height)
            .accessibilityLabel("University of Tennessee at Chattanooga")
    }
}

#Preview {
    UTCLogo()
        .padding()
}
