-- @Author:fenghaibin 
-- @Date: 2021-03-25
-- @Description: 点石成金 回收Cell

local GoldenTouchRecycleCell = class("GoldenTouchRecycleCell", cc.TableViewCell)

function GoldenTouchRecycleCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"GoldenTouchRecycleCell.ccbi",0,nil,true,nil)
    self:initCell()
end

function GoldenTouchRecycleCell:initCell()
	local touchLayer = cc.Layer:create()
    local function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:addChild(touchLayer)
    touchLayer:setTouchEnabled(true)
    touchLayer:registerScriptTouchHandler(onTouch)
    touchLayer:setSwallowsTouches(false)
    self._touchLayer = touchLayer
    return true
end

function GoldenTouchRecycleCell:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.GoldenTouch.GoldenTouchMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function GoldenTouchRecycleCell:refreshCell( itemData, idx )
    if table.isNilOrEmpty(itemData) then
        return
    end
    if not self.selectEvent then
        self.selectEvent = itemData.selectEvent
    end
    self.m_idx = idx
    self.m_itemData = itemData
    local goods_icon = cc.Node:create()
    local v = {
        type = "7",
        value = {
            id = itemData.itemId,
            num = itemData.itemNum
        }
    }
    LibaoCommonFunc.createRewardItemInfo(v, goods_icon, 88, nil, self.ui.m_pItemLabel, nil, false)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(goods_icon)
    local nowNum = self:getMgrIns():getItemCount(self.m_itemData.itemId)
    self.ui.m_allInSpr:setVisible(nowNum == self.m_itemData.inRecycleNum)
end

function GoldenTouchRecycleCell:getItemId()
    return self.m_itemData.itemId
end

function GoldenTouchRecycleCell:getCurCanUse()
    local parentIns = self.m_itemData.parentIns
    local grade = self.m_itemData.oneGrade
    local max_num = math.floor((parentIns.m_maxGrade - parentIns.m_curGrade) / tonumber(grade))
    local cur_num = self:getMgrIns():getItemCount(self.m_itemData.itemId) - self.m_itemData.inRecycleNum
    return max_num > cur_num and cur_num or max_num, cur_num == 0
end

function GoldenTouchRecycleCell:onTouchBegan(x, y)
    if touchInside(self.ui.m_touchNode, x, y) and self.m_itemData.parentIns.m_isSelect then
        self.m_touchPoint = ccp(x, y)
        -- self.ui.m_touchNode:runAction(utils.getDelayAction(0.5,function (  )
        --     if self.selectEvent then
        --         self.selectEvent:emit({idx = self.m_idx, itemId = self.m_itemData.itemId})
        --         self.m_touchPoint = nil
        --     end
        -- end))
    end
    return true
end

function GoldenTouchRecycleCell:onTouchMoved(x, y)
    if self.m_touchPoint and ccpDistance(self.m_touchPoint, ccp(x, y)) > 10 then
        self.m_touchPoint = nil
        self.ui.m_touchNode:stopAllActions()
    end
end

function GoldenTouchRecycleCell:onTouchEnded(x, y)
    if self.m_touchPoint then
        self.m_touchPoint = nil
        self.ui.m_touchNode:stopAllActions()
        self:showMulLotteryView()
    end
end

function GoldenTouchRecycleCell:showMulLotteryView()
    local parentIns = self.m_itemData.parentIns
    local cur_can_use, lack_items = self:getCurCanUse()
    local _id = self.m_itemData.itemId
    local _cp = utils.getExtendClass( 'itemComponent' ):create(nil,'1', _id)
    if cur_can_use > 0 then
        local function callback(tnum)
            parentIns.m_useEvent:emit( {itemId = _id, num = tnum} )
        end
        local params = {
            grade = self.m_itemData.oneGrade,
            maxNum = cur_can_use,
            name = _cp:getName(),
            call_func = function ( tnum )
                parentIns.m_useEvent:emit( {itemId = _id, num = tnum} )
            end
        }
        local view = Drequire("game.activity.GoldenTouch.GoldenTouchRecycleConfirm"):create(params)
        PopupViewController:addPopupView(view)
    elseif lack_items then
        -- 9711429=道具不足
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9711429"))
    else
        -- 132235=已达上限
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("132235"))
    end
end

return GoldenTouchRecycleCell