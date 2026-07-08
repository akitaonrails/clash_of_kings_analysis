-- 投石机状态信息页
local TrebuchetInfoView = class("TrebuchetInfoView", function ( )
    return PopupBaseView:create()
end)
local json = require("CommonLib.dkjson")
local _loadPerTime = 40
local WorldActivityState = {
    NotOpen = 0,
    OpenNoKing = 1,
    PeaceTime = 2,
    WarTime = 3,
    WarWating = 4,
}

function TrebuchetInfoView:create(params) 
    local view = TrebuchetInfoView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"TrebuchetInfoView.ccbi",0,nil,true,{'onClickClose','onClickTab'})
    if view:initView(params) == false then
        return nil
    end
    return view
end

function TrebuchetInfoView:initView(params)
    self.m_params = params
    self.m_cityIndex = params.cityIndex
    self.ctrl = require("game.kingdomThrone.KingdomThroneController").getInstance()
   
    self.m_currentTab = -1
    self.infoData = nil
    self.hasMore = true
    self.showData = {}
    self.m_historyRecords = {}
    self.m_currentNum = 0
    self.sType = WorldActivityState.NotOpen
    self.nextRefreshTime = 0
    self.m_expireTime = 0
    
    registerTouchHandler(self)
    self.ui.m_titleLabel:setString(getLang("110081"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn1, getLang("102271"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn2, getLang("52793416"))
    self.ui.m_noRecordText:setString(getLang("110115"))
    self.ui.m_occupyTxt1:setString(getLang("52793414"))
    self.ui.m_lbOccupyName:setString(getLang("108714"))
    self.ui.m_lbWarTitle1:setString(getLang("52793415"))
    self.ui.m_lbTxt1:setString(getLang("52793417"))
    self.ui.m_lbDesc1:setString(getLang("52793418"))
    self.ui.m_lbTxt2:setString(getLang("52793419"))
    self.ui.m_lbTxt3:setString(getLang("52793422"))
    self.ui.m_lbTxt4:setString(getLang("52793423"))
    self.ui.m_lbTitleNormal:setString(getLang("52793414"))

    self:initTableView()
    self:refreshTabUI(1)
    return true
end

function TrebuchetInfoView:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_nodeList:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function TrebuchetInfoView:scrollViewDidScroll(view)
    if not self.historyBack or not self.hasMore then 
        return 
    end
    local mindy = self.m_tableView:minContainerOffset().y
    local dy = self.m_tableView:getContentOffset().y
	local dy = self.m_tableView:getContentOffset().y
    if dy > 0 then
        self:reqHistoryData()
    end
end

function TrebuchetInfoView:cellSizeForTable(tab, idx)
    return 540,110
end 

function TrebuchetInfoView:tableCellAtIndex(tab, idx)
	if idx >= #self.showData then return end
    local luaIndex  = idx +1 
	local itemData =  self.showData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire("game.kingdomThrone.ThroneInfoCell"):create()
	end
	cell:refreshCell(itemData,luaIndex)
	return cell
end 

function TrebuchetInfoView:numberOfCellsInTableView()
    return #self.showData
end

function TrebuchetInfoView:onClickTab(pSender, event)
    local tag = pSender:getTag()
    if tag == self.m_currentTab then 
        return 
    end
    self:refreshTabUI(tag)
    self.m_currentTab = tag
end

function TrebuchetInfoView:onClickClose()
    self:call("closeSelf")
end

function TrebuchetInfoView:refreshTabUI(tabNum, isForce)
    if tabNum == self.m_currentTab and not isForce then return end
    for index = 1, 2 do
        self.ui["m_tabBtn" .. index]:setEnabled(index ~= tabNum)
    end
    self.sType = WorldController:call("getInstance"):call("getKingActivityStateByType", 0)--fight_of_king
    self.ui.m_nodeList:setVisible(tabNum == 2)
    self.isShowWar = self.sType == WorldActivityState.WarTime
    self.showInfo = false--tabNum == 1 and not self.isShowWar
    self.ui.m_infoNode:setVisible(self.showInfo)
    self.ui.m_contentBgNor:setVisible(self.showInfo)
    self.ui.m_warNode:setVisible(tabNum == 1 and self.isShowWar)
    self.ui.m_contentBg:setVisible(tabNum == 2)
    self.ui.m_timeNode:setVisible(self.showInfo)

    if tabNum == 1 then
        self:refreshDetail()
    elseif tabNum == 2 then
        self.showData = self.m_historyRecords
        if #self.showData == 0 then
            self:reqHistoryData()
        end
        self.m_tableView:reloadData()
    end
    self.ui.m_noRecordText:setVisible(self.m_currentNum == 0 and tabNum == 2)
    self.m_tableView:setTouchEnabled(tabNum == 2)
end

function TrebuchetInfoView:reqHistoryData(startIdx,endIdx)
    self.historyBack = false
    local startIdx = self.m_currentNum
    local endIdx = startIdx + _loadPerTime - 1
    local params = {{'pointId', CCInteger:create(self.m_cityIndex)},{'start', CCInteger:create(startIdx)},{'end', CCInteger:create(endIdx)}}
    utils.requestServer('kingdom.fight.bulletin', params, nil, function ( tbl,dict )
        self:historyDataBack(dict)
    end)
end

function TrebuchetInfoView:dataBack(dict)
    local tbl = dictToLuaTable(dict)
    self.m_infoData = tbl
    if not tbl then return end
    self:refreshDetail()
end

function TrebuchetInfoView:historyDataBack(dict)
    self.historyBack = true
    local tbl = dictToLuaTable(dict)
    local arr = tbl.result or {}
    if not table.isNilOrEmpty(tbl.result) or #arr < _loadPerTime then
        self.hasMore = false
    end
    self.m_currentNum = self.m_currentNum + #arr
    for i,v in ipairs(arr) do
        local jsondata = json.decode(v) or {}
        if jsondata then
            local v = clone(jsondata)
            v.showType = 3
            v.cityType = self.m_params.cityType
            table.insert(self.m_historyRecords, v)
        end
    end

    self.ui.m_noRecordText:setVisible(self.m_currentNum == 0 and self.m_currentTab == 2)
    self.showData = self.m_historyRecords
    self.m_tableView:reloadData()
end

function TrebuchetInfoView:refreshDetail()
    local tbl = self.m_infoData
    if not tbl then return end
    self.sType = WorldController:call("getInstance"):call("getKingActivityStateByType", 0)--fight_of_king
    local occupyNameStr = tbl and tbl.name or getLang("108714")
    if tbl and tbl.allianceName then
        occupyNameStr = string.format("[%s] %s", tbl.allianceName, occupyNameStr)
    end
    self.ui.m_lbOccupyName:setString(occupyNameStr)
    if self.isShowWar then
        self:refreshDetailWar(tbl)
    elseif self.showInfo then
        self:refreshDetailNormal(tbl)
    end
end

function TrebuchetInfoView:refreshDetailWar(tbl)
    local newInfo = tbl.trebuchetNewInfo
    if not newInfo then return end
    
    local killPer = atoi(newInfo.catapultKillRatioRaw) * 0.01
    self.ui.m_lbNum4:setString(string.format("%.2f%%", killPer))
    local nexAttTime = atoi(newInfo.nextStrikeAtMs)/1000
    self.nexAttTime = GlobalData:call("shared"):call("changeTime", nexAttTime)
    local catapultBuffStr = newInfo.catapultBuff
    local text = getLang("52793420")
    local desc = "<s 18><c 898989ff>"..text.."<c bcbcbcff>"
    if catapultBuffStr then
        local tmpVec = string.split(catapultBuffStr, "|")
        for i,v in ipairs(tmpVec) do
            local per = v*0.01
            local str = getLang("52793421", i, "+"..per)
            text = text .."\n" .. str
            local rDesc = getLang("52793421", i, string.format("<c 12c326ff>+%d<c bcbcbcff>", per))
            desc = desc .. "\n" .. rDesc
        end
    end
    local wSize = self.ui.m_lbDesNode2:getContentSize().width
    local desLabel = cc.Label:createWithSystemFont(text, "Helvetica", 18, cc.size(wSize, 0))
    self.ui.m_lbDesNode2:removeAllChildren()
    if not string.isNilOrEmpty(desc) then
        local ContentLabel = IFHyperlinkText:call("create", desc, cc.size(wSize, 0), false, false)
        if ContentLabel then
            ContentLabel:setAnchorPoint(cc.p(0, 1))
            ContentLabel:setPositionY(250)
            self.ui.m_lbDesNode2:addChild(ContentLabel)
        end
    end
end

function TrebuchetInfoView:refreshDetailNormal(tbl)
    local kingName = tbl.name or ""
    local startTime = atoi(tbl.st)*1000
    local endTime = atoi(tbl.et)*1000
    local serverId = tbl.serverId
    local kingAllianceName = tbl.allianceName 
    local picName = tbl.pic
    local picVer = tbl.picVer
    local picfraId = tbl.picfraId
    local uid = tbl.uid
    local alliancePicName = tbl.allianceIcon
    local snum = tbl.currSoldiers
    local tnum = tbl.maxSoldiers

    if alliancePicName == "" and kingAllianceName ~= "" then
        alliancePicName = "Allance_flay"
    end
    self.sType = WorldController:call("getInstance"):call("getKingActivityStateByType", 0)--fight_of_king
    self.ui.m_iconContainer:removeAllChildren()
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if self.sType == WorldActivityState.NotOpen then
        self.nextRefreshTime = 0
        self.ui.m_timeText:setString("")
    else
        self.ui.m_soldierNode:removeAllChildren()
        if self.sType == WorldActivityState.OpenNoKing then
            self.nextRefreshTime = startTime
        elseif self.sType == WorldActivityState.WarTime then
            self.nextRefreshTime = endTime
        elseif self.sType == WorldActivityState.PeaceTime then
            self.nextRefreshTime = startTime
        end

        self.ui.m_picNode:removeAllChildren()
        if picName ~= "" then
            local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, picName, picfraId, picVer, 60)
            self.ui.m_picNode:addChild(headIcon)
        end
        self.ui.m_allianceNode:removeAllChildren()
        if alliancePicName ~= "" then
            local alliancePic = CCLoadSprite:createSprite(alliancePicName .. ".png")
            alliancePic:setScale(0.5)
            self.ui.m_allianceNode:addChild(alliancePic)
        end
	    local nameStr = kingAllianceName
        if serverId then
            nameStr = "#" .. serverId .. " " .. kingAllianceName
        end
        self.ui.m_allianceName:setString(nameStr)
        self.ui.m_occupyName:setString(kingName)

        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	    local allianceInfo = playerInfo:getProperty("allianceInfo")
        local allianceName = allianceInfo:getProperty("name")
        if tnum ~= "0" and (allianceName == kingAllianceName or GlobalDataCtr.getPlayerName() == kingName or PlayerInfoController:getGmFlag() == 1) then
            local soldierSpr = CCLoadSprite:createSprite("go_marching.png")
            self.ui.m_soldierNode:addChild(soldierSpr)
            self.ui.m_soldierText:setString(CC_ITOA(snum) .. " / " .. CC_ITOA(tnum))
        end
    end

    if tbl.superDefense then
        self.m_expireTime = atoi(tbl.superDefense.expireTime) / 1000
    end
    self:updateTime()
end

function TrebuchetInfoView:updateTime()
    if self.isShowWar then
        local now = getWorldTime()
        local leftTime = self.nexAttTime - now
        local timeStr = leftTime>0 and format_time(leftTime) or getLang("108714")
        self.ui.m_lbNum3:setString(timeStr)
    end

    local now1 = WorldController:call("getTime")
    local dTime = math.ceil((self.nextRefreshTime - now1) / 1000)
    if dTime >= 0 then
        local timeStr = CCCommonUtilsForLua:call("timeLeftToCountDown", dTime)
        local timeDesc = ""
        if self.sType == WorldActivityState.OpenNoKing then
            timeDesc = getLang("110074")..timeStr
        elseif self.sType == WorldActivityState.PeaceTime then
            timeDesc = getLang("110072")..timeStr
        elseif self.sType == WorldActivityState.WarTime then
            timeDesc = getLang("110071")..timeStr
        elseif self.sType == WorldActivityState.WarWating then
            timeDesc = getLang("170060")
        end
        self.ui.m_timeDesc:setString(timeDesc)
    else
        self.ui.m_timeDesc:setString("")
    end
    
    local now2 = GlobalData:call("getTimeStamp")
	if self.m_expireTime > now2 then
        local left = math.floor(m_expireTime - now2)
		self.ui.m_superDenfenseText:setString(_lang_1("6100045", CC_SECTOA2(left)))
    else
        self.ui.m_superDenfenseText:setString("")
	end
end

function TrebuchetInfoView:trebuchetAttBack(dict)
    local tbl = dictToLuaTable(dict)
    if atoi(tbl.pointId) ~= atoi(self.m_cityIndex) then
        return
    end
    if tbl.nextStrikeAtMs then
        local nexAttTime = atoi(tbl.nextStrikeAtMs)/1000
        self.nexAttTime = GlobalData:call("shared"):call("changeTime", nexAttTime)
    end
    self:updateTime()
end

function TrebuchetInfoView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function TrebuchetInfoView:onTouchMoved(x, y)
end

function TrebuchetInfoView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function TrebuchetInfoView:onEnter()
    registerScriptObserver(self, self.dataBack, 'MSG_KINGDOM_INFO_DATA')
    registerScriptObserver(self, self.trebuchetAttBack, "TrebuchetAttact")
    self.ctrl:reqKindomInfo(self.m_cityIndex)

    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function TrebuchetInfoView:onExit()
    GlobalData:call("shared"):setProperty("isBind", false)
    unregisterScriptObserver(self,  "MSG_KINGDOM_INFO_DATA")
    unregisterScriptObserver(self, "TrebuchetAttact")

    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

return TrebuchetInfoView