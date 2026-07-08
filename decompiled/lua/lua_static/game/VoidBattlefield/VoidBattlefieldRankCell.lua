local VoidBattlefieldRankCell = class("VoidBattlefieldRankCell", function()
    return cc.Layer:create()
end)

VoidBattlefieldRankCell.__index = VoidBattlefieldRankCell
function VoidBattlefieldRankCell:create(idx)
    local ret = VoidBattlefieldRankCell.new()
    require("game.VoidBattlefield.VoidBattlefieldRankCell_ui"):create(ret)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret:setTouchEnabled(true)
    ret:registerScriptTouchHandler(onTouch)
    ret:setSwallowsTouches(false)
    return ret
end

function VoidBattlefieldRankCell:refreshCell(info , idx)
    self.m_info = info
    self.index = idx
    self.ui.m_titleLabel:setString(info.title)
    local picFrame = "BG_yingxiongpinzhikuang_bai.png"
    local sf = CCLoadSprite:call("getSF", picFrame)
    if sf then
        self.ui.m_pIconBg:setSpriteFrame(sf)
    end

    local icon = info.icon
    if icon then
        local spr = CCLoadSprite:call("createSprite",icon)
        if spr then
            spr:setScale(0.9)
            self.ui.m_pIconPic:addChild(spr)
        end
    end
end

function VoidBattlefieldRankCell:onEnterFrame()

end

function VoidBattlefieldRankCell:onEnter()
    
end

function VoidBattlefieldRankCell:onExit()
    
end

function VoidBattlefieldRankCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_pTouch, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    end
    return false
end

function VoidBattlefieldRankCell:onTouchMoved(x, y)
end

function VoidBattlefieldRankCell:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInside(self.ui.m_pTouch, x, y) then
        local view = Drequire("game.VoidBattlefield.VoidBattlefieldDetailRankView"):create(self.index + 1, self.m_info.title)
        PopupViewController:call("addPopupInView", view)
    end
end

return VoidBattlefieldRankCell