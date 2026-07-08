-- @Description: 纷争战场 封赏选择
local FactionGiveRewardSelect = class("FactionGiveRewardSelect", PopupBaseView)

local NUM_CELLS = 3
local CELL_WIDTH = 200
local CELL_HEIGHT = 300
local LABEL_HEIGHT = 30
function FactionGiveRewardSelect:ctor(param)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionGiveRewardSelect.ccbi",0,nil,true,{
        'onSearchClick','onClickRwd'
    })
	self:initView(param)
end

function FactionGiveRewardSelect:initView(param)
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    gNotifierCenter:listen(self.m_ctrl.m_refreshPresentDetailKey, self.refreshView, self)
    self.ui.m_desTxt:setVisible(false)
    self:initStaticTxt()
    self.m_index = param.idx
    self.groupId = param.groupId
    self.m_rwdData = self.m_ctrl:getRwardDataByIdx(param.idx,param.groupId)

    if self.m_ctrl:isFactionKingInAwardState(param.groupId) then
        self:initTableView()
    else
        self.ui.m_bottomNode:setVisible(false)
        local c_s = self.ui.m_centerNode:getContentSize()
        local curSize = cc.size(c_s.width, c_s.height + 530)
        self.ui.m_centerNode:setContentSize(curSize)
        self.ui.m_scrollBg:setContentSize(curSize)
        self.ui.m_headNode2:setPositionY( self.ui.m_centerNode:getPositionY() - 45 )
    end

    self.m_scorllSize = cc.size(340, self.ui.m_centerNode:getContentSize().height - 150)
    self:initInputBox()
    self:initHead()
    -- self:refreshView()
    if self.m_rwdData then
        self.m_ctrl:reqPresentDetail(self.m_rwdData.presentId,param.groupId)
    end
end

function FactionGiveRewardSelect:initHead()
    local itemId = self.m_ctrl:getBoxGoodsId(self.m_index,self.groupId)
    local itemData = {
        type = 0,
        itemId = itemId
    }
    self.m_rewardBoxId = itemId
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, 90, self.ui.m_headTxt1)  
end

function FactionGiveRewardSelect:createScrollView(viewSize)
    self.ui.m_scrollBase:removeAllChildren()
	local scrollView = CCScrollView:create(viewSize)
    scrollView:setDirection(kCCScrollViewDirectionVertical)
    scrollView:setDelegate()
    scrollView:setPosition(- viewSize.width / 2, - viewSize.height)
    self.ui.m_scrollBase:addChild(scrollView)
    self.m_scrollView = scrollView
end

function FactionGiveRewardSelect:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_titleTxt, getLang('52248113')},
        {self.ui.m_titleLbl, getLang('52248114')},
        {self.ui.m_desTxt, getLang('52248115')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
        {self.ui.m_searchBtn, getLang('52248116')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end

-- 初始化输入框
function FactionGiveRewardSelect:initInputBox()
    self.ui.m_inputBase:removeAllChildren()
    local _inputSize = self.ui.m_inputBase:getContentSize()
	local _inputPic = CCLoadSprite:call("createScale9Sprite", "clash_overview_bg_di.png")
    _inputPic:setContentSize(_inputSize)
    _inputPic:setInsetBottom(1)
    _inputPic:setInsetTop(1)
    _inputPic:setInsetRight(1)
    _inputPic:setInsetLeft(1)
    _inputPic:setVisible(false)
    _inputPic:setAnchorPoint(cc.p(0,0.5))

    local inputBox = CCEditBox:create(_inputSize,_inputPic)
    inputBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    inputBox:setMaxLength(30)
    inputBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    inputBox:setPosition(ccp(0, _inputSize.height/2))
    inputBox:setFontSize(18)
    inputBox:setFontColor(cc.c3b(236, 220, 170))
    inputBox:setAnchorPoint(cc.p(0,0.5))
    -- inputBox:setText(getLang('9442071'))
	self.ui.m_inputBase:addChild(inputBox)
    self.m_inputBox = inputBox
end

function FactionGiveRewardSelect:refreshView()
    self.m_presentDetail = self.m_ctrl:getPresentDetail(self.groupId)
    if self.m_ctrl:isFactionKingInAwardState(self.groupId) then
        local cellData = self.m_presentDetail.recommendArray
        self.m_cellData = table.shuffle(cellData)
        self.m_infoList:reloadData()
    end

    local rewardPlayerArray = self.m_presentDetail.rewardPlayerArray
    if not table.isNilOrEmpty(rewardPlayerArray) then
        self.ui.m_desTxt:setVisible(false)
        self:createScrollView(self.m_scorllSize)
        local txtCount = #rewardPlayerArray
        local viewSize = self.m_scrollView:getViewSize()
        self.m_scrollView:setContentSize(cc.size(viewSize.width, LABEL_HEIGHT * txtCount))
        local contentSize = self.m_scrollView:getContentSize()
        local goodsName = utils.getItemNameByItemId( self.m_rewardBoxId )
        for idx = 1,txtCount do
            local oneData = rewardPlayerArray[idx]
            local tempTxt = string.join('', '#', oneData.serverId,'     ', oneData.name)
            local label = cc.Label:createWithSystemFont(tempTxt, "Helvetica", 18, cc.size(500,0))   
            label:setAnchorPoint(ccp(0,0.5))
            label:setPosition(ccp(0, contentSize.height - LABEL_HEIGHT * idx))
            label:setColor(cc.c3b(242, 187, 129))
            label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
            self.m_scrollView:addChild(label)
        end
        self.m_scrollView:setContentOffset(cc.p(0, viewSize.height-contentSize.height))
    else
        self.ui.m_desTxt:setVisible(true)
    end

    if self.m_rwdData then
        local str = string.join('', getLang('110127'), self.m_rwdData.curNum, '/', self.m_rwdData.maxNum)
        self.ui.m_headTxt2:setString(str)
    end
end

function FactionGiveRewardSelect:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

function FactionGiveRewardSelect:onEnter()
    UIComponent:call("showPopupView", 1)
end

function FactionGiveRewardSelect:onExit()

end

function FactionGiveRewardSelect:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_infoList = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_infoList:setDelegate(delegate)
    self.m_infoList:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_infoList:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_infoList)
end

function FactionGiveRewardSelect:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_cellData) then
        return
    end
    local luaIdx = idx + 1
    if luaIdx > #self.m_cellData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.NewWorld.overview.FactionGiveRewardSelectCell"):create() 
    end
    local param = {
        rwdData = self.m_rwdData,
        boxItemid = self.m_rewardBoxId,
        groupId = self.groupId
    }
    cell:refreshCell(self.m_cellData[luaIdx], idx, param)
    return cell
end

function FactionGiveRewardSelect:numberOfCellsInTableView()
    return self.m_cellData and math.ceil(#self.m_cellData / NUM_CELLS) or 1
end

function FactionGiveRewardSelect:numberOfGridsInCell()
    return NUM_CELLS
end

function FactionGiveRewardSelect:gridSizeForTable(tab, idx)
    return CELL_WIDTH, CELL_HEIGHT
end

function FactionGiveRewardSelect:onSearchClick()
    local nameTxt = self.m_inputBox:getText()
    self.m_ctrl:reqPresentSearch(self.m_rwdData.presentId, nameTxt,self.groupId)
end

function FactionGiveRewardSelect:onClickRwd()
    local param = {
        rewardId = self.m_rwdData.rewardId,
        boxItemId = self.m_rewardBoxId
    }
    local view = Drequire("game.NewWorld.overview.FactionGiveRewardShow"):create(param)
    PopupViewController:addPopupView(view)
end


return FactionGiveRewardSelect
