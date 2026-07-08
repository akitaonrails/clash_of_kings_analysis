--基础主题页
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()

local ThemeGuideBasePage = class("ThemeGuideBasePage", cc.Layer)

local ThemeGuideIconList = {
	["0"] = "game.ThemeGuide.ThemeGuideMainIcon.ThemeGuideMainIcon1",
	["1"] = "game.ThemeGuide.ThemeGuideMainIcon.ThemeGuideMainIcon1",
	["2"] = "game.ThemeGuide.ThemeGuideMainIcon.ThemeGuideMainIcon2",
	["3"] = "game.ThemeGuide.ThemeGuideMainIcon.ThemeGuideMainIcon3",
	["4"] = "game.ThemeGuide.ThemeGuideMainIcon.ThemeGuideMainIcon4",
	["5"] = "game.ThemeGuide.ThemeGuideMainIcon.ThemeGuideMainIcon5",
}

function ThemeGuideBasePage:ctor()
end 

function ThemeGuideBasePage:create(mainConfig)
end

function ThemeGuideBasePage:initNode(mainConfig)
	return true
end

function ThemeGuideBasePage:ouRegisterTouchHandler()
	local function touchHandle(eventType, x, y)  
		if eventType == "began" then  
			return self:onTouchBegan(x, y)  
		elseif eventType == "moved" then  
			return self:onTouchMoved(x, y)  
		else  
			return self:onTouchEnded(x, y)  
		end
	end
	self:registerScriptTouchHandler(touchHandle)
	self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
end

function ThemeGuideBasePage:onTouchBegan(x,y)
	return false 
end
function ThemeGuideBasePage:onTouchMoved(x,y)

end
function ThemeGuideBasePage:onTouchEnded(x,y)

end

function ThemeGuideBasePage:colletcTextFly(config)
	local resNode =  self.icons[config.id]
	if resNode then
		local posx,posy = resNode:getParent():getPosition()
		local label = self:getResTextNode(config.data,ccp(posx,posy + 50))
		
		self : playResFlyAction(config.data,ccp(posx,posy + 50))
		self.ui.m_pLayerMap:addChild(label)
		-- self.ui.m_pLayerMap:addChild(actionNode)
	end 
end 

function ThemeGuideBasePage:playResFlyAction(data,pos)
	local nums = tonumber(data.itemNum) /1000
    nums = math.max(nums,5) --最小5个
    nums = math.min(nums,15)
	--m_node6

	local pox =  self.ui.m_node15:getPositionX()
	local poy =  self.ui.m_node15:getPositionY()
	--local node = CCNode:create()
    
    local  beziercofig = {}
	beziercofig[3] = cc.p(pox,poy)
    beziercofig[1] = cc.p(pos.x, pos.y)
    beziercofig[2] = cc.p(pos.x, pos.y+100)

	for index = 1,nums do
		-- body
		local itemNode = CCNode:create()
		CCCommonUtilsForLua:call("createGoodsIcon", tonumber(data.itemId) ,itemNode, CCSize(40, 40))
		itemNode:removeChildByTag(GOODS_BG_TAG)

		itemNode:setPosition(pos)
		itemNode:setZOrder(100)

		itemNode:setVisible(false)
	    local function callBack()
			itemNode:setVisible(true)
		end
		local func = cc.CallFunc:create(callBack)

		local forward = cc.BezierTo:create(0.8, beziercofig)
		forward = tolua.cast(forward, "cc.ActionInterval")
		itemNode:runAction(cc.Sequence:create(cc.DelayTime:create(0.1* (index -1)),func,forward, cc.CallFunc:create(function ()
		  
		end), cc.RemoveSelf:create()))
        
		self.ui.m_pLayerMap:addChild(itemNode)
	end
end 
function ThemeGuideBasePage:getResTextNode(data,pos)
	local lbl = CCLabel:create()
	lbl:setSystemFontSize(30)
	lbl:setAnchorPoint(cc.p(0.5, 0.5))
	lbl:setColor(cc.c3b(0,255,0))
	lbl:setPosition(pos)
	lbl:setString('+'..(data.itemNum or ""))

	
	--动画

	local function callBack()
		lbl:removeFromParent()
	end

	local moveto = cc.MoveTo:create(1, cc.p(pos.x, pos.y + 100))
	local func = cc.CallFunc:create(callBack)
	local fade_out = cc.FadeOut:create(0.55)
	local sequence = cc.Sequence:create(moveto,fade_out,func)
	lbl:runAction(sequence)
	return lbl
end 

function ThemeGuideBasePage:onEnter()
end

function ThemeGuideBasePage:onExit()
end

function ThemeGuideBasePage:getFogsState(fogsId)
	self.m_Fogs =  ThemeGuideCtl:getFogData()
	for k,v in pairs(self.m_Fogs) do
		if v.coverUnlockId == fogsId then
			return  tonumber(v.coverUnlockState) 
		end
	end
	return -1
end
--这里刷新迷雾
function ThemeGuideBasePage:updateFogView()
	for k,v in pairs(self.icons) do --这里初始化迷雾  根
		local state = self:getFogsState(k)
		v:updateFogsSpine(state)
	end
end

function ThemeGuideBasePage:getThemeGuideIconList()
	return ThemeGuideIconList
end

return ThemeGuideBasePage
