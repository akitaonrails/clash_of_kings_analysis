-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能列表 全部分解

local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
local DSAdvanceMgrIns = require("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedMgr").getInstance()
local DragonSkillResolveAllView = class("DragonSkillResolveAllView", PopupBaseView)
function DragonSkillResolveAllView:ctor(data)
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillResolveAllView.ccbi",0,nil,true,
    {'onClickConfirm','onClickClose'})
    self:registerTouchFuncs()
	self:initView(data)
end

function DragonSkillResolveAllView:initView(dataList)
    DSAdvanceMgrIns:getEvent('onResolveSkillBack'):add(self.onResolveBack,self)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, getLang('confirm'))
    self.ui.m_lblContent:setString(getLang('52512366'))
    self.ui.m_titleLabel:setString(getLang('9711882'))
    self.ui.m_warningText:setString(getLang('52512374'))
	self.dataList = dataList
    self.numlist = {}
    for _,v in ipairs(dataList) do
        if DragonSkillUtils.checkDragonSkillCanResolve( v.skillId ) then
            local luaQuality = v.quality + 1 + v.advancedLevel
            
            self.numlist[luaQuality] = self.numlist[luaQuality] or {}
            table.insert(self.numlist[luaQuality], v)
        end
    end
	self.selects = {}--选中的条目 
    self:initScrollView()--列表改成滚动
	self:createCells()

    self.m_warningNum = atoi(luaXmlController:getPropByIdGroup("data_config", "dragon_skill", "k1"))
    self:resetWarningText()
end

function DragonSkillResolveAllView:resetWarningText()
    local skillIdTbl = self:getCurSelectSkill()
    local selectNum = #skillIdTbl
    if self.m_warningNum > 0 and selectNum >= self.m_warningNum then
        self.ui.m_warningText:setVisible(true)
    else
        self.ui.m_warningText:setVisible(false)
    end
end
function DragonSkillResolveAllView:initScrollView()
    local scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_nodeList:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
	scrollView:setBounceable(false)
	self.ui.m_nodeList:addChild(scrollView)
    local height = 90 * #self.numlist
    local viewSize = self.ui.m_nodeList:getContentSize()
    scrollView:setContentSize(CCSize(viewSize.width,height))
    scrollView:setContentOffset(cc.p(0, viewSize.height - height))
    local node = cc.Node:create()
    scrollView:addChild(node)
    node:setPosition(ccp(viewSize.width/2,height))
    self.node = node
end
function DragonSkillResolveAllView:createCells(  )
	local DragonSkillOwnCell = Drequire("game.NewDragon.DragonSkillOwn.DragonSkillResolveAllCell")
    local h = 0
	for k,v in ipairs4ScatteredT(self.numlist) do
		local state = true
		self.selects[k] = true
		local cell = DragonSkillOwnCell:create(state, k, #v, function ( quality,state )
			self:onClickCell(quality, state)
		end)
		self.node:addChild(cell)
		cell:setPositionY(h)
		h = h - cell:getContentSize().height - 10
	end
end

function DragonSkillResolveAllView:onClickCell(quality, state)
	self.selects[quality] = state
    self:resetWarningText()
end

function DragonSkillResolveAllView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function DragonSkillResolveAllView:onClickClose()
    self:closeSelf()
end

function DragonSkillResolveAllView:onClickConfirm()
    if table.isNilOrEmpty(self.numlist) then
		LuaController:flyHint("", "", getLang("52512371"))
        self:closeSelf()
        return
    end 
    local skillIdTbl = self:getCurSelectSkill()
    if not table.isNilOrEmpty(skillIdTbl) then
        if self.m_waitInterface == nil then
            self.m_waitInterface = GameController:call("showWaitInterface1",self.ui.m_btnConfirm, 64, 0)
        end
        DSAdvanceMgrIns:reqResolveSkill(skillIdTbl)
    else
		LuaController:flyHint("", "", getLang("52512371"))
    end
end

function DragonSkillResolveAllView:getCurSelectSkill()
    local skillIdTbl = {}
    for k,v in pairs(self.numlist) do
        if self.selects[k] then
            for i,obj in ipairs(v) do
                table.insert(skillIdTbl, obj.skillId)
            end
        end
    end
    return skillIdTbl
end

function DragonSkillResolveAllView:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		return true
	end
	return false
end

function DragonSkillResolveAllView:onTouchMoved(x, y)
end

function DragonSkillResolveAllView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		self:closeSelf()
	end
end

function DragonSkillResolveAllView:onCleanup()
    DSAdvanceMgrIns:getEvent('onResolveSkillBack'):remove(self.onResolveBack,self)
end

function DragonSkillResolveAllView:onResolveBack()
    if self.m_waitInterface ~= nil then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
    self:closeSelf()
end

return DragonSkillResolveAllView