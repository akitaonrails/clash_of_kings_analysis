-- 王座状态信息页
local ThroneInfoView = class("ThroneInfoView", function ( )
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

function ThroneInfoView:create(params) 
    local view = ThroneInfoView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"ThroneInfoView.ccbi",0,nil,true,{'onClickClose','onClickTab','onInfoClick'})
    if view:initView(params) == false then
        return nil
    end
    return view
end

function ThroneInfoView:initView(params)--115885
    self.m_params = params
    self.m_cityIndex = params.cityIndex

    self.ctrl = require("game.kingdomThrone.KingdomThroneController").getInstance()
     --  CCLoadSprite::doResourceByCommonIndex(7, true);
    --     CCLoadSprite::doResourceByCommonIndex(208, true);
    --     CCLoadSprite::doResourceByCommonIndex(310, true);

    self.m_currentTab = -1
    self.infoData = nil
    self.hasMore = true
    self.showData = {}
    self.m_historyRecords = {}
    self.m_curPage = 1
    self.m_totalPage = 1
    self.m_m_kTimes = ""
    self.m_kingRecords = {}
    self.m_currentNum = 0
    self.sType = WorldActivityState.NotOpen
    self.nextRefreshTime = 0
    self.m_expireTime = 0

    registerTouchHandler(self)
    self.ui.m_titleLabel:setString(getLang("110070"))
    -- 国战服名字修改
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_NATIONALWAR or serverType == ServerType.SERVER_SEA_WAR or serverType == ServerType.SERVER_SEA_WAR_KING then
        self.ui.m_titleLabel:setString(getLang("9200786"))
    elseif serverType == ServerType.SERVER_WORLD_CRAFT then
        self.ui.m_titleLabel:setString(getLang("45000364"))
    end

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn1, getLang("102271"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn2, getLang("52793416"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn3, getLang("110134"))
    self.ui.m_noRecordText:setString(getLang("110115"))
    self.ui.m_lbTitleNormal:setString(getLang("52793414"))
    
    self:initTableView()
    self:refreshTabUI(1)
    return true
end

function ThroneInfoView:initTableView()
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

function ThroneInfoView:scrollViewDidScroll(view)
    if not (self.m_currentTab == 2 or self.m_currentTab == 3) then
        return
    end
    if self.m_currentTab == 2 and (not self.historyBack or not self.hasMore) then
        return 
    end
    if self.m_currentTab == 3 and self.m_curPage > self.m_totalPage then
        return 
    end
    local mindy = self.m_tableView:minContainerOffset().y
    local dy = self.m_tableView:getContentOffset().y
    if dy > 0 then
        if self.m_currentTab == 2 then
            self:reqHistoryData()
        end

        if self.m_currentTab == 3 and self.kingRecordBack then
            self:reqKingRecordData()
        end
    end
end

function ThroneInfoView:cellSizeForTable(tab, idx)
    local itemData = self.showData and self.showData[idx+1] or {}
    if itemData.showType == 1 then
        return 540,180
    elseif itemData.showType == 2 then
        if itemData.subType == 4 then
            return 540,120
        end
        return 540,165
    else
        return 540,110
    end
end 

function ThroneInfoView:tableCellAtIndex(tab, idx)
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

function ThroneInfoView:numberOfCellsInTableView()
    return #self.showData
end

function ThroneInfoView:onClickTab(pSender, event)
    local tag = pSender:getTag()
    if tag == self.m_currentTab then 
        return 
    end
    self:refreshTabUI(tag)
    self.m_currentTab = tag
end

function ThroneInfoView:onInfoClick()
    LuaController:call("showFAQ","45201")
end

function ThroneInfoView:onClickClose()
    self:call("closeSelf")
end

function ThroneInfoView:refreshTabUI(tabNum, isForce)
    if tabNum == self.m_currentTab and not isForce then return end
    for index = 1, 3 do
        self.ui["m_tabBtn" .. index]:setEnabled(index ~= tabNum)
    end
    self.ui.m_infoNode:setVisible(false)
    self.m_tableView:setTouchEnabled(tabNum ~= 1)
    if tabNum == 1 then
        self:refreshDetail()
    elseif tabNum == 2 then
        self.ui.m_nodeList:setVisible(true)
        self.showData = self.m_historyRecords
        if #self.showData == 0 then
            self:reqHistoryData()
        end
        self.m_tableView:reloadData()
    elseif tabNum == 3 then
        self.ui.m_nodeList:setVisible(true)
        self.showData = self.m_kingRecords
        if #self.showData == 0 then
            self:reqKingRecordData()
        end
        self.m_tableView:reloadData()
    end
    self.ui.m_noRecordText:setVisible(self.m_currentNum == 0 and tabNum == 2)
end

function ThroneInfoView:reqHistoryData(startIdx,endIdx)
    self.historyBack = false
    local startIdx = self.m_currentNum
    local endIdx = startIdx + _loadPerTime - 1
    local params = {{'pointId', CCInteger:create(self.m_cityIndex)},{'start', CCInteger:create(startIdx)},{'end', CCInteger:create(endIdx)}}
    utils.requestServer('kingdom.fight.bulletin', params, nil, function ( tbl,dict )
        self:historyDataBack(dict)
    end)
end

function ThroneInfoView:reqKingRecordData()
    self.kingRecordBack = false
    GameController:call("getInstance"):call("showWaitInterface")
    local cursId = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
    local params = {{'serverId', CCInteger:create(cursId)},{'page', CCInteger:create(self.m_curPage)}}
    utils.requestServer('Get.FightOfKing.Record', params, nil, function ( tbl,dict )
        self:kingRecordCallBack(dict)
    end)
    self.m_curPage = self.m_curPage + 1
end

function ThroneInfoView:dataBack(dict)
    local tbl = dictToLuaTable(dict)
    self.m_infoData = tbl
    if not tbl then return end
    self.sType = WorldController:call("getInstance"):call("getKingActivityStateByType", 0)--fight_of_king
    local startTime = atoi(tbl.st)*1000
    local endTime = atoi(tbl.et)*1000
    if self.sType == WorldActivityState.NotOpen then
        self.nextRefreshTime = 0
    else
        if self.sType == WorldActivityState.OpenNoKing then
            self.nextRefreshTime = startTime
        elseif self.sType == WorldActivityState.WarTime then
            self.nextRefreshTime = endTime
        elseif self.sType == WorldActivityState.PeaceTime then
            self.nextRefreshTime = startTime
        end
    end
    if tbl.superDefense then
        self.m_expireTime = atoi(tbl.superDefense.expireTime) / 1000
    end
    self:updateTime()

    self:refreshDetail()
end

function ThroneInfoView:historyDataBack(dict)
    self.historyBack = true
    local tbl = dictToLuaTable(dict)
    local arr = tbl.result or {}
    if table.isNilOrEmpty(tbl.result) or #arr < _loadPerTime then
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
    self:refreshTableView(2, true)
end

function ThroneInfoView:kingRecordCallBack(dict)
    self.kingRecordBack = true
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl = dictToLuaTable(dict)
    if tbl.totalPage then
        self.m_totalPage = tonumber(tbl.totalPage)
    end
    local list = tbl.list or {}
    for i,v in ipairs(list) do
        local kTimeStr = v.kTime
        local pos1, pos2 = string.find(self.m_m_kTimes, kTimeStr)
        if pos1 then
        else
            self.m_m_kTimes = self.m_m_kTimes .. "," .. kTimeStr
            v.showType = 4
            table.insert(self.m_kingRecords, v)
        end
    end
    table.sort(self.m_kingRecords, function(a, b)
        return atoi(a.kPeriodId) > atoi(b.kPeriodId)
    end)
    self:refreshTableView(3, true)
end

function ThroneInfoView:refreshDetail()
    local tbl = self.m_infoData
    if not tbl then return end
    
    if self.sType == WorldActivityState.WarTime then
        self:refreshDetailWar(tbl)
    else
        self:refreshDetailNormal(tbl)
    end
end

function ThroneInfoView:refreshDetailWar(tbl)
    self.showData = self.ctrl.m_throneOccupyData
    self.m_tableView:reloadData()
    self.ui.m_nodeList:setVisible(true)
end

function ThroneInfoView:refreshDetailNormal(tbl)
    self.ui.m_infoNode:setVisible(true)
    self.ui.m_nodeList:setVisible(false)

    local kingName = tbl.name or ""
    local openTime = atoi(tbl.opt)*1000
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
    self.ui.m_iconContainer:removeAllChildren()

    self.sType = WorldController:call("getInstance"):call("getKingActivityStateByType", 0)--fight_of_king
    if self.sType == WarTime then
        self.ui.m_occupyTitle:setString(_lang("110028"))
    else
        self.ui.m_occupyTitle:setString(_lang("110037"))
    end

    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if self.sType == WorldActivityState.NotOpen then
        self.ui.m_occupyTitle:setString("")
    else
        self.ui.m_soldierNode:removeAllChildren()
        if self.sType == WorldActivityState.OpenNoKing then
            self.ui.m_occupyTitle:setString("")
        elseif self.sType == WorldActivityState.WarTime then
        elseif self.sType == WorldActivityState.PeaceTime then
            if kingName ~= "" then
                local kingSprite = CCLoadSprite:createSprite("icon_216000.png")
                -- 国战服换一个王冠图
                if serverType == ServerType.SERVER_NATIONALWAR
                    or serverType == ServerType.SERVER_SEA_WAR
                    or serverType == ServerType.SERVER_SEA_WAR_KING then
                    CCLoadSprite:loadDynamicResourceByName("NationalWar_1_face")
                    kingSprite = CCLoadSprite:createSprite("icon_wangguan.png")
                end
                CCCommonUtilsForLua:call('setSpriteMaxSize', kingSprite, 50, true)
                self.ui.m_iconContainer:addChild(kingSprite)
            end
            if not self.oriOccupyTitlePosX then
                self.oriOccupyTitlePosX = self.ui.m_occupyTitle:getPositionX()
            end
            local posX = kingName ~= "" and self.oriOccupyTitlePosX or self.ui.m_occupyName:getPositionX()
            self.ui.m_occupyTitle:setPositionX(posX)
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
        if kingName == "" then
            self.ui.m_occupyTitle:setString("")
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
end

function ThroneInfoView:refreshTableView(tabNum,isBack)
    if self.m_currentTab ~= tabNum then return end
    if tabNum == 3 then
        self.showData = self.m_kingRecords
    else
        self.showData = self.m_historyRecords
    end
    self.ui.m_noRecordText:setVisible(self.m_currentNum == 0 and (self.m_currentTab == 2))
    if not isBack then
        self.m_tableView:reloadData()
        return
    end
    local miny = self.m_tableView:minContainerOffset().y
    local pos = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    local mincurry = self.m_tableView:minContainerOffset().y
	pos.y = pos.y + mincurry - miny
	self.m_tableView:setContentOffset(pos)
end

function ThroneInfoView:updateTime()
    if table.isNilOrEmpty(self.m_infoData) then return end
    local now = WorldController:call("getTime")
    local dTime = math.ceil((self.nextRefreshTime - now) / 1000)
    local timeDesc = ""
    if dTime >= 0 then
        local timeStr = CCCommonUtilsForLua:call("timeLeftToCountDown", dTime)
        if self.sType == WorldActivityState.OpenNoKing then
            timeDesc = getLang("110074")..timeStr
        elseif self.sType == WorldActivityState.PeaceTime then
            timeDesc = getLang("110072")..timeStr
        elseif self.sType == WorldActivityState.WarTime then
            timeDesc = getLang("110071")..timeStr
        elseif self.sType == WorldActivityState.WarWating then
            timeDesc = getLang("170060")
        end
    end
    self.ui.m_timeDesc:setString(timeDesc)
    self.ui.m_timeNode:setVisible(not string.isNilOrEmpty(timeDesc))

    local now2 = GlobalData:call("getTimeStamp")
	if self.m_expireTime > now2 then
        local left = math.floor(m_expireTime - now2)
		self.ui.m_superDenfenseText:setString(_lang_1("6100045", CC_SECTOA2(left)))
    else
        self.ui.m_superDenfenseText:setString("")
	end
end

function ThroneInfoView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function ThroneInfoView:onTouchMoved(x, y)
end

function ThroneInfoView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function ThroneInfoView:onEnter()
    registerScriptObserver(self, self.dataBack, 'MSG_KINGDOM_INFO_DATA')

    self.ctrl:reqKindomInfo(self.m_cityIndex)
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function ThroneInfoView:onExit()
    GlobalData:call("shared"):setProperty("isBind", false)
    unregisterScriptObserver(self, "MSG_KINGDOM_INFO_DATA")

    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

return ThroneInfoView