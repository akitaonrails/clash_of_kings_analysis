local OLegendBattleEffectCell = class("OLegendBattleEffectCell",
    function()
        return cc.Layer:create()
    end
)
OLegendBattleEffectCell.__index = OLegendBattleEffectCell
function OLegendBattleEffectCell:create(parmas)
    local view = OLegendBattleEffectCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"OLegendBattleEffectCell.ccbi",0,nil,true,nil)
	if view:initView(parmas) then
		return  view
	end 
	
	return nil 
end  

function OLegendBattleEffectCell:initView(parmas)
    if not parmas then return false end
    self.ui.m_iconNode:setPositionY(-20)
	self.ui.m_pMarqueeName:setString(getLang(parmas.name))
	local value = parmas.value
	if parmas.is_percent then
		value = value.."%"
	end
	self.ui.m_pMarqueeValue:setString(value)
    
	local sf = CCLoadSprite:call("getSF", ""..parmas.icon..".png")
	self.ui.m_pSpriteIcon:setSpriteFrame(sf)
    
	self.config =  parmas
	
	return true 
end 
function OLegendBattleEffectCell:updateView(parmas)
	self.ui.m_pMarqueeName:setString(getLang(parmas.name))
	local value = parmas.value
	if parmas.is_percent then
		value = value.."%"
	end

	self.ui.m_pMarqueeValue:setString(value)
	if parmas.type == 0  then  --武器属性，需要读相应表格
		local sf = CCLoadSprite:call("getSF", ""..parmas.icon..".png")
		self.ui.m_pSpriteIcon:setSpriteFrame(sf)
	end 

	if   parmas.type ~= 0  then 

		if self.config.value  ~=  parmas.value then 
			
			self.ui.m_pMarqueeValue:stopAllActions()
			self.ui.m_pMarqueeValue:setScale(1)
			self:runScaleAction(self.ui.m_pMarqueeValue,parmas.value - self.config.value )
			self.config =  parmas
		end 

	end 
end 


function OLegendBattleEffectCell:runScaleAction(node,num)

	local currScale = node:getScale()
	local scaleTo = cc.ScaleTo:create(0.2,1.2)
	local scaleTo1 = cc.ScaleTo:create(0.2,0.8)
	local scaleTo2 = cc.ScaleTo:create(0.2,currScale)

	local function callback()
		node:stopAllActions()
		node:setScale(currScale)
	end 

	local function callback1()
		self:runFlyAction(num,30)
	end 

    local func = cc.CallFunc:create(callback)
	local func1 = cc.CallFunc:create(callback1)
	local sequence = cc.Sequence:create(scaleTo,func1,scaleTo1,scaleTo2,func)
	node:runAction(sequence)

end 


function OLegendBattleEffectCell:runFlyAction(num,dy)
	
	local node = cc.Node:create()
    local t_name = cc.LabelTTF:create()
    
	dy = num >= 0 and  -dy or dy
	t_name:setColor(num >= 0 and cc.c3b(0,255,0)  or cc.c3b(255,0,0))
    
	local str  = num >= 0 and "+"..num or num
	t_name:setFontSize(22)
	t_name:setAnchorPoint(cc.p(1,0.5))
    t_name:setString(str)
	node:addChild(t_name)
   
	
	self.ui.m_pNodeFly:addChild(node)

	local function callBack()
	   node:removeFromParent()
	end 

	
	

	local moveto = cc.MoveTo:create(0.5, cc.p(0, -dy))
	local func = cc.CallFunc:create(callBack)
	local sequence = cc.Sequence:create(moveto, func)
	node:runAction(sequence)

end

return OLegendBattleEffectCell