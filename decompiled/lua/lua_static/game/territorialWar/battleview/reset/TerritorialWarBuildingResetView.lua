--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            重置面板                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarBuildingResetView = class("TerritorialWarBuildingResetView", function() 
    return PopupBaseView:create() 
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarBuildingResetView:create(data, cityIndex, cityInfoServerId)
    local view = TerritorialWarBuildingResetView.new()
	Drequire("game.territorialWar.battleview.reset.TerritorialWarBuildingResetView_ui"):create(view, 1)
	view:initView(data, cityIndex, cityInfoServerId)
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *             重置面板应用于两种建筑                                                              *
 *             古堡之眼（type 200）可重置古堡                                                      *
 *             水井之眼（type 202）可重置水井                                                      *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarBuildingResetView:initView(data, cityIndex, cityInfoServerId)
    self.data             = data
    self.cityIndex        = cityIndex
    self.cityInfoServerId = cityInfoServerId

    self.ui.m_labelTitle:setString(getLang("52525325")) --52525325=重置水井
    self.ui.m_des:setString(getLang("52525327")) --52525327=您可以重置敌方水井为中立状态，并遣返守军。

    if data.buildInfo[1].type == "200" then 
        self.ui.m_labelTitle:setString(getLang("52525324")) --52525324=重置古堡
        self.ui.m_des:setString(getLang("52525326")) --52525326=您可以重置敌方古堡为中立状态，并遣返守军。
    end

    self:updateNextUseSkillTime()
    self.ui:setTableViewDataSource("m_list", data.buildInfo)

    TerritorialWarController.getInstance():getNoticeCenter():ignoreScope(self)
    TerritorialWarController.getInstance():getNoticeCenter():listen(
        "TerritorialWarBuildingResetCell", function(a,id)
        a:listenReset(id)
    end, self)
end

 --[[********************************************************************************************
 * updateNextUseSkillTime -- 更新重置功能使用cd时间                                               *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarBuildingResetView:updateNextUseSkillTime()
    self.waitTime = math.ceil(self.data.nextUseSkillTime/1000 - getTimeStamp())
    if self.waitTime > 0 and self.waitTime ~= nil then 
        self.ui.m_state:setVisible(true)
        self.ui.m_state:setString(getLang("52525332", self.waitTime)) --52525332=冷却中：{0}s
        self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    else
        self.ui.m_state:setVisible(false)
    end
end

 --[[********************************************************************************************
 * listenReset -- 当cell中点击重置时，调用此函数，执行重置操作                                        *
 *                重置操作完成后，开启cd倒计时                                                     *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarBuildingResetView:listenReset(resetBuildingId)
    TerritorialWarController:getInstance():resetbuilding(
        self.data.buildingId, 
        resetBuildingId, 
        function(tbl)
            -- self.data.nextUseSkillTime = tonumber(tbl.nextUseSkillTime)
            -- self:updateNextUseSkillTime()
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525350")) --52525350=重置成功！
            self:reGetWorldDetailInfo()
    end)
end

 --[[********************************************************************************************
 * updateTime -- 更新cd倒计时                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarBuildingResetView:updateTime()
    self.waitTime = self.waitTime - 1
    self.ui.m_state:setString(getLang("52525332", self.waitTime)) --52525332=冷却中：{0}s
    if self.waitTime <= 0 then 
        self.ui.m_state:setVisible(false)
        if self.entry then
            unscheduleLuaScriptFunc(self.entry)
            self.entry = nil
        end
        self:reGetWorldDetailInfo()
    end
end

 --[[********************************************************************************************
 * reGetWorldDetailInfo -- 当倒计时结束时，或者 在重置之后，重新拉取点信息                             *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarBuildingResetView:reGetWorldDetailInfo()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfoServerId)
    cmd:send()
end

 --[[********************************************************************************************
 * refreshDetail -- 获取点信息回调                                                                *
 *                                                                                             *
 *=============================================================================================]]
 function TerritorialWarBuildingResetView:refreshDetail(ref)
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end
    
    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then 
        return 
    end

    --解析传递过来的数据
    -- http://10.1.3.209:8181/docs/a/a-1e2agm8oh84nc
    local viewData            = {}
    viewData.allianceId       = data.allianceId --占领者联盟id 没有占领不发
    viewData.campId           = tonumber(data.campId) --占领者阵营id 没有占领不发1 红 2 蓝
    viewData.occupyRewardNum  = tonumber(data.occupyRewardNum) --定时可获取的晶矿数
    viewData.occupyRewardTime = tonumber(data.occupyRewardTime) -- 定时获取晶矿的 时间间隔 毫秒
    viewData.calcScoreTime    = tonumber(data.calcScoreTime) --下次发晶矿的时间 毫秒 无人占领 设置0
    viewData.buildingId       = data.buildingId
    viewData.nextUseSkillTime = tonumber(data.nextUseSkillTime) --下次使用技能时间
    viewData.buildInfo        = data.buildInfo
    viewData.owner            = data.owner
    viewData.armyNum          = data.armyNum
    viewData.armyMaxNum       = data.armyMaxNum

    self:initView(viewData, self.cityIndex, self.cityInfoServerId)
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarBuildingResetView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    TerritorialWarController.getInstance():getNoticeCenter():ignoreScope(self)
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

 --[[********************************************************************************************
 * onCloseButtonClick -- 关闭界面                                                                *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarBuildingResetView:onCloseButtonClick()
    self:call("closeSelf")
end

return TerritorialWarBuildingResetView