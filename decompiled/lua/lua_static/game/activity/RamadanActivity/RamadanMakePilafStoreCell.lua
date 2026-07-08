local RamadanMakePilafStoreCell = class("RamadanMakePilafStoreCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()

function RamadanMakePilafStoreCell:create(idx)
    local ret = RamadanMakePilafStoreCell.new()
    Drequire("game.activity.RamadanActivity.RamadanMakePilafStoreCell_ui"):create(ret)
    ret.controller = require("game.activity.RamadanActivity.FestivalActMakeDumplingsCtr").getInstance()
    return ret
end

 -- "RamadanMakePilafStoreCell:refreshCell+++" = {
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
function RamadanMakePilafStoreCell:refreshCell(info , idx)
    -- dump(info,"RamadanMakePilafStoreCell:refreshCell+++")
    self.ui.m_sprJia:setVisible(idx==0)
    self.ui.m_scoreBg1:setVisible(idx~=0)
    self.ui.m_score1:setVisible(idx~=0)
    self.info = info
    for k=1, #info do 
        local rewardNode = self.ui["m_rewardNode"..k]
        local picNode = self.ui["m_itemNode"..k]
        local sprSelected = self.ui["m_sprSelected"..k]
        local label = self.ui["m_score"..k]
        if rewardNode and picNode and label then
            rewardNode:setVisible(true)
            picNode:removeAllChildren()
           
            self.ui["m_nodeLevel"..k]:removeAllChildren()
            if info[k] == "+" then
            else
                local desc = info[k].senderName and getLang("500047", info[k].senderName) or nil
                local itemData = { type = 0, itemId = gtblGoodsId.fakePilaf, num=1 }
                label:setString(getLang("650037", math.ceil(100 * (60 - info[k].score)/ 60)))
                -- itemData, iconNode, iconSize, nameLabel, numLabel, nameWithNum, beTouch, touchParentNode
                LibaoCommonFunc.createItemInfoShow(itemData, picNode, 98, nil, nil, nil, true)
                if MakeController.selectedCakeInfo and MakeController.selectedCakeInfo.giftId== info[k].giftId then 
                    sprSelected:setVisible(true)
                else
                    sprSelected:setVisible(false)
                end
                ---制作饺子添加
                if  self.controller:getLevelPic(info[k].score) then
                   
                    local pic = self.controller:getLevelPic(info[k].score)[4]
                    self.ui["m_nodeLevel"..k]:addChild(CCLoadSprite:call("createSprite",pic))        
                    --self.ui["m_nodeLevel"..k]:setScale(0.3)
                    label:setVisible(false)
                end
            end
        end
    end
    for k=#info+1, 5 do
        local rewardNode = self.ui["m_rewardNode"..k]
        if rewardNode then 
            rewardNode:setVisible(false)
        end
    end
end

function RamadanMakePilafStoreCell:onEnter()
    -- dump("RamadanMakePilafStoreCell:onEnter+++")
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

function RamadanMakePilafStoreCell:onExit()
    -- dump("RamadanMakePilafStoreCell:onExit+++")
    unregisterScriptObserver(self, MSG_CAKE_STORE_CELL_TOUCH_CHANGED)
end

function RamadanMakePilafStoreCell:changeSelected()
    for k=1,5 do 
        local sprSelected = self.ui["m_sprSelected"..k]
        if sprSelected then 
            local isSelected = MakeController.selectedCakeInfo and MakeController.selectedCakeInfo.giftId 
                and self.info and self.info[k] and self.info[k].giftId==MakeController.selectedCakeInfo.giftId
            sprSelected:setVisible(isSelected)
        end
    end 
end

function RamadanMakePilafStoreCell:onTouchBegan(x, y)
    -- dump("RamadanMakePilafStoreCell:onTouchBegan+++")
    self.touchType = nil
    self.touchNode = nil
    self.touchX = 0
    self.touchY = 0
    if self.info then 
        for k=1, 5 do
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
        for k=1, 5 do
            local itemNode = self.ui["m_rewardNode"..k]
            if itemNode and itemNode:isVisible() and touchInside(itemNode, x, y) then 
                self:showItemGetView(gtblGoodsId.fakePilaf)
                break
            end
        end
    end
    return false
end

function RamadanMakePilafStoreCell:onTouchMoved(x, y)
    if self.touchType and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 10 then
        self.touchType = nil
        self.touchNode = nil
    end
end

function RamadanMakePilafStoreCell:showItemGetView( itemId )
    -- dump(itemId, "showItemGetView+++")
    MakeController.curReqGoodsId = itemId
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
end 

function RamadanMakePilafStoreCell:onTouchEnded(x, y)
    -- dump("RamadanMakePilafStoreCell:onTouchEnded+++")
    MakeController.selectedCakeInfo = nil
    if self.touchType and self.info[self.touchType] and self.touchNode then
        if touchInside(self.touchNode, x, y) then
            if self.touchType == 1 and self.ui.m_sprJia:isVisible() then
                -- 跳转请求帮助
                MakeController:reqHelpMakexxx({
                    ["goodsId"] = gtblGoodsId.fakePilaf,
                    ["dialog1"] = "110246",
                    ["dialog2"] = "500042",
                    ["msgKey"] = "reqHelpMakePilaf",
                })
                return
            end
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

return RamadanMakePilafStoreCell
