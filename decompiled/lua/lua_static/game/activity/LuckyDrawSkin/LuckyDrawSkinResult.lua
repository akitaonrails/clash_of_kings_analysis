-- @Author:fenghaibin 
-- @Date: 2020-11-05
-- @Description: 幸运抽奖 获奖记录
local LuckyDrawSkinResult = class("LuckyDrawSkinResult", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local COL_NUM = 5
function LuckyDrawSkinResult:create(data)
    local view = LuckyDrawSkinResult.new()
    utils.getExtendClass( "Template_ui" ):create(view,"LuckyDrawSkinResult.ccbi",0,viewSize,true,nil)
    if view:initView(data) then
        return view
    end
end

function LuckyDrawSkinResult:initView(data)
    self.m_data = data
    self:registerTouchFuncs()
    self.ui.m_titleTxt:setString(getLang("9461512"))
    self.ui.m_myKeysTxt:setString(getLang('9461514'))
    self.m_switchNames = { getLang('9461515'), getLang('9461516'), getLang('9461517')}
    self:setSwitch()
	return true
end

function LuckyDrawSkinResult:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.m_allRwdKeysBg:getContentSize().width 
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,50,bw},parKey="SignInGiftView"},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
        self.m_touchGroup = touchGroup
        touchGroup:highLight(1)
	end
end

function LuckyDrawSkinResult:toggleIdx( switchIdx )
	self.curSwitchIdx = switchIdx
	self:refreshView()
end

function LuckyDrawSkinResult:refreshView()
    local info = self.m_data.lotteryInfoArray[self.curSwitchIdx]
    self.m_numAllTbl = {}
    self.ui.m_contentTable:removeAllChildren()
    if not string.isNilOrEmpty(info.lotteryNumber) then
        local viewSize = self.ui.m_contentTable:getContentSize()
        local numAllTbl = string.split(info.lotteryNumber, ';')
        local all_view = self:createNumView(viewSize, numAllTbl)
        self.ui.m_contentTable:addChild(all_view)
        self.m_numAllTbl = numAllTbl
    end
    self.ui.m_myKeysNode:removeAllChildren()
    if not string.isNilOrEmpty(self.m_data.userNumber) then
        local viewSize = self.ui.m_myKeysNode:getContentSize()
        local numMyTbl = string.split(self.m_data.userNumber, ';')
        local my_view = self:createNumView(viewSize, numMyTbl, true)
        self.ui.m_myKeysNode:addChild(my_view)
    end
end

function LuckyDrawSkinResult:createNumView(viewSize, tbl, checkNum)
    local labelHeight = math.ceil(#tbl / COL_NUM) * 30
	local scrollView = cc.ScrollView:create()
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
    scrollView:setViewSize(viewSize)
    scrollView:setContentSize(cc.size(viewSize.width, labelHeight))
    scrollView:setContentOffset(ccp(5, viewSize.height - labelHeight))
    local cellH = 105
    local cellW = 30
    for k,v in ipairs(tbl) do
        local pos_x = math.mod(k - 1, COL_NUM) * cellH
        local pos_y = labelHeight - math.ceil(k / COL_NUM) * 30
        local label = cc.Label:createWithSystemFont(v, "Helvetica", 18, cc.size(cellH,cellW))
        if checkNum and (not self.m_numAllTbl or not table.findVar(self.m_numAllTbl, v)) then
            label:setColor(cc.c3b(255, 255, 255))
        else
            label:setColor(cc.c3b(255, 155, 29))
        end
        label:setAnchorPoint(ccp(0, 0.5))
        label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        label:setPosition(ccp(pos_x, pos_y))
        scrollView:addChild(label)
    end
    return scrollView
end

function LuckyDrawSkinResult:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function LuckyDrawSkinResult:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchBg, x, y) then
        self.touchType = 1
    end
    return true
end

function LuckyDrawSkinResult:onTouchMoved(x, y)
end

function LuckyDrawSkinResult:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchBg, x, y)==false then
        self:closeSelf()
    end
end

function LuckyDrawSkinResult:onOkBtnClick()
    self:closeSelf()
end

return LuckyDrawSkinResult