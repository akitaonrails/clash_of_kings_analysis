-- 纷争战场 结算页面
local FactionCtrIns = require("game.NewWorld.FactionController").getInstance()
local FactionKingdomAwardView = class('FactionKingdomAwardView', cc.Layer)

function FactionKingdomAwardView:create(dataInfo, viewSize)
    local view = FactionKingdomAwardView.new(viewSize)
    if view:initView(dataInfo) then
        return view
    end
end

function FactionKingdomAwardView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingdomAwardView.ccbi", 0, viewSize,true,{
		"onClickBtn1", "onClickBtn2", "onClickMore",}
	)
end

function FactionKingdomAwardView:initView(dataInfo)
    self.m_data = dataInfo
    self.ui.m_tabBtnLbl1:setString(getLang("672002"))
    self.ui.m_tabBtnLbl2:setString(getLang("672003"))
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

function FactionKingdomAwardView:initData()
    local serverIdTbl = {}
    self.tabListNode = {}
    self.tabListData = {}
    local data = self.m_data.fightObj or {}
    self.tabListData[2] = data.defenceArr
    self.tabListData[1] = data.fightArr
end

function FactionKingdomAwardView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_msgListNode", 
    "game.NewWorld.kingdomInfo.FactionKingdomWaringEventCell", 1, 5, "FactionKingdomWaringEventCell")
    self.ui.m_msgListNode:setSwallowsTouches(true)
end

function FactionKingdomAwardView:setBtnInfo(touchIndex)
    if self.msgSmallType == false then
        return
    end
    if self.m_curSelect == touchIndex then
        return
    end
    for i = 1, 2 do
        local beSign = i == touchIndex
        self.ui["m_tabBtn"..i]:setEnabled(not beSign)
        self.ui["m_tabBtnSign"..i]:setVisible(beSign)
        self.ui["m_tabBtnLbl"..i]:setColor(beSign and cc.c3b(255, 228, 138) or cc.c3b(255, 255, 255))
    end
    self.m_curSelect = touchIndex
    self:showTabList()
end

function FactionKingdomAwardView:showTabList()
    for i = 1, 2 do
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
        local serverList = self.tabListData[self.m_curSelect] or {}
        local function _touchFunc(cellInfo)
            self:cellTouchFunc(cellInfo, self.m_curSelect)
        end

        local param = {
            touchFunc = _touchFunc,
            hideCellBg = true,
            desTxt = self.m_curSelect == 3 and #serverList == 0 and getLang('52248096') or nil,
        }
        if not table.isNilOrEmpty(serverList) then
            serverList[1].showPaticle = true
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

function FactionKingdomAwardView:showMsgList()
    self.m_msgList = FactionCtrIns:getMsgList(self.m_data.newsArr)
    local infoData = FactionCtrIns:getFactionKingdomInfoData()
    if infoData.waiting == "1" then
        table.insert(self.m_msgList, 1, {
            msgDes = getLang("52248033"),
            msgContent = getLang("620043"),
            msgSettle = true
        })
    end
    self.ui:setTableViewDataSource("m_msgListNode", self.m_msgList)
end

function FactionKingdomAwardView:cellSizeForTable(tab, idx)
    local info = self.m_msgList[idx + 1]
    local height = self.msgEventCell:getCellHeight(info)
    return 640, height
end

function FactionKingdomAwardView:onEnter( ... )
end

function FactionKingdomAwardView:onExit( ... )
end

function FactionKingdomAwardView:onCleanup()
end


function FactionKingdomAwardView:cellTouchFunc(cellInfo, type)
    local param = {
        info = cellInfo,
        okBtnName = getLang("confirm")
    }
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomPublicityAnnounceView"):create(param)
    PopupViewController:addPopupView(view)
end

function FactionKingdomAwardView:onClickBtn1()
    self:setBtnInfo(1)
end

function FactionKingdomAwardView:onClickBtn2()
    self:setBtnInfo(2)
end

function FactionKingdomAwardView:onClickMore()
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

return FactionKingdomAwardView