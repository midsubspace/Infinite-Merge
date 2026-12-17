import XCTest
@testable import InfiniteMerge
final class GameEngineTests:XCTestCase {
 func testMergeAndUndo() {
 var game=GameEngine(snapshot:GameSnapshot(cells:[2,2,2,2]+Array(repeating:0,count:12),score:0,moves:0,hasWon:false,keepPlaying:false))
 let before=game.snapshot
 XCTAssertTrue(game.move(.left,spawn:false).changed)
 XCTAssertEqual(Array(game.snapshot.cells.prefix(4)),[4,4,0,0])
 XCTAssertEqual(game.snapshot.score,8)
 XCTAssertTrue(game.undo()); XCTAssertEqual(game.snapshot,before)
 }
 func testGameOver() {
 let game=GameEngine(snapshot:GameSnapshot(cells:[2,4,2,4,4,2,4,2,2,4,2,4,4,2,4,2],score:0,moves:0,hasWon:false,keepPlaying:false))
 XCTAssertTrue(game.gameOver)
 }
 func testVictory() {
 var game=GameEngine(snapshot:GameSnapshot(cells:[1024,1024]+Array(repeating:0,count:14),score:0,moves:0,hasWon:false,keepPlaying:false))
 XCTAssertTrue(game.move(.left,spawn:false).reachedGoal)
 XCTAssertFalse(game.move(.right,spawn:false).changed)
 game.continuePlaying(); XCTAssertTrue(game.move(.right,spawn:false).changed)
 }
}
