
local FactionKingdomWaringView = class('FactionKingdomWaringView', cc.Layer)

function FactionKingdomWaringView:create(dataInfo, viewSize)
    local view = FactionKingdomWaringView.new(viewSize)
	
    if view:initView(dataInfo) then
        return view
    end
end

function FactionKingdomWaringView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingdomWaringView.ccbi",0,viewSize,true,{
		"onClickBtn1", "onClickBtn2", "onClickBtn3", "onClickMore",}
	)
end

function FactionKingdomWaringView:initView(dataInfo)
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.m_data = dataInfo
    self.ui.m_tabBtnLbl1:setString(getLang("672001"))
    self.ui.m_tabBtnLbl2:setString(getLang("672002"))
    self.ui.m_tabBtnLbl3:setString(getLang("672003"))
    self.ui.m_titleLbl:setString(getLang("672004"))

    -- 计算高度用
    self.msgEventCell = Drequire("game.NewWorld.kingdomInfo.FactionKingdomWaringEventCell"):create(1)
    self:addChild(self.msgEventCell)
    self.msgEventCell:setVisible(false)

    self.ui.m_moreBtnLbl:setString(getLang("102105"))

    self.msgListSize = self.ui.m_msgListNode:getContentSize()
    self.msgNodePosY = self.ui.m_msgNode:getPositionY()
    self.msgListNodePosY = self.ui.m_msgListNode:getPositionY()
    self.msgBgStartSize = self.ui.m_msgListBg:getContentSize()
    self.msgSmallType = true

    self:initTableViewByOwner()
    self:initData()
    self:setBtnInfo(1)
    self:showMsgList()
    return true
end

function FactionKingdomWaringView:initData()
    local serverIdTbl = {}
    self.tabListNode = {}
    self.tabListData = {}
    local data = self.m_data.fightObj
    self.tabListData[3] = data.defenceArr
    self.tabListData[2] = data.fightArr
    -- 因为只可以去宣战国，所以近期列表只能是自己的宣战对象中查询。
    for i, info in pairs(data.fightArr) do
        serverIdTbl[info.serverId] = info
    end
    for i, info in pairs(data.defenceArr) do
        serverIdTbl[info.serverId] = info
    end
    local selfServer = nil
    local crossFightSrcServerId = PlayerInfoController:getCrossFightSrcServerId()
    if crossFightSrcServerId > 0 then
        selfServer = tostring(crossFightSrcServerId)
    else
        selfServer = tostring(PlayerInfoController:getSelfServerId())
    end
    
    if serverIdTbl[selfServer] == nil then
        local kingdom = self.m_data.kingdomInfo
        serverIdTbl[selfServer] = kingdom
    end
    local tbl = {}
    if data.enterServer and data.enterServer ~= "" then
        local temp = string.split(data.enterServer, ";")
        local index = 1
        for i, id in pairs(temp) do
            if serverIdTbl[id] then
                tbl[index] = serverIdTbl[id]
                index = index + 1
                if index > 12 then
                    break
                end
            end
        end
    end

    self.tabListData[1] = tbl
end

function FactionKingdomWaringView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_msgListNode", 
    "game.NewWorld.kingdomInfo.FactionKingdomWaringEventCell", 1, 5, "FactionKingdomWaringEventCell")
    self.ui.m_msgListNode:setSwallowsTouches(true)
end

function FactionKingdomWaringView:setBtnInfo(touchIndex)
    if self.msgSmallType == false then
        return
    end
    if self.m_curSelect == touchIndex then
        return
    end
    
    for i = 1, 3 do
        local beSign = i == touchIndex
        self.ui["m_tabBtn"..i]:setEnabled(not beSign)
        self.ui["m_tabBtnSign"..i]:setVisible(beSign)
        self.ui["m_tabBtnLbl"..i]:setColor(beSign and cc.c3b(255, 228, 138) or cc.c3b(255, 255, 255))
    end
    self.m_curSelect = touchIndex

    self:showTabList()
end

function FactionKingdomWaringView:showTabList()
    for i = 1, 3 do
        if self.tabListNode[i] then
            self.tabListNode[i]:setVisible(false)
        end
    end
    local curNode = self.tabListNode[self.m_curSelect]
    if curNode == nil then
        local viewSize = self.ui.m_kingListNode:getContentSize()
        local scrollView = CCScrollView:create(viewSize)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.ui.m_kingListNode:addChild(scrollView)
        local serverList = self.tabListData[self.m_curSelect]
        local function _touchFunc(cellInfo)
            self:cellTouchFunc(cellInfo, self.m_curSelect)
        end

        local param = {
            touchFunc = _touchFunc,
            hideCellBg = true,
            desTxt = self.m_curSelect == 3 and #serverList == 0 and getLang('52248096') or nil,
        }
        if not table.isNilOrEmpty(serverList) then
            serverList[1].showPaticle = self.m_curSelect == 1
        end
        local fightCell = Drequire("game.NewWorld.kingdomInfo.FactionKingdomKingTitleWithCell"):create(serverList, param)
        local fightCellSize = fightCell:getContentSize()
        scrollView:setContentSize(fightCellSize)
        scrollView:addChild(fightCell)
        scrollView:setContentOffset(cc.p(0, viewSize.height - fightCellSize.height))
        if self.m_curSelect == 1 or viewSize.height > fightCellSize.height then
            scrollView:setTouchEnabled(false)
        else
            scrollView:setTouchEnabled(true)
        end
        self.tabListNode[self.m_curSelect] = scrollView
        curNode = scrollView
    end
    curNode:setVisible(true)
end

function FactionKingdomWaringView:showMsgList()
    self.m_msgList = self.m_ctrl:getMsgList(self.m_data.newsArr)
    self.ui:setTableViewDataSource("m_msgListNode", self.m_msgList)
end

function FactionKingdomWaringView:cellSizeForTable(tab, idx)
    local info = self.m_msgList[idx + 1]
    local height = self.msgEventCell:getCellHeight(info)
    return 640, height
end

function FactionKingdomWaringView:onEnter( ... )
    gNotifierCenter:listen("FactionKingdomGotoEnemyCountry", self.onGotoEnemyCountry, self)
end

function FactionKingdomWaringView:onExit( ... )
    gNotifierCenter:ignore("FactionKingdomGotoEnemyCountry", self.onGotoEnemyCountry, self)
end

function FactionKingdomWaringView:onCleanup()
end


function FactionKingdomWaringView:cellTouchFunc(cellInfo, type)
    local param = {
        info = cellInfo,
    }
    param.okBtnName = getLang("671971")
    param.messagePosted = "FactionKingdomGotoEnemyCountry"
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomPublicityAnnounceView"):create(param)
    PopupViewController:addPopupView(view)
end

function FactionKingdomWaringView:onClickBtn1()
    self:setBtnInfo(1)
end

function FactionKingdomWaringView:onClickBtn2()
    self:setBtnInfo(2)
end

function FactionKingdomWaringView:onClickBtn3()
    self:setBtnInfo(3)
end

function FactionKingdomWaringView:onGotoEnemyCountry(info)
    if self.msgSmallType == false then
        return
    end
    local serverId = atoi(info.serverId)
    GlobalData:call("shared"):getProperty("playerInfo"):setProperty("currentServerId", serverId)

    local point = cc.p(600, 600)
    local pointIndex = WorldController:call("getIndexByPoint", point)
    local data = self.m_ctrl:getClashData()
    if not table.isNilOrEmpty(data) then
        local idx = math.random(1, #data)
        pointIndex = data[idx].pointId
        point = WorldController:call("getPointByIndex", pointIndex)
    end
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        WorldMapView:call("gotoTilePoint", point, true, serverId)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, pointIndex)
    end
    PopupViewController:call("forceClearAll", true)
end

function FactionKingdomWaringView:onClickMore()
    if self.msgSmallType then
        self.ui.m_kingSelectNode:setVisible(false)
        self.ui.m_infoNode:setVisible(false)
        self.msgSmallType = false
        local viewSize = self:getContentSize()
        local offset = viewSize.height - self.msgBgStartSize.height
        self.ui.m_msgNode:setPositionY(viewSize.height)
        self.ui.m_msgListBg:setContentSize(viewSize)
        local newViewSize = CCSize(self.msgListSize.width, self.msgListSize.height + offset)
        self.ui.m_msgListNode:setViewSize(newViewSize)
        self.ui.m_msgListNode:setPositionY(self.msgListNodePosY - offset)
        local contentSize = self.ui.m_msgListNode:getContentSize()
        self.ui.m_msgListNode:setContentOffset(cc.p(0, newViewSize.height - contentSize.height))
        self.ui.m_moreBtnLbl:setString(getLang("103667"))
    else
        self.ui.m_kingSelectNode:setVisible(true)
        self.ui.m_infoNode:setVisible(true)
        self.msgSmallType = true
        self.ui.m_msgNode:setPositionY(self.msgNodePosY)
        self.ui.m_msgListBg:setContentSize(self.msgBgStartSize)
        self.ui.m_msgListNode:setViewSize(self.msgListSize)
        self.ui.m_msgListNode:setPositionY(self.msgListNodePosY)
        local contentSize = self.ui.m_msgListNode:getContentSize()
        self.ui.m_msgListNode:setContentOffset(cc.p(0, self.msgListSize.height - contentSize.height))
        self.ui.m_moreBtnLbl:setString(getLang("102105"))
    end
end

return FactionKingdomWaringView