-- 官职/管理王国
local ManagerKingdomNode = class("ManagerKingdomNode", cc.Node)

local KINGDOM_NAME_CHANGE = "kingdom_name_change"
local KINGDOM_BANNER_CHANGE = "kingdom_banner_change"
local KINGDOM_PALACE_CHANGE = "kingdom_palace_change"
local KINGDOM_PRIMIER_ID = "216002"

function ManagerKingdomNode:ctor(params)
	Drequire("game.kingrights.ManagerKingdomNode_ui"):create(self, 0)
end

function ManagerKingdomNode:create(params)
    local node = ManagerKingdomNode.new(params)
	if node:initNode(params) then return node end
end

function ManagerKingdomNode:initNode(params)
    CCLoadSprite:call("doResourceByCommonIndex", 102, true)
    CCLoadSprite:call("doResourceByCommonIndex", 307, true)
    CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon_middle")
    if SceneController:call("getCurrentSceneId") ~= SCENE_ID_WORLD then
        CCLoadSprite:call("doResourceByCommonIndex", 2, true)
    end
    self.ctrl = require("game.kingrights.KingRightsController").getInstance()
    self.m_beKing = GlobalData:call("getPlayerInfo"):getProperty("officer") == KINGDOM_KING_ID
    local selfServer = GlobalData:call("getPlayerInfo"):call("isInSelfServer")
    self.isPad = CCCommonUtilsForLua:call('isIosAndroidPad') 
    self.viewType = (selfServer and self.m_beKing) and 1 or 2 -- 1:管理王国 2:官职

    self.params = params
    self.m_serverId = params and params.serverId or -1
    self.m_offices = nil
    self.m_kingData = {}
    self.m_palace = "301"
    self.m_chenckName = ""
    self.m_chBanner = true
    self.m_chTime = -1
    self.m_resIndex = -1

    self:initBgNode()
    self.m_showData = {}
    self:initTableView()

    self:refreshNameBtn(true)
    if self.viewType == 1 then
        self.ui.m_nodeKingdom:setVisible(false)
        self.ui.m_countryFlagNode:setVisible(CCCommonUtilsForLua:call("isShowFlagForChinese"))
        self.ui.m_bannerAni:setVisible(not self.m_chBanner)
        self.ui.m_giftNode:setVisible(true)
    else
        local selfServer = GlobalData:call("getPlayerInfo"):call("isInSelfServer")
        if not selfServer then
            self.ui.m_giftNode:setVisible(false)
        end
        local showNodeKingdom = CCCommonUtilsForLua:isFunOpenByKey("king_on") and WorldController:call("getInstance"):call("isOpenKingRihgts")
        showNodeKingdom = showNodeKingdom and not (self.params and self.params.hideNodeKingdom)
        self.ui.m_nodeKingdom:setVisible(showNodeKingdom)
        self.ui.m_countryFlagNode:setVisible(false)
    end
    
    self:refreshNode()

    return true
end

function ManagerKingdomNode:initBgNode()
    local newBgHeight = self.ui.m_buildBG:getContentSize().height
    local BGcount = (newBgHeight - 80) / 100 + 2
    for i = 1,BGcount do
        local pic = CCLoadSprite:call('createSprite', 'technology_09.png')
        pic:setAnchorPoint(ccp(0, 0))
        self.ui.m_NodeBG:addChild(pic)
        pic:setPositionY(-i * 100)
        if self.isPad then
            pic:setScaleX(2.4)
        end
    end
end

function ManagerKingdomNode:initTableView()
    if self.params and self.params.noBottom == true then
        local size = self.ui.m_infoList2:getContentSize()
        self.ui.m_listNode:setContentSize(size)
    end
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

function ManagerKingdomNode:cellSizeForTable(tab, idx)
    local cellData = self.m_showData[idx+1]
    local height = self:getCellHeight(cellData)
    return 640,height
end 

function ManagerKingdomNode:tableCellAtIndex(tab, idx)
	if idx >= #self.m_showData then return end
    local luaIndex  = idx +1 
	local itemData =  self.m_showData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire("game.kingrights.ManagerKingdomCell"):create({showArea = self.ui.m_listNode})
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function ManagerKingdomNode:numberOfCellsInTableView()
    return #self.m_showData
end

function ManagerKingdomNode:getCellHeight(cellData)
    local cellType = cellData.cellType
    if cellType == 0 then
        return 60
    elseif cellType == 1 then
        return 245
    elseif cellType == 2 then
        return 210
    elseif cellType == 3 then
        return 330
    end
    return 245
end

function ManagerKingdomNode:getDealShowData(_list, maxPerRow)
    local temp = {}
    local currentGroup = {}
    for i, v in ipairs(_list) do
        table.insert(currentGroup, v)
        if #currentGroup == maxPerRow or i == #_list then
            table.insert(temp, {list = currentGroup})
            currentGroup = {}
        end
    end
    return temp
end

function ManagerKingdomNode:getShowData()
    local officeConfig, list = self.ctrl:getOfficeConfigAndList()
    self.officeData = self.officeData or clone(list)
    local temp = {}
    local oList = {}
    local sList = {}
    for index, value in ipairs(self.officeData) do
        if index > 1 and index < 10 then
            table.insert(oList, value)
        end
        if index >= 10 then
            table.insert(sList, value)
        end
    end
    local isManager = self.viewType == 1
    local serverId = self.viewType == 1 and self.m_serverId or -1
    if #oList > 0 then
        table.insert(temp, {cellType = 0, subTitle = _lang_1("110026")})
        local oTempList = self:getDealShowData(oList,4)
        for i, v in ipairs(oTempList) do
            if self.viewType == 2 then
                if GlobalData:call("getPlayerInfo"):getProperty("officer") == KINGDOM_PRIMIER_ID and CCCommonUtilsForLua:isFunOpenByKey("king_right_share") then
                    isManager = (i == 1 or i == 2) and false or true -- 首相不能认命女王、首相
                end
            end
            table.insert(temp, {cellType = 1, list = v.list, manager = isManager, serverId = serverId})
        end
    end
    if #sList > 0 then
        table.insert(temp, {cellType = 0, subTitle = _lang_1("110027")})
        local sTempList = self:getDealShowData(sList,4)
        for _, v in ipairs(sTempList) do
            table.insert(temp, {cellType = 2, list = v.list, manager = isManager, serverId = serverId})
        end
    end
    if self.viewType == 1 then
        table.insert(temp, {cellType = 0, subTitle = _lang_1("110034")})
        table.insert(temp, {cellType = 3, chTime = self.m_chTime, resIndex = self.m_resIndex})
    end

    self.m_showData = temp
end

function ManagerKingdomNode:getKing()
    local officeConfig, list = self.ctrl:getOfficeConfigAndList()
    self.officeData = self.officeData or clone(list)
    local info = {}
    for index, value in ipairs(self.officeData) do
        if value.id == KINGDOM_KING_ID then
            info = value
            break
        end
    end
    return info
end

function ManagerKingdomNode:refreshNameBtn(isInit)
    local showNameNode = self.viewType == 1 and not (self.m_params and self.m_params.hideNameBtn)
    self.ui.m_nameBtn:setVisible(showNameNode)
    if isInit and showNameNode then
        self.ui.m_nameBtn:setEnabled(false)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_nameSpr, false)
    end
end

function ManagerKingdomNode:refreshNode()
    self:getShowData()
    self.m_tableView:reloadData()
end

function ManagerKingdomNode:refreshKingdomName(dict)
    self.ui.m_nameBtn:setEnabled(false)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_nameSpr, false)
    local kingdomName = self:getKing().kingdomName or ""
    local tbl = dictToLuaTable(dict)
    if tbl then
        kingdomName = tbl.name or ""
    end
    self.ui.m_kingTxt:setString(_lang_1("110023",kingdomName))
end

function ManagerKingdomNode:refreshKingdomBanner(ref)
    if not ref then return end
    self.m_banner = ref:getCString()
    self:refreshBanner()
    self.m_chBanner = true
    self.ui.m_bannerAni:setVisible(not self.m_chBanner)
end

function ManagerKingdomNode:refreshKingdomPalace(ref)
    if not ref then return end
    self.m_palace = ref:getCString()
    self.m_chThronePicFlag = true
    self.ui.m_palaceAni:setVisible(not self.m_chThronePicFlag)
end

function ManagerKingdomNode:refreshBanner()
    self.ui.m_flagNode:removeAllChildren()
    local bPath = CCCommonUtilsForLua:call("getCountryIconByName", self.m_banner or "")
    if not string.isNilOrEmpty(bPath) then
        local banner = CCLoadSprite:call("createSprite", bPath)
        CCCommonUtilsForLua:call("setSpriteMaxSize", banner, 60, true)
        self.ui.m_flagNode:addChild(banner)
    end
end

function ManagerKingdomNode:onChangeNameClick(pSender, event)
    local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType >= ServerType.SERVER_BATTLE_FIELD then
		YesNoDialog:show(getLang("138064")) 
		return
	end
	if CCCommonUtilsForLua:call("isKuaFuWangZhan") then
		YesNoDialog:show(getLang("170048"))
		return
	end
    if CCCommonUtilsForLua:isFunOpenByKey("MGPB_state_mail_628") then -- 敏感时期屏蔽，国家名称修改
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9711104"))
        return
    end

    local info = self:getKing()
    if info then
        local infoDict = luaTableToDict(info)
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("KingdomNameChangeView"), "name")
        dict:setObject(infoDict, "info")
        dict:setObject(CCString:create(tostring(self.m_serverId)), "serverId")
        LuaController:call("openPopViewInLua", dict)
    end
end

function ManagerKingdomNode:reqKingdomExecCmd(dict)
    GameController:call("getInstance"):call("showWaitInterface")
    local tmp = dictToLuaTable(dict)
    local params = {{"type",CCInteger:create(4)},{"resType",CCInteger:create(tmp.resIndex)}}
    if self.m_serverId ~= -1 then
        table.insert(params, {'serverId', CCInteger:create(self.m_serverId)})
    end
    utils.requestServer('kingdom.king.exec', params, nil, function ( tbl,dict )
        CCSafeNotificationCenter:postNotification("MSG_KINGDOM_EXEC_SUCCESS", dict)
    end)
end

function ManagerKingdomNode:modifyOutputResSuccess(dict)
    local tbl = dictToLuaTable(dict)
    --todomark
end

function ManagerKingdomNode:onClickKingNode()
    if not self.m_offices then
        return
    end
    local info = self:getKing()
    if not info then return end
    local infoDict = luaTableToDict(info)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("KingdomRemoveAppointView"), "name")
    dict:setObject(infoDict, "info")
    dict:setObject(CCInteger:create(0), "manager")
    dict:setObject(CCString:create(tostring(self.m_serverId)), "serverId")
    LuaController:call("openPopViewInLua", dict)
end

function ManagerKingdomNode:onClickFlagArea()
    if self.m_chBanner then
        return
    end
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("CountryChooseFlagView"), "name")
    dict:setObject(CCInteger:create(0), "flag")
    dict:setObject(CCString:create(tostring(self.m_serverId)), "serverId")
    LuaController:call("openPopViewInLua", dict)
end

function ManagerKingdomNode:onClickPalaceArea()
    if self.m_chThronePicFlag then return end
end

function ManagerKingdomNode:onClickGiftArea()
    if CCCommonUtilsForLua:isFunOpenByKey("closeKingGiftViewLua") then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("KingsGiftView"), "name")
        dict:setObject(CCString:create(tostring(self.m_serverId)), "serverId")
        LuaController:call("openPopViewInLua", dict)
    else
        onFireEvent("openKingGiftView", {m_serverId = self.m_serverId})
    end
end

function ManagerKingdomNode:onClickKingdomArea()
    CCCommonUtilsForLua.jumpToTarget(7, "79")
end

function ManagerKingdomNode:reqKingdomOfficersCmd()
    local params = nil
    if self.m_serverId ~= -1 then
        params = {{'serverId', CCInteger:create(self.m_serverId)}}
    else
        if self.viewType == 2 then
            local cserverId = PlayerInfoController:getCurrentServerId()
            params = {{'serverId', CCInteger:create(cserverId)}}
        end
    end
    utils.requestServer('kingdom.officers', params, nil, function ( tbl,dict )
        CCSafeNotificationCenter:postNotification("MSG_KINGDOM_OFFICERS_BACK", dict)
    end)
end

function ManagerKingdomNode:getOfficersData(dict)
    local tbl = dictToLuaTable(dict)
    self.m_offices = tbl
    if self.viewType == 1 then
        self.m_banner = tbl.banner
        self:refreshBanner()
        if tbl.resIndex then
            self.m_resIndex = tonumber(tbl.resIndex)
        end
        if tbl.thronePic then
            self.m_palace = tbl.thronePic
        end
    end

    local kingdomName = tbl.kingdomName
    if kingdomName == "" then
        local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
        local cserverId = PlayerInfoController:getCurrentServerId()
        local sId = self.viewType == 1 and selfServerId or cserverId    
        kingdomName = "#" .. CC_ITOA(sId)
    end
    local kingAllianceName = tbl.alliancename

    local officeConfig, list = self.ctrl:getOfficeConfigAndList()
    self.officeData = self.officeData or list
    local officers = tbl.officers or {}
    for i = 1, #officers do
        local officerInfo = officers[i]
        for j = 1, #self.officeData do
            local info = self.officeData[j]
            if officerInfo.positionId == info.id then
                info.playerName = officerInfo.name
                info.uid = officerInfo.uid
                info.playerIcon = officerInfo.pic
                info.abbr = officerInfo.abbr
                info.picVer = officerInfo.picVer
                info.chNameFlag = officerInfo.chNameFlag
                info.m_chBanner = officerInfo.chBannerFlag
                info.time = officerInfo.time
                if officerInfo.appointTime then
                    local appointTime = GlobalDataCtr.changeTime(atoi(officerInfo.appointTime))
                    info.appointTime = appointTime
                end
                info.alliancename = officerInfo.alliancename

                if info.id == "216000" then
                    self.m_chBanner = info.m_chBanner == "1"
                    self.ui.m_bannerAni:setVisible(not self.m_chBanner)
                    self.m_chThronePicFlag = officerInfo.m_chThronePicFlag == "1"
                    self.ui.m_palaceAni:setVisible(not self.m_chThronePicFlag)
                    if info.chNameFlag == "0" then
                        self.ui.m_nameBtn:setEnabled(true)
                    end

                    local temp = ""
                    if info.uid == "" then
                        temp = _lang("110025")
                    else
                        temp = info.playerName
                        if (string.len(temp) > 19) then
                            temp = CCCommonUtilsForLua:call("subStrByUtf8", temp, 0, 19)
                            temp = temp .. "..."
                        end
                    end
                    self.ui.m_playerTxt:setString(temp)
                    self.ui.m_allianceTxt:setString(info.alliancename or "")
                    info.kingdomName = kingdomName
                    self.ui.m_kingTxt:setString(kingdomName)
                    self.m_kingIcon = info.playerIcon
                    self.m_chTime = tonumber(info.time)

                    local headNode = self.ui.m_iconNode
                    headNode:removeAllChildren()
                    if not self.m_kingIcon or self.m_kingIcon == "0" then
                        self.m_kingIcon = "g044"
                    end
                    local pic = CCLoadSprite:call("createSprite", self.m_kingIcon.."_middle.png", CCLoadSpriteType_HEAD_ICON_MIDDLE)
                    headNode:addChild(pic)
                end
            end
        end
    end

    self:refreshNode()
end

function ManagerKingdomNode:onEnter()
    registerScriptObserver(self, self.refreshKingdomName, KINGDOM_NAME_CHANGE)
    registerScriptObserver(self, self.refreshKingdomBanner, KINGDOM_BANNER_CHANGE)
    registerScriptObserver(self, self.refreshKingdomPalace, KINGDOM_PALACE_CHANGE)
    registerScriptObserver(self, self.modifyOutputResSuccess, "MSG_KINGDOM_EXEC_SUCCESS")
    registerScriptObserver(self, self.reqKingdomExecCmd, "MSG_KINGDOM_REQEXEC")
    registerScriptObserver(self, self.getOfficersData, "MSG_KINGDOM_OFFICERS_BACK")
    
    self:reqKingdomOfficersCmd()
end

function ManagerKingdomNode:onExit()
    unregisterScriptObserver(self,  KINGDOM_NAME_CHANGE)
    unregisterScriptObserver(self,  KINGDOM_BANNER_CHANGE)
    unregisterScriptObserver(self,  KINGDOM_PALACE_CHANGE)
    unregisterScriptObserver(self,  "MSG_KINGDOM_EXEC_SUCCESS")
    unregisterScriptObserver(self,  "MSG_KINGDOM_REQEXEC")
    unregisterScriptObserver(self,  "MSG_KINGDOM_OFFICERS_BACK")
end

return ManagerKingdomNode