-- @Author:fenghaibin 
-- @Date: 2022-08-11
-- @Description: 龙技能升级&强化 消耗确认

local DragonSkillUpgradeConfirm = class('DragonSkillUpgradeConfirm', PopupBaseView)
local DragonSkillUpgradeConfirmCell = class("DragonSkillUpgradeConfirmCell", cc.TableViewCell)
function DragonSkillUpgradeConfirmCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillUpgradeConfirmCell.ccbi",0,nil,true)
end
function DragonSkillUpgradeConfirmCell:refreshCell( info, idx )
    self.idx = idx
    self.data = info
    self.uuid = info.uuid
    self.dragonUuid = info.dragonUuid
    self.rootView = info.rootView
    self.count = info.count
    self.itemId = info.itemId
    self.level = info.level
    self.isLock = info.lock -- 0:未锁 1:已锁    
    self.selectNum = info.selectNum
    self.exp_type = info.exp_type
    self.quality = info.quality
    local itemData = {
        type = self.exp_type ~= 0 and 0 or 2,
        itemId = self.itemId,
    }
    local iconNode = cc.Node:create()
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, 75, nil, nil, nil, true)
    if iconNode then
        self.ui.m_picNode:addChild(iconNode)
    end
    self.ui.m_toolCount:setString('x'..CC_ITOA(self.selectNum ))
end
------------------------------DragonSkillUpgradeConfirm start------------------------------
function DragonSkillUpgradeConfirm:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillUpgradeConfirm.ccbi",0,viewSize,true
    ,{'onClickBtnCancel','onClickBtnOK','onClickClose'})
    self:initView(params)
end

function DragonSkillUpgradeConfirm:initView(params)
    self.m_callback = params.callback
    self.m_data = params.data
    self:initStaticTxt()
    self:registerTouchFuncs()
    self:initTableView()
    self.m_tableView:reloadData()
    if params.strenNum > 0 then
        self.ui.m_desTxt:setVisible(false)
        local numTxt = string.join('', '<s 16><c C46835FF>', params.strenNum, '<s 16><c A99D71FF>')
        local txt = string.join('', '<s 16><c A99D71FF>', getLang('52512716', numTxt))
        local contentLabel = IFHyperlinkText:call("create",txt,cc.size(480,0), true, false)
        contentLabel:setAnchorPoint(ccp(0.5, 0.5))
        self.ui.m_strenNumNode:addChild(contentLabel)
    end
end

function DragonSkillUpgradeConfirm:initStaticTxt()
    local staticTextArr = {
		{self.ui.m_titleTxt, getLang('confirm')},
		{self.ui.m_desTxt, getLang('52512406') },
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
		{self.ui.m_btnOK,"confirm"},
        {self.ui.m_btnCancel,"cancel_btn_label"},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end
end

function DragonSkillUpgradeConfirm:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_contentTable:removeAllChildren()
    local size = self.ui.m_contentTable:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_tableView.m_tableView:setBounceable(false)
    self.ui.m_contentTable:addChild(self.m_tableView)
end

function DragonSkillUpgradeConfirm:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self.m_data
    if luaIdx > #curShopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = DragonSkillUpgradeConfirmCell:create() 
    end
    cell:refreshCell(curShopData[luaIdx], idx)
    return cell
end

function DragonSkillUpgradeConfirm:numberOfCellsInTableView()
    local data = self.m_data
    return data and math.ceil(#data / 4) or 4
end

function DragonSkillUpgradeConfirm:numberOfGridsInCell()
    return 4
end

function DragonSkillUpgradeConfirm:gridSizeForTable()
    return 120, 120
end

function DragonSkillUpgradeConfirm:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function DragonSkillUpgradeConfirm:onClickClose()
    self:closeSelf()
end

function DragonSkillUpgradeConfirm:onClickBtnCancel()
    self:closeSelf()
end

function DragonSkillUpgradeConfirm:onClickBtnOK()
    if self.m_callback then
        self.m_callback()
        self:closeSelf()
    end
end

function DragonSkillUpgradeConfirm:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function DragonSkillUpgradeConfirm:onTouchMoved(x, y)
    self.touchedInView = false
end

function DragonSkillUpgradeConfirm:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:closeSelf()
    end
end

return DragonSkillUpgradeConfirm