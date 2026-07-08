--功能废弃

local AtlantisBossRaidMarchView = class("AtlantisBossRaidMarchView", 
function()
    return PopupBaseView:create()
end
)

function AtlantisBossRaidMarchView:create(cellx,celly, map)
    local view = AtlantisBossRaidMarchView.new()
    Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidMarchView_ui"):create(view, 0)
    if view:initView(cellx,celly, map) then
        return view
    end
end

function AtlantisBossRaidMarchView:initView(cellx,celly, map)
    self:setTitleName( getLang("105150") )
    self.ui.m_msg2Label:setString(getLang("52585129"))
    self.ui.m_msg1Label:setString(getLang(""))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1, getLang("108634"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2, getLang("108635"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn3, getLang("108636"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_donateBtn, getLang("105150"))

    local viewSize = self:getContentSize()
    local s = self.ui.m_infoList:getContentSize()
    local list_size = cc.size(s.width, viewSize.height - self.ui.m_infoList:getPositionY() - 130)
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

    self.cellx = cellx
    self.celly = celly
    self.map = map

    self:generateData()
    return true
end


function AtlantisBossRaidMarchView:generateData()
    TroopsController:call("getInstance"):setProperty("m_tmpFreeSoldiers", {})
    TroopsController:call("getInstance"):setProperty("m_tmpBattleInfos", {})
    TroopsController:call("getInstance"):setProperty("m_tmpConfSoldiers", {})
    self.m_tmpArray = {}

    local armyList = GlobalData:call("shared"):getProperty("armyList")
    for key, army_value in pairs(armyList) do
        if army_value:getProperty("free") > 0 and army_value:getProperty("isArmy") then
            local showArmyLevel = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", key, "level"))
            -- local support_donate = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms", key, "support_donate"))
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
    if #self.m_tmpArray > 0 then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_quickChooseBtn, _lang("105146"))
        self:selectAll()
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_quickChooseBtn, _lang("105149"))
    end
end

function AtlantisBossRaidMarchView:onClickDonateBtn()
    self.map:March(self.cellx, self.celly)
    self:call("closeSelf")
end


-- TableView
function AtlantisBossRaidMarchView:cellSizeForTable1(table, idx)
    return 640, 105
end

function AtlantisBossRaidMarchView:tableCellAtIndex1(table, idx)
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

function AtlantisBossRaidMarchView:tableCellTouched1(table, cell)
    -- if cell ~= nil then
    --     cell:cellTouchEnded()
    -- end
end

function AtlantisBossRaidMarchView:numberOfCellsInTableView1(table)
    return #self.m_tmpArray
end

function AtlantisBossRaidMarchView:getMaxSoilderNum()
	return #self.m_tmpArray
end

function AtlantisBossRaidMarchView:selectAll()
    local maxForceNum = self:getMaxSoilderNum()
    
    for index, value in ipairs(self.m_tmpArray) do
        local soldierId = tostring(value)
        TroopsController:call("getInstance"):call("updateTmpBattleData", soldierId, 0, soldierId, false);
    end

    if (#self.m_tmpArray > 0) then
        local soldierIdCnt = #self.m_tmpArray <= 8 and #self.m_tmpArray or 8
        local preSoldierNum = soldierIdCnt --maxForceNum --math.ceil(/);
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

function AtlantisBossRaidMarchView:unselectAll()
    for index, value in ipairs(self.m_tmpArray) do
        local soldierId = value
        TroopsController:call("getInstance"):call("updateTmpBattleData", soldierId, 0, soldierId, false)
    end
    TroopsController:call("getInstance"):call("makeLoadNumAll")
    self:reloadSoldierView()
    self:updateView()
end

function AtlantisBossRaidMarchView:reloadSoldierView()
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


function AtlantisBossRaidMarchView:onClickLvOrder()
    self:updateNode(1)
end

function AtlantisBossRaidMarchView:onClickTypeOrder()
	self:updateNode(2)
end

function AtlantisBossRaidMarchView:onClickNumOrder()
	self:updateNode(3)
end

function AtlantisBossRaidMarchView:updateNode(clickIndex)
    -- if self.orderNow == clickIndex or not CCCommonUtilsForLua:isFunOpenByKey("new_go_battle") then
    --     return
    -- end
    -- self.ui.m_sp1:setRotation(self.smsCtrl.lvOrder and -90 or 90)
    -- self.ui.m_sp2:setRotation(self.smsCtrl.typeOrder and -90 or 90)
    -- self.ui.m_sp3:setRotation(self.smsCtrl.numOrder and -90 or 90)

    self.ui.m_btn1:setEnabled(clickIndex ~= 1)
    self.ui.m_btn2:setEnabled(clickIndex ~= 2)
    self.ui.m_btn3:setEnabled(clickIndex ~= 3)

    self.orderNow = clickIndex
    -- if self.orderNow == 1 then
    --     self.smsCtrl:notifyMarchViewUpdateByLv()
    -- elseif self.orderNow == 2 then
    --     self.smsCtrl:notifyMarchViewUpdateByType()
    -- elseif self.orderNow == 3 then
    --     self.smsCtrl:notifyMarchViewUpdateByNum()
    -- else
    --     self.smsCtrl:notifyMarchViewUpdateByLv()
    -- end
end

function AtlantisBossRaidMarchView:updateView(params)
    local total = 0
    self.m_armyPoint = 0
    self.rwRatio = 0
    local rwdData = {}
    local battleInfos = TroopsController:call("getInstance"):getProperty("m_tmpBattleInfos")
    for key, value in pairs(battleInfos) do
        if (value > 0) then
            total = total + value
            -- self.m_armyPoint = self.m_armyPoint + self.atCtrl:getDonatePointBySoldierId(key, self.m_donateConfig) * value
            -- local temRdTbl = self.atCtrl:getDonateRewardTbl(key, value, self.m_donateConfig)
            -- rwdData = self.atCtrl:mergeRewardTbl(rwdData, temRdTbl)
        end
    end
end

return AtlantisBossRaidMarchView