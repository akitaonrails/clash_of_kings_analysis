-- @Author:fenghaibin 
-- @Date: 2022-08-11
-- @Description: 龙技能升级&强化 道具选择

local DragonSkillUpgradeSelect = class("DragonSkillUpgradeSelect", PopupBaseView)
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
function DragonSkillUpgradeSelect:ctor(params)
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillUpgradeSelect.ccbi",0,viewSize,true,
    {"onCloseButtonClick","onUseClick"})
    self:initView(params)
end

function DragonSkillUpgradeSelect:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function DragonSkillUpgradeSelect:onCleanup(  )
end

function DragonSkillUpgradeSelect:initView(params)
	self.m_call_func = params.call_func
	local staticTextArr = {
		{self.ui.m_lblTitle,getLang( "52512405" ) },
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

	local btns = {
		{self.ui.m_useBtn,getLang('confirm') },
	}

	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
	local maxNum = params.maxNum
	local curNum = params.curNum
	local itemId = tostring(params.itemId)
	local inputNumber = utils.getExtendClass( 'inputNumber',true ):create({0,maxNum},nil,curNum)
	self.ui.m_barRoot:addChild(inputNumber)
	self.m_inputNumber = inputNumber
    inputNumber.m_editNode:setPositionX(150)
    inputNumber.m_numNode:setPositionX(20)
    self.ui.m_maxCount:setString('/'..maxNum)

    local itemData = {
        type = params.exp_type ~= 0 and 0 or 2,
        itemId = itemId,
		num = params.numCount,
    }
    local iconNode = cc.Node:create()
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, 75, self.ui.m_iconName, self.ui.m_toolCount, nil, true)
    if iconNode then
        self.ui.m_iconNode:addChild(iconNode)
    end
	local content
	if params.exp_type ~= 0 then
		content = getLang(CCCommonUtilsForLua:getPropById(itemId, "description"))
	else
		content = DragonSkillUtils.getSkillDesc(itemId)
	end
	-- self.ui.m_iconDes:setString(content)
	local t_lb = utils.getExtendClass("adaptLabelTTF").create(content,cc.size(520,120),{cc.c3b(200,200,200),18})
	local tt = self.ui.m_iconDes
	local tx,ty = tt:getPosition()
	local pa = tt:getParent()
	t_lb:setPosition(cc.p(tx + 520 /2,ty))
	pa:addChild(t_lb)

	local skillExpTable = CCCommonUtilsForLua:getGroupByKey("dragon_skill_exp")
	local exp = "0"
	for key,value in pairs(skillExpTable) do
		if tonumber(value.quality) == params.quality and tonumber(value.level) == params.level then
			exp = value.exp
			break
		end
  	end
	self.ui.m_lblExp:setString(getLang("139094", exp))

	self:registerTouchFuncs()
    return true
end

function DragonSkillUpgradeSelect:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function DragonSkillUpgradeSelect:onTouchMoved(x, y)

end

function DragonSkillUpgradeSelect:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

function DragonSkillUpgradeSelect:onCloseButtonClick( pSender )
	self:closeSelf()
end

function DragonSkillUpgradeSelect:onUseClick( pSender )
	local tFunc = self.m_call_func
	local tNumber = self.m_inputNumber:getNumber()
	if tFunc then
		tFunc(tNumber)
	end
	self:closeSelf()
end

return DragonSkillUpgradeSelect