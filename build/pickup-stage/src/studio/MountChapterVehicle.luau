-- Em Edit, com a carroceria antiga no capítulo e o pacote original em ServerStorage.
assert(game.PlaceId == 76527856800261 and not game:GetService("RunService"):IsRunning(), "Abra o EYE em Edit.")
require(game.ServerScriptService.TheEyeServer.ChapterIdentity).mountPickup(workspace.TheEyeChapter01.Vehicle)
game:GetService("ChangeHistoryService"):SetWaypoint("Montar caminhonete v01")
