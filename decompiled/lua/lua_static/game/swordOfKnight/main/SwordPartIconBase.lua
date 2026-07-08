-- @Author: yanwei
-- @Date:   2020-09-18 10:07:58
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-30 10:51:10
-- 骑士之剑Icon基类
local SwordPartIconBase = class("SwordPartIconBase",cc.Node)
function SwordPartIconBase:ctor(  )
	
end

function SwordPartIconBase:registerLifeHandler( ... )
	--注册生命周期函数
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function SwordPartIconBase:registerTouchHandler( touchLayer )
	-- 注册触摸函数
	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    touchLayer:registerScriptTouchHandler(onTouch)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
end

return SwordPartIconBase