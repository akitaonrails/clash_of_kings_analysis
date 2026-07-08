
local KingReturnMissionView_new = class("KingReturnMissionView_new", function()
    return cc.Layer:create()
end)


--废弃掉
-- local KingReturnGetDayMissionRewardCmd = class("KingReturnGetDayMissionRewardCmd", LuaCommandBase)
-- function KingReturnGetDayMissionRewardCmd.create()
--     MyPrint("KingReturnGetDayMissionRewardCmd.create")
--     local ret = KingReturnGetDayMissionRewardCmd.new()
--     ret:initWithName("goddessreturn.award_day_return")
--     return ret
-- end

-- function KingReturnGetDayMissionRewardCmd:handleReceive(dict)
--     local flag, params = self:parseMsg(dict)
--     MyPrint("KingReturnGetDayMissionRewardCmd:handleReceive | parse flag=", flag)
--     if (type(flag) == "boolean") then
--         return flag
--     end
--     CCSafeNotificationCenter:postNotification("get_day_reward_over", params)
--     return true
-- end


function KingReturnMissionView_new:create(viewSize)
    local view = KingReturnMissionView_new.new()
    Drequire("game.activity.toNewServer.KingReturnMissionView_new_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function KingReturnMissionView_new:ctor()
	MyPrint('KingReturnMissionView_new:ctor')
	self.ctl = ToNewServerController.getInstance().missionCtl
	ToNewServerController.getInstance():getMissionData_v2()
end

function KingReturnMissionView_new:initView()
    --dump("KingReturnMissionView_new:initView+++")
    CCLoadSprite:call("doResourceByCommonIndex", 11, true)
    CCLoadSprite:call("loadDynamicResourceByName", "ArtUseRes")
    local spr = nil
    local icon = CCLoadSprite:call("getSF", "UserDragonReward.png")
    if icon ~= nil then
        spr = CCLoadSprite:call("createSprite", "UserDragonReward.png")
    else
        dump("error:dragon gift bg icon is not found+++")
        spr = CCLoadSprite:call("createSprite", "banner.png")
        -- self.ui.m_pNodePic:setScale(1)
    end
    self:showCallback()
    -- self:initData()
    local label_wid = self.ui.m_dollorLabel:getContentSize().width
    self.ui.m_extraNode:setVisible(false)
    -- self.ui.m_getMoreNode:setPositionX(self.ui.m_dollorLabel:getPositionX()+label_wid + 60)
    return true
end

-- function KingReturnMissionView_new:updateTime( dt )
--     local now = getTimeStamp()

-- end

function KingReturnMissionView_new:showCallback()
    local tinfo = ToolController:call("getToolInfoForLua", ToNewServerController.getInstance().itemId) --“美元”
    self.ui.m_numLabel:setString(getLang("4249621"))
    if tinfo then      
        self.ui.m_dollorLabel:setString("$"..tinfo:call("getCNT"))
    else
        self.ui.m_dollorLabel:setString("$0")
    end
end

function KingReturnMissionView_new:onFinished( params )
    local tbl = dictToLuaTable(params)
    self:showParticle()
    self:showCallback()
    self.m_allTipnums = self.m_allTipnums - 1
    self.ctl.tipsNum = self.m_allTipnums 
    if tbl.infoDic.taskId then
        for k, v in pairs(self.m_taskList or {}) do
            if v.taskId == tbl.infoDic.taskId then
                v.awardState = "1"
                break
            end
        end
    end
    CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")
end

function KingReturnMissionView_new:showParticle( )
    local sc = cc.ScaleTo:create(0.5,1.4)
    local sc2 = cc.ScaleTo:create(0.1,1)
    local sequence = cc.Sequence:create(sc,sc2)
    self.ui.m_dollorLabel:runAction(sequence)
end


function KingReturnMissionView_new:onEnter()
    self:onEnterFrame()
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false))
    registerScriptObserver(self, self.getDataBack, 'refersh_mission_bonus_data')
    registerScriptObserver(self, self.onFinished, "got_mission_bonus") 
    registerScriptObserver(self, self.onDayCellClicked, "kingReturnMissionDayCellTouched") 
    registerScriptObserver(self, self.onGetDayRewardOver, "get_day_reward_over") 
    registerScriptObserver(self, self.setDayMissionData, MSG_GET_REWARD_DETAIL_BACK)
    registerScriptObserver(self, self.onGetConloginRewardOver, "kingReturnConloginReward") 
end

function KingReturnMissionView_new:onExit()
    unregisterScriptObserver(self, 'refersh_mission_bonus_data')
    unregisterScriptObserver(self, "got_mission_bonus")
    unregisterScriptObserver(self, "kingReturnMissionDayCellTouched")
    unregisterScriptObserver(self, "get_day_reward_over")
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
    unregisterScriptObserver(self, "kingReturnConloginReward") 
    if self.entry then self:getScheduler():unscheduleScriptEntry(self.entry) end
end

function KingReturnMissionView_new:onEnterFrame(dt)
    local endTime = ToNewServerController.getInstance().endTime
    local now = getTimeStamp() 
    if endTime - now > 0 then
        self.ui.m_timeTitle:setString(getLang("4250152", format_time(endTime - now)))
    else
        CCSafeNotificationCenter:postNotification("close_KingReturnView")
    end
end

function KingReturnMissionView_new:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("KingReturnLevel"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

-- 界面初始化数据
function KingReturnMissionView_new:getDataBack(params)
    -- local tbl = dictToLuaTable(params)
    -- dump(tbl.taskDayInfos, "KingReturnMissionView_new:getDataBack!!!!")
    self:setData(params)
end

function KingReturnMissionView_new:onDayCellClicked( params )
    -- local tbl = dictToLuaTable(params)
    -- if tbl.clickedEnum then 
    --     self.m_selectEnum = tbl.clickedEnum
    --     self:setMissionList()
    -- end
end
--领取完每日额外奖励后
function KingReturnMissionView_new:onGetDayRewardOver( params )
    local tbl = dictToLuaTable(params)
    self.ui.m_getButton:setEnabled(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("101312"))
    GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.rewardArray), true)
end

--领取完连续登陆奖励
function KingReturnMissionView_new:onGetConloginRewardOver()
    local chestSp = CCLoadSprite:createSprite("common11baoxiangkaijin.png")
    self.ui.m_chestNode:removeAllChildren()
    self.ui.m_chestNode:addChild(chestSp)
    self.ui.m_chestBtn:setEnabled(false)
end

function KingReturnMissionView_new:setData(params)
    local tbl = dictToLuaTable(params)
    -- dump(tbl, "KingReturnMissionView_new")
    self.ui.m_extraNode:setVisible(true)
    -- self.m_curDay = math.min(tbl.curDay, #string.split(ToNewServerController.m_missionDayDescStr, "|"))
    -- self.m_selectDay = math.min(tbl.curDay, #string.split(ToNewServerController.m_missionDayDescStr, "|"))
    -- self.m_offlineDays = tbl.offlineDays
    self.m_taskList = tbl.taskDayInfos
    -- self.m_dayAwardId = tbl.dayAwardId
    -- self.m_dayAwardState = tbl.dayAwardState
    -- self.m_dayFinishNum = tonumber(tbl.dayFinishNum)
    self.conLoginDays = atoi(tbl.conLoginDays)
    self.conLoginDaysMax = atoi(tbl.conLoginDaysMax)
    self.gotConLoginReward = (tbl.gotConLoginReward == "1")
    self.conLoginRewardId = tbl.conLoginRewardId
    if self.conLoginRewardId then GlobalData:call("checkAndRequestRewardData", self.conLoginRewardId) end

    local percent = self.conLoginDaysMax ~= 0 and self.conLoginDays / self.conLoginDaysMax or 0
    self.ui.m_pSalesBar:setScaleX(percent)
    self.ui.m_progressTxt:setString(getLang("4250144", self.conLoginDays .. "/" .. self.conLoginDaysMax))
    self.ui.m_continueTitle:setString(getLang("4250143", self.conLoginDaysMax))

    local bg = "common11baoxiangjin.png"
    if self.gotConLoginReward then bg = "common11baoxiangkaijin.png" end

    local chestSp = CCLoadSprite:createSprite(bg)
    self.ui.m_chestNode:removeAllChildren()
    self.ui.m_chestNode:addChild(chestSp)
    
    self.m_showData = {}
    self.m_tipsList = {}
    self.m_allTipnums = 0

    local rewardArray = {}
    for k, v in pairs(self.m_taskList or {}) do
        local _type = CCCommonUtilsForLua:getPropByIdGroup("lucky_return_tasks2", v.taskId, "type")
        if self.m_tipsList[_type] == nil then
            self.m_tipsList[_type] = 0
        end
        if v.awardState == "0" and tonumber(CCCommonUtilsForLua:getPropByIdGroup("lucky_return_tasks2", v.taskId, "target_num")) <= tonumber(v.num) then
            self.m_allTipnums = self.m_allTipnums + 1
            self.m_tipsList[_type] = self.m_tipsList[_type] + 1
        end

        table.insert(rewardArray, v.reward)
    end
    GlobalData:call("requestMultiRewardData", rewardArray)

    self.ctl.tipsNum = self.m_allTipnums
    CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")
    self:setEnumData()
    self:setMissionList()
    --self:setDayMissionData()
    -- local dict = CCDictionary:create()
    -- dict:setObject(CCString:create(self.m_selectEnum), "clickedEnum") --默认显示当前天任务
    -- CCSafeNotificationCenter:postNotification("kingReturnMissionDayCellTouched", dict)
end
--设置选择天数list
function KingReturnMissionView_new:setEnumData(  )
    --local missionDayDescVec = string.split(ToNewServerController.m_missionDayDescStr, "|")
    local enumData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("lucky_return_tasks2")
    -- dump(xmlData, "xmlData")
    local tMap = {}
    for k, v in ipairs4ScatteredT(xmlData) do
        local _type = tostring(v.type)
        if not tMap[_type] then
            table.insert(enumData, {dialog = _type, tipsNum = self.m_tipsList[tostring(_type)]})
            tMap[_type] = 1
        end
        if not self.m_selectEnum then self.m_selectEnum = _type end
    end

    local function sort(a, b) return a.dialog < b.dialog end
    table.sort(enumData, sort)
    
    local function select(cell)
        if self.m_selectEnum == cell:getEnum() then
            return true
        else
            return false
        end
    end

    for _, data in ipairs(enumData) do data.selectCb = select end
    self.enumData = enumData
    -- self.ui:setTableViewDataSource("m_dayListView", enumData)

    self.m_tableView = cc.TableView:create(self.ui.m_enumNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)                                                                                                                                                                                                                                                                                                                                                                                                   
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    --self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll1(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable1(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex1(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView1(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(function(tab, cell) self:tableCellTouched1(tab, cell) end, cc.TABLECELL_TOUCHED)
	self.ui.m_enumNode:addChild(self.m_tableView)
	--self.m_tableView:setTouchEnabled(false)
	self.m_tableView:reloadData()
    
    -- local offset = math.max(188*math.min(tonumber(self.m_curDay), #dayData)-410, 0)
    -- self.ui.m_dayListView:setContentOffset(cc.p(-offset, 0))
end
--设置界面下方每日额外奖励部分
function KingReturnMissionView_new:setDayMissionData(  )
    -- self.ui.m_titleLabel:setString(getLang("4250073", tostring(ToNewServerController.m_dayMissionNeedCount), tostring(self.m_offlineDays)) .. " ("..tostring(self.m_dayFinishNum).."/"..tostring(ToNewServerController.m_dayMissionNeedCount)..")")
    -- if self.m_dayAwardState == "1" then 
    --     self.ui.m_getButton:setEnabled(false)
    --     CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("101312")) --已领取
    -- elseif self.m_dayAwardState == "0" and self.m_dayFinishNum >= ToNewServerController.m_dayMissionNeedCount then
    --     self.ui.m_getButton:setEnabled(true)
    --     CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("138029")) --领取
    -- elseif self.m_dayAwardState == "0" and self.m_dayFinishNum < ToNewServerController.m_dayMissionNeedCount then
    --     self.ui.m_getButton:setEnabled(false)
    --     CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("138029")) --领取
    -- end
    -- local rwd = GlobalData:call("getCachedRewardData", self.m_dayAwardId)
    -- self.rwdData = arrayToLuaTable(rwd)
    -- if #self.rwdData == 0 then 
    --     GlobalData:call("checkAndRequestRewardData", self.m_dayAwardId)
    -- else
    --     self.ui:setTableViewDataSource("m_listView", self.rwdData)
    -- end
    -- if self.entry == nil then 
    --     self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
    --         self:onEnterFrame(dt)
    --     end, 1, false))
    -- end
end
--设置任务list
function KingReturnMissionView_new:setMissionList()
    self.m_showData = {}
    for k, v in pairs(self.m_taskList or {}) do
        local _type = CCCommonUtilsForLua:call("getPropByIdGroup", "lucky_return_tasks2", v.taskId, "type")
        Dprint("_type, self.m_selectEnum", _type, self.m_selectEnum)
        if tostring(_type) == tostring(self.m_selectEnum) then
            local state = 0
            local sort = 0
            if v.awardState == "0" and tonumber(CCCommonUtilsForLua:getPropByIdGroup("lucky_return_tasks2", v.taskId, "target_num")) <= tonumber(v.num) then 
                state = 1
                sort = 2
            elseif v.awardState == "0" and tonumber(CCCommonUtilsForLua:getPropByIdGroup("lucky_return_tasks2", v.taskId, "target_num")) > tonumber(v.num) then 
                state = 0
                sort = 1
            else
                state = 2
                sort = 0
            end
            local gold_param = CCCommonUtilsForLua:getPropByIdGroup("lucky_return_tasks2", v.taskId, "gold_param")
            gold_param = gold_param ~= "" and gold_param or nil
            local data = {num = v.num, taskId = v.taskId, state = state, sort = sort, missionType = "new_return_mission", gold_param = gold_param, rewardId = v.reward}
            self.m_showData[#self.m_showData + 1] = data
        end
    end
    function sortBySort(a,b) 
        if tonumber(a.sort) == tonumber(b.sort) then
            return a.taskId < b.taskId
        else
            return tonumber(a.sort) > tonumber(b.sort) 
        end
    end
    table.sort( self.m_showData, sortBySort)
    self.ui:setTableViewDataSource("m_listTableView", self.m_showData)
end

function KingReturnMissionView_new:cellSizeForTable1(tabView, idx)
    return 180, 60
end

function KingReturnMissionView_new:tableCellAtIndex1(tabView, idx)
    if idx >= table.getn(self.enumData) then return end
    
    local cell = tabView:dequeueCell()
    if not cell then
        cell = Drequire("game.activity.toNewServer.KingReturnMissionDayCell"):create()
    end
    cell:refreshCell(self.enumData[idx + 1], idx)
    return cell
end

function KingReturnMissionView_new:tableCellTouched1(tab, cell)
    if cell then
        self.m_selectEnum = cell:getEnum()
        self:setMissionList()
        CCSafeNotificationCenter:postNotification("KingReturnMissionDayCell:cellTouched")
	end
end

function KingReturnMissionView_new:numberOfCellsInTableView1(tabView)
    return #self.enumData
end

function KingReturnMissionView_new:onGetButtonClick( )
    -- local cmd = KingReturnGetDayMissionRewardCmd.create()
    -- cmd:send()
end

function KingReturnMissionView_new:onClickUseBtn(  )
    CCSafeNotificationCenter:postNotification("KingReturnView:jumpToIndexView",CCString:create("discount"))
end

function KingReturnMissionView_new:onChestBtnClick()
    Dprint("self.gotConLoginReward, self.conLoginRewardId", self.gotConLoginReward, self.conLoginRewardId)
    if self.conLoginRewardId and self.gotConLoginReward == false then
        local rwdData = GlobalData:call("getCachedRewardData", tostring(self.conLoginRewardId))
        rwdData = arrayToLuaTable(rwdData)
        -- dump(rwdData, "rwdData")
        if #rwdData > 0 then  
            -- myRequire("game.CommonPopup.RewardShowView")
            local function callback() ToNewServerController.getInstance():getConloginReward() end
            -- local canGet = self.conLoginDays >= self.conLoginDaysMax
            -- local view = RewardShowView.create(rwdData, getLang("114109"), canGet, callback)
            -- PopupViewController:call("addPopupView", view)
            local paras = {}
            paras.sourceData = rwdData
            paras.canGet = self.conLoginDays >= self.conLoginDaysMax
            paras.callback = callback
            -- paras.gold = self.rewardGold
            paras.title = "114109"
            paras.type = "reward"
            local view = Drequire("game.activity.toNewServer.KingReturnLibaoView"):create(paras)
            PopupViewController:call("addPopupView", view)
        end
    end
end

return KingReturnMissionView_new

