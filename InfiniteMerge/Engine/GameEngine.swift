import Foundation
struct GameSnapshot: Codable, Equatable {
 var cells: [Int]; var score: Int; var moves: Int; var hasWon: Bool; var keepPlaying: Bool
}
enum MoveDirection: CaseIterable { case left,right,up,down }
struct MoveResult { var changed: Bool; var merged: Bool; var reachedGoal: Bool; var gameOver: Bool }
struct GameEngine {
 private(set) var snapshot: GameSnapshot
 private(set) var previous: GameSnapshot?
 private(set) var bestScore: Int
 init(snapshot: GameSnapshot? = nil, previous: GameSnapshot? = nil, bestScore: Int = 0) {
 self.snapshot = snapshot ?? GameSnapshot(cells:Array(repeating:0,count:16),score:0,moves:0,hasWon:false,keepPlaying:false)
 self.previous = previous; self.bestScore = max(bestScore,self.snapshot.score)
 if snapshot == nil { newGame() }
 }
 mutating func newGame() { snapshot = GameSnapshot(cells:Array(repeating:0,count:16),score:0,moves:0,hasWon:false,keepPlaying:false); previous=nil; spawnTile(); spawnTile() }
 mutating func continuePlaying() { snapshot.keepPlaying=true }
 var gameOver: Bool {
 if snapshot.cells.contains(0) { return false }
 for r in 0..<4 { for c in 0..<4 {
 let v=snapshot.cells[r*4+c]
 if c<3 && v == snapshot.cells[r*4+c+1] { return false }
 if r<3 && v == snapshot.cells[(r+1)*4+c] { return false }
 }}
 return true
 }
 mutating func undo() -> Bool { guard let previous else { return false }; snapshot=previous; self.previous=nil; return true }
 @discardableResult mutating func move(_ direction: MoveDirection, spawn: Bool=true) -> MoveResult {
 if gameOver || (snapshot.hasWon && !snapshot.keepPlaying) { return MoveResult(changed:false,merged:false,reachedGoal:false,gameOver:gameOver) }
 var updated=snapshot.cells; var gained=0
 for line in 0..<4 {
 let indices:[Int] = (0..<4).map { p in
 switch direction { case .left:return line*4+p; case .right:return line*4+3-p; case .up:return p*4+line; case .down:return (3-p)*4+line }
 }
 let values=indices.map { snapshot.cells[$0] }.filter { $0 != 0 }
 var output:[Int]=[]; var i=0
 while i<values.count {
 if i+1<values.count && values[i]==values[i+1] { let v=values[i]*2; output.append(v); gained+=v; i+=2 }
 else { output.append(values[i]); i+=1 }
 }
 output += Array(repeating:0,count:4-output.count)
 for (p,index) in indices.enumerated() { updated[index]=output[p] }
 }
 guard updated != snapshot.cells else { return MoveResult(changed:false,merged:false,reachedGoal:false,gameOver:gameOver) }
 previous=snapshot; snapshot.cells=updated; snapshot.score+=gained; snapshot.moves+=1; bestScore=max(bestScore,snapshot.score)
 let won = !snapshot.hasWon && updated.contains(where:{$0>=2048})
 if won { snapshot.hasWon=true }; if spawn { spawnTile() }
 return MoveResult(changed:true,merged:gained>0,reachedGoal:won,gameOver:gameOver)
 }
 private mutating func spawnTile() { if let i=snapshot.cells.indices.filter({snapshot.cells[$0]==0}).randomElement() { snapshot.cells[i]=Int.random(in:0..<10)==0 ? 4:2 } }
}
struct StoredGame: Codable { var current:GameSnapshot; var previous:GameSnapshot?; var bestScore:Int; var gamesPlayed:Int; var bestTile:Int }
