--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          联盟报名界面 Cell                                    *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarSignUpCell = class("TerritorialWarSignUpCell", function ()
	return cc.Layer:create()
end)

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpCell:create()
	local view = TerritorialWarSignUpCell.new()
	Drequire("game.territorialWar.view.TerritorialWarSignUpCell_ui"):create(view, 1)
	view:initView()
	return view
end

 --[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpCell:initView()
	-- local function onTouch(eventType, x, y)  
    --     if eventType == "began" then  
    --         return self:onTouchBegan(x, y)
    --     elseif eventType == "moved" then  
    --         -- return self:onTouchMoved(x, y)
    --     else  
    --         return self:onTouchEnded(x, y)  
    --     end
    -- end
    -- self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    -- self.ui.m_touchLayer:setTouchEnabled(true)
    -- self.ui.m_touchLayer:setSwallowsTouches(false)
end

-- function TerritorialWarSignUpCell:onTouchBegan(x, y)
-- 	self.touchType = nil
-- 	self.onTouch = ccp( x, y )
-- 	if touchInside(self.ui.m_touchLayer, x, y) then
-- 		self.touchType = 1
-- 		return true
-- 	end

-- 	return false
-- end

-- function TerritorialWarSignUpCell:onTouchEnded(x, y)
-- 	if (ccpDistance(self.onTouch, ccp(x, y)) > 10) then return end
-- 	if self.touchType == 1 and touchInside(self.ui.m_touchLayer, x, y) then
-- 		CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGE")
-- 		self.ui.m_selectSpr:setVisible( true )
-- 		dump(self.id)
-- 		TerritorialWarController.getInstance():setWillSelectChangeToTimeId(self.id)
-- 		self.touchType = nil
-- 	end
-- end

 --[[********************************************************************************************
 * refreshCell -- 刷新数据                                                                       *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpCell:refreshCell(info, idx)
    self.ui.m_timeLabel:setString(   info.startTime .. " - " .. info.endTime )
	self.ui.m_selectBtn:setVisible(  TerritorialWarController.getInstance():getWarState() == 1 )
    self.ui.m_selectSpr:setVisible(  info.selected   )
    self.ui.m_playerName:setString(  info.playerName )
	self.ui.m_selectNode:setVisible( info.selected   )
	self.id = info.id
end

 --[[********************************************************************************************
 * onSelectClick -- 选择当前cell                                                                 *
 *                  此操作 触发 MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGE 消息                 *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpCell:onSelectClick()
	CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGE")
	self.ui.m_selectSpr:setVisible( true )
	TerritorialWarController.getInstance():setWillSelectChangeToTimeId(self.id)
end


 --[[********************************************************************************************
 * refreshSignUpSelectData -- 关闭选中时的高亮组件                                                 *
 *                            MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGE 消息回调              *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpCell:refreshSignUpSelectData(data)
	self.ui.m_selectSpr:setVisible( false )
end

 --[[********************************************************************************************
 * onEnter -- onEnter生命周期                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpCell:onEnter()
    registerScriptObserver(self, self.refreshSignUpSelectData, "MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGE")
end

 --[[********************************************************************************************
 * onExit -- onExit生命周期                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarSignUpCell:onExit()
    unregisterScriptObserver(self, "MSG_TERRITORIALWAR_SIGNUP_BATTLE_TIME_CHANGE")
end


return TerritorialWarSignUpCell