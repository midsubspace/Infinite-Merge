import SwiftUI
struct GameView: View {
 @StateObject private var store=GameStore()
 @State private var confirm=false
 @State private var settings=false
 @State private var stats=false
 private var ink:Color { store.darkMode ? .white : Color(red:0.46,green:0.43,blue:0.39) }
 private let accent=Color(red:0.55,green:0.48,blue:0.41)
 var body: some View {
 GeometryReader { geo in
 let landscape = geo.size.width > geo.size.height
 let layout = landscape ? AnyLayout(HStackLayout(spacing:8)) : AnyLayout(VStackLayout(spacing:8))
 layout {
 VStack(spacing:6) {
 HStack(spacing:6) {
 Text("2048").font(.system(size:30,weight:.black,design:.rounded)).minimumScaleFactor(0.5)
 Spacer(minLength:0)
 score("SCORE",store.engine.snapshot.score)
 score("BEST",store.engine.bestScore)
 }
 HStack {
 Button("New Game") { confirm=true }.buttonStyle(.bordered)
 Button("Undo") { store.undo() }.buttonStyle(.bordered).disabled(store.engine.previous==nil)
 Spacer(minLength:0)
 Button { stats=true } label:{ Image(systemName:"chart.bar.fill") }.accessibilityLabel("Statistics")
 Button { settings=true } label:{ Image(systemName:"gearshape.fill") }.accessibilityLabel("Settings")
 }.font(.subheadline)
 }.frame(maxWidth:landscape ? 250 : .infinity)
 GeometryReader { area in
 board(max(1,area.size.width),max(1,area.size.height))
 }
 }.padding(6).frame(maxWidth:.infinity,maxHeight:.infinity)
 .foregroundStyle(ink).background((store.darkMode ? Color(red:0.1,green:0.12,blue:0.16):Color(red:0.98,green:0.97,blue:0.94)).ignoresSafeArea())
 }.tint(accent).preferredColorScheme(store.darkMode ? .dark:.light)
 .confirmationDialog("Start a new game?",isPresented:$confirm,titleVisibility:.visible) { Button("New Game",role:.destructive){store.newGame()}; Button("Cancel",role:.cancel){} }
 .sheet(isPresented:$settings) { NavigationStack { Form { Toggle("Dark mode",isOn:$store.darkMode); Toggle("Haptic feedback",isOn:$store.hapticsEnabled); LabeledContent("Version",value:"1.0.0") }.navigationTitle("Settings").toolbar { ToolbarItem(placement:.confirmationAction){Button("Done"){settings=false}} } } }
 .sheet(isPresented:$stats) { NavigationStack { List { LabeledContent("Best score",value:store.engine.bestScore.formatted()); LabeledContent("Highest tile",value:store.bestTile.formatted()); LabeledContent("Games started",value:store.gamesPlayed.formatted()); LabeledContent("Moves",value:store.engine.snapshot.moves.formatted()) }.navigationTitle("Statistics").toolbar { ToolbarItem(placement:.confirmationAction){Button("Done"){stats=false}} } } }
 }
 private func score(_ title:String,_ value:Int)->some View { VStack { Text(title).font(.caption.bold()); Text(value.formatted()).font(.title3.bold()).lineLimit(1).minimumScaleFactor(0.5) }.frame(width:76,height:44).foregroundStyle(.white).background(accent,in:RoundedRectangle(cornerRadius:8)) }
 private func tileColor(_ v:Int)->Color {
 switch v {
 case 0:return .white.opacity(0.22)
 case 2:return Color(red:0.93,green:0.89,blue:0.83)
 case 4:return Color(red:0.93,green:0.87,blue:0.76)
 case 8:return Color(red:0.95,green:0.69,blue:0.46)
 case 16:return Color(red:0.96,green:0.58,blue:0.39)
 case 32:return Color(red:0.96,green:0.49,blue:0.37)
 case 64:return Color(red:0.96,green:0.37,blue:0.23)
 default:return Color(hue:0.12,saturation:0.75,brightness:0.92)
 }
 }
 private func board(_ width:CGFloat,_ height:CGFloat)->some View {
 let gap:CGFloat=6; let cellWidth=max(1,(width-gap*5)/4); let cellHeight=max(1,(height-gap*5)/4); let side=min(cellWidth,cellHeight)
 let won=store.engine.snapshot.hasWon && !store.engine.snapshot.keepPlaying
 return ZStack {
 RoundedRectangle(cornerRadius:12).fill(Color(red:0.73,green:0.68,blue:0.63))
 LazyVGrid(columns:Array(repeating:GridItem(.fixed(cellWidth),spacing:gap),count:4),spacing:gap) {
 ForEach(0..<16,id:\.self) { i in
 let v=store.engine.snapshot.cells[i]
 RoundedRectangle(cornerRadius:6).fill(tileColor(v)).overlay {
 if v != 0 { Text("\(v)").font(.system(size:side*(v<128 ? 0.39:0.28),weight:.heavy,design:.rounded)).minimumScaleFactor(0.4).lineLimit(1).foregroundStyle(v<=4 ? Color(red:0.46,green:0.43,blue:0.39):.white) }
 }.frame(width:cellWidth,height:cellHeight).accessibilityLabel(v==0 ? "Empty":"\(v)")
 }
 }.padding(gap)
 if won || store.engine.gameOver {
 RoundedRectangle(cornerRadius:12).fill((store.darkMode ? Color.black:Color.white).opacity(0.85))
 VStack(spacing:16) {
 Text(won ? "You made 2048!":"Game over!").font(.title.bold())
 if won { Button("Keep Going"){store.keepGoing()}.buttonStyle(.borderedProminent) }
 if store.engine.previous != nil { Button("Undo"){store.undo()}.buttonStyle(.bordered) }
 Button("Try Again"){store.newGame()}.buttonStyle(.borderedProminent)
 }
 }
 }.frame(width:width,height:height).contentShape(Rectangle()).highPriorityGesture(DragGesture(minimumDistance:18).onEnded { g in
 let x=g.translation.width,y=g.translation.height
 guard max(abs(x),abs(y))>=25 else {return}
 store.move(abs(x)>abs(y) ? (x>0 ? .right:.left):(y>0 ? .down:.up))
 }).animation(.easeInOut(duration:0.12),value:store.engine.snapshot.cells)
 }
}
