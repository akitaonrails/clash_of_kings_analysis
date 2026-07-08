local GrowthFundRewardCell = class("GrowthFundRewardCell", function()
    return CCTableViewCell:new()
end)
local GrowthFundRewardCellSize = CCSize(640, 100)
local itemCellSize = cc.size(40, 40)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
function GrowthFundRewardCell.getCellSize(rewardItemNum)
    local height = 40 + rewardItemNum*(itemCellSize.height+10) + 20
    if height < GrowthFundRewardCellSize.height then
        height = GrowthFundRewardCellSize.height
    end

    return cc.size(GrowthFundRewardCellSize.width, height)
end

function GrowthFundRewardCell:create(param)
    -- dump(" GrowthFundRewardCell:create(param) ~~~~~~~~")
    --初始化界面
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    CCLoadSprite:call("loadDynamicResourceByName", "manual")
    ccbiURL = "ccbi/GrowthFundRewardCell.ccbi"
    self.m_bIsPad = m_bIsPad
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        -- print("GrowthFundRewardCell loadccb error")
        return false
    end
    self:addChild(nodeccb)
    self.nodeccb = nodeccb
    self.touchFunc = param.touchFunc

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchlayer:setTouchEnabled(true)
    self.m_touchlayer:registerScriptTouchHandler(onTouch)
    self.m_touchlayer:setSwallowsTouches(false)
    self.mainCityLv = FunBuildController:call("getMainCityLv")
    self:refresh(param)
    return self
end

function GrowthFundRewardCell:refresh(param)
    -- dump(param, " GrowthFundRewardCell:refresh(param) ~~~~~~~ 111111111 ~")
    self.itemData = param.itemData
    self.isBuy = param.isBuy
    self.hasGot = param.hasGot
    self.m_btnTxt:setString(getLang("9401188", self.itemData.lv))
    local nums = #self.itemData.reward
    self.m_baseNode:removeAllChildren()

    for i, rewardData in pairs(self.itemData.reward) do
        local baseNode = self:createItemInfo(rewardData)
        self.m_baseNode:addChild(baseNode)
        baseNode:setTag(i)
        baseNode:setPositionY(0 - i * (itemCellSize.height+10))
    end

    local allHeight = nums * (itemCellSize.height + 10) + 60
    self.m_sprBG:setContentSize(cc.size(640, height))
    self.nodeccb:setPositionY(allHeight)
    self.m_buyBtn:setPositionY(0 - allHeight*0.5)

    CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, getLang("138029"))
    if self.isBuy then
        if self.hasGot[self.itemData.lv] then
            self.m_buyBtn:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, getLang("101312"))
        elseif self.mainCityLv >= tonumber(self.itemData.lv) then
            self.m_buyBtn:setEnabled(true)
        else
            self.m_buyBtn:setEnabled(false)
        end
    else
        self.m_buyBtn:setEnabled(false)
    end
end

function GrowthFundRewardCell:createItemInfo(itemData, baseNode)
    local baseNode = cc.Node:create()
    baseNode:setContentSize(cc.size(560, itemCellSize.height+10))
    local startX = 20
    local halfItemSizeWidth = 30
    -- 物品框
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    local halfHeight = itemCellSize.height*0.5
    itemkuang:setPosition(cc.p(startX, halfHeight))
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, itemCellSize.width+6, true)
    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    iconNode:setPosition(cc.p(startX, halfHeight))

    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    nameLabel:setColor(cc.c3b(255, 220, 160))
    nameLabel:setPosition(cc.p(startX + itemCellSize.width, halfHeight))
    nameLabel:setAnchorPoint(cc.p(0, 0.5))
    baseNode:addChild(nameLabel)

    LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, itemCellSize.width, nameLabel, nil, true)
    return baseNode
end


function GrowthFundRewardCell:onTouchBegan(x, y)
    -- dump("GrowthFundRewardCell onTouchBegan")
    self.touchItem = nil
    for i =1, #self.itemData.reward do
        local baseNode = self.m_baseNode:getChildByTag(i)
        local reward = self.itemData.reward[i]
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
    return false
end

function GrowthFundRewardCell:onTouchMoved(x, y)
    -- dump("GrowthFundRewardCell onTouchBegan")
    if self.touchItem then
        if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
            self.touchFunc(false)
            self.touchItem = false
        end
    end
end
function GrowthFundRewardCell:onTouchEnded(x, y)
    -- dump("GrowthFundRewardCell onTouchBegan")
    if self.touchItem then
        self.touchFunc(false)
        self.touchItem = false
    end
end

function GrowthFundRewardCell:onBuyBtnClick()
    if self.isBuy then
        if self.mainCityLv < tonumber(self.itemData.lv) then
            return
        end
    else
        return
    end
    self.m_buyBtn:setEnabled(false)
    GrowthFundController:getRewardData(self.itemData)
end

return GrowthFundRewardCell