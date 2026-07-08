local WorldCupCompetitionPre = class("WorldCupCompetitionPre", function()
    return PopupBaseView:create()
end)
local WorldCupCompetitionCtl = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance()


function WorldCupCompetitionPre:ctor()
	
end
   
function WorldCupCompetitionPre:create(preParams)
    local view = WorldCupCompetitionPre.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionPre_ui"):create(view, 0)
    if view:initView(preParams) then return view end
end

function WorldCupCompetitionPre:onEnter()
	-- self.ui.m_notiTime:onEnterOuter()
	-- self.ui.m_notiTime:onEnter()
	self:setTitleName(getLang("53171849"))

end

function WorldCupCompetitionPre:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function WorldCupCompetitionPre:onExit()
	
    
end


function WorldCupCompetitionPre:initView(preParams)
   
    self.curLayer = Drequire("game.activity.ActivityPreview.ActivityPreviewNode"):create(preParams)
    if self.curLayer then
        self.ui.m_contentNode:addChild(self.curLayer)
        if self.curLayer.positionYInMainView then
            self.curLayer:setPositionY(self.curLayer.positionYInMainView)
        end
       -- CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("LUA_UI_integrateNewPlayerSignin"))
    end
    return true
end


return WorldCupCompetitionPre