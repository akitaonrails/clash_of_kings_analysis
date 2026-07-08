-- @Author: tangwen
-- @Date:   2019-06-04 14:49:43
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-04 16:44:13

--[[
    不支持cccontrollbutton
]]

local switchGroup = class("switchGroup")

function switchGroup.create(spriteArr,callback,initIdx)

    local ret = switchGroup.new()
    ret:initWithParam(spriteArr,callback,initIdx)
    return ret
end

function switchGroup:initWithParam(spriteArr,callback,initIdx)
    
    self.m_spriteArr = spriteArr
    self.m_callback = callback
    -- self.m_btnType = #spriteArr[1] == 1 and "button" or "sprite"
    -- if self.m_btnType == "button" then
    --     for _,v in ipairs(spriteArr) do
    --         v[1]:setSwallowsTouches(false)
    --     end
    -- end
    initIdx = initIdx or 1
    self:highLight(initIdx)
end

function switchGroup:onTouchBegan( x, y )
    for i,v in ipairs(self.m_spriteArr) do
        -- cclog("isTouchInside,,,, %s,%s",i,isTouchInside(v[1],x,y))
        if isTouchInside(v[1],x,y) then
            self.m_startPoint = cc.p(x, y)
            return true
        end
    end
    return false
end

function switchGroup:onTouchMoved( x, y )
end


function switchGroup:onTouchEnded( x, y )
    -- cclog("onTouchEnded check %s",self.m_startPoint and ccpDistance(self.m_startPoint, cc.p(x, y)) <= 10)
    if self.m_startPoint and ccpDistance(self.m_startPoint, cc.p(x, y)) <= 10 then
        for i,v in ipairs(self.m_spriteArr) do
            if isTouchInside(v[1],x,y) then
                self:highLight(i)
                break
            end
        end
    end
end

function switchGroup:highLight( idx )
    -- cclog("self.m_curHightIdx == idx %s",self.m_curHightIdx == idx)
    if self.m_curHightIdx == idx then
        return
    end

    self.m_curHightIdx = idx

    -- if self.m_btnType == "button" then
    --     for i,v in ipairs(self.m_spriteArr) do
    --         cclog("setHighlighted %s", i ~= idx)
    --         -- v[1]:setEnabled(i ~= idx)
    --         -- v[1]:setSwallowsTouches(false)
    --         -- v[1]:setTouchEnabled(false)
    --     end
    -- else
        for i,v in ipairs(self.m_spriteArr) do
            v[2]:setVisible(i == idx)
        end
    -- end

    if self.m_callback then
        self.m_callback(idx)
    end
end

return switchGroup