local PVEBallGameMainView = class("PVEBallGameMainView",
    function ( )
        return PopupBaseView:create()
    end)

PVEBallGameMainView.__index = PVEBallGameMainView


function PVEBallGameMainView:create(ctlInstance,eventData)
    local view = PVEBallGameMainView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "BallGame_face")
    Drequire("game.PVE2023.PVEExplore.pveBallGame.PVEBallGameMainView_ui"):create(view)
    if view:initView(ctlInstance,eventData) then
        return view
    end
end

function PVEBallGameMainView:initView(ctlInstance,eventData)
    self.ctlInstance = ctlInstance
    self.ui.m_lbTitle:setString(getLang(eventData.name))
    self.ui.m_lbDesc:setString(getLang(eventData.description))
    return true
end

function PVEBallGameMainView:onCloseBtnClick( )
     --二次确认
     local text = getLang("52044957")
     local function confirmFunc()
        require("game.PVE2023.PVEExplore.PVEExploreCtl").getInstance():reqExploreFinish(0)
        self:closeUI()
     end
     local view = YesNoDialog:show(text, confirmFunc)
     YesNoDialog:showCancelButton(view)
    
end


function PVEBallGameMainView:onClickBtnStart()
   local view = Drequire("game.PVE2023.PVEExplore.pveBallGame.PVEBallGameView"):create()
    PopupViewController:addPopupView(view)
end

function PVEBallGameMainView:onEnter()
   CCCommonUtilsForLua:call("setHardExitEnabled", false)
end

function PVEBallGameMainView:closeUI()
   PopupViewController:call("removePopupView", self)
end

function PVEBallGameMainView:onExit()
   CCCommonUtilsForLua:call("setHardExitEnabled", true)
end

return PVEBallGameMainView