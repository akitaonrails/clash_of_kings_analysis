local ExpeditionStarNode = class("ExpeditionStarNode", cc.Node)

local ExpeditionStarNodeTag = 20190911

function ExpeditionStarNode:create(param)
    local node = ExpeditionStarNode.new()
    node:initView(param)  
end

function ExpeditionStarNode:initView(param)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.param = param
    CCLoadSprite:call("doResourceByCommonIndex",1, true)
    CCLoadSprite:call("loadDynamicResourceByName", "fortress_face")
    self:setTag(ExpeditionStarNodeTag)
    if self.param.num then
        if self.param.num <=3 then 
            local basePos = -62 * 3 / 2
            for i=1, 3 do
                local spr = CCLoadSprite:call("createSprite", "icon_xingxing02.png")
                spr:setPosition(ccp(basePos+(i-1)*62, 0))
                self:addChild(spr)

                if i <= self.param.num then
                    local spr = CCLoadSprite:call("createSprite", "ICON_xingxing01_new.png")
                    spr:setPosition(ccp(basePos+(i-1)*62, 0))
                    self:addChild(spr)
                end
            end
        else 
            local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 40, cc.size(0.0,0))
            numLabel:setColor(cc.c3b(184, 172, 132))
            numLabel:setPosition(ccp(-50, 0))
            numLabel:setString(tostring(self.param.num))
            self:addChild(numLabel)

            local spr = CCLoadSprite:call("createSprite", "ICON_xingxing01_new.png")
            spr:setPosition(ccp(0, 0))
            self:addChild(spr)
        end
    end
    if self.param.scale then
        self:setScale(self.param.scale)
    end
    if self.param.parent then
        self.param.parent:removeAllChildren()
        self.param.parent:addChild(self)
    end
end

function ExpeditionStarNode:onEnter()
    
end

function ExpeditionStarNode:onExit()
   
end

return ExpeditionStarNode