local WomensDayCakeStoreCell = class("WomensDayCakeStoreCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()

function WomensDayCakeStoreCell:create(idx)
    local ret = WomensDayCakeStoreCell.new()
    Drequire("game.activity.WomensDay.WomensDayCakeStoreCell_ui"):create(ret)
    return ret
end

 -- "WomensDayCakeStoreCell:refreshCell+++" = {
 --     1 = {
 --         "activityId" = "57343"
 --         "giftId"     = "1547798246916"
 --         "goodsId"    = "214740"
 --         "score"      = "16"
 --         "state"      = "0"
 --         "uid"        = "216251000188"
 --     }
 --     2 = {
 --         "activityId" = "57343"
 --         "giftId"     = "1547803347363"
 --         "goodsId"    = "214740"
 --         "score"      = "20"
 --         "state"      = "0"
 --         "uid"        = "216251000188"
 --     }
 -- }
function WomensDayCakeStoreCell:refreshCell(info , idx)
    dump(info,"WomensDayCakeStoreCell:refreshCell+++")
    self.ui.m_sprJia:setVisible(false)
    if not info or info == "emptyL" or info == "emptyR" then 
        for k=1, 4 do
            local rewardNode = self.ui["m_rewardNode"..k]
            if rewardNode then 
                if idx==0 and k==1 then  
                    self.ui.m_itemNode1:removeAllChildren()
                    self.ui.m_sprJia:setVisible(info == "emptyR")
                    rewardNode:setVisible(info == "emptyR")
                else
                    rewardNode:setVisible(false)
                end
            end
        end
        self.info = nil
        return 
    end
    self.info = info
    for k=1, #info do 
        local rewardNode = self.ui["m_rewardNode"..k]
        local picNode = self.ui["m_itemNode"..k]
        local sprSelected = self.ui["m_sprSelected"..k]
        if rewardNode and picNode  then
            rewardNode:setVisible(true)
            picNode:removeAllChildren() 
            local desc = info[k].senderName and getLang("500047", info[k].senderName) or nil
            local itemData = { type = 0, itemId = info[k].goodsId, num=1, newDesc=desc }
            -- itemData, iconNode, iconSize, nameLabel, numLabel, nameWithNum, beTouch, touchParentNode
            LibaoCommonFunc.createItemInfoShow(itemData, picNode, 85, nil, nil, nil, true)
            if MakeController.selectedCakeInfo and MakeController.selectedCakeInfo.giftId== info[k].giftId then 
                sprSelected:setVisible(true)
            else
                sprSelected:setVisible(false)
            end
        end
    end
    for k=#info+1, 4 do
        local rewardNode = self.ui["m_rewardNode"..k]
        if rewardNode then 
            rewardNode:setVisible(false)
        end
    end
end

function WomensDayCakeStoreCell:onEnter()
    dump("WomensDayCakeStoreCell:onEnter+++")
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    registerScriptObserver(self, self.changeSelected, MSG_CAKE_STORE_CELL_TOUCH_CHANGED)
end

function WomensDayCakeStoreCell:onExit()
    dump("WomensDayCakeStoreCell:onExit+++")
    unregisterScriptObserver(self, MSG_CAKE_STORE_CELL_TOUCH_CHANGED)
end

function WomensDayCakeStoreCell:changeSelected()
    for k=1,4 do 
        local sprSelected = self.ui["m_sprSelected"..k]
        if sprSelected then 
            local isSelected = MakeController.selectedCakeInfo and MakeController.selectedCakeInfo.giftId 
                and self.info and self.info[k] and self.info[k].giftId==MakeController.selectedCakeInfo.giftId
            sprSelected:setVisible(isSelected)
        end
    end 
end

function WomensDayCakeStoreCell:onTouchBegan(x, y)
    dump("WomensDayCakeStoreCell:onTouchBegan+++")
    self.touchType = nil
    self.touchNode = nil
    self.touchX = 0
    self.touchY = 0
    if self.info then 
        for k=1, 4 do
            local itemNode = self.ui["m_rewardNode"..k]
            if itemNode and touchInside(itemNode, x, y) then 
                self.touchType = k
                self.touchNode = itemNode
                self.touchX = x
                self.touchY = y
                return true
            end
        end
    else
        for k=1, 4 do
            local itemNode = self.ui["m_rewardNode"..k]
            if itemNode and itemNode:isVisible() and touchInside(itemNode, x, y) then 
                self:showItemGetView(gtblGoodsId.fakeCake)
                break
            end
        end
    end
    return false
end

function WomensDayCakeStoreCell:onTouchMoved(x, y)
    if self.touchType and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 10 then
        self.touchType = nil
        self.touchNode = nil
    end
end

function WomensDayCakeStoreCell:showItemGetView( itemId )
    dump(itemId, "showItemGetView+++")
    MakeController.curReqGoodsId = itemId
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
end 

function WomensDayCakeStoreCell:onTouchEnded(x, y)
    dump("WomensDayCakeStoreCell:onTouchEnded+++")
    MakeController.selectedCakeInfo = nil
    if self.touchType and self.info[self.touchType] and self.touchNode then
        if touchInside(self.touchNode, x, y) then
            local touchItemInfo = self.info[self.touchType]
            dump(touchItemInfo,"onTouchEnded info+++")
            if touchItemInfo then
                MakeController.selectedCakeInfo = touchItemInfo
                CCSafeNotificationCenter:postNotification(MSG_CAKE_STORE_CELL_TOUCH_CHANGED)
            end
        end
        self.touchNode = nil
        self.touchType = nil
    end
end

return WomensDayCakeStoreCell