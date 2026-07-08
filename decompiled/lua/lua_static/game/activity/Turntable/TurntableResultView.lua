--[[ 
	战损玩家促活活动-抽奖结果界面
	2019.4.3	Awen
 ]]
local TurntableResultView = class("TurntableResultView",
    function()
        return PopupBaseView:create()
    end)
TurntableResultView.__index = TurntableResultView

function TurntableResultView.create(itemId, colorIndex, reviveNum)
	local view = TurntableResultView.new()
	Drequire("game.activity.Turntable.TurntableResultView_ui"):create(view, 1)
	if view:initView(itemId, colorIndex, reviveNum) == false then
		return nil
	end
  	return view
end

function TurntableResultView:initView(itemId, colorIndex, reviveNum)
	Dprint("TurntableResultView:initView", itemId, colorIndex, reviveNum)
	if itemId == nil or colorIndex == nil then
		return false
	end
	function onTouch(eventType, x, y)  
		if eventType == "began" then  
			return self:onTouchBegan(x, y)  
		elseif eventType == "moved" then  
			return self:onTouchMoved(x, y)  
		else
			return self:onTouchEnded(x, y)  
		end
	end
	self:setTouchEnabled(true)
	self:registerScriptTouchHandler(onTouch) 

	-- 提示框
	self.v_nodeTip = callItSelfCallFunc(CommonItemDescNode, "create", "", "", false)
	self.ui.m_nodeTop:addChild(self.v_nodeTip)
	local tInfo= ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
	local name = tInfo:call("getName")
	local content = tInfo:getProperty("des")
	callItSelfCallFunc(self.v_nodeTip, "setItemNameAndContent", name, getLang(content))
	self.v_nodeTip:setVisible(false)

	-- 560006=你已恢复{0}士兵
	self.ui.m_labelDes:setString(getLang("560006", CC_CMDITOA(reviveNum)))

	local _colorId = math.min(math.max((tonumber(colorIndex) - 1) , 0) , 5)
	local _colorBg = CCLoadSprite:createSprite("color_c_".._colorId..".png")
	if _colorBg then
		_colorBg:setScale(1.08)
		self.ui.m_nodeIcon:addChild(_colorBg)
	end

	CCCommonUtilsForLua:createGoodsIcon(tonumber(itemId), self.ui.m_nodeIcon, CCSize(120, 120) )
	self.ui.m_nodeIcon:getChildByTag(GOODS_BG_TAG):setVisible(false)

	return true
end

-- 点击关闭
function TurntableResultView:onClickBtnClose( )
	self:closeSelf()
end

function TurntableResultView:onTouchBegan(x, y)
	self.touch_x = x
	self.touch_y = y
	if touchInside(self.ui.m_iconBg, x, y) then
		self.v_nodeTip:setVisible(true)
	end
	return true
end

function TurntableResultView:onTouchMoved(x, y)
end

function TurntableResultView:onTouchEnded(x, y)
	self.v_nodeTip:setVisible(false)

	if (not touchInside(self.ui.m_bg, x, y)) and (not touchInside(self.ui.m_bg, self.touch_x, self.touch_y)) then
		self:onClickBtnClose()
	end
end

return TurntableResultView