local PVEHitBallMainView = class("PVEHitBallMainView",
    function ( )
        return PopupBaseView:create()
    end)

PVEHitBallMainView.__index = PVEHitBallMainView


function PVEHitBallMainView:create(ctlInstance,eventData)
    local view = PVEHitBallMainView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "PVEHitBall_face")
    Drequire("game.PVE2023.PVEExplore.pveHitBall.PVEHitBallMainView_ui"):create(view)
    if view:initView(ctlInstance,eventData) then
        return view
    end
end

function PVEHitBallMainView:initView(ctlInstance,eventData)
   self.ui.m_lbTitle:setString(getLang(eventData.name))
   self.ui.m_lbDesc:setString(getLang(eventData.description))
   self.ctlInstance = ctlInstance
   for i = 1,4 do
        local ballid = ctlInstance.ballIds[i]
        self.ui["m_ball"..i]:setVisible(ballid ~= nil)
        if ballid then
            local pic = CCLoadSprite:createSprite(ctlInstance.ballsConfig[ballid].pic)
            pic:setScale(0.8)
            self.ui["m_ball"..i]:addChild(pic)
            self.ui["m_lbScore"..i]:setString(ctlInstance.ballsScore and ctlInstance.ballsScore[ballid] or 0)
        end
    end
    
    return true
end

function PVEHitBallMainView:onCloseBtnClick( )
     --二次确认
     local text = getLang("52630103")
     local function confirmFunc()
           self:closeUI()
           require("game.PVE2023.PVEExplore.PVEExploreCtl").getInstance():reqExploreFinish(0)
     end
     local view = YesNoDialog:show(text, confirmFunc)
     YesNoDialog:showCancelButton(view)
    
end

function PVEHitBallMainView:closeUI()
    PopupViewController:call("removePopupView", self)
 end
function PVEHitBallMainView:onClickGoto()
   local view = Drequire("game.PVE2023.PVEExplore.pveHitBall.PVEHitBallView"):create(self.ctlInstance)
    PopupViewController:addPopupView(view)
end

function PVEHitBallMainView:onEnter()
   CCCommonUtilsForLua:call("setHardExitEnabled", false)
end



function PVEHitBallMainView:onExit()
   CCCommonUtilsForLua:call("setHardExitEnabled", true)
end

return PVEHitBallMainView