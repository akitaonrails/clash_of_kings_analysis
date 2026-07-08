--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            重置面板                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBTerritorialWarBuildingResetView = class("DBTerritorialWarBuildingResetView", function() 
    return PopupBaseView:create() 
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingResetView:create(data, cityIndex, cityInfoServerId)
    local view = DBTerritorialWarBuildingResetView.new()
	Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.reset.DBTerritorialWarBuildingResetView_ui"):create(view, 1)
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
function DBTerritorialWarBuildingResetView:initView(data, cityIndex, cityInfoServerId)
    self.data             = data
    self.cityIndex        = cityIndex
    self.cityInfoServerId = cityInfoServerId

    self.ui.m_labelTitle:setString(getLang("52525325")) --52525325=重置水井
    self.ui.m_des:setString(getLang("52525327")) --52525327=您可以重置敌方水井为中立状态，并遣返守军。

    if data.buildInfo[1].type == tostring(WorldCityType.DB_TERRITORIAL_WAR_OLD_CASTLE) then 
        self.ui.m_labelTitle:setString(getLang("52525324")) --52525324=重置古堡
        self.ui.m_des:setString(getLang("52525326")) --52525326=您可以重置敌方古堡为中立状态，并遣返守军。
    end

    self:updateNextUseSkillTime()
    self.ui:setTableViewDataSource("m_list", data.buildInfo)

    DBTerritorialWarController.getInstance():getNoticeCenter():ignoreScope(self)
    DBTerritorialWarController.getInstance():getNoticeCenter():listen(
        "DBTerritorialWarBuildingResetCell", function(a,id)
        a:listenReset(id)
    end, self)
end

 --[[********************************************************************************************
 * updateNextUseSkillTime -- 更新重置功能使用cd时间                                               *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingResetView:updateNextUseSkillTime()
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
function DBTerritorialWarBuildingResetView:listenReset(resetBuildingId)
    DBTerritorialWarController:getInstance():resetbuilding(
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
function DBTerritorialWarBuildingResetView:updateTime()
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
function DBTerritorialWarBuildingResetView:reGetWorldDetailInfo()
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfoServerId)
    cmd:send()
end

 --[[********************************************************************************************
 * refreshDetail -- 获取点信息回调                                                                *
 *                                                                                             *
 *=============================================================================================]]
 function DBTerritorialWarBuildingResetView:refreshDetail(ref)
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
    viewData.campId           = tonumber(data.campId) --占领者阵营id 没有占领不发 0 红 1 蓝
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
 * onEnter -- onEnter生命周期                                                                    *
 *            WorldDetailCommand 发送，获取点信息                                                 *
 *                                                                                             *
 *=============================================================================================]]
 function DBTerritorialWarBuildingResetView:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingResetView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    DBTerritorialWarController.getInstance():getNoticeCenter():ignoreScope(self)
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

 --[[********************************************************************************************
 * onCloseButtonClick -- 关闭界面                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBTerritorialWarBuildingResetView:onCloseButtonClick()
    self:call("closeSelf")
end

return DBTerritorialWarBuildingResetView