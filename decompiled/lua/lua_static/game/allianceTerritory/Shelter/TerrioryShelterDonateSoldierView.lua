-- 联盟庇护所捐兵操作界面
local TerrioryShelterDonateSoldierView = class("TerrioryShelterDonateSoldierView",
	function()
		return PopupBaseView:create()
	end
)
TerrioryShelterDonateSoldierView.__index = TerrioryShelterDonateSoldierView

function TerrioryShelterDonateSoldierView:create(params)
	local view = TerrioryShelterDonateSoldierView.new()
	Drequire("game.allianceTerritory.Shelter.TerrioryShelterDonateSoldierView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function TerrioryShelterDonateSoldierView:initView(params)
    self.atCtrl = require("game.allianceTerritory.AllianceTerritoryController").getInstance()
    self.smsCtrl = require("game.setting.SoildersMarchSettingController").getInstance()
    self.m_params = params
    self.m_soilder_perSet = 0
    self.m_targetIndex = atoi(self.m_params.pointIndex)
    self.m_minArmyLv = atoi(self.m_params.minArmyLv)
    self.m_donateConfig = self.m_params.donateConfig or {}
    self.m_canDonateSoldier = atoi(self.m_params.maxDonate) - atoi(self.m_params.curDonate)
    self.ui.m_lblDonateDes1:setString(getLang("624904", self.m_minArmyLv))
    self.ui.m_lblDonateDes2:setString(getLang("624839", self.m_params.curDonate or "0", self.m_params.maxDonate or "0"))
    self.m_bType = MarchMethodType.MethodShelterDonateSoldier
    self.orderNow = 0
    self:updateNode(1)

	local list_size = self.ui.m_infoList:getContentSize()
    self.m_tabView = cc.TableView:create(list_size)
    self.m_tabView:setTag(1234)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(function(table, cell) self:tableCellTouched1(table, cell)           end, cc.TABLECELL_TOUCHED)
    self.m_tabView:registerScriptHandler(function(table, idx)  return self:cellSizeForTable1(table, idx)     end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(function(table)       return self:numberOfCellsInTableView1(table)  end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(function(table, idx)  return self:tableCellAtIndex1(table, idx)     end, cc.TABLECELL_SIZE_AT_INDEX)
    self.ui.m_infoList:addChild(self.m_tabView, 1)
    
    self:generateData()
	return true
end

function TerrioryShelterDonateSoldierView:generateData()
    TroopsController:call("getInstance"):setProperty("m_tmpFreeSoldiers", {})
    TroopsController:call("getInstance"):setProperty("m_tmpBattleInfos", {})
    TroopsController:call("getInstance"):setProperty("m_tmpConfSoldiers", {})
    self.m_tmpArray = {}

    local armyList = GlobalData:call("shared"):getProperty("armyList")
    for key, army_value in pairs(armyList) do
        if army_value:getProperty("free") > 0 and army_value:getProperty("isArmy") then
            local showArmyLevel = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", key, "level"))
            local support_donate = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms", key, "support_donate"))
            if showArmyLevel >= self.m_minArmyLv and support_donate == 1 then
                local tmpFreeSoldiers = TroopsController:call("getInstance"):getProperty("m_tmpFreeSoldiers")
                local tmpConfSoldiers = TroopsController:call("getInstance"):getProperty("m_tmpConfSoldiers")
    
                tmpFreeSoldiers[key] = army_value:getProperty("free") 
                tmpConfSoldiers[key] = army_value:getProperty("free") 
    
                TroopsController:call("getInstance"):setProperty("m_tmpFreeSoldiers", tmpFreeSoldiers)
                TroopsController:call("getInstance"):setProperty("m_tmpConfSoldiers", tmpConfSoldiers)
    
                local addFlag = false
                for tmp_index, tmp_value in ipairs(self.m_tmpArray) do
                    local armyId = tmp_value
                    local armyLevel = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armyId, "level")) - 1
                    if (armyLevel < army_value:getProperty("armyLevel")) then
                        table.insert(self.m_tmpArray, tmp_index, key)
                        addFlag = true
                        break
                    end
                end
    
                if (not addFlag) then
                    table.insert(self.m_tmpArray, key)
                end
            end
        end
    end
    if #self.m_tmpArray > 0 then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_quickChooseBtn, _lang("105146"))
        self:selectAll()
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_quickChooseBtn, _lang("105149"))
    end
end

-- TableView
function TerrioryShelterDonateSoldierView:cellSizeForTable1(table, idx)
    return 640, 105
end

function TerrioryShelterDonateSoldierView:tableCellAtIndex1(table, idx)
    if idx >= #self.m_tmpArray then
        return nil
    end
    
    local maxForceNum = self:getMaxSoilderNum()
    local cell = table:dequeueCell()
    if idx < #self.m_tmpArray then
        local gid = self.m_tmpArray[idx+1]
        local num = 0;
        local battleInfos = TroopsController:call("getInstance"):getProperty("m_tmpBattleInfos")
        if battleInfos[gid] ~= nil then
            num = battleInfos[gid]
        end

        if cell then
            cell:setData(gid, num, self.m_bType, 0, maxForceNum)
            cell:setTag(idx)
        else
            cell = Drequire("game.CommonPopup.SoldierCell"):create(self, gid, num, self.m_bType, 0, maxForceNum, 0, -1)
            cell:setTag(idx)
        end
    end
    return cell
end

function TerrioryShelterDonateSoldierView:tableCellTouched1(table, cell)
    -- if cell ~= nil then
    --     cell:cellTouchEnded()
    -- end
end

function TerrioryShelterDonateSoldierView:numberOfCellsInTableView1(table)
    return #self.m_tmpArray
end

function TerrioryShelterDonateSoldierView:getMaxSoilderNum()
	return self.m_canDonateSoldier
end

function TerrioryShelterDonateSoldierView:selectAll()
    local maxForceNum = self:getMaxSoilderNum()
    
    for index, value in ipairs(self.m_tmpArray) do
        local soldierId = tostring(value)
        TroopsController:call("getInstance"):call("updateTmpBattleData", soldierId, 0, soldierId, false);
    end

    if (#self.m_tmpArray > 0) then
        local soldierIdCnt = #self.m_tmpArray <= 8 and #self.m_tmpArray or 8
        local preSoldierNum = math.ceil(maxForceNum/soldierIdCnt);
        local _tmpLastNum = maxForceNum;
        
        local tmpQuickNum = {}
        for index, value in ipairs(self.m_tmpArray) do
            local soldierId = value
            local tmpCntNum = TroopsController:call("getInstance"):getProperty("m_tmpConfSoldiers")[soldierId] or 0
            tmpCntNum = tmpCntNum > preSoldierNum and preSoldierNum or tmpCntNum
            tmpCntNum = tmpCntNum > _tmpLastNum and _tmpLastNum or tmpCntNum
            table.insert(tmpQuickNum, tmpCntNum)
            _tmpLastNum = _tmpLastNum - tmpCntNum
            if (index >= soldierIdCnt) then
                break
            end
        end
        
        if (_tmpLastNum >= 0) then
            for index, value in ipairs(self.m_tmpArray) do
                local soldierId = value
                local tmpCntNum = 0
                local sendNum = 0
                tmpCntNum = TroopsController:call("getInstance"):getProperty("m_tmpConfSoldiers")[soldierId] or 0
                if (index <= #tmpQuickNum) then
                    tmpCntNum = tmpCntNum - tmpQuickNum[index]
                    tmpCntNum = tmpCntNum > _tmpLastNum and _tmpLastNum or tmpCntNum
                    tmpQuickNum[index] = tmpQuickNum[index] + tmpCntNum
                    sendNum = tmpQuickNum[index]
                    _tmpLastNum = _tmpLastNum - tmpCntNum
                else
                    tmpCntNum = tmpCntNum > _tmpLastNum and _tmpLastNum or tmpCntNum;
                    sendNum = tmpCntNum;
                    _tmpLastNum = _tmpLastNum - tmpCntNum;
                end
                
                TroopsController:call("getInstance"):call("updateTmpBattleData", soldierId, sendNum, soldierId, false)
                if (_tmpLastNum <= 0 and index >= soldierIdCnt) then
                    break
                end
            end
            TroopsController:call("getInstance"):call("makeLoadNumAll")
            self:updateView()
        end
    end
    self:reloadSoldierView()
end

function TerrioryShelterDonateSoldierView:unselectAll()
    for index, value in ipairs(self.m_tmpArray) do
        local soldierId = value
        TroopsController:call("getInstance"):call("updateTmpBattleData", soldierId, 0, soldierId, false)
    end
    TroopsController:call("getInstance"):call("makeLoadNumAll")
    self:reloadSoldierView()
    self:updateView()
end

function TerrioryShelterDonateSoldierView:reloadSoldierView()
    if self.m_tabView and self.soldierOffset then
        self.soldierOffset = self.m_tabView:getContentOffset()
    end
    self.m_tabView:reloadData()
    if self.soldierOffset then
        self.m_tabView:setContentOffset(self.soldierOffset)
    else
        self.soldierOffset = self.m_tabView:getContentOffset()
    end
end

-- 显示奖励
function TerrioryShelterDonateSoldierView:showRewardData(rwdData)
    if #rwdData > 0 then
        table.sort( rwdData, function (a, b)
            if a.value and b.value then
                return atoi(a.value.id) < atoi(b.value.id)
            else
                return true
            end
        end )
		if self.ui.m_listRewardTableView and self.offset then
            self.offset = self.ui.m_listRewardTableView:getContentOffset()
        end
    
        self.ui:setTableViewDataSource("m_listRewardTableView", rwdData)
        
        if self.offset then
            self.ui.m_listRewardTableView:setContentOffset(self.offset)
        else
            self.offset = self.ui.m_listRewardTableView:getContentOffset()
        end
    else
        self.ui:setTableViewDataSource("m_listRewardTableView", {})
    end
end

function TerrioryShelterDonateSoldierView:onEnter()
	UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.updateView        , MessageType.MSG_TROOPS_BATTLE_LOAD)
    registerScriptObserver(self, self.soilderSetUpdate      , MessageType.MSG_SOILDERSET_UPDATE)
end

function TerrioryShelterDonateSoldierView:onExit()
    unregisterScriptObserver(self, MessageType.MSG_TROOPS_BATTLE_LOAD)
    unregisterScriptObserver(self, MessageType.MSG_SOILDERSET_UPDATE)
end

function TerrioryShelterDonateSoldierView:updateView(params)
    local total = 0
    self.m_armyPoint = 0
    self.rwRatio = 0
    local rwdData = {}
    local battleInfos = TroopsController:call("getInstance"):getProperty("m_tmpBattleInfos")
    for key, value in pairs(battleInfos) do
        if (value > 0) then
            total = total + value
            self.m_armyPoint = self.m_armyPoint + self.atCtrl:getDonatePointBySoldierId(key, self.m_donateConfig) * value
            local temRdTbl = self.atCtrl:getDonateRewardTbl(key, value, self.m_donateConfig)
            rwdData = self.atCtrl:mergeRewardTbl(rwdData, temRdTbl)
        end
    end
    self.ui.m_msg1Label:setString(total .. "/")
    self.ui.m_msg3Label:setString(self:getMaxSoilderNum())
    self.ui.m_msg2Label:setString(self.m_armyPoint)
    self.ui.m_donateBtn:setEnabled(total > 0)
    self:showRewardData(rwdData)
end

function TerrioryShelterDonateSoldierView:onBtnInfo()
    local rewardTab = {}
    rewardTab[#rewardTab + 1] = {type = 1000, label = getLang("624846")}
    local temRd1 = self.atCtrl:getDonateRewardTblByLevel(1, 10, self.m_donateConfig)
    for k, v in pairs(temRd1) do
        v.value.num = nil
        rewardTab[#rewardTab + 1] = v
    end
    rewardTab[#rewardTab + 1] = {type = 1000, label = getLang("624847")}
    local temRd2 = self.atCtrl:getDonateRewardTblByLevel(11, 13, self.m_donateConfig)
    for k, v in pairs(temRd2) do
        v.value.num = nil
        rewardTab[#rewardTab + 1] = v
    end

    local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(rewardTab, 0, getLang("138572"), "")
    PopupViewController:call("addPopupView", view)
end

function TerrioryShelterDonateSoldierView:onClickLvOrder()
    self:updateNode(1)
end

function TerrioryShelterDonateSoldierView:onClickTypeOrder()
	self:updateNode(2)
end

function TerrioryShelterDonateSoldierView:onClickNumOrder()
	self:updateNode(3)
end

function TerrioryShelterDonateSoldierView:updateNode(clickIndex)
    if self.orderNow == clickIndex or not CCCommonUtilsForLua:isFunOpenByKey("new_go_battle") then
        return
    end
    self.ui.m_sp1:setRotation(self.smsCtrl.lvOrder and -90 or 90)
    self.ui.m_sp2:setRotation(self.smsCtrl.typeOrder and -90 or 90)
    self.ui.m_sp3:setRotation(self.smsCtrl.numOrder and -90 or 90)

    self.ui.m_btn1:setEnabled(clickIndex ~= 1)
    self.ui.m_btn2:setEnabled(clickIndex ~= 2)
    self.ui.m_btn3:setEnabled(clickIndex ~= 3)

    self.orderNow = clickIndex
    if self.orderNow == 1 then
        self.smsCtrl:notifyMarchViewUpdateByLv()
    elseif self.orderNow == 2 then
        self.smsCtrl:notifyMarchViewUpdateByType()
    elseif self.orderNow == 3 then
        self.smsCtrl:notifyMarchViewUpdateByNum()
    else
        self.smsCtrl:notifyMarchViewUpdateByLv()
    end
end

function TerrioryShelterDonateSoldierView:soilderSetUpdate(ref)
    if (ref == nil) then
        return
    end

    local receiver = dictToLuaTable(ref)
    if (receiver == nil) then
        return
    end

    local cInt1 = tonumber(receiver["lvSet"])
    if cInt1 then
        self.m_lvSet = cInt1
        self:unselectAll()
        self:generateData()
    end
    
    local cInt2 = tonumber(receiver["perSet"])
    if cInt2 then
        self.m_soilder_perSet = cInt2
    end
    
    local cBool1 = receiver["lvOrderSet"]
    if cBool1 ~= nil then
        self.m_lvOrderSet = cBool1
        self:sortTmpArrayByLv()
    end
    
    local cBool2 = receiver["typeOrderSet"]
    if cBool2 ~= nil then
        self.m_typeOrderSet = cBool2
        self:sortTmpArrayByType()
    end
    
    local cBool3 = receiver["numOrderSet"]
    if cBool3 ~= nil then
        self.m_numOrderSet = cBool3
        self:sortTmpArrayByNum()
    end
    
    self:reloadSoldierView()
end

-- 按指定字段排序
function TerrioryShelterDonateSoldierView:sortTmpArrayByLv()
    local compare = function (armgId1, armgId2)
        local lvRank1 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId1, "level_rank")) or 0
        local lvRank2 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId2, "level_rank")) or 0
        -- true代表升序 false降序
        if self.m_lvOrderSet then
            return lvRank1 < lvRank2
        else 
            return lvRank2 < lvRank1
        end
    end
    
    table.sort(self.m_tmpArray, compare)
end

function TerrioryShelterDonateSoldierView:sortTmpArrayByType()
    local compare = function (armgId1, armgId2)
        local armRank1 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId1, "arms_rank")) or 0
        local armRank2 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId2, "arms_rank")) or 0
        if self.m_typeOrderSet then
            return armRank1 < armRank2
        else 
            return armRank2 < armRank1
        end
    end
    
    table.sort(self.m_tmpArray, compare)
end

function TerrioryShelterDonateSoldierView:sortTmpArrayByNum()
    local compare = function (armgId1, armgId2)
        local armyList = GlobalData:call("shared"):getProperty("armyList")
        local armNum1 = armyList[armgId1]:getProperty("free")
        local armNum2 = armyList[armgId2]:getProperty("free")
        if self.m_numOrderSet then
            return armNum1 < armNum2
        else 
            return armNum2 < armNum1
        end
    end
    
    table.sort(self.m_tmpArray, compare)
end


function TerrioryShelterDonateSoldierView:onClickDonateBtn()
    local soldierDict = TroopsController:call("getInstance"):call("saveBattle")
    -- local march_dict = CCDictionary:create()
    -- march_dict:setObject(CCString:create(self.m_targetIndex), "index")
    -- march_dict:setObject(CCString:create(self.m_bType), "marchType")
    -- march_dict:setObject(soldierDict, "army")
    -- WorldController:call("getInstance"):call("sendWorldMarchCommand", march_dict)
    -- PopupViewController:call("forceClearAll", true)
    
    -- 不走出征队列，用新协议
    self.atCtrl:requestShelterDonateSoldier(soldierDict)
    PopupViewController:call("forceClearAll", true)
end

function TerrioryShelterDonateSoldierView:onClickQuickChooseBtn()
    if (#self.m_tmpArray == 0) then
        return
    end
	if(math.floor(TroopsController:call("getInstance"):getProperty("m_curLoadNum")) == 0) then
        self:selectAll()
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_quickChooseBtn, _lang("105146"))
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_quickChooseBtn, _lang("105149"))
        self:unselectAll()
    end
end

return TerrioryShelterDonateSoldierView
