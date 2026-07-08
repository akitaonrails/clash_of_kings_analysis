--小球游戏 数据处理

local GuideMiniGameCtl = class("GuideMiniGameCtl")
local _MiniGameInstance = nil
function GuideMiniGameCtl.getInstance()
    if  _MiniGameInstance == nil then
        _MiniGameInstance = GuideMiniGameCtl.new()
    end
    return _MiniGameInstance
end


function GuideMiniGameCtl:ctor()

    registerScriptObserver(self, self.closeView, "MSG_MINI_GAME_CLOSE") --只用与打开ui时 刷新
    registerScriptObserver(self, self.minGameOver, "MSG_MINI_GAME_OVER") --只用与打开ui时 刷新
    self.gameid = 0
end

function GuideMiniGameCtl:minGameOver()
    
end 
function GuideMiniGameCtl:closeView()
    LogController:sendBiEvent("new_user_process_order", {flag = "index_7_end",GameId = self.gameid})
    PopupViewController:call("forceClearAll", true)
    SceneController:call("gotoScene", SCENE_ID_MAIN)  
     --只用与打开ui时 刷新
end

function GuideMiniGameCtl:openMiniGameForUser(gameId)
    self.gameid = gameId
    LogController:sendBiEvent("new_user_process_order", {flag = "index_7_star",GameId = gameId })
    SceneController:call("gotoScene", SCENE_ID_SMALLGAME)
    local view = Drequire("game.minigame.MiniGameView"):create(gameId)
    PopupViewController:addPopupInView(view)
end 

function GuideMiniGameCtl:purge()
    unregisterScriptObserver(self, "MSG_MINI_GAME_CLOSE")
    unregisterScriptObserver(self,  "MSG_MINI_GAME_OVER")
   _MiniGameInstance = nil
end

return GuideMiniGameCtl
