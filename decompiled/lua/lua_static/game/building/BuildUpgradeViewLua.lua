-- 建筑升级
local BuildUpgradeViewLua = class("BuildUpgradeViewLua", function() return ArcPopupBaseView:call("create", 9) end)

local LUCKDAY_EFFECT_NOTIFY = "LuckdayActivityEffectNotify"
local MSG_REFREASH_BUILD_UPGRADE = "msg_refreash_build_upgrade"
local MSG_UPDATE_BUILDING_AND_SCENE = "msg_update_building_and_scene"
local MSG_SHOW_TIME_BAR = "msg_show_time_bar"
local MSG_MAINSCENCE_GOBACK = "msg_main_scence_goback"
local MSG_ShowPrincess = "MSG_ShowPrincess"
local MSG_BUILD_CELL = "msg_build_cell"
local LUCKDAY_EFFECT_4_VALUE = 454
local luckyDayNodeTag = 85713
local BUILD_QUEUE_2ND = 1102

local UpgradeCellType = {
    -- 1-10 已有
    EXPLORE_ROAD        = 11, --开拓之路等级限制
    EPOCH_LIMIT         = 12, --纪元等级限制
    RACE_PROMOTE_SWITCH = 13, --先祖之魂晋升切换条件
}
local timeGainExplainCtrl = require("game.gainExplain.TimeGainExplainController").getInstance()

function BuildUpgradeViewLua:create(params) 
    local view = BuildUpgradeViewLua.new()
    Drequire("game.building.BuildUpgradeViewLua_ui"):create(view)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function BuildUpgradeViewLua:initView(params)
    CCLoadSprite:call("loadDynamicResourceByName", "Common_3")
    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

    self.m_params = params
    self.m_buildId = params.buildId or 0
    self.m_pos = params.pos or 0
    self.m_cityType = params.cityType or CityType.CityMain

    self._tmpGold = 0
    self._resGold = 0
    self._tmpTime = 0
    self.m_openNum = 0
    self.m_qid = QID_MAX
    self.m_rentTime = 0
    self.m_bRent = false

    if BeginnerStoryMgr:isInBeginnerStory() and self.m_buildId == FUN_BUILD_MAIN_CITY_ID then 
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("52667532"))
        return false
    end
    local buildInfo = FunBuildController:call("getFunbuildForLua", atoi(self.m_buildId))
    if not buildInfo then
        Dprint("BuildUpgradeViewLua:initView buildInfo is nil m_buildId=",self.m_buildId)
        return false
    end
    self:updateBuildInfo(params)

    self.m_isReturn = true
    self.m_lastLevel = -1
    self.isUpgraded = false --是否已经点过升级
    self.m_tmpBuildShow = false
    self.m_tmpBuildScale = 1
    self.m_tmpBuildPos = ccp(0, 0)
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    self.m_bIsPad = m_bIsPad

    self.ui.m_upBtnMsgLabel:setString(_lang("102104"))
    self.ui.m_btnMsgLabel:setString(_lang("102127"))
    self.ui.m_inBtnGoldNum:setString("1")
    if self.m_pos > 0 then
        self.ui.m_upBtnMsgLabel:setString(_lang("102126"))
        self.ui.m_btnMsgLabel:setString(_lang("102128"))
    end
    self.showData = {}
    self:initTableView()
    self:updateInfo()
    
    -- -- vector<CCNode*> tmpVec;
    -- -- CCCommonUtils::getRGBAProtocols(self.ui.m_mainNode, &tmpVec);
    -- -- for (int i=0; i<tmpVec.size(); i++) {
    -- --     CCActionInterval * fadeIn = CCFadeIn::create(0.5);
    -- --     tmpVec[i]->runAction(fadeIn);
    -- -- }
    
    self.m_btnOriScaleX = self.ui.m_upBtn:getScaleX()
    self.m_btnOriScaleY = self.ui.m_upBtn:getScaleY()
    
    self.freeTipFlag = false
    self.m_freeTime = 0

    local winSize = cc.Director:getInstance():getIFWinSize()
    local luckyDayLabel = cc.Label:create()
    luckyDayLabel:setVisible(false)
    luckyDayLabel:setAnchorPoint(ccp(0.5, 1))
    luckyDayLabel:setColor(cc.c3b(187, 0, 0))
    if not m_bIsPad then
        luckyDayLabel:setPosition(ccp(winSize.width*0.5, winSize.height - 90))
        luckyDayLabel:setSystemFontSize(22)
        luckyDayLabel:setDimensions(winSize.width - 50, 0)
    else
        luckyDayLabel:setPosition(ccp(winSize.width*0.5, winSize.height - 160))
        luckyDayLabel:setSystemFontSize(40)
        luckyDayLabel:setDimensions(winSize.width - 100, 0)
    end
    self.m_luckyDayLabel = luckyDayLabel
    self:addChild(luckyDayLabel)
    
    self:initTmpBuildInfo(math.floor(self.m_buildId/1000))

	return true
end

function BuildUpgradeViewLua:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_nodeList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function BuildUpgradeViewLua:cellSizeForTable(tab, idx)
    local height = 50
    if self.showData and (self.showData[idx+1].showType == 1 or self.showData[idx+1].showType == 2) then
        if self.showData[idx+1].showType == 1 then
            height = 30
        elseif self.showData[idx+1].showType == 2 then
            height = 60
        end
        return 580,height
    end
    return 580,height
end 

function BuildUpgradeViewLua:tableCellAtIndex(tab, idx)
	if idx >= #self.showData then return end
    local luaIndex  = idx +1 
	local itemData =  self.showData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
        cell = Drequire("game.building.BuildUpgradeViewLuaCell"):create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function BuildUpgradeViewLua:numberOfCellsInTableView()
    return #self.showData
end 

function BuildUpgradeViewLua:updateBuildInfo()
    local buildInfo = FunBuildController:call("getFunbuildForLua", atoi(self.m_buildId))
    if not buildInfo then
        return false
    end
    self.m_buildInfo = buildInfo
    self.m_buildType = buildInfo:getProperty("type")
    self.m_buildLevel = buildInfo:getProperty("level")

    self.m_buildName = buildInfo:getProperty("name") or ""
    self.m_silver_need = buildInfo:getProperty("silver_need") or 0
    self.m_time_need = buildInfo:getProperty("time_need") or 0
    self.m_wood_need = buildInfo:getProperty("wood_need") or 0
    self.m_stone_need = buildInfo:getProperty("stone_need") or 0
    self.m_food_need = buildInfo:getProperty("food_need") or 0
    self.m_iron_need = buildInfo:getProperty("iron_need") or 0
    self.m_tool_need = buildInfo:getProperty("tool_need") or ""

    local civilization_level = 0
    self.m_building = buildInfo:getProperty("building")
    local destip = ""
    local starNum = 0
    local buildUuid = ""
    self.m_buildPic = buildInfo:getProperty("pic") or ""
    if self.m_pos > 0 then
        local buildDict = LocalController:call("shared"):call("DBXMLManager"):call("getObjectByKey",atoi(self.m_buildId))
        local tbl = dictToLuaTable(buildDict)
        self.m_buildName = tbl.name
        self.m_silver_need = atoi(tbl.silver)
        self.m_time_need = atoi(tbl.time)
        self.m_wood_need = atoi(tbl.wood)
        self.m_stone_need = atoi(tbl.stone)
        self.m_food_need = atoi(tbl.food)
        self.m_iron_need = atoi(tbl.iron)
        self.m_tool_need = tbl.item
        self.m_building = tbl.building
        destip = tbl.description
        self.m_buildPic = tbl.pic
    else
        starNum = buildInfo:getProperty("starNum")
        buildUuid = buildInfo:getProperty("uuid")
        civilization_level = buildInfo:getProperty("civilization_level")
    end
    self.m_starNum = starNum
    self.m_buildUuid = buildUuid
    self.m_civilization_level = civilization_level
end

function BuildUpgradeViewLua:updateInfo(dict)
    self:updateBuildInfo()

    local castleLevel = FunBuildController:call("getMainCityLv")
    local _conditionsData = {}

    local level = self.m_buildLevel
    local isCanUp = true
    local serverTime = CCCommonUtilsForLua:isFunOpenByKey("timecost_server")
    -- 文明堡垒分城建造不使用主城的作用号
    if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType ~= CityType.CityMain then
        self._tmpTime = self.m_time_need
    else
        local stone_need = FunBuildController:call("getInstance"):call("getBuildFinalResCost",self.m_stone_need, self.m_buildType, level, self.m_starNum, WorldResourceType.Stone)
        local iron_need = FunBuildController:call("getInstance"):call("getBuildFinalResCost",self.m_iron_need, self.m_buildType, level, self.m_starNum, WorldResourceType.Iron)
        local food_need = FunBuildController:call("getInstance"):call("getBuildFinalResCost",self.m_food_need, self.m_buildType, level, self.m_starNum, WorldResourceType.Food )
        local wood_need = FunBuildController:call("getInstance"):call("getBuildFinalResCost",self.m_wood_need, self.m_buildType, level, self.m_starNum, WorldResourceType.Wood )
        self.m_stone_need = math.floor(stone_need)
        self.m_iron_need = math.floor(iron_need)
        self.m_food_need = math.floor(food_need)
        self.m_wood_need = math.floor(wood_need)

        -- 从后端获取需要消耗的时间
        if serverTime then
            if self.m_lastLevel ~= level and self.m_cityType == CityType.CityMain then
                registerScriptObserver(self, self.updateCostTime, "ServerUpdateCostTime")
                self.m_lastLevel = level
                self._tmpTime = 0
                local params = {itemId = CC_ITOA(self.m_buildId)}
                if self.m_pos <= 0 then
                    params.uuid = self.m_buildInfo:getProperty("uuid")
                end
                require("game.controller.BuildingUpController"):reqQueryTime(params)
            end
        else
            -- 前端自己计算时间
            if self.m_pos > 0 then
                local buildUpgradeTimeBuffEffect1 = CCCommonUtilsForLua:call("getEffectValueByNum", 2144)--王国增益城建速度增加
                local buildUpgradeTimeBuffEffect2 = CCCommonUtilsForLua:call("getEffectValueByNum", 2145)--王国增益城建时间减少
                local buildupgradeTimeMinusEffect = CCCommonUtilsForLua:call("getEffectValueByNum", 2910)--2910  建造建筑时间减少（时间减少固定值h）
                local timeNeed = self.m_time_need - buildupgradeTimeMinusEffect * 3600
                -- 建造
                local effect68 = CCCommonUtilsForLua:call("getEffectValueByNum",68, true, self.m_buildUuid)
                local effect302 = CCCommonUtilsForLua:call("getEffectValueByNum",302)
                local effect2207 = CCCommonUtilsForLua:call("getEffectValueByNum",2207)
                self._tmpTime = timeNeed/(1+(effect68+effect302+effect2207 + buildUpgradeTimeBuffEffect1)*1/100) - buildUpgradeTimeBuffEffect2
            else
                -- 升级
                self._tmpTime = FunBuildController:call("getUpdateTime", level, self.m_time_need, self.m_buildUuid)
            end
        end
    end
    self.m_isFreeUp = false
    if self._tmpTime >= 0 or serverTime == false then
        self._tmpTime = math.max(3, self._tmpTime)
        self._tmpGold = CCCommonUtilsForLua:call('getGoldByTime', self._tmpTime)
        self._tmpMGold = CCCommonUtilsForLua:call("getMGoldByTime", self._tmpTime)
        self._resGold = 0
        -- 是否显示免费
        self.m_isFreeUp = CCCommonUtilsForLua:isFunOpenByKey("building_finish_free") and self.m_pos <= 0 and self.m_cityType == CityType.CityMain and self._tmpTime <= GlobalData:call("shared"):getProperty("freeSpdT")
        self.m_nextLevel = level + 1
        if self.m_isFreeUp then
            self.ui.m_timeLabel:setString(_lang("114213"))--114213=免费
        else
            self.ui.m_timeLabel:setString(format_time_q(self._tmpTime))
        end
    end
    self.ui.m_upBtn:setEnabled(true)
    self.ui.m_instantBtn:setEnabled(true)
    
    self.m_lfood = 0
    self.m_lwood = 0
    self.m_liron = 0
    self.m_lstone = 0

    local luckydayReduce = 0
    if self.m_pos <= 0 then
        -- 新建筑也走荣耀6幸运日开关
        if newBuiding == 1 then
            if CCCommonUtilsForLua:isFunOpenByKey("p6_luckyday") then
                luckydayReduce = CCCommonUtilsForLua:call("getEffectValueByNum",LUCKDAY_EFFECT_4_VALUE)/100
            end
        else
            luckydayReduce = CCCommonUtilsForLua:call("getEffectValueByNum",LUCKDAY_EFFECT_4_VALUE)/100
        end
    end

    local _stoneData = self:getOneCellInfo(WorldResourceType.Stone, self.m_stone_need, GlobalData:call("shared"):getProperty("resourceInfo"):call("totalStone"), self.m_lstone, luckydayReduce)
    local _ironData = self:getOneCellInfo(WorldResourceType.Iron, self.m_iron_need, GlobalData:call("shared"):getProperty("resourceInfo"):call("totalIron"), self.m_liron, luckydayReduce)
    local _foodData = self:getOneCellInfo(WorldResourceType.Food, self.m_food_need, GlobalData:call("shared"):getProperty("resourceInfo"):call("totalFood"), self.m_lfood, luckydayReduce)
    local _woodData = self:getOneCellInfo(WorldResourceType.Wood, self.m_wood_need, GlobalData:call("shared"):getProperty("resourceInfo"):call("totalWood"), self.m_lwood, luckydayReduce)
    if not table.isNilOrEmpty(_stoneData) then
        table.insert(_conditionsData, 1, _stoneData)
    end
    if not table.isNilOrEmpty(_ironData) then
        table.insert(_conditionsData, 1, _ironData)
    end
    if not table.isNilOrEmpty(_foodData) then
        table.insert(_conditionsData, 1, _foodData)
    end
    if not table.isNilOrEmpty(_woodData) then
        table.insert(_conditionsData, 1, _woodData)
    end

    if self.m_tool_need ~= "" then
        local toolItems = CCCommonUtilsForLua:splitString(self.m_tool_need, "|");
        for i=1,#toolItems do
            local curTool = toolItems[i]
            local item = CCCommonUtilsForLua:splitString(curTool, ";")
            local itemId = tonumber(item[1])
            local num = tonumber(item[2])
            if itemId == 200065 then --荣耀徽记id
                num = FunBuildController:call("getRongYaoHuiJiNum", num)
            elseif itemId == 36007996 then --永夜城升级道具-不洁徽章
                num = FunBuildController:call("getBuJieHuiZhangNum", num, self.m_buildId)
            elseif itemId == 212189 then --文明堡垒和文明结晶矿升级道具 -- 文明圣物
                num = FunBuildController:call("getCivilizationRelicNum", num, self.m_buildId)
            end
            if num > 0 then
                local param = {_type = 1, itemId = itemId, value = num, isShow = false, isNewBuild = self.m_pos>0, m_buildId = self.m_buildId}
                local cellData = {group = 2, showType = 3, param = param}
                table.insert(_conditionsData, 1, cellData)
                local itemTool = Drequire("game.building.BuildUpgradeViewLuaCell"):create(cellData)
                itemTool:refreshConditionCell(cellData)
                if not itemTool:isCellOk() then
                    local toolInfo = ToolController:call("getToolInfoByIdForLua", itemId)
                    self._resGold = self._resGold + (num - toolInfo:call("getCNT")) * toolInfo:getProperty("price")
                    if itemId == 200065 or itemId == 212189 or itemId == 36007996 then
                        -- 荣耀徽记不可升级
                        isCanUp = false
                        self.ui.m_instantBtn:setEnabled(false)
                    end
                end
            end
        end
    end

    local civType = GlobalData:call("getPlayerInfo"):call("getCivilizationType")
    if civType > 0 and self.m_civilization_level > 0 then --文明声望需求
        local param = {_type = 9, itemId = civType, value = self.m_civilization_level, isShow = true, isNewBuild = self.m_pos>0, m_buildId = self.m_buildId}
        local cellData = {group = 2, showType = 3, param = param}
        table.insert(_conditionsData, 1, cellData)
        local itemBuild = Drequire("game.building.BuildUpgradeViewLuaCell"):create(cellData)
        itemBuild:refreshConditionCell(cellData)
        if not itemBuild:isCellOk() then
            isCanUp = false
            self.ui.m_instantBtn:setEnabled(false)
        end
    end

    if self._tmpTime > 0 or serverTime  == false then
        if self.m_isFreeUp then
            self.ui.m_inBtnGoldNum:setString(_lang("114213"))    --114213=免费
        else
            self._tmpGold = self._tmpGold + self._resGold
            self._tmpMGold = self._tmpMGold + self._resGold
            self.ui.m_inBtnGoldNum:setString(CC_ITOA(self._tmpGold))
            if CCCommonUtilsForLua:isFunOpenByKey("gold_less") and self._tmpGold < self._tmpMGold then
                if not self.ui.m_inBtnGoldNum:getChildByTag(luckyDayNodeTag) then
                    local offx = self.ui.m_inBtnGoldNum:getContentSize().width*self.ui.m_inBtnGoldNum:setScaleX()/2
                    self.ui.m_goldIcon:setPositionX(self.ui.m_goldIcon:getPositionX()-offx)
                    self.ui.m_inBtnGoldNum:setPositionX(self.ui.m_inBtnGoldNum:getPositionX()-offx)
                end
                self.ui.m_inBtnGoldNum:setString(CC_ITOA(self._tmpMGold))
                setLabelReduce(self.ui.m_inBtnGoldNum, 3, CC_ITOA(self._tmpGold), true)
            end
        end
    end
    
    if self.m_building ~= "" then        
        local buildItems = CCCommonUtilsForLua:splitString(self.m_building, "|");
        for i=1,#buildItems do
            local curBuild = buildItems[i];
            local tmpbuildVec = CCCommonUtilsForLua:splitString(curBuild, ";");
            local paramBuild = atoi(tmpbuildVec[1])+atoi(tmpbuildVec[2]);
            local param = {_type = 2, itemId = paramBuild, value = 0, isShow = false, isNewBuild = self.m_pos>0, m_buildId = self.m_buildId}
            -- 文明堡垒分城前置建筑特殊处理
            if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType ~= CityType.CityMain then
                param = {_type = 2, itemId = paramBuild, value = 0, isShow = false, cityType = self.m_cityType}
            end
            local cellData = {group = 2, showType = 3, param = param}
            table.insert(_conditionsData, 1, cellData)
            local itemBuild = Drequire("game.building.BuildUpgradeViewLuaCell"):create(cellData)
            itemBuild:refreshConditionCell(cellData)
            if not itemBuild:isCellOk() then
                isCanUp = false
                self.ui.m_instantBtn:setEnabled(false)
            end
        end
    end

    -- 没有队列，显示条件不足
    local qType = QueueType.TYPE_BUILDING
    local parentType = 0
    -- 文明堡垒分城指定队列类型
    if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType == CityType.CityCivFortress then
        qType = QueueType.TYPE_CIV_FORTRESS
        parentType = 3
    end
    local qid = QueueController:call("getInstance"):call("canMakeItemByType",qType, 1)--_tmpTime, 取空闲队列，并不判断有效期是否够用
    if QID_MAX == qid then
        local qid = QueueController:call("getMinTimeQidByType", qType)
        local param = {_type = 3, itemId = WorldResourceType.Food, value = qid, isShow = false, isNewBuild = self.m_pos>0, m_buildId = self.m_buildId, parentType = parentType}
        table.insert(_conditionsData, 1, {group = 2, showType = 3, param = param})
        self.m_qid = qid
        -- 文明堡垒分城指定队列类型
        if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType == CityType.CityCivFortress then
           isCanUp = false
        end
    else 
        self.m_qid = qid
    end

    if math.floor(self.m_buildId/1000) == FUN_BUILD_MAIN then
        -- 开拓之路 只有主城升级需要显示限制条件
        if CCCommonUtilsForLua:isFunOpenByKey("open_up_way") then
            local dict = CCDictionary:create()
            require("game.ExploreRoad.ExploreRoadController").getInstance():getExploreRoadLimit(dict)
            local tbl = dictToLuaTable(dict)
            if not tbl.noData and not tbl.isUnlock and not tbl.isSpecial then
                local param = {_type = UpgradeCellType.EXPLORE_ROAD, itemId = -1, value = 0, isShow = false, isNewBuild = self.m_pos>0, m_buildId = self.m_buildId}
                local cellData = {group = 2, showType = 3, param = param}
                table.insert(_conditionsData, 1, cellData)
                local item = Drequire("game.building.BuildUpgradeViewLuaCell"):create(cellData)
                item:refreshConditionCell(cellData)
                if not item:isCellOk() then
                    isCanUp = false
                    self.ui.m_instantBtn:setEnabled(false)
                end
            end
        end
        -- 纪元等级限制
        if CCCommonUtilsForLua:isFunOpenByKey("era_stage_setting") then
            local dict = CCDictionary:create()
            require("game.Epoch.EpochController").getInstance():getEpochLimit(dict)
            local tbl = dictToLuaTable(dict)
            if not tbl.noData and not tbl.isUnlock then
                local param = {_type = UpgradeCellType.EPOCH_LIMIT, itemId = -1, value = 0, isShow = false, isNewBuild = self.m_pos>0, m_buildId = self.m_buildId}
                local cellData = {group = 2, showType = 3, param = param}
                table.insert(_conditionsData, 1, cellData)
                local item = Drequire("game.building.BuildUpgradeViewLuaCell"):create(cellData)
                item:refreshConditionCell(cellData)
                if not item:isCellOk() then
                    isCanUp = false
                    self.ui.m_instantBtn:setEnabled(false)
                end
            end
        end
    end

    if #_conditionsData > 0 then
        table.insert(_conditionsData, 1, {group = 2, showType = 2, title = _lang("102130")})
    end
    
    self:refreshBuildTitle(self.m_buildName,level)
    self.ui.m_nextLabel:setString(_lang("102176").." "..CC_ITOA(self.m_buildLevel+1))--102176=下一等级
    self:refreshOrignalTime()

    local nextData = self:getNextList()
    local conditionData = _conditionsData
    self.showData = {}
    table.append(self.showData, nextData)
    table.append(self.showData, conditionData)
    self.m_tableView:reloadData()

    local lvLimit = CCCommonUtilsForLua:getPropByIdGroup("data_config","guide_new","k1")
    lvLimit = atoi(lvLimit)
    if self.isUpgraded and not isCanUp and castleLevel<=lvLimit then
        --不能连续点升级的情况下，关闭界面
        self:call("closeSelf")
        return
    end
    self.ui.m_upBtn:setEnabled(isCanUp)
end

local function getAddStr( curPara, nextPara, isPersent, isAdd)
    local ret = ""
    if isAdd then
        ret = "+"
    end
    local add1 = atoi(nextPara) - atoi(curPara)
    ret = ret..CC_CMDITOA(add1)
    if isPersent then
        ret = ret.."%"
    end
    return ret
end 

function BuildUpgradeViewLua:addNextPower()
    local _nextData = {}
    local ctrl = require("game.building.BuildUpgradeController").getInstance()
    local itemId = math.floor(self.m_buildId/1000)
    local buildingCfg = ctrl:getBuildingCfgById(itemId)
    if table.isNilOrEmpty(buildingCfg) then
        return _nextData
    end
    
    local m_info = FunBuildController:call("getFunbuildForLua", atoi(self.m_buildId))
    local level = m_info:getProperty("level")
    local starNum = m_info:getProperty("starNum")
    local starRate = m_info:getProperty("starRate")
       
    local levelPower = 0
    local nextMsg = ""
    if level < 30 and starNum == 0 and starRate == 0 then
        local powerList = buildingCfg.powerList
        levelPower = powerList[level].levelPower
        local nextLevelPower = powerList[level+1] and powerList[level+1].levelPower or 0
        nextMsg = getAddStr(levelPower, nextLevelPower, false, true)
    end
    table.insert(_nextData, {group = 1, showType = 1, name = getLang("102163"), num = levelPower, nextMsg = nextMsg})
    return _nextData      
end

function BuildUpgradeViewLua:getNextList()
    local _nextData = {}
    local _powerData = self:addNextPower()
    if not table.isNilOrEmpty(_powerData) then
        _nextData = clone(_powerData)
    end

    local ctrl = require("game.building.BuildUpgradeController").getInstance()
    local itemId = math.floor(self.m_buildId/1000)
    local buildingCfg = ctrl:getBuildingCfgById(itemId)
    if table.isNilOrEmpty(buildingCfg) then
        return _nextData
    end

    local m_info = FunBuildController:call("getFunbuildForLua", atoi(self.m_buildId))
    local level = m_info:getProperty("level")
    local starNum = m_info:getProperty("starNum")
    local starRate = m_info:getProperty("starRate")
    local buildType = m_info:getProperty("type")

    local infomationList = buildingCfg.informationList
    local titleArr = infomationList[1]
    local curLevelList = infomationList[level+1]
    local nextLevelList = infomationList[level+2]
    if curLevelList and nextLevelList then
        local levelNumStr = ""
        local nextMsg = ""
        for i = 2,#curLevelList do
            levelNumStr = CC_CMDITOA(curLevelList[i])
            nextMsg = getAddStr(curLevelList[i], nextLevelList[i], false, true)
            if buildType == FUN_BUILD_FORGE and (i == 2 or i == 3) then
                levelNumStr = levelNumStr .."%"
                nextMsg = getAddStr(curLevelList[i], nextLevelList[i], true, true)
            elseif buildType == FUN_BUILD_TAVERN and (i == 3) then
                levelNumStr = levelNumStr .."%"
                nextMsg = getAddStr(curLevelList[i], nextLevelList[i], true, false)
            elseif buildType == FUN_BUILD_ARROW_TOWER and i == 3 then
                levelNumStr = levelNumStr .."%"
                nextMsg = getAddStr(curLevelList[i], nextLevelList[i], true, true)
            elseif buildType == FUN_BUILD_BARRACK and i == 3 then
                levelNumStr = levelNumStr .."%"
                nextMsg = getAddStr(curLevelList[i], nextLevelList[i], true, true)
            end
            table.insert(_nextData, {group = 1, showType = 1, name = getLang(titleArr[i]), num = levelNumStr, nextMsg = nextMsg})
        end
    end

    return _nextData
end

function BuildUpgradeViewLua:refreshBuildTitle(name,level)
    -- 文明堡垒分城建造时显示建筑静态图
    if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType ~= CityType.CityMain then
        self.ui.m_layerCiv:setVisible(true)
        local _picName = pic.."_" .. CC_ITOA(GlobalData:call("shared"):getProperty("contryResType"))..".png"
        local _iconFrame = CCLoadSprite:call("getSF",_picName)
        if _iconFrame then
            self.ui.m_sprBuilding:setSpriteFrame(_iconFrame)
        end
    else
        self.ui.m_layerCiv:setVisible(false)
    end
    self.ui.m_nameLabel:setString(_lang(name))

    local title = _lang_1("102272", CC_ITOA(level))--102272=等级{0}
    local maxBuildLv = GlobalData:call("shared"):getProperty("MaxBuildLv")
    if self.m_buildType == 8201000 then -- 结晶矿场 特殊处理最大等级
        maxBuildLv = GlobalData:call("shared"):getProperty("CivilizationCrystalMineMaxBuildLv")
    end
    if level >=  maxBuildLv then
        title = title .. _lang("102183")--102183=（最大）
    end
    self.ui.m_lvLabel:setString(title)
    if self.m_pos > 0 then
        if self.m_bIsPad then
            self.ui.m_nameLabel:setPositionY(self.ui.m_nameLabel:getPositionY() + 19.4)
        else
            self.ui.m_nameLabel:setPositionY(self.ui.m_nameLabel:getPositionY())
        end
    end
end

function BuildUpgradeViewLua:refreshOrignalTime()
    local isShow = timeGainExplainCtrl:isOpen()
    self.ui.originalTimeNode:setVisible(isShow)
    if not isShow then
        return
    end
    local show = timeGainExplainCtrl:checkShowGainExplain("1")
    self.ui.m_gainExplainBtn:setVisible(show)
    local timeStr = _lang("53167801")..format_time_q(self.m_time_need)
    self.ui.m_originalTimeLabel:setString(timeStr)
	self.ui.m_originalTimeLabel2:setString(timeStr)
    local fw1 = self.ui.m_originalTimeLabel2:getContentSize().width
    local fw = self.ui.m_originalTimeLabel:getContentSize().width
    if fw>fw1 then
        fw = fw1
    end
    local posX = show and (fw*0.5-30) or (fw*0.5)
    self.ui.m_gainExplainBtn:setPositionX(posX+30)
    self.ui.m_originalTimeLabel:setPositionX(posX)
end

function BuildUpgradeViewLua:getOneCellInfo(_type, need_res, cur_res, m_sRes, luckydayReduce)
    local _oneData = {}
    -- 文明堡垒不支持幸运日
    if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType ~= CityType.CityMain then
        luckydayReduce = 0
    end
    if tonumber(need_res) > 0 then
        local real_res = 0
        local cost_res = need_res
        local offset = 0
        if tonumber(luckydayReduce) > 0 then
            real_res = math.floor(need_res/(1 - luckydayReduce))
            offset = 10
        end
        local param = {_type = 0, itemId = _type, value = cost_res, isShow = false, initPrice = real_res, isNewBuild = self.m_pos>0, m_buildId = self.m_buildId}
        _oneData = {group = 2, showType = 3, param = param}
        local tmpSub = cost_res - cur_res
        if tmpSub>0 then
            self._resGold = CCCommonUtilsForLua:call("getResGlodByType", _type, tmpSub) + self._resGold
            self.m_sRes = tmpSub
        end
    end
    return _oneData
end

function BuildUpgradeViewLua:initTmpBuildInfo(itemId)
    local xmlData = CCCommonUtilsForLua:getGroupByKey('build_view_blur')
    local raceType = GlobalData:call("getPlayerInfo"):call("getCivilizationType")
    for i, v in pairs(xmlData) do
        if tonumber(v.buildId) == itemId and tonumber(v.race) == raceType then
            self.m_tmpBuildShow = v.show == "1"
            self.m_tmpBuildScale = tonumber(v.scale)
            self.m_tmpBuildPos.x = tonumber(v.posX)
            self.m_tmpBuildPos.y = tonumber(v.posY)
            break
        end
    end
end

function BuildUpgradeViewLua:onEnterFrame(dt)
    self:updateTime(dt)
    self:updateLuckydayLbl(dt)
end

function BuildUpgradeViewLua:updateTime(dt)
    self.m_freeTime = self.m_freeTime + 1
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if self.m_freeTime >=3 and mainCityLv < 3 and self.ui.m_upBtn:isEnabled() and self.freeTipFlag == false then
        self.freeTipFlag = true
        if self.ui.m_upBtnNode then
            local handGuide = self.ui.m_upBtnNode:getChildByTag(100)
            if not handGuide then
                handGuide = CCLoadSprite:createSprite("UI_hand.png")
                handGuide:setAnchorPoint(ccp(0, 0))
                handGuide:setGlobalZOrder(100)
                handGuide:setTag(100)
                self.ui.m_upBtnNode:addChild(handGuide)
            end
            local req = cc.Repeat:create( cc.Sequence:create(cc.MoveBy:create(0.5, ccp(0, 50)), cc.MoveBy:create(0.5, ccp(0, -50))), 3 )
            local fun = cc.CallFunc:create(function() 
                self:resetFreeTime()
            end)
            handGuide:runAction(cc.Sequence:create(req, cc.RemoveSelf:create(), fun))
        end
    end
end

function BuildUpgradeViewLua:resetFreeTime()
    self.m_freeTime = 0
    self.freeTipFlag = false
end

function BuildUpgradeViewLua:updateLuckydayLbl(dt)
    -- 文明堡垒不支持幸运日
    if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType ~= CityType.CityMain then
        return
    end
    if not self.m_luckyDayLabel then
        return
    end
    local buildInfo = FunBuildController:call("getFunbuildForLua", atoi(self.m_buildId))
    local newBuilding = buildInfo and buildInfo:getProperty("newBuilding") or 0
    if newBuilding == 1 then
        if CCCommonUtilsForLua:isFunOpenByKey("p6_luckyday") then
        -- do nothing
        else
            self.m_luckyDayLabel:setVisible(false)
            return
        end
    end
    local luckyday = CLuckdayController:call("getInstance")
    if RecallController.getInstance():isRecallOpen() then
        self.m_luckyDayLabel:setVisible(true);
        self.m_luckyDayLabel:setString(getLang("151275"));
    else
        local luckyday = CLuckdayController:call("getInstance")
        if self.m_pos <= 0 and luckyday:call("checkLuckyDayType",4) then
            self.m_luckyDayLabel:setVisible(true)
            self.m_luckyDayLabel:setString(luckyday:call("getLuckyDayEffectDialog"));
        else 
            self.m_luckyDayLabel:setVisible(false);
        end
    end
end

function BuildUpgradeViewLua:onPayFinished()
    self:updateInfo()
end

function BuildUpgradeViewLua:sendCommandCB(dict)
    local tbl = dictToLuaTable(dict)
    if table.isNilOrEmpty(tbl) then
        return
    end
    local buildInfo = FunBuildController:call("getFunbuildForLua", atoi(self.m_buildId))
    if not buildInfo then return end
    local buildLevel = buildInfo:getProperty("level")
    local buildType = buildInfo:getProperty("type")
    local starlv = buildInfo:getProperty("starNum")

    -- 道具
    local tool_need = buildInfo:getProperty("tool_need")
    if not string.isNilOrEmpty(tool_need) then
        local toolItems = CCCommonUtilsForLua:splitString(tool_need, "|")
        for i, curTool in ipairs(toolItems) do
            local item = CCCommonUtilsForLua:splitString(curTool, ";")
            local itemId = atoi(item[1])
            local num = atoi(item[2])
            if itemId == 200065 then --荣耀徽记id
                num = FunBuildController:call("getRongYaoHuiJiNum", num, buildLevel, starlv)
            elseif itemId == 36007996 then --永夜城升级道具-不洁徽章
                num = FunBuildController:call("getBuJieHuiZhangNum", num, self.m_buildId)
            elseif itemId == 212189 then --文明堡垒和文明结晶矿升级道具 -- 文明圣物
                num = FunBuildController:call("getCivilizationRelicNum", num, self.m_buildId)
            end
            local toolInfo = ToolController:call("getToolInfoByIdForLua", itemId)
            local count = toolInfo:call("getCNT")
            if num > count then
                ToolController:call("useTool", itemId, count, false)--tool.itemId
            else
                ToolController:call("useTool", itemId, num, false)
            end
        end
    end
    -- 资源
    local wood_need = buildInfo:getProperty("wood_need")
    local food_need = buildInfo:getProperty("food_need")
    local stone_need = buildInfo:getProperty("stone_need")
    local iron_need = buildInfo:getProperty("iron_need")
    local _costWood = FunBuildController:call("getInstance"):call("getBuildFinalResCost",wood_need, buildType, buildLevel, starlv, WorldResourceType.Wood )
    local _costFood = FunBuildController:call("getInstance"):call("getBuildFinalResCost",food_need, buildType, buildLevel, starlv, WorldResourceType.Food )
    local _costStone = FunBuildController:call("getInstance"):call("getBuildFinalResCost",stone_need, buildType, buildLevel, starlv, WorldResourceType.Stone)
    local _costIron = FunBuildController:call("getInstance"):call("getBuildFinalResCost",iron_need, buildType, buildLevel, starlv, WorldResourceType.Iron)
    _costWood = math.floor(_costWood)
    _costFood = math.floor(_costFood)
    _costStone = math.floor(_costStone)
    _costIron = math.floor(_costIron)
    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    resourceInfo:call("reduceWood", _costWood)
    resourceInfo:call("reduceFood", _costFood)
    resourceInfo:call("reduceStone", _costStone)
    resourceInfo:call("reduceIron", _costIron)
    CCSafeNotificationCenter:postNotification(MSG_CITY_RESOURCES_UPDATE)

    --等待服务器确认
    FunBuildController:call("getInstance"):call("setWaitServerFlag", self.m_buildId, true)
    local multySpeedType = atoi(tbl.multySpeedType)
    local param = atoi(tbl.multySpeedType) == 0 and 2 or 1
    local tempGoodsStr = ""
    if CCCommonUtilsForLua:isFunOpenByKey("use_multy_speed") and CCCommonUtilsForLua:isFunOpenByKey("use_multy_speed_v2") and tbl.tempGoodsStr then
        tempGoodsStr = tbl.tempGoodsStr
    end
    --文明堡垒分城升级
    local buildingUuid = buildInfo:getProperty("uuid")
    if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and atoi(tbl.cityType) == CityType.CityCivFortress then
        FunBuildController:call("getInstance"):call("reqCivFortressUpgrade",buildingUuid, param)
    else
        self.isUpgraded = false
        FunBuildController:call("getInstance"):call("reqFunBuildCmd",buildingUuid, "build.upgrade", param, 0, multySpeedType, tempGoodsStr)
    end
    if buildType == FUN_BUILD_HOSPITAL then
        local scene = ImperialScene:call("getInstance")
        if scene ~= nil then 
            scene:call("setNeedRefreshHealIconTips", 0)
        end
    end
    local updateTime = buildInfo:getProperty("updateTime")
    local itemId = buildInfo:getProperty("itemId")
    QueueController:call("updateQueueInfo", self.m_qid, updateTime, itemId)
    FunBuildController:call("getInstance"):setProperty("curFunBuildId", self.m_buildId)
    buildInfo:setProperty("is_Dirc", true)
    if multySpeedType == 0 then
        buildInfo:setProperty("is_Dirc", false)
        local curFunBuildId = FunBuildController:call("getInstance"):getProperty("curFunBuildId")
        CCSafeNotificationCenter:postNotification(MSG_SHOW_TIME_BAR, CCInteger:create(curFunBuildId))
    end
    local isError = FunBuildController:call("getInstance"):getProperty("isError")
    if isError then
        FunBuildController:call("getDataFromServer")
    end
    -- 自定义
    self.m_isReturn = false
    if multySpeedType == 1 then
        if buildLevel == 29 then
            PopupViewController:call("removeAllPopupView")
            CCSafeNotificationCenter:call("postNotification", MSG_MAINSCENCE_GOBACK)
        end
    else
        PopupViewController:call("removeAllPopupView")
        local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
        local scene = ImperialScene:call("getInstance")
        if layer and scene then
            layer:call("showBuildBtns", self.m_buildId)
        end
    end
end

local BLUR_SPRITE_TAG = -1000
local BUILDING_MODEL_TAG = -1001
function BuildUpgradeViewLua:updateBuildingAndScene()
    local itemId = math.floor(self.m_buildId/1000)
    --主城 箭塔 城墙
    if not self.m_tmpBuildShow then
        return
    end
    if self:getChildByTag(BLUR_SPRITE_TAG) then
        return
    end
    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
    local scene = ImperialScene:call("getInstance")
    if layer and scene then
        CCCommonUtilsForLua:call("createBlurSprite", layer, 20)
    end
end

function BuildUpgradeViewLua:refreshSceneBackSprite(obj)
    if self:getChildByTag(BLUR_SPRITE_TAG) then
        return
    end
    local sprite = tolua.cast(obj, "cc.Sprite")
    sprite:setTag(BLUR_SPRITE_TAG)
    self:addChild(sprite, -1)
    self:showTmpBuild(math.floor(self.m_buildId/1000))
end

function BuildUpgradeViewLua:showTmpBuild(itemId)
	self:hideTmpBuild()
    local pic = tonumber(CCCommonUtilsForLua:call("getPropById", CC_ITOA(itemId), "pic"))
    local ccbName = pic.."_"..CC_ITOA(GlobalData:call("shared"):getProperty("contryResType")).."_1"
    if (itemId == FUN_BUILD_HOSPITAL or itemId == FUN_BUILD_TRAINFIELD) and CCCommonUtilsForLua:call("isFlip") then
        ccbName = pic.."_alb"
	end
    local buildNode = CCNode:create()
    CCBLoadFile(ccbName, buildNode)
    buildNode:setTag(BUILDING_MODEL_TAG)
    self.ui.m_node_title:addChild(buildNode, -1)
    buildNode:setPosition(self.ui.m_nameLabel:getPosition())
    buildNode:setScale(self.m_tmpBuildScale)
end

function BuildUpgradeViewLua:hideTmpBuild()
	self.ui.m_node_title:removeChildByTag(BUILDING_MODEL_TAG)
end

function BuildUpgradeViewLua:onInstantClick()
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
    if self.m_pos <=0 then
        local buildInfo = FunBuildController:call("getFunbuildForLua", atoi(self.m_buildId))
        local buildType = buildInfo:getProperty("type")
        local buildLevel = buildInfo:getProperty("level")
        local shield_base = GlobalData:call("shared"):getProperty("shield_base")
        if buildType == FUN_BUILD_MAIN and buildLevel == (shield_base-1) then
            local function yes()
                self:showWarningInstantUp()
            end
            -- 108588=城堡即将升级，您离最强领主又近了一步，您的新手免战状态和新手迁城道具将被收回，是否继续？
            YesNoDialog:show(getLang("108588",tostring(shield_base)), yes)
        else
            self:showWarningInstantUp()
        end
    else
        self:showWarningInstantUp()
    end
end

function BuildUpgradeViewLua:onCreateOrUpClick()
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
    local qid = 0
    -- 文明堡垒分城
    if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType == CityType.CityCivFortress then
        qid = QueueController:call("getInstance"):call("canMakeItemByType",QueueType.TYPE_CIV_FORTRESS, self._tmpTime)
    else
        qid = QueueController:call("getInstance"):call("canMakeItemByType",QueueType.TYPE_BUILDING, self._tmpTime)
    end

    if QID_MAX == qid and not self.m_isFreeUp then--没有获取到满足升级条件的队列，免费升级时不需要队列
        local st = true
        if self.m_qid ~= QID_MAX then
            local allQueuesInfos = GlobalData:call("shared"):call("allQueuesInfo")
            local qInfo = allQueuesInfos[self.m_qid]
            local endTime = qInfo:getProperty("endTime")
            local curTime = GlobalData:call("shared"):call("getWorldTime")
            if endTime ~= 0 then -- 获取的是2号队列但是已开启，可能空闲， 也 可能不空闲但是秒cd时间 要小于 1号队列
                lastTime = endTime - curTime
                self:showRentQueueDialog(lastTime)
                self.m_bRent = true
                st = false
            else
                local mainCityLv = FunBuildController:call("getMainCityLv")
                if mainCityLv >= 3 then
                    local _qInfo = allQueuesInfos[BUILD_QUEUE_2ND]
                    local _endTime = qInfo:getProperty("endTime")
                    if _endTime ~= 0 and _endTime <= curTime then -- 租用二号队列，目前二号队列 未开启
                        self.m_bRent = true
                        self:showRentQueueDialog(0)
                        st = false
                    else -- 二号队列有效 且 二号队列正在使用中 且 m_qid 是一号队列， 一号队列正在使用中， 一号队列的秒cd时间最小
                        -- 提示秒一号队列， 即 提示秒 m_qid 的队列
                        CCCommonUtilsForLua:call("flyHint", "icon_time.png", "", _lang("160261"))
                        CCSafeNotificationCenter:call("postNotification", MSG_BUILD_CELL)
                    end
                else
                    -- 二号队列暂时不能开启，可以提示 3级城堡后开启二级队列， 或者 提示 秒一号队列cd
                    CCCommonUtilsForLua:call("flyHint", "icon_time.png", "", _lang("102120"))
                    CCSafeNotificationCenter:call("postNotification", MSG_BUILD_CELL)
                end
            end
        end
    else
        if self.m_pos <=0 then
            local shield_base = GlobalData:call("shared"):getProperty("shield_base")
            local buildInfo = FunBuildController:call("getFunbuildForLua", atoi(self.m_buildId))
            local buildType = buildInfo:getProperty("type")
            local buildLevel = buildInfo:getProperty("level")
            if buildType == FUN_BUILD_MAIN and buildLevel == (shield_base-1) then
                local function yes()
                    self:onOkUp()
                end
                YesNoDialog:show(getLang("108588",tostring(shield_base)), yes)
            else
                self:onOkUp()
            end
        else 
            self:onOkUp()
        end
    end
end

function BuildUpgradeViewLua:onGainExplainClick()
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
    timeGainExplainCtrl:showView("1")
end

function BuildUpgradeViewLua:onYesRent()
    if self.m_bRent == true then
        QueueController:call("getInstance"):call("rentQueue",BUILD_QUEUE_2ND, self.m_rentTime,self.m_bRent)
    else
        QueueController:call("getInstance"):call("rentQueue",self.m_qid, self.m_rentTime,self.m_bRent)
    end
    self.m_bRent = false
end

function BuildUpgradeViewLua:showRentQueueDialog(lastTime)
    if lastTime < self._tmpTime then -- 第二队列剩余时间不满足升级所需时间，此时提示租用第二队列
        lastTime = math.max(0, lastTime);
        local needTime = self._tmpTime - lastTime
        local baseTime = FunBuildController:call("getInstance"):getProperty("building_base_k8")
        local needDay = math.ceil(needTime*1.0/86400)
        local minDay = baseTime / 86400 
        needDay = math.max(needDay, minDay)
        local day = 0
        if needDay%minDay ~= 0 then
            local tmp = math.floor(needDay*1.0/minDay)
            day = tmp+1
            needDay = day * minDay
        else
            day = needDay/minDay
        end
        needTime = day * baseTime
        local needCost = day * FunBuildController:call("getInstance"):getProperty("building_base_k9")
        self.m_rentTime = needTime
        
        local showTip = getLang("102297", tostring(needDay))
        local t2 = ""
        if self.m_pos <=0 then
            local buildInfo = FunBuildController:call("getFunbuildForLua", atoi(self.m_buildId))
            local buildLevel = buildInfo:getProperty("level")
            local name = buildInfo:getProperty("name")
            if buildLevel > 0 then
                t2 = getLang("102502",getLang(name))
            else
                t2 = getLang("102503",getLang(name))
            end
        else
            local dictInfo = LocalController:call("shared"):call("DBXMLManager"):call("getObjectByKey",tostring(self.m_buildId));
            t2 = getLang("102503",getLang(dictInfo:valueForKey("name"):getCString()));
        end
        local function yes()
            self:onYesRent()
        end
        YesNoDialog:call("showQueueConfirm",showTip,yes,getLang("102501"),t2,lastTime,self._tmpTime,getLang("102174"),needCost)
    else
        --提示秒二号队列
        CCCommonUtilsForLua:call("flyHint", "icon_time.png", "", getLang("160261"))
        CCSafeNotificationCenter:call("postNotification", MSG_BUILD_CELL)
    end
end

function BuildUpgradeViewLua:showWarningInstantUp()
    -- 如果是免费升级，不用弹确认，走消耗时间建造流程
    if self.m_isFreeUp then
        self:onOkUp()
        return
    end
    -- 在不退出建筑升级界面的情况下，“立即升级”按钮只在第一次点击时弹出确认界面
    if not self.m_needFirstWarning then
        self:onOkInstantUp()
        return
    end
    self.m_needFirstWarning = false

    local name = ""   
    if self.m_pos <=0 then
        name = self.m_buildInfo:getProperty("name")
    else
        local dictInfo = LocalController:call("shared"):call("DBXMLManager"):call("getObjectByKey",tostring(self.m_buildId));
        name = dictInfo:valueForKey("name"):getCString()
    end
    local showString = getLang("102498",getLang(name))
    local function callback() self:onOkInstantUp() end
    local callfunc = cc.CallFunc:create(callback)
    local dialog = YesNoDialog:call("showButtonAndGold", showString, callfunc, self.ui.m_btnMsgLabel:getString(), self._tmpGold)
    if CCCommonUtilsForLua:isFunOpenByKey("gold_less") and self._tmpGold < self._tmpMGold then
        dialog:call("setMGoldMsg", CC_ITOA( self._tmpMGold))
    end
end

function BuildUpgradeViewLua:onOkInstantUp()
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_city_build)    
    
    if self.m_pos <=0 then
        FunBuildController:call("getInstance"):call("setUpFunBuildIsInstant",true)
        local buildInfo = FunBuildController:call("getFunbuildForLua", atoi(self.m_buildId))
        local buildState = buildInfo:getProperty("state")
        local buildType = buildInfo:getProperty("type")
        local buildLevel = buildInfo:getProperty("level")
        if buildState == FUN_BUILD_NORMAL and FunBuildController:call("getInstance"):call("startUpFunBuild",self.m_buildId, self._tmpGold) then
            self.m_isReturn = false
            -- 文明堡垒分城
            if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType == CityType.CityCivFortress then
                return
            else
                if buildType == FUN_BUILD_MAIN and buildLevel == 2 then
                    CCSafeNotificationCenter:call("postNotification", MSG_MAINSCENCE_GOBACK)
                    CCSafeNotificationCenter:call("postNotification", MSG_ShowPrincess)
                    PopupViewController:call("removeAllPopupView")
                    return
                end
                if buildLevel == 29 then
                    CCSafeNotificationCenter:call("postNotification", MSG_MAINSCENCE_GOBACK)
                    PopupViewController:call("removeAllPopupView")
                    return
                end
            end
        end
    else
        -- 文明堡垒分城
        if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType ~= CityType.CityMain then
            local state = FunBuildController:call("getInstance"):call("startOpenFunBuildByCity",self.m_buildId, self.m_pos,self._tmpGold, false, self.m_cityType)
            if state then
                self.m_isReturn = false
                PopupViewController:call("goBackPopupView")
                -- PopupViewController:call("goBackPopupView")--??
            end
        else
            if (FunBuildController:call("getInstance"):call("startOpenFunBuild",self.m_buildId, self.m_pos, self._tmpGold)) then
                self.m_isReturn = false
                local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
                local scene = ImperialScene:call("getInstance")
                if layer and scene then
                    layer:call("hideTmpBuild",self.m_pos)
                end
                CCSafeNotificationCenter:call("postNotification", MSG_MAINSCENCE_GOBACK)
                PopupViewController:call("removeAllPopupView")
            end
        end
    end
end

function BuildUpgradeViewLua:onOkUp()
    if self._resGold>0 then
        local _dialog = "102312" --102312=领主大人，您的资源不足以升级该建筑，花费一些金币即可补齐资源！
        local _btnDialog = "102104"
        if self.m_pos > 0 then
            _dialog = "102313" --建造提示
            _btnDialog = "102126"
        end        
        local function onLastUp() self:onLastUp() end
        local handler = self:registerHandler(onLastUp) 
        local view = ConfirmDialogView:call("createForLua", self.m_lfood,self.m_lwood,self.m_liron,self.m_lstone,0,self._resGold,handler,getLang(_dialog),getLang(_btnDialog), false)
        PopupViewController:call("addPopupView", view)

    else 
        self:onLastUp()
    end
end

function BuildUpgradeViewLua:onLastUp()
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_city_build)    
    local isForce = self._resGold>0
    if self.m_pos <=0 then
        FunBuildController:call("getInstance"):call("setUpFunBuildIsInstant",false)
        local buildInfo = FunBuildController:call("getFunbuildForLua", atoi(self.m_buildId))
        local buildState = buildInfo:getProperty("state")
        local buildType = buildInfo:getProperty("type")
        local buildLevel = buildInfo:getProperty("level")
        -- 文明堡垒分城
        if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType == CityType.CityCivFortress then
            if buildState == FUN_BUILD_NORMAL and FunBuildController:call("getInstance"):call("startUpFunBuildForCiv",self.m_buildId, self._resGold, isForce) then
                self.m_isReturn = false
                PopupViewController:call("goBackPopupView")
            end
        else
            if buildState == FUN_BUILD_NORMAL and FunBuildController:call("getInstance"):call("startUpFunBuild",self.m_buildId, self._resGold, isForce, 0, self.m_isFreeUp, self._tmpTime) then
                self.isUpgraded = true
                -- 免费升级时停留在升级界面
                local maxBuildLv = GlobalData:call("shared"):getProperty("MaxBuildLv")
                if self.m_isFreeUp and self.m_nextLevel < maxBuildLv then
                    self.ui.m_instantBtn:setEnabled(false)
                    self.ui.m_upBtn:setEnabled(false)
                    if CCCommonUtilsForLua:isFunOpenByKey("building_opt_upgrade_close_page") then
                        PopupViewController:call("removeAllPopupView")
                    end
                else
                    self.m_isReturn = false
                    PopupViewController:call("removeAllPopupView")
                    if buildType == FUN_BUILD_MAIN and buildLevel == 2 then
                        CCSafeNotificationCenter:call("postNotification", MSG_ShowPrincess)
                    end
                    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
                    local scene = ImperialScene:call("getInstance")
                    if layer and scene then
                        layer:call("showBuildBtns", self.m_buildId)
                    end
                end
            end
        end
    else
        -- 文明堡垒分城特殊处理
        if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType ~= CityType.CityMain then
            if FunBuildController:call("getInstance"):call("startOpenFunBuildByCity",self.m_buildId, self.m_pos, self._resGold, isForce, self.m_cityType) then
                self.m_isReturn = false
                PopupViewController:call("goBackPopupView")
                -- PopupViewController:call("goBackPopupView")
            end
        else
            if FunBuildController:call("getInstance"):call("startOpenFunBuild",self.m_buildId, self.m_pos, self._resGold, isForce) then
                self.m_isReturn = false
                local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
                local scene = ImperialScene:call("getInstance")
                if layer and scene then
                    layer:call("hideTmpBuild",self.m_pos)
                end          
                PopupViewController:call("removeAllPopupView")
            end
        end
    end
end

function BuildUpgradeViewLua:onTouchBegan(x, y)
    self.m_freeTime = 0
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function BuildUpgradeViewLua:onTouchMoved(x,y)
end

function BuildUpgradeViewLua:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function BuildUpgradeViewLua:updateCostTime(dict)
    local tbl = dictToLuaTable(dict)
    if tbl and tbl.needTime then
        self._tmpTime = tonumber(tbl.needTime) / 1000
        self:updateInfo()
    end
end

function BuildUpgradeViewLua:onEnter()
    UIComponent:call("showResourceBar", true)
    self.m_needFirstWarning = true
    if self.m_pos <= 0 then
        CCSafeNotificationCenter:postNotification(MSG_MAINSCENCE_SAVEPOS)
        local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
        local scene = ImperialScene:call("getInstance")
        if scene and layer then
            layer:call("onMoveToBuildAndOpen", self.m_buildId, 9)
        end
        CCSafeNotificationCenter:postNotification("msg_scence_build_focus", CCString:create(tostring(self.m_buildId)))
    end
    
    if self.m_openNum > 0 then
        self:updateInfo()
    end
    if self.m_pos <= 0 then
        registerScriptObserver(self, self.updateInfo, LUCKDAY_EFFECT_NOTIFY)
    end
    self.m_openNum = self.m_openNum + 1
    registerScriptObserver(self, self.updateInfo, MSG_REFREASH_BUILD_UPGRADE)
    registerScriptObserver(self, self.onPayFinished, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.sendCommandCB, "useMultySpeed_Building")
    if CCCommonUtilsForLua:isFunOpenByKey("BuildViewBlur") then
        registerScriptObserver(self, self.updateBuildingAndScene, MSG_UPDATE_BUILDING_AND_SCENE)
    end
    registerScriptObserver(self, self.refreshSceneBackSprite, "CCCommonUtils::createBlurSprite")

    self:onEnterFrame(0)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))
end

function BuildUpgradeViewLua:onExit()
    UIComponent:call("showResourceBar", false)
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
    unregisterScriptObserver(self, MSG_REFREASH_BUILD_UPGRADE)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, LUCKDAY_EFFECT_NOTIFY)
    unregisterScriptObserver(self, "useMultySpeed_Building")
    unregisterScriptObserver(self, "ServerUpdateCostTime")
    unregisterScriptObserver(self, MSG_UPDATE_BUILDING_AND_SCENE)
    unregisterScriptObserver(self, "CCCommonUtils::createBlurSprite")
    self.m_needFirstWarning = true
end

return BuildUpgradeViewLua