local KnightActCirclePopView = class("KnightActCirclePopView",PopupBaseView)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

function KnightActCirclePopView:ctor()
    Drequire("game.knightActivity.mainView.KnightActCirclePopView_ui"):create(self)
    self:initView()
end

function KnightActCirclePopView:initView()
    self.controller = require("game.knightActivity.KnightActivityController"):getInstance()
    self.m_state = self.controller:getState()
    self.ui.m_labelTitle:setString(getLang("681921"))
    self.ui.m_tipsLbl:setString(getLang("681924"))
    self:initData()
    return true
end

function KnightActCirclePopView:initData(  )
    local id = self.controller:getConfigId()
    local circleXML = CCCommonUtilsForLua:getPropByIdGroup(KnightActConstData.XMLConfig.circle,id,"period_circle_name")
    local circleData = string.split(circleXML,";")
    local t_data = {}
    for index,name in ipairs(circleData) do
        local t = {name=name,state = self.m_state, open = false}
        table.insert(t_data,t)
    end
    --活动未开启
    if self.m_state == KnightActConstData.ActState.NotOpen then
        self.ui:setTableViewDataSource("m_tableView",t_data)
        return
    end
    --活动已开启
    local stageData = self.controller:getKnightStageData()
    local currentStage = self.controller:getStage()
    t_data[currentStage].isCur = true
    for index,v in ipairs(stageData or {}) do
        t_data[index].open = true
        if v.score then
            t_data[index].score = v.score
        end
        if v.upgrade_state then
            t_data[index].upgrade_state = v.upgrade_state
        end
    end
    self.ui:setTableViewDataSource("m_tableView",t_data)
end

function KnightActCirclePopView:onClickBtnClose()
    self:call("closeSelf")
end

return KnightActCirclePopView