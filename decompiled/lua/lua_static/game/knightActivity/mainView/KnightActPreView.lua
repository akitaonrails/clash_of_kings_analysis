local KnightActPreView = class("KnightActPreView",cc.Layer)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

function KnightActPreView:create(viewSize)
    local view = KnightActPreView.new()
    Drequire("game.knightActivity.mainView.KnightActPreView_ui"):create(view,0,viewSize)
    if view:initView() then
        return view
    end
end

function KnightActPreView:initView()
    self.controller = require("game.knightActivity.KnightActivityController"):getInstance()
    self.m_state = self.controller:getState()
    self.ui.m_tipsLbl2:setString(getLang("681924"))
    self:initData()
    return true
end

function KnightActPreView:initData(  )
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
    self:addAni()
end

function KnightActPreView:addAni()
    self.ui.m_aniNode:removeAllChildren()
    --箭头
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath .. "sk_KnightActSword.atlas" 
    local skin_json = rootPath .. "sk_KnightActSword.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if animationObj then
            animationObj:setPosition(0,-70)
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, "animation", true)         
            self.ui.m_aniNode:addChild(animationObj)
        end
    end
end

function KnightActPreView:onEnter( )
    self:registerUpdate()
end

function KnightActPreView:onExit( )
    self:unregisterUpdate()
end

function KnightActPreView:registerUpdate( )
    if self.m_entryId then
        self:unregisterUpdate()
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()
end

function KnightActPreView:unregisterUpdate( )
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function KnightActPreView:update(t)
    local openTime = 0
    local dialog = "681923"
    if self.m_state == KnightActConstData.ActState.NotOpen then
        openTime = self.controller:getStartTime()
    else
        openTime = self.controller:getStageStartTime()
        dialog = "681925"
    end
    local lessTime = openTime - getTimeStamp()
    if lessTime >= 0 then
        self.ui.m_stateLabel:setString(getLang(dialog,CC_SECTOA(lessTime)))
    else
        self:unregisterUpdate()
    end
end

return KnightActPreView