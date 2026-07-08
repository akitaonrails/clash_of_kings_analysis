-- 建筑详情
local BuildMoreInfoViewLua = class("BuildMoreInfoViewLua", PopupBaseView)
local BuildMoreInfoViewCell = class("BuildMoreInfoViewCell", cc.TableViewCell)

function BuildMoreInfoViewLua:create(params) 
    local view = BuildMoreInfoViewLua.new()
    Drequire("game.building.BuildMoreInfoViewLua_ui"):create(view, 0)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function BuildMoreInfoViewLua:initView(params)
    CCLoadSprite:call("loadDynamicResourceByName", "Common_310")

    self.m_params = params
    self.m_buildId = params.buildId or 0
    self.m_isExpansion = params.isExpansion or false
    self.m_pos = params.pos or -1
    self.m_isHeroSlot = params.isHeroSlot or false
    self.m_heroCount = params.heroCount or 0
    self.m_buildLevel = -1
    self.m_starlv = -1

    self.m_qid = QID_MAX
    local qid = QueueController:call("getQueueQidByKey", CC_ITOA(self.m_buildId))
    if qid > 0 then
        self.m_qid = qid
    end

    self.m_showData = {}
	self:initTableView()
    self.m_lightTotalHeight = 0

    local buildInfo = FunBuildController:call("getFunbuildForLua", atoi(self.m_buildId))
    if not buildInfo then
        Dprint("BuildMoreInfoViewLua:initView buildInfo is nil m_buildId=",self.m_buildId)
        return false
    end
    self.m_buildInfo = buildInfo
    local buildType = buildInfo:getProperty("type")
    self.m_buildType = buildType
    local buildLevel = buildInfo:getProperty("level")
    self.m_buildLevel = buildLevel
    self.m_starlv = buildInfo:getProperty("starNum")
    self.m_cityType = buildInfo:getProperty("m_cityType")

    self.ui.m_btnNode:setVisible(false)
    self:refreshView()
	registerTouchHandler(self)
	return true
end

function BuildMoreInfoViewLua:refreshView()
    self.showLightIdx = -1
    if self.m_isExpansion then
        self:updateExpansionInfo()
    else
        self:updateInfo()
        local building_Miracle_open = FunBuildController:call("getInstance"):getProperty("building_Miracle_open")
		if building_Miracle_open then
            local buildLevel = self.m_buildInfo:getProperty("level")
            local MaxBuildLv = GlobalData:call("shared"):getProperty("MaxBuildLv")
            if buildLevel < MaxBuildLv then
            else
                if FunBuildController:call("checkOpenUpstar", self.m_buildType) then -- 建筑可以升级荣耀 m_buildId/1000
                    if self.m_buildType == FUN_BUILD_WATCH_TOWER and isFunOpenByKey("glory_watchtower") == false then
                    else
                        self:updateStarInfo()
                    end
                end
            end
        end
    end

    local viewSize = self.ui.m_listNode:getContentSize()
    local offsetY = self.ui.m_listNode:getContentSize().height - self.m_lightTotalHeight
    offsetY = math.max(0, offsetY)
    self.m_tableView:reloadData()
    if self.m_lightTotalHeight > viewSize.height then
        self.m_tableView:setContentOffset(ccp(0, offsetY))
    end
    self:updateBtns()
end

function BuildMoreInfoViewLua:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_listNode:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function BuildMoreInfoViewLua:cellSizeForTable(tab, idx)
    local _height = 50
    if self.m_showData and self.m_showData[idx+1] then
        _height = self.m_showData[idx+1].cellHeight or _height
    end
    return 542,_height
end

function BuildMoreInfoViewLua:tableCellAtIndex(tab, idx)
	if idx >= #self.m_showData then return end
    local luaIndex = idx +1 
	local itemData = self.m_showData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = BuildMoreInfoViewCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function BuildMoreInfoViewLua:numberOfCellsInTableView()
    return #self.m_showData
end 

function BuildMoreInfoViewLua:doCloseAction()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	PopupViewController:call("removePopupView", self)
end

function BuildMoreInfoViewLua:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function BuildMoreInfoViewLua:onTouchEnded(x, y)
	if ( (not isTouchInside(self.ui.m_touchNode, x, y)) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:doCloseAction()
	end
end

function BuildMoreInfoViewLua:onCloseButtonClick()
	self:doCloseAction()
end

function BuildMoreInfoViewLua:onMoreClick()
end

function BuildMoreInfoViewLua:onMoveClick()
	local buildState = self.m_buildInfo:getProperty("state")
    if buildState == FUN_BUILD_NORMAL then
        local m_pos = self.m_buildInfo:getProperty("pos")
        PopupViewController:call("removeAllPopupView")
        FunBuildController:call("OpenMoveBuild")
        FunBuildController:call("SetMoveBuildPos", m_pos)
    end
end

function BuildMoreInfoViewLua:onDestroyClick()
    local buildState = self.m_buildInfo:getProperty("state")
    local buildType = self.m_buildInfo:getProperty("type")
    if self.m_qid ~= QID_MAX then
        local allQueuesInfos = GlobalData:call("shared"):call("allQueuesInfo")
        local qInfo = allQueuesInfos[self.m_qid]
        local finishTime = qInfo:getProperty("finishTime")
        local curTime = GlobalData:call("shared"):call("getWorldTime")
        if finishTime <= curTime then
            self:onResetDesBtn()
        else
            local qType = qInfo:getProperty("type")
            local tmpMsg = ""
            if qType == QueueType.TYPE_BUILDING or qType == QueueType.TYPE_CIV_FORTRESS then
                if buildState == FUN_BUILD_CREATE then
                    tmpMsg = _lang("135007")--135007=是否确定取消建造
                elseif buildState == FUN_BUILD_DESTROY then
                    tmpMsg = _lang("310225")--310225=是否确认取消拆除
                else
                    tmpMsg = _lang("135005")--135005=是否确定取消升级
                end
            elseif qType == QueueType.TYPE_SCIENCE then
                tmpMsg = _lang("135008")
            elseif qType == QueueType.TYPE_HOSPITAL then
                tmpMsg = _lang("135009")
            elseif qType == QueueType.TYPE_NEWARMY_CURE then
                tmpMsg = _lang("135009")
            elseif qType == QueueType.TYPE_ARTILLERY then
                tmpMsg = _lang("9490014")
            else
                tmpMsg = _lang("135006")
                if buildType == FUN_BUILD_FORT then
                    tmpMsg = _lang("135007")
                end
            end
            local function fun()
                self:onFirstCancelQueue()
            end
            YesNoDialog:call("show", tmpMsg, cc.CallFunc:create(fun))
        end
    else
        if buildState == FUN_BUILD_NORMAL and buildType == FUN_BUILD_MAIN then
            PopupViewController:call("removeAllPopupView")
            FunBuildController:call("OpenMoveBuild")
        else
            local function fun()
                self:onYesDestroy()
            end
            YesNoDialog:call("show", getLang("102182"), cc.CallFunc:create(fun))
        end
    end
end

function BuildMoreInfoViewLua:onResetDesBtn()
    local allQueuesInfos = GlobalData:call("shared"):call("allQueuesInfo")
    local qInfo = allQueuesInfos[self.m_qid]
    local qType = qInfo:getProperty("type")
    local tmpMsg = "102290"
    if qType == QueueType.TYPE_BUILDING then
        tmpMsg = "103679"
    elseif qType == QueueType.TYPE_SCIENCE then
        tmpMsg = "102289"
    elseif qType == QueueType.TYPE_HOSPITAL then
        tmpMsg = "103677"
    elseif qType == QueueType.TYPE_NEWARMY_CURE then
        tmpMsg = "103677"
    elseif TYPE_FORCE == qType or TYPE_RIDE_SOLDIER == qType or TYPE_BOW_SOLDIER == qType or TYPE_CAR_SOLDIER == qType or TYPE_NEWARMY == qType or TYPE_ANGLE_ARMY_TRAIN == qType then
        tmpMsg = "103673"
    elseif qType == QueueType.TYPE_ARTILLERY then
        tmpMsg = "9490015"
    end
    CCCommonUtilsForLua:call("flyHint", "", "", getLang(tmpMsg))--提示该队列已经完成

    self.m_qid = QID_MAX
    local limitNum = self.m_buildInfo:getProperty("limitNum")
    if limitNum <= 1 then
        self.ui.m_instantBtn:setVisible(false)
        self.ui.m_instantBtn:setEnabled(false)
        self.ui.m_moreBtn:setPositionX(0)
    else
        local buildState = self.m_buildInfo:getProperty("state")
        if buildState ~= FUN_BUILD_NORMAL then
            self.ui.m_instantBtn:setEnabled(false)
        end
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_instantBtn, _lang("102121"))
end

function BuildMoreInfoViewLua:onYesDestroy()
    local state = FunBuildController:call("startDestroyBuild", self.m_buildId)
    if not state then return end
    -- 文明堡垒分城
    if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType ~= CityType.CityMain then
        PopupViewController:call("goBackPopupView")
        return
    end
    PopupViewController:call("removeAllPopupView")
end

function BuildMoreInfoViewLua:onFirstCancelQueue()
    local allQueuesInfos = GlobalData:call("shared"):call("allQueuesInfo")
    local qInfo = allQueuesInfos[self.m_qid]
    local finishTime = qInfo:getProperty("finishTime")
    local curTime = GlobalData:call("shared"):call("getWorldTime")
    if finishTime <= curTime then
        self:onResetDesBtn()
    else
        local tip = "102195"--102195=若您取消队列则会返还全部所消耗的建筑升级道具和一半的资源，除此之外将不会得到任何东西！
        local qType = qInfo:getProperty("type")
        if qType == QueueType.TYPE_ARTILLERY then
            tip = "9490012"
        end
        local buildState = self.m_buildInfo:getProperty("state")
        if buildState == FUN_BUILD_DESTROY then
            tip = "310242"
        end
        local function fun()
            self:onLastCancelQueue()
        end
        YesNoDialog:call("show", _lang(tip), cc.CallFunc:create(fun))
    end
end

function BuildMoreInfoViewLua:onLastCancelQueue()
    local allQueuesInfos = GlobalData:call("shared"):call("allQueuesInfo")
    local qInfo = allQueuesInfos[self.m_qid]
    local finishTime = qInfo:getProperty("finishTime")
    local curTime = GlobalData:call("shared"):call("getWorldTime")
    if finishTime <= curTime then
        self:onResetDesBtn()
    else
        QueueController:call("startCancelQueue", self.m_qid)
        local qType = qInfo:getProperty("type")
        if qType == QueueType.TYPE_BUILDING then --取消建筑升级
            local buildKey = CC_ITOA(self.m_buildInfo:getProperty("itemId"))
            local level = CC_ITOA(self.m_buildInfo:getProperty("level"))
            local plevel = CC_ITOA(self.m_buildInfo:getProperty("plevel"))
            local starNum = CC_ITOA(self.m_buildInfo:getProperty("starNum"))
            local pos = CC_ITOA(self.m_buildInfo:getProperty("pos"))
            local param = {buildingId = buildKey,level = level,plevel = plevel,starNum = starNum,pos = pos}
		    sendAdjustStatistic("CancelUpgradeBuilding", param)
        elseif TYPE_FORCE == qType or TYPE_RIDE_SOLDIER == qType or TYPE_BOW_SOLDIER == qType or TYPE_CAR_SOLDIER == qType or TYPE_NEWARMY == qType or TYPE_ANGLE_ARMY_TRAIN == qType or TYPE_FORT == qType then --取消造兵步骑弓车||取消造陷阱
            local itemId = qInfo:getProperty("itemId")
            local param = {soldierId = CC_ITOA(itemId)}
		    sendAdjustStatistic("CancelBuildSoldier", param)
        -- elseif qType == QueueType.TYPE_ARTILLERY then --取消大炮生产 do nothing
        elseif qType == QueueType.TYPE_HOSPITAL then --取消医疗伤兵
            local endTime = qInfo:getProperty("endTime")
            local totalTime = qInfo:getProperty("totalTime")
            local param = {endTime = endTime, totalTime = totalTime}
		    sendAdjustStatistic("CancelBuildSoldier", param)
        elseif qType == QueueType.TYPE_CIV_FORTRESS then --取消文明堡垒分城建造或升级
            PopupViewController:call("goBackPopupView")
        end
        PopupViewController:call("removePopupView", self)
    end
end

function BuildMoreInfoViewLua:updateExpansionInfo()
end

-- showType:1描述；2.标题；3.行标题；4.行内容
function BuildMoreInfoViewLua:getCellHeightByData(info)
    local height = 50
    local showType = info.showType
    local maxColumn = 6
    local width = self.ui.m_listNode:getContentSize().width
    local lvWidth = 100
    local _maxHeight = 50
    local function getLabelHeightByInfo(columnX, des, fontSize)
        local _widthLb = columnX-15
        local tempLabel = cc.Label:createWithSystemFont(des, "Helvetica", fontSize, cc.size(_widthLb,0))
        local tempHeight = tempLabel:getContentSize().height + 10
        return tempHeight
    end

    if showType == 1 then
        local tempHeight = getLabelHeightByInfo(width, info.desc, 18)
        if tempHeight > _maxHeight then
            _maxHeight = tempHeight
        end
        height = _maxHeight
    elseif showType == 2 then
        height = info.cellHeight
    elseif showType == 3 then
        local temp = string.split(info.lineStr, ";")
        local columnX = math.floor((width-lvWidth)/(#temp-1))
        for i, v in ipairs(temp) do
            local tempHeight = getLabelHeightByInfo(columnX, getLang(v), 20)
            if tempHeight > _maxHeight then
                _maxHeight = tempHeight
            end
        end
        height = _maxHeight
    elseif showType == 4 then
        local temp = string.splitNSep(info.lineStr,";,")
        local columnX = math.floor((width-lvWidth)/(#temp-1))
        for i, tinyItems in ipairs(temp) do
           local cellMsg = ""
            local size = #tinyItems
            if size == 1 then
                cellMsg = _lang(tinyItems[1])
            elseif size == 2 then
                cellMsg = _lang_1(tinyItems[1], CC_CMDITOA(atoi(tinyItems[2])))
            elseif size == 3 then
                cellMsg = _lang_2(tinyItems[1], CC_CMDITOA(atoi(tinyItems[2])), CC_CMDITOA(atoi(tinyItems[3])))
            end
            local tempHeight = getLabelHeightByInfo(columnX, cellMsg, 18)
            if tempHeight > _maxHeight then
                _maxHeight = tempHeight
            end
        end
        height = _maxHeight
    end
    return height
end 

function BuildMoreInfoViewLua:updateInfo()
    local buildInfo = self.m_buildInfo
    local curY = 0
    local name = _lang(buildInfo:getProperty("name"))
    local des = buildInfo:getProperty("description")
    local title = ""

    local descHeight = 0
    if not string.isNilOrEmpty(des) then
        if self.m_isHeroSlot then
        else
        end
        des = "    " .. _lang(des)
        local cellData = {group = 1, showType = 1, desc = des, cellHeight = 50}
        local _cellHeight = self:getCellHeightByData(cellData)
        cellData.cellHeight = _cellHeight
        table.insert(self.m_showData, #self.m_showData+1 , cellData)
        if self.showLightIdx == -1 then
            self.m_lightTotalHeight = self.m_lightTotalHeight + _cellHeight
        end
    end
    local information = buildInfo:getProperty("information")
    if not string.isNilOrEmpty(information) then
        local nameDetails = name .. " " .. _lang("102191") -- 102191=细节
        table.insert(self.m_showData, #self.m_showData+1, {group = 1, showType = 2, title1 = nameDetails, cellHeight = 50})
        if self.showLightIdx == -1 then
            self.m_lightTotalHeight = self.m_lightTotalHeight + 50
        end
    end
    
    if self.m_pos < 0 then
        title = name.." ".._lang_1("102272", CC_ITOA(self.m_buildLevel))
        
        curY = self:analyzeInfo(information)
    else
        name = CCCommonUtilsForLua:call("getNameById", CC_ITOA(self.m_buildId))
        title = name
        local information = CCCommonUtilsForLua:call("getPropById", CC_ITOA(self.m_buildId), "information")
        if self.m_buildId == FUN_BUILD_SCIENE then
        elseif self.m_buildId == FUN_BUILD_HIGHTECH then
        else
            curY = self:analyzeInfo(information)
        end
    end
    self.ui.m_titleTTF:setString(title)
end

function BuildMoreInfoViewLua:updateStarInfo()
    local information = self.m_buildInfo:getProperty("information")
    if string.isNilOrEmpty(information) then
        return
    end

    local buildInfo = self.m_buildInfo
    local curY = 0
    local name = buildInfo:getProperty("name")
    name = _lang(name)
    local des = buildInfo:getProperty("starDescription")
    local title = name.." ".._lang_1("102272", CC_ITOA(self.m_buildLevel))
    
    local descHeight = 0
    if not string.isNilOrEmpty(des) then
        des = "    " .. _lang(des)
        local cellData = {group = 1, showType = 1, desc = des, cellHeight = 50}
        local _cellHeight = self:getCellHeightByData(cellData)
        cellData.cellHeight = _cellHeight
        table.insert(self.m_showData, #self.m_showData+1,cellData)
        if self.showLightIdx == -1 then
            self.m_lightTotalHeight = self.m_lightTotalHeight + _cellHeight
        end
    end
    local nameDetails = name .. " ".. _lang("160025")--160025=荣耀详情
    table.insert(self.m_showData, #self.m_showData+1, {group = 1, showType = 2, title1 = nameDetails, cellHeight = 50})

    if self.m_pos < 0 then
        if FunBuildController:call("checkOpenUpstar", self.m_buildType) and self.m_starlv >= 1 then
            title = name .." ".. _lang("160001").." ".. CC_ITOA(self.m_starlv)
        end
        local starInformation = buildInfo:getProperty("starInformation")
        curY = self:analyzeStarInfo(starInformation)
    end

    self.ui.m_titleTTF:setString(title)
end

function BuildMoreInfoViewLua:analyzeInfo(moreInfomation,Ypos)
    local resInfo = moreInfomation
    
    local checkFunctionShow = CCCommonUtilsForLua:isFunOpenByKey("tower")  and self.m_buildType == FUN_BUILD_WATCH_TOWER
    local resource_plunder_limit = true
    if self.m_buildType==FUN_BUILD_MAIN then
        resource_plunder_limit = CCCommonUtilsForLua:isFunOpenByKey("resource_plunder_limit")
    end
    local lineItems = string.split(resInfo, "|")
    for i, lineInfo in ipairs(lineItems) do
        local _group = 1
        if i == 1 then
            local cellData = {group = _group, showType = 3, lineStr = lineInfo, cellHeight = 50}
            local _cellHeight = self:getCellHeightByData(cellData)
            cellData.cellHeight = _cellHeight
            table.insert(self.m_showData, cellData)
            if self.showLightIdx == -1 then
                self.m_lightTotalHeight = self.m_lightTotalHeight + _cellHeight
            end
        else
            local showCellBg = i % 2 == 0
            local showLightCellBg = self:checkShowLightCellBg(i-1, _group)
            local cellData = {group = _group, showType = 4, lineStr = lineInfo, showCellBg = showCellBg, cellHeight = 50, showLightCellBg = showLightCellBg}
            local _cellHeight = self:getCellHeightByData(cellData)
            cellData.cellHeight = _cellHeight
            table.insert(self.m_showData, cellData)
            if showLightCellBg then 
                self.showLightIdx = #self.m_showData
            end
            if self.showLightIdx == -1 or showLightCellBg then
                self.m_lightTotalHeight = self.m_lightTotalHeight + _cellHeight
            end
        end
    end
    return 0
end

function BuildMoreInfoViewLua:analyzeStarInfo(moreInfomation,Ypos)
    local resInfo = moreInfomation

    local lineItems = string.split(resInfo, "|")
    for i, lineInfo in ipairs(lineItems) do
        local _group = 2
        if i == 1 then
            local cellData = {group = _group, showType = 3, lineStr = lineInfo, cellHeight = 50}
            local _cellHeight = self:getCellHeightByData(cellData)
            cellData.cellHeight = _cellHeight
            table.insert(self.m_showData, cellData)
            if self.showLightIdx == -1 then
                self.m_lightTotalHeight = self.m_lightTotalHeight + _cellHeight
            end
        else
            local showCellBg = i % 2 == 0
            local showLightCellBg = self:checkShowLightCellBg(i-1,_group)
            local cellData = {group = _group, showType = 4, lineStr = lineInfo, showCellBg = showCellBg, cellHeight = 50, showLightCellBg = showLightCellBg}
            local _cellHeight = self:getCellHeightByData(cellData)
            cellData.cellHeight = _cellHeight
            table.insert(self.m_showData, cellData)
            if showLightCellBg then 
                self.showLightIdx = #self.m_showData
            end
            if self.showLightIdx == -1 or showLightCellBg then
                self.m_lightTotalHeight = self.m_lightTotalHeight + _cellHeight
            end
        end
    end

    return 0
end

function BuildMoreInfoViewLua:checkShowLightCellBg(i,_group)
    local state = false
    if self.m_starlv == 0 then
        state = self.m_buildLevel>=1 and i==self.m_buildLevel
    else
        state = i==self.m_starlv and _group == 2
    end
    return state
end

local ITEM_MOVE_BUILD = 200032
function BuildMoreInfoViewLua:updateBtnsInfo()
    if self.m_buildType == FUN_BUILD_SCIENE then
        if self.m_qid == QID_MAX then
            self.m_qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_SCIENCE)
        end
    elseif self.m_buildType == FUN_BUILD_HIGHTECH then
        if self.m_qid == QID_MAX then
            self.m_qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HIGHTECH)
        end
    elseif self.m_buildType == FUN_BUILD_HOSPITAL then
        if self.m_qid == QID_MAX then
            self.m_qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HOSPITAL)
        end
    elseif self.m_buildType == FUN_BUILD_NEWARMY then
        if self.m_qid == QID_MAX then
            self.m_qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_NEWARMY)
        end
    elseif self.m_buildType == FUN_BUILD_NEWARMY_CURE then
        if self.m_qid == QID_MAX then
            self.m_qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_NEWARMY_CURE)
        end
    elseif self.m_buildType == FUN_BUILD_ARTILLERY then
        if self.m_qid == QID_MAX then
            self.m_qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_ARTILLERY)
        end
    elseif (self.m_buildType == FUN_BUILD_BARRACK1 or self.m_buildType == FUN_BUILD_BARRACK2 or self.m_buildType == FUN_BUILD_BARRACK3 or self.m_buildType == FUN_BUILD_BARRACK4 or self.m_buildType == FUN_BUILD_FORT) then
        if self.m_qid == QID_MAX then
            local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", self.m_buildType)
            if qType > 0 then
                self.m_qid = QueueController:call("getMinTimeQidByType", qType)
            end
        end
    end

    local buildState = self.m_buildInfo:getProperty("state")
    if self.m_qid == QID_MAX then
        -- 文明堡垒
        if CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and self.m_cityType == CityType.CityCivFortress then
            local m_pos = self.m_buildInfo:getProperty("pos")
            local status = CivFortress2Controller:isBuildingDestroy(m_pos)
            local canDestroy = 0
            if status then
                canDestroy = status
            end
            if canDestroy == 0 then
                self.ui.m_instantBtn:setVisible(false)
                self.ui.m_instantBtn:setEnabled(false)
                self.ui.m_moreBtn:setPositionX(0)
            end
        else
            local limitNum = self.m_buildInfo:getProperty("limitNum")
            if limitNum <= 1 then
                if buildState == FUN_BUILD_NORMAL and self.m_buildType == FUN_BUILD_MAIN then
                    local tinfo = ToolController:call("getToolInfoByIdForLua", ITEM_MOVE_BUILD)
                    if tinfo and tinfo:getProperty("itemId")>0 and CCCommonUtilsForLua:isFunOpenByKey("building_move") then
                        self.ui.m_moreBtn:setPositionX(150)
                        self.ui.m_instantBtn:setPositionX(-150)
                        CCCommonUtilsForLua:setButtonTitle(self.ui.m_instantBtn, _lang("104082"))--移动建筑
                    else
                        self.ui.m_instantBtn:setVisible(false)
                        self.ui.m_instantBtn:setEnabled(false)
                        self.ui.m_moreBtn:setPositionX(0)
                    end
                    if CCCommonUtilsForLua:isFunOpenByKey("building_move") then
                        self.ui.m_instantBtn:setVisible(false)
                    end
                else
                    self.ui.m_instantBtn:setVisible(false)
                    self.ui.m_instantBtn:setEnabled(false)
                    self.ui.m_moreBtn:setPositionX(0)
                end
                if CCCommonUtilsForLua:isFunOpenByKey("building_move") then
                    self.ui.m_moveBtn:setPositionX(0)
                end
            else
                if buildState ~= FUN_BUILD_NORMAL then
                    self.ui.m_instantBtn:setEnabled(false)
                end
            end
        end
    else
        local allQueuesInfos = GlobalData:call("shared"):call("allQueuesInfo")
        local qInfo = allQueuesInfos[self.m_qid]
        local qType = qInfo:getProperty("type")
        if qType == QueueType.TYPE_BUILDING or qType == QueueType.TYPE_CIV_FORTRESS then
            if buildState == FUN_BUILD_CREATE then
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_instantBtn, _lang("135002"))--135002=取消建造
            elseif buildState == FUN_BUILD_DESTROY then
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_instantBtn, _lang("310101"))--310101=取消拆除
            else
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_instantBtn, _lang("135000"))--135000=取消升级
            end
        elseif qType == QueueType.TYPE_SCIENCE then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_instantBtn, _lang("135003"))
        elseif qType == QueueType.TYPE_HOSPITAL then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_instantBtn, _lang("135004"))
        elseif qType == QueueType.TYPE_NEWARMY_CURE then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_instantBtn, _lang("135004"))
        elseif qType == QueueType.TYPE_ARTILLERY then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_instantBtn, _lang("9490013"))
        else
            local btnStr = _lang("135001")
            if self.m_buildType == FUN_BUILD_FORT then
                btnStr = _lang("135002")
            elseif self.m_buildType == FUN_BUILD_HIGHTECH then
                self.ui.m_instantBtn:setVisible(false)
            end
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_instantBtn, btnStr)
        end
        if CCCommonUtilsForLua:isFunOpenByKey("building_move") then
            -- 升级、建造中不显示建筑移动
            self.ui.m_moveBtn:setVisible(false)
            self.ui.m_instantBtn:setPositionX(0)
        end
    end
end

function BuildMoreInfoViewLua:updateBtns()
    local showMoveBtn = false
    if CCCommonUtilsForLua:isFunOpenByKey("building_move") then
        local m_pos = self.m_buildInfo:getProperty("pos")
        local isMainCity = CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_extend") and (self.m_cityType == CityType.CityMain) or true
        local tileType = FunBuildController:call("getTileType", m_pos)
        local canMove = tileType ~= 3 and isMainCity
        showMoveBtn = canMove
    end
    self.ui.m_moreBtn:setVisible(false)
    self.ui.m_moveBtn:setVisible(showMoveBtn)
    self:updateBtnsInfo()
end

----------------------------------------------------------------
function BuildMoreInfoViewCell:create()
    local view = BuildMoreInfoViewCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"BuildMoreInfoViewLuaCell.ccbi",0,nil,true,{})
	if view:init() then
		return view
	end 
	return nil 
end  

function BuildMoreInfoViewCell:init()
	return true 
end 

-- showType:1描述；2.标题；3.行标题；4.行内容
function BuildMoreInfoViewCell:refreshCell(idx,info)
    self.m_index = idx
    local showType = info.showType
    for index = 1, 4 do
        self.ui["m_node"..index]:setVisible(showType == index)
    end
    local maxColumn = 6
    local width = 542
    local lvWidth = 100
    if showType == 1 then
        self.ui.m_desc:setString(info.desc)
        self.ui.m_desc:setPositionY(info.cellHeight*0.5)
    elseif showType == 2 then
        self.ui.m_title:setString(info.title1)
    elseif showType == 3 then
        local temp = string.split(info.lineStr, ";")
        local startX = 0
        local columnX = math.floor((width-lvWidth)/(#temp-1))
        for i, v in ipairs(temp) do
            local label = self.ui["m_subTitle"..i]
            if label then
                label:setString(getLang(v))
                if i > 1 then
                    label:setDimensions(columnX - 15 ,0)
                    startX = lvWidth + columnX*(i-2)
                    label:setPositionX(startX)
                end
            end
        end
        for i = 1, maxColumn do
            self.ui["m_subTitle"..i]:setVisible(i <= #temp)
            self.ui["m_subTitle"..i]:setPositionY(info.cellHeight*0.5)
        end
    elseif showType == 4 then
        local temp = string.splitNSep(info.lineStr,";,")
        local startX = 0
        local columnX = math.floor((width-lvWidth)/(#temp-1))
        for i, tinyItems in ipairs(temp) do
            local label = self.ui["m_txt"..i]
            if label then
                local cellMsg = ""
                local size = #tinyItems
                if size == 1 then
                    cellMsg = _lang(tinyItems[1])
                elseif size == 2 then
                    cellMsg = _lang_1(tinyItems[1], CC_CMDITOA(atoi(tinyItems[2])))
                elseif size == 3 then
                    cellMsg = _lang_2(tinyItems[1], CC_CMDITOA(atoi(tinyItems[2])), CC_CMDITOA(atoi(tinyItems[3])))
                end
                label:setString(cellMsg)
            end
            if i > 1 then
                label:setDimensions(columnX - 15 ,0)
                startX = lvWidth + columnX*(i-2)
                self.ui["m_txt"..i]:setPositionX(startX)
            end
        end
        for i = 1, maxColumn do
            self.ui["m_txt"..i]:setVisible(i <= #temp)
            self.ui["m_txt"..i]:setPositionY(info.cellHeight*0.5)
        end
        self.ui.m_cellBg4:setVisible(info.showCellBg==true)
        self.ui.m_lightCellBg4:setVisible(info.showLightCellBg==true)
        self.ui.m_cellBg4:setPositionY(info.cellHeight*0.5)
        self.ui.m_lightCellBg4:setPositionY(info.cellHeight*0.5)
        local size =  cc.size(width,info.cellHeight)
        self.ui.m_cellBg4:setContentSize(size)
        self.ui.m_lightCellBg4:setContentSize(size)
    end
end 
----------------------------------------------------------------

return BuildMoreInfoViewLua