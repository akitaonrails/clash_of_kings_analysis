
-------------------------------------------- ConsumeActivityRewardCellEx Start --------------------------------------------
local ConsumeActivityRewardCellEx = class("ConsumeActivityRewardCellEx", function()
    return cc.Layer:create()
end)

ConsumeActivityRewardCellEx.m_bgHeight = 130
local icon_size = 80

function ConsumeActivityRewardCellEx:create(idx)
    local ret = ConsumeActivityRewardCellEx.new()
    Drequire("game.activity.consumePointEx.ConsumeActivityRewardCellEx_ui"):create(ret)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret.ui.m_touchlayer:setTouchEnabled(true)
    ret.ui.m_touchlayer:registerScriptTouchHandler(onTouch)
    ret.ui.m_touchlayer:setSwallowsTouches(false)

    return ret
end

function ConsumeActivityRewardCellEx:refreshCell(info , idx)
    -- dump(info, "ConsumeActivityRewardCellEx:refreshCell+++",10)
    self.m_idx = tonumber(info.level)
    self.touchFunc = info.touchFunc
    self.parent = info.parent
    -- 修改为自动领奖
    if tonumber(info.costPoint) < tonumber(info.rewardMax) then -- 未完成115306
        self.ui.m_buyTxt:setString(getLang("115306"))
    else
        self.ui.m_buyTxt:setString(getLang("140556"))
    end
    
    self.ui.m_baseNode:removeAllChildren()
	self.ui.m_btnTxt:setString(getLang("140553" ,info.level, info.rewardMax))
    self.reward = info.costReward.reward
    self.cellNode = {}
	for k,v in pairs(info.costReward.reward) do
        if tonumber(v.type) == 5 then
            self:addLabel(v.type , nil , v.value, k)
        elseif tonumber(v.type) == 7 then
            self:addLabel(v.type , v.value.id, v.value.num, k)    
        end
    end
end

function ConsumeActivityRewardCellEx:onEnter()
end

function ConsumeActivityRewardCellEx:onExit()
end

function ConsumeActivityRewardCellEx:addLabel( itemType, id ,num, k)
    local halfHeight = icon_size*0.5
    local cellNode = cc.Node:create()
    cellNode:setAnchorPoint(cc.p(1, 1))
    cellNode:setContentSize(cc.size(icon_size, icon_size))
    local posx = 85 + 100*((k-1)%5)
    local posy = 5-(math.ceil(k/5)-1)*80
    cellNode:setPosition(posx, posy)

    self.ui.m_baseNode:addChild(cellNode)
    local iconBg = CCLoadSprite:call("createSprite","icon_kuang.png")
    iconBg:setScale(0.8)
    iconBg:setPosition(icon_size/2,icon_size/2)
    cellNode:addChild(iconBg)
    local iconNode = cc.Node:create()
    if tonumber(itemType) == 7 then
        CCCommonUtilsForLua:call("createGoodsIcon", tonumber(id), iconNode, CCSizeMake(icon_size, icon_size))
        iconNode:setPosition(iconBg:getPosition())
        cellNode:addChild(iconNode)
    elseif tonumber(itemType) == 5 then
        local goldSpr = CCLoadSprite:call("createSprite", "ui_gold.png")
        cellNode:addChild(goldSpr)
    end

    local itemName = CCCommonUtilsForLua:call("getNameById", tostring(id))
    if tonumber(itemType) == 5 then
        itemName = getLang("151412")
    end
    
    local label_bg = CCLoadSprite:call("createSprite", "W_tongyongjianbian01.png")
    label_bg:setAnchorPoint(1,0)
    label_bg:setColor(cc.c3b(0,0,0))
    label_bg:setFlipX(true)
    label_bg:setPosition(icon_size,0)
    cellNode:addChild(label_bg)

    local label1 = cc.Label:createWithSystemFont("x"..tostring(num), "Helvetica", 18, cc.size(0,0))
    label1:setAnchorPoint(cc.p(1,0))
    label1:setPosition(icon_size,0)
    cellNode:addChild(label1)

    self.cellNode[k] = cellNode
end

function ConsumeActivityRewardCellEx:onTouchBegan(x, y)
    -- dump(self.reward, "ConsumeActivityRewardCellEx onTouchBegan")
    self.touchItem = nil
    if touchInside(self.parent, x, y) then
        for k, reward in pairs(self.reward) do
            local baseNode = self.cellNode[k]
            if reward and tonumber(reward.type) == RewardTypeConfig.R_GOODS then
                if touchInside(baseNode, x, y) then
                    self.touch_x = x
                    self.touch_y = y
                    self.touchItem = reward
                    local newPos = self:convertToNodeSpace(cc.p(x, y))
                    self.touchFunc(true, self.touchItem, x, y)
                    return true
                end
            end
        end
    end
    return false
end

function ConsumeActivityRewardCellEx:onTouchMoved(x, y)
    -- dump("ConsumeActivityRewardCellEx onTouchBegan")
    if self.touchItem then
        if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
            self.touchFunc(false)
            self.touchItem = false
        end
    end
end
function ConsumeActivityRewardCellEx:onTouchEnded(x, y)
    -- dump("ConsumeActivityRewardCellEx onTouchBegan")
    if self.touchItem then
        self.touchFunc(false)
        self.touchItem = false
    end
end
-------------------------------------------- ConsumeActivityRewardCellEx End --------------------------------------------

return ConsumeActivityRewardCellEx