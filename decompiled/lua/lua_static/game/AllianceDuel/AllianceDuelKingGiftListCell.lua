local AllianceDuelKingGiftListCell = class("AllianceDuelKingGiftListCell", function()
    return cc.Layer:create()
end)

function AllianceDuelKingGiftListCell:create(idx)
    local cell = AllianceDuelKingGiftListCell.new()
    Drequire("game.AllianceDuel.AllianceDuelKingGiftListCell_ui"):create(cell, 0)
    self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return cell:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return cell:onTouchMoved(x, y)  
        else  
            return cell:onTouchEnded(x, y)  
        end
    end
    cell:setTouchEnabled(true)
    cell:registerScriptTouchHandler(onTouch)
    cell:setSwallowsTouches(false)
    return cell
end

function AllianceDuelKingGiftListCell:refreshCell(info, idx)
    self.info = info
    self.idx = idx
    local picConfig = {"baoxiang3.png", "Daily-log_treasure.png", "baoxiang2.png", "daily_baoxiang1.png"}
    local spr = CCLoadSprite:call("createSprite",picConfig[idx+1])
    if spr then
        if idx==1 then
            spr:setScale(0.75)
        end
        self.ui.m_rwPicNode:addChild(spr)
    end
    self.ui.m_lblCanGiveTips:setVisible(info.active and info.active == 1)
    self.ui.m_lblReportTitle:setString(getLang(info[1].name_new))
    self.ui.m_lblDes:setString(getLang(info[1].des))
end

function AllianceDuelKingGiftListCell:onEnter()
	
end

function AllianceDuelKingGiftListCell:onExit()
	
end

function AllianceDuelKingGiftListCell:onTouchBegan(x, y)
    self.m_touchPoint = cc.p(x, y)
    if (not isTouchInside(self.ui.m_bg1, x, y))then 
        return false
    end

    if (self.ui.m_bg1 and isTouchInside(self.ui.m_bg1, x, y)) then
        self:setScale(0.98)
        return true
    end
    return false
end

function AllianceDuelKingGiftListCell:onTouchMoved(x, y)
end

function AllianceDuelKingGiftListCell:onTouchEnded(x, y)
    self:setScale(1)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInside(self.ui.m_bg1, x, y) then
        local view = Drequire("game.AllianceDuel.AllianceDuelKingGiftView"):create(self.info)
        PopupViewController:addPopupInView(view)
    end
end

return AllianceDuelKingGiftListCell