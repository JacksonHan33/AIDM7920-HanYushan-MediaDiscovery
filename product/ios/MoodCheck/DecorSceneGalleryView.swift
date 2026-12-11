import SwiftUI

struct DecorSceneGalleryView: View {
    private let ocean=HarbourTheme.accent
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                Text("给心情留一点慢下来的空间。选一个场景，把喜欢的物品一件件安放好。")
                    .font(.subheadline).foregroundStyle(HarbourTheme.secondary).padding(.bottom,2)
                ForEach(Array(DecorScene.all.enumerated()),id:\.element.id) { index,scene in
                    NavigationLink {
                        DeskPlayView(scene:scene).id(scene.id)
                    } label: {
                        VStack(alignment:.leading,spacing:0) {
                            if let image=StickerSceneArt.background(for:scene) {
                                Image(uiImage:image).resizable().scaledToFill()
                                    .frame(height:170).clipped()
                                    .overlay(alignment:.topLeading) {
                                        Text(String(format:"%02d",index+1)).font(.headline.monospacedDigit()).foregroundStyle(.white)
                                            .padding(10).background(HarbourTheme.ink.opacity(0.90),in:RoundedRectangle(cornerRadius:12)).padding(12)
                                    }
                            }
                            VStack(alignment:.leading,spacing:7) {
                                HStack {
                                    Text(scene.title).font(.title3.bold())
                                    Spacer()
                                    Image(systemName:"arrow.up.right").font(.subheadline.weight(.semibold))
                                }.foregroundStyle(ocean)
                                Text(scene.subtitle).font(.subheadline).foregroundStyle(HarbourTheme.secondary)
                                Text("\(scene.items.count)件物品 · 独立保存 · 轻整理 / 自由造景")
                                    .font(.caption).foregroundStyle(HarbourTheme.secondary)
                            }.padding(16)
                        }.background(.white).clipShape(RoundedRectangle(cornerRadius:22))
                            .overlay(RoundedRectangle(cornerRadius:22).stroke(ocean.opacity(0.1)))
                    }.buttonStyle(HarbourButtonStyle())
                }
            }.padding(16)
        }.background(HarbourTheme.background).foregroundStyle(HarbourTheme.ink)
            .navigationTitle("慢慢造景").navigationBarTitleDisplayMode(.inline).harbourNavigationStyle()
    }
}
