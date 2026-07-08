--[[
    CommonTouchScaleNode
    通用触摸响应缩放节点
]]
local TOUCH_LAYER_TAG = -10000
local CommonTouchScaleNode = class("CommonTouchScaleNode", cc.Node)

--[[
    子类 new 的时候传递 nodeSize，并且不要再实现 ctor ！！！
    self.super 中的 metatable 找不到 addChild 方法，会导致报错

    由于 ProtectedNode 触摸优先级问题，CommonTouchScaleNode 不能继承 ProtectedNode，暂时没有其他办法防止 __touchLayer 被删除
    因此，需要执行 removeAllChildren 时，建议使用 removeAllChildrenExceptTouchLayer 方法代替。
    否则，__touchLayer 被删除之后，无法再响应触摸缩放（注意：不会影响 UiCompoentLuaLayer 的点击事件，只是点击之后不能再缩放而已）
]]
function CommonTouchScaleNode:ctor(nodeSize, swallow)
    self.__touchLayer = cc.Layer:create()
    self:addChild(self.__touchLayer)
    self.__touchLayer:setContentSize(nodeSize)
    self.__touchLayer:setPosition(cc.p(0, 0))
    self.__touchLayer:setTag(TOUCH_LAYER_TAG)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.__touchLayer:registerScriptTouchHandler(onTouch)

    self.__touchLayer:setTouchEnabled(true)
    self.__touchLayer:setSwallowsTouches(swallow or false)
    self:setUseTouchScale(true)
end

function CommonTouchScaleNode:onTouchBegan(x, y)
    if touchInside(self.__touchLayer, x, y) then
        self:setTouchScaled(true)
        return true
    end

    return false
end

function CommonTouchScaleNode:onTouchMoved(x, y)

end

function CommonTouchScaleNode:onTouchEnded(x, y)
    self:setTouchScaled(false)
end

function CommonTouchScaleNode:onEnter()

end

function CommonTouchScaleNode:onExit( )

end

function CommonTouchScaleNode:removeAllChildrenExceptTouchLayer()
    local children = self:getChildren()
    for _, child in ipairs(children) do
        if child:getTag() ~= TOUCH_LAYER_TAG then
            child:removeFromParent()
        end
    end
end

return CommonTouchScaleNode
