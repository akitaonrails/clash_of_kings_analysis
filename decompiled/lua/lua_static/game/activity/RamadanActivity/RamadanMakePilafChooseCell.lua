local RamadanMakePilafChooseCell =
    class(
    "RamadanMakePilafChooseCell",
    function()
        return cc.Layer:create()
    end
)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()

function RamadanMakePilafChooseCell:create(idx)
    local ret = RamadanMakePilafChooseCell.new()
    Drequire("game.activity.RamadanActivity.RamadanMakePilafChooseCell_ui"):create(ret)
    ret.controller = require("game.activity.RamadanActivity.FestivalActMakeDumplingsCtr").getInstance()
    return ret
end

function RamadanMakePilafChooseCell:refreshCell(info, idx)
    dump(info, "RamadanMakePilafChooseCell:refreshCell+++")
    self.info = info
    for k = 1, #info do
        local rewardNode = self.ui["m_rewardNode" .. k]
        local picNode = self.ui["m_itemNode" .. k]
        local label = self.ui["m_score" .. k]
        if rewardNode and picNode and label then
            rewardNode:setVisible(true)
            picNode:removeAllChildren()
            local desc = info[k].senderName and getLang("500047", info[k].senderName) or nil
            local itemData = {type = 0, itemId = info[k].goodsId, num = 1, newDesc = desc}
            label:setString(getLang("650037", math.ceil(100 * (60 - info[k].score) / 60)))
            -- itemData, iconNode, iconSize, nameLabel, numLabel, nameWithNum, beTouch, touchParentNode
            LibaoCommonFunc.createItemInfoShow(itemData, picNode, 85, nil, nil, nil, true)

            local levelPicData = self.controller:getLevelPic(info[k].score)
            self.ui["m_nodeLevel"..k]:removeAllChildren()       
            if levelPicData then          
                self.ui["m_nodeLevel"..k]:addChild(CCLoadSprite:call("createSprite",levelPicData[4]))
                --self.ui["m_nodeLevel"..k]:setScale(0.3)
                label:setVisible(false)
            end
        end
    end
    for k = #info + 1, 5 do
        local rewardNode = self.ui["m_rewardNode" .. k]
        if rewardNode then
            rewardNode:setVisible(false)
        end
    end
end

function RamadanMakePilafChooseCell:onEnter()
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
end

function RamadanMakePilafChooseCell:onExit()
end

function RamadanMakePilafChooseCell:onTouchBegan(x, y)
    dump("RamadanMakePilafChooseCell:onTouchBegan+++")
    self.touchType = nil
    self.touchNode = nil
    self.touchX = 0
    self.touchY = 0
    if self.info then
        for k = 1, 5 do
            local itemNode = self.ui["m_rewardNode" .. k]
            if itemNode and touchInside(itemNode, x, y) then
                self.touchType = k
                self.touchNode = itemNode
                self.touchX = x
                self.touchY = y
                return true
            end
        end
    else
        for k = 1, 5 do
            local itemNode = self.ui["m_rewardNode" .. k]
            if itemNode and itemNode:isVisible() and touchInside(itemNode, x, y) then
                self:showItemGetView(gtblGoodsId.fakePilaf)
                break
            end
        end
    end
    return false
end

function RamadanMakePilafChooseCell:onTouchMoved(x, y)
    if self.touchType and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 10 then
        self.touchType = nil
        self.touchNode = nil
    end
end

function RamadanMakePilafChooseCell:showItemGetView(itemId)
    dump(itemId, "showItemGetView+++")
    MakeController.curReqGoodsId = itemId
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
end

function RamadanMakePilafChooseCell:onTouchEnded(x, y)
    dump("RamadanMakePilafChooseCell:onTouchEnded+++")
    MakeController.selectedCakeInfo = nil
    if self.touchType and self.info[self.touchType] and self.touchNode then
        if touchInside(self.touchNode, x, y) then
            local touchItemInfo = self.info[self.touchType]
            dump(touchItemInfo, "onTouchEnded info+++")
            if touchItemInfo then
                PopupViewController:call("removeLastPopupView")
                MakeController:openMailWriteByStoreBagView(gtblGoodsId.fakePilaf, touchItemInfo.activityId, 
                touchItemInfo.senderUid, touchItemInfo.giftId, touchItemInfo.senderName)
            end
        end
        self.touchNode = nil
        self.touchType = nil
    end
end

return RamadanMakePilafChooseCell
