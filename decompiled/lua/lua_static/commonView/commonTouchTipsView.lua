local commonTouchTipsView = class("commonTouchTipsView",
    function()
        return cc.Layer:create()
    end
)

function commonTouchTipsView:ctor(params)
    local iconNode = params.iconNode
    if iconNode == nil then
        return
    end

    self.showName = tostring(params.showName)
    self.showContent = tostring(params.showContent)
    self.desScale = tonumber(params.desScale)
    self:setContentSize(params.touchSize)
    
    local descNode = nil
    iconNode:registerScriptHandler(function (event)
        if event == "cleanup" then
            if descNode then
                descNode:removeFromParent()
                descNode=nil 
            end
        end
    end)

    local touchBeginFlag = false
    local touchHandle = nil

    touchHandle = function( eventType, x, y, user_data, fromAction )
        if eventType == "began" then
            if iconNode:isVisible(true) and touchInside(self, x, y) then
                self.x = x
                self.y = y
                local curView = PopupViewController:call("getCurrentPopupView")
                if curView then
                    local newPos = curView:convertToNodeSpace(cc.p(x, y))
                    if descNode then
                        descNode:removeFromParent()
                        descNode=nil 
                    end
                    descNode = CommonItemDescNode:call("create", self.showName, self.showContent, false)
                    curView:addChild(descNode)
                    local size = descNode:getContentSize()
                    local winSize = curView:getContentSize()
                    if newPos.x < size.width *0.5+10 then
                        newPos.x = size.width *0.5+10
                    elseif newPos.x > winSize.width - size.width *0.5-10 then
                        newPos.x = winSize.width - size.width *0.5-10
                    end
                    if params.setColor then
                        descNode:call("setContentColor", params.setColor)
                    end
                    newPos.y = newPos.y + size.height * 0.5
                    if newPos.y > winSize.height - size.height *0.5-40 then
                        newPos.y = winSize.height - size.height *0.5-40
                    end
                    if self.desScale then 
                        descNode:setScale(self.desScale)
                    end
                    descNode:setPosition(newPos)
                    return true
                end
            end
        elseif eventType == "moved" then
            if descNode and cc.pGetDistance(cc.p(self.x, self.y), cc.p(x,y)) > 20 then
                descNode:removeFromParent()
                descNode=nil 
            end
        else
            if descNode then
                descNode:removeFromParent()
                descNode=nil 
            end
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

return commonTouchTipsView