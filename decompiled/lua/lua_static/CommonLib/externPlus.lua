
function schedule(node, callback, delay)
    --print "function schedule(node, callback, delay)"
    --print "delay = cc.DelayTime:create(delay)"
    local delay = cc.DelayTime:create(delay)
    --print "local callfunc = cc.CallFunc:create(callback)"
    local callfunc = cc.CallFunc:create(callback)
    --print "local sequence = cc.Sequence:initWithTwoActions(delay, callfunc)"
    local sequence = cc.Sequence:create(delay, callfunc)
    --print "local action = cc.RepeatForever:create(sequence)"
    local action = cc.RepeatForever:create(sequence)
    --print "node:runAction(action)"
    node:runAction(action)
    --print "return action"
    return action
end

function scheduleForTime(node, callback, finishCallback, totalTime)
    tolua.cast(node, "cc.Node")
    local tmpNode = cc.Node:create()
    node:addChild(tmpNode)
    local deltaTime = 0
    scheduleUpdate(tmpNode, function(what, dt)
        deltaTime = deltaTime + dt
        if deltaTime > totalTime then
            unscheduleUpdate(tmpNode)
            tmpNode:removeFromParent()
            if callback then
                callback(totalTime)
            end
            if finishCallback then
                finishCallback()
            end
        else
            if callback then
                callback(deltaTime)
            end
        end
    end)
end

function lerpForScalar(value1, value2, lerp)
    return (1-lerp)*value1 + lerp*value2
end

function lerpForPoint(point1, point2, lerp)
    return cc.pAdd(cc.pMul(point1, 1-lerp), cc.pMul(point2, lerp))
end

function clampForScalar(lowerBound, upperBound, value)
    if value < lowerBound then
        return lowerBound
    elseif value > upperBound then
        return upperBound
    else
        return value
    end
end

function getRandomDirection()
    local angle = math.random() * 2.0 * math.pi
    return math.cos(angle), math.sin(angle), angle
end

function rotatePoint(p, angle)
    local c = math.cos(angle)
    local s = math.sin(angle)
    return ccp(p.x * c - p.y * s, p.x * s + p.y * c)
end

function manhattenDistance(p1, p2)
    local delta = cc.pSub(p1, p2)
    return math.abs(delta.x) + math.abs(delta.y)
end

function dotProduct(p1, p2)
    return p1.x * p2.x + p1.y * p2.y
end

function dotProduct2(p1, p2)
    return p1[1] * p2[1] + p1[2] * p2[2]
end

function mapRangeForScalar(value, fromMin, fromMax, toMin, toMax, clamp)
    local percent = (value - fromMin) / (fromMax - fromMin)
    if clamp then
        percent = clampForScalar(0, 1, percent)
    end
    return lerpForScalar(toMin, toMax, percent)
end

function mapRangeForPoint(value, fromMin, fromMax, toMin, toMax)
    local x = mapRangeForScalar(value.x, fromMin.x, fromMax.x, toMin.x, toMax.x)
    local y = mapRangeForScalar(value.y, fromMin.y, fromMax.y, toMin.y, toMax.y)
    return ccp(x, y)
end

function deepcopy(t)
    if type(t) ~= "table" then
        return t
    end
    local nt = {}
    for k,v in pairs(t) do
        nt[k] = deepcopy(v)
    end
    return nt
end

function performWithDelay(node, callback, delay)
    local delay = cc.DelayTime:create(delay)
    local callfunc = cc.CallFunc:create(callback)
    local sequence = cc.Sequence:create(delay, callfunc)
    node:stopAllActions()
    node:runAction(sequence)
    return sequence
end

function delayDealWithFunc(...)   
    --print "function delayDealWithFunc(...)"            
    local args = ...
    local ret = function ()
        --print "local ret = function ()"
        args.target:callbackFunc()
    end
    return ret        
end
function scheduleDealWithFunc( ... )
    --print "function scheduleDealWithFunc( ... )"
    local args = ...
    local ret = function ()
        --print "local ret = function ()"
        args.target:scheduleBack()
    end
    return ret
end
function isTouchInside( node, x, y )
    if nil == node then return false end
    if nil == node:getParent() then return false end
    local pos = node:getParent():convertToNodeSpace(cc.p(x, y))
    local rect = node:getBoundingBox()
    if cc.rectContainsPoint(rect, pos) == true then 
        return true
    else
        return false
    end
end

function setLabelReduce(lbl, showType, value, isEnough)
    local luckyDayNodeTag = 85713;
    local luckyDayNode = lbl:getChildByTag(luckyDayNodeTag)
    if showType == 0 then
        -- 隐藏luckyDayNode
        if luckyDayNode ~= nil then
            luckyDayNode:removeFromParent()
            return;
        end
    end
    
    if luckyDayNode == nil then

        luckyDayNode = cc.Node:create()
        lbl:getParent():addChild(luckyDayNode);
        luckyDayNode:setPosition(lbl:getPosition())
        luckyDayNode:setTag(luckyDayNodeTag);
        
        local line = CCLoadSprite:call("createSprite","Recharge_cha1.png")
        line:setAnchorPoint(ccp(0.5, 0.5))
        luckyDayNode:addChild(line);
        line:setTag(1);
        
        local fontsize = lbl:getSystemFontSize()
        local reducedLbl = cc.Label:create()
        luckyDayNode:addChild(reducedLbl);
        reducedLbl:setTag(2);
        reducedLbl:setSystemFontSize(fontsize+1);
        reducedLbl:setAnchorPoint(ccp(0, 0.5))
        reducedLbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        reducedLbl:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    end
    
    local line = luckyDayNode:getChildByTag(1)

    local lbWidth = lbl:getContentSize().width
    local lbHeight = lbl:getContentSize().height
    local lbX, lbY = lbl:getPosition()

    local posX = 0 - lbWidth * lbl:getAnchorPoint().x
    local posY = 0 - lbHeight * lbl:getAnchorPoint().y
    
    line:setPosition(ccp(posX + lbWidth*0.5, 0));
    line:setScaleX((lbWidth+6)/line:getContentSize().width);
    line:setOpacity(200);
    
    local reducedLbl = luckyDayNode:getChildByTag(2)
    reducedLbl:setString(value)
    if isEnough then
        reducedLbl:setColor(cc.c3b(0, 255, 0))
    else
        reducedLbl:setColor(cc.c3b(255, 0, 0))
    end
    
    if showType == 1 then    --右侧显示
        reducedLbl:setPosition(ccp(posX + lbWidth + 10, 0))
    else                --下方显示
        local rdHeight = reducedLbl:getContentSize().height
        reducedLbl:setPosition(ccp(posX + 10, posY - rdHeight*0.5));
    end
end