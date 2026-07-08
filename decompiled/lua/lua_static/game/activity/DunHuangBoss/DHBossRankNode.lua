local DHBossRankNode = class("DHBossRankNode", PopupBaseView)
local DHBossController =  require("game.activity.DunHuangBoss.DHBossController")
function DHBossRankNode:ctor()
end

function DHBossRankNode:create()
    local view = DHBossRankNode.new()
	Drequire("game.activity.DunHuangBoss.DHBossRankNode_ui"):create(view,0,viewSize)
    view:initView()
    return view
end
function DHBossRankNode:initView()
     
    self.ranType = 1 -- 1.进攻排行榜，2 防守排行
	self.controller = require("game.activity.DunHuangBoss.DHBossController").getInstance()
     
	local  textId  = ""
	if self.controller:compareCamp(DHBossController.CampType.CampA)  then
		-- body
		textId = "52571033"
        
        self.ui.m_rankNode:removeAllChildren()
        local params = {
            name = "DunhuangBossKill1",
            id = "35366074",
            viewSize = self.ui.m_rankNode:getContentSize(),
        }
        local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
        local rankView = CommonRankRealTimeView:create(params)
        if rankView then
            self.ui.m_rankNode:addChild(rankView)
        end

	elseif self.controller:compareCamp(DHBossController.CampType.CampB) then
		-- body
		textId = "52571034"

        self.ui.m_rankNode:removeAllChildren()
        local params = {
            name = "DunhuangBossKill2",
            id = "35366075",
            viewSize = self.ui.m_rankNode:getContentSize(),
        }
        local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
        local rankView = CommonRankRealTimeView:create(params)
        if rankView then
            self.ui.m_rankNode:addChild(rankView)
        end
	end
   
    self:setTitleName(getLang(textId))
    self:updateRankButton()
end


function DHBossRankNode:updateRankButton()
    -- body
    Dprint("DHBossRankNode:updateRankButton()")
    -- self.ui.m_btn1:setHighlighted(self.ranType == 1)
    -- self.ui.m_btn2:setHighlighted(self.ranType == 2)

      self.ui.m_btn1:setEnabled(self.ranType == 2)
    self.ui.m_btn2:setEnabled(self.ranType == 1)
    -- if  self.ranType == 1 then
    --     -- body
       
    --     self.ui.m_btn1 : setSelected(true)
    --     self.ui.m_btn2 : setSelected(true)
    -- elseif  self.ranType == 2 then 
    -- end
end
function DHBossRankNode:onClickATKBtn(x, y)
   
    self.ranType = 1
    if self.controller:compareCamp(DHBossController.CampType.CampA)  then

        self.ui.m_rankNode:removeAllChildren()
        local params = {
            name = "DunhuangBossKill1",
            id = "35366074",
            viewSize = self.ui.m_rankNode:getContentSize(),
        }
        local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
        local rankView = CommonRankRealTimeView:create(params)
        if rankView then
            self.ui.m_rankNode:addChild(rankView)
        end

	elseif self.controller:compareCamp(DHBossController.CampType.CampB) then
        self.ui.m_rankNode:removeAllChildren()
        local params = {
            name = "DunhuangBossKill2",
            id = "35366075",
            viewSize = self.ui.m_rankNode:getContentSize(),
        }
        local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
        local rankView = CommonRankRealTimeView:create(params)
        if rankView then
            self.ui.m_rankNode:addChild(rankView)
        end
	end

    self:updateRankButton()
end

function DHBossRankNode:onClickDEFBtn(x, y)
    self.ranType = 2
    if self.controller:compareCamp(DHBossController.CampType.CampA)  then
		-- body
        self.ui.m_rankNode:removeAllChildren()
        local params = {
            name = "DunhuangBossDonate1",
            id = "35366076",
            viewSize = self.ui.m_rankNode:getContentSize(),
        }
        local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
        local rankView = CommonRankRealTimeView:create(params)
        if rankView then
            self.ui.m_rankNode:addChild(rankView)
        end

	elseif self.controller:compareCamp(DHBossController.CampType.CampB) then
		-- body
        self.ui.m_rankNode:removeAllChildren()
        local params = {
            name = "DunhuangBossDonate2",
            id = "35366077",
            viewSize = self.ui.m_rankNode:getContentSize(),
        }
        local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
        local rankView = CommonRankRealTimeView:create(params)
        if rankView then
            self.ui.m_rankNode:addChild(rankView)
        end
	end

    self:updateRankButton()
end

return DHBossRankNode