import SwiftUI
import UIKit
@MainActor final class GameStore: ObservableObject {
 @Published private(set) var engine: GameEngine
 @Published private(set) var gamesPlayed:Int
 @Published private(set) var bestTile:Int
 @AppStorage("darkMode") var darkMode=false
 @AppStorage("haptics") var hapticsEnabled=true
 private let key="infiniteMerge.savedGame.v1"
 init() {
 if let data=UserDefaults.standard.data(forKey:key), let saved=try? JSONDecoder().decode(StoredGame.self,from:data), saved.current.cells.count==16, saved.previous == nil || saved.previous?.cells.count==16 {
 engine=GameEngine(snapshot:saved.current,previous:saved.previous,bestScore:saved.bestScore); gamesPlayed=saved.gamesPlayed; bestTile=saved.bestTile
 } else { let initialEngine = GameEngine(); engine=initialEngine; gamesPlayed=1; bestTile=initialEngine.snapshot.cells.max() ?? 0 }
 persist()
 }
 func move(_ direction:MoveDirection) {
 let result=engine.move(direction); guard result.changed else { return }
 if hapticsEnabled { UIImpactFeedbackGenerator(style:result.merged ? .medium : .light).impactOccurred() }
 bestTile=max(bestTile,engine.snapshot.cells.max() ?? 0); persist()
 }
 func undo() { if engine.undo() { persist() } }
 func newGame() { engine.newGame(); gamesPlayed+=1; persist() }
 func keepGoing() { engine.continuePlaying(); persist() }
 private func persist() {
 let saved=StoredGame(current:engine.snapshot,previous:engine.previous,bestScore:engine.bestScore,gamesPlayed:gamesPlayed,bestTile:bestTile)
 if let data=try? JSONEncoder().encode(saved) { UserDefaults.standard.set(data,forKey:key) }
 }
}
