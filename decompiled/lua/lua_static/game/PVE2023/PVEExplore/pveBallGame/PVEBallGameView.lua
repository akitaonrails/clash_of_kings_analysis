local superClass = Drequire("game.BallGame.BallGameView")
local PVEBallGameView = class("PVEBallGameView",superClass)
function PVEBallGameView:create()
    local view = PVEBallGameView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "BallGame_face")
    utils.getExtendClass( "Template_ui" ):create(view,"PVEBallGameView.ccbi",0,nil,true,{"onClickBtnRestart","onCloseBtnClick"})
    if view:initView() then
        return view
    end
end
function PVEBallGameView:ctor()
    self.BallGameCtl = require("game.PVE2023.PVEExplore.pveBallGame.PVEBallGameCtl").getInstance()
    self.gameConfig = self.BallGameCtl:getGameConfig()
    --移动次数
    self.movedNum = 0
    --剩余时间
    self.leftTime = 0
    --是否能展示重新开始
    self.isCanRestart = false
end


function PVEBallGameView:popResultView(isWin)
    local view = Drequire("game.PVE2023.PVEExplore.pveBallGame.PVEBallGameResultView"):create(isWin)
    PopupViewController:addPopupView(view)
end

function PVEBallGameView:onCloseBtnClick( )
     --二次确认
     local text = getLang("52630103")
     local function confirmFunc()
           self:closeUI()
     end
     local view = YesNoDialog:show(text, confirmFunc)
     YesNoDialog:showCancelButton(view)
    
end


function PVEBallGameView:onEnter()
    self.super.onEnter(self)
   CCCommonUtilsForLua:call("setHardExitEnabled", false)
end
function PVEBallGameView:onExit()
    self.super.onExit(self)
   CCCommonUtilsForLua:call("setHardExitEnabled", true)
end

return PVEBallGameView