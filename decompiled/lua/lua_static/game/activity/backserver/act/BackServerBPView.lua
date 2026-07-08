
-- 回归bp
local BaseBPView = Drequire('game.activity.BP2021.view.BPMainView')
local BackServerBPView = class('BackServerBPView', BaseBPView)
local BackServerActCtl = require("game.activity.backserver.act.BackServerActCtl").getInstance()

function BackServerBPView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "BPList_face")
    CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Backserver_face")
    Drequire("game.activity.backserver.act.BackServerBPView_ui"):create(self, 1)
    self.m_activityId = '57704'
    self.m_groupId = 1 --组的下标
    self:initView()
    self:initOther()
end

function BackServerBPView:initOther()
    self.ui.m_sprPoster:setSpriteFrame(CCLoadSprite:call("loadResource", "huigui_banner.png"))
    self.ui.m_titleNode:setVisible(false)
    for i,v in ipairs(self.baseConfig.desDialog) do
        self.ui['m_lblRewardDes'..i]:setString(getLang(v))
    end
end

function BackServerBPView:onClickInfo()
    local params = {}
	params.title = getLang("683383")
    params.info = getLang("364004") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function BackServerBPView:onClickBuffInfo()
    local params = {}
	params.title = getLang("683383")
    local tipsStr = BackServerActCtl:getBuffInfo("para6", getLang("364003"))
    if string.isNilOrEmpty(tipsStr) then return end
    params.info = tipsStr
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function BackServerBPView:onTaskData(tbl)
    --获取数据
    BaseBPView.onTaskReceive(self)
end

function BackServerBPView:onTaskReceive(tbl)
    -- 领取
    BaseBPView.onTaskReceive(self)
end

return BackServerBPView