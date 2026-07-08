local integrateNewbornCastleRewardCell = class("integrateNewbornCastleRewardCell", function()
    return CCTableViewCell:new()
end)
local integrateNewbornCastleRewardCellSize = CCSize(580, 100)
local itemCellSize = cc.size(580, 74)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
function integrateNewbornCastleRewardCell.getCellSize(rewardItemNum, beReward)
    local height = 50 + rewardItemNum*(itemCellSize.height) + 10
    if height < integrateNewbornCastleRewardCellSize.height then
        height = integrateNewbornCastleRewardCellSize.height
    end

    if beReward then
        height = height + 80
    end

    return cc.size(integrateNewbornCastleRewardCellSize.width, height)
end

function integrateNewbornCastleRewardCell:create(param)
    -- dump(" integrateNewbornCastleRewardCell:create(param) ~~~~~~~~")
    --初始化界面
    local  proxy = cc.CCBProxy:create()

    
    local ccbiURL = ""
    CCLoadSprite:call("loadDynamicResourceByName", "manual")
    ccbiURL = "ccbi/integrateNewbornCastleRewardCell.ccbi"
    self.m_bIsPad = m_bIsPad
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        print("integrateNewbornCastleRewardCell loadccb error")
        return false
    end
    self:addChild(nodeccb)
    self.nodeccb = nodeccb
    self.touchFunc = param.touchFunc
    self.parent = param.parent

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
    
    CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("105036")) --105036=领取奖励
    return self
end

function integrateNewbornCastleRewardCell:refresh(param)
    self.rewardAddRate = param.rewardAddRate
    self.itemData = param.itemData
    --9401201=城堡等级达到{0}后可获得
    self.m_lvLabel:setString(getLang("9401201", self.itemData.level))
    local nums = #self.itemData.reward
    self.m_infoListNode:removeAllChildren()

    for i, rewardData in pairs(self.itemData.reward) do
        local baseNode = self:createItemInfo(rewardData)
        self.m_infoListNode:addChild(baseNode)
        baseNode:setTag(i)
        baseNode:setPositionY(0 - i * (itemCellSize.height))
    end
    local allHeight = nums * (itemCellSize.height) + 60

    if self.itemData.level >= self.itemData.curRewardLevel then
        self.m_okBtn:setVisible(true)
        self.m_okBtn:setPositionY(-allHeight-30)
        allHeight = allHeight + 80
        if self.itemData.level > self.itemData.mainCityLv then
            self.m_okBtn:setEnabled(false)
        else
            self.m_okBtn:setEnabled(true)
        end
    else
        self.m_okBtn:setVisible(false)
    end

    self.m_sprBG:setContentSize(cc.size(integrateNewbornCastleRewardCellSize.width, allHeight))
    -- self:setContentSize(cc.size(integrateNewbornCastleRewardCellSize.width, height))
    self.nodeccb:setPositionY(allHeight)
end

function integrateNewbornCastleRewardCell:createItemInfo(itemData, baseNode)
    local baseNode = cc.Node:create()
    baseNode:setContentSize(itemCellSize)
    local startX = 50
    local halfItemSizeWidth = 30
    local halfHeight = itemCellSize.height*0.5

    -- 底框
    local itemkuang = CCLoadSprite:call("createSprite", "new_title_bg.png")
    baseNode:addChild(itemkuang)
    itemkuang:setPosition(cc.p(itemCellSize.width*0.5, halfHeight))
    itemkuang:setScaleX(1.8)
    itemkuang:setScaleY(0.8)

    local kuangSize = 68
    -- 物品框
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    itemkuang:setPosition(cc.p(startX, halfHeight))
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, kuangSize, true)
    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    iconNode:setPosition(cc.p(startX, halfHeight))

    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    nameLabel:setColor(cc.c3b(245, 206, 158))
    nameLabel:setPosition(cc.p(itemCellSize.width*0.5, halfHeight))
    nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
    nameLabel:setDimensions(350, 0)
    baseNode:addChild(nameLabel)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(245, 206, 158))
    numLabel:setPosition(cc.p(itemCellSize.width - startX, halfHeight))
    numLabel:setAnchorPoint(cc.p(0.5, 0.5))
    numLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    -- numLabel:setDimensions(350, 50)
    baseNode:addChild(numLabel)

    local showAddRate = CCCommonUtilsForLua:isFunOpenByKey("show_reward_add_rate")
    if showAddRate and self.rewardAddRate and self.rewardAddRate[itemData.itemId] then
        local rateSpr = CCLoadSprite:createSprite("manual_new.png")   
        rateSpr:setPosition(ccp(startX-15, halfHeight+15))
        rateSpr:setScaleX(0.5)
        rateSpr:setScaleY(0.5)
        baseNode:addChild(rateSpr)

        local rateLabel = CCLabelIF:call("create","")
        rateLabel:call("setString", "100%")
        rateLabel:call("setFontSize",12)
        rateLabel:setPosition(ccp(startX-20, halfHeight+20))
        rateLabel:setRotation(-45)
        baseNode:addChild(rateLabel)
    end

    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, kuangSize - 10, nameLabel, numLabel)
    return baseNode
end


function integrateNewbornCastleRewardCell:onTouchBegan(x, y)
    -- dump("integrateNewbornCastleRewardCell onTouchBegan")
    self.touchItem = nil

    if touchInside(self.parent, x, y) then
        for i =1, #self.itemData.reward do
            local baseNode = self.m_infoListNode:getChildByTag(i)
            local reward = self.itemData.reward[i]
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

function integrateNewbornCastleRewardCell:onTouchMoved(x, y)
    -- dump("integrateNewbornCastleRewardCell onTouchBegan")
    if self.touchItem then
        if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
            self.touchFunc(false)
            self.touchItem = false
        end
    end
end
function integrateNewbornCastleRewardCell:onTouchEnded(x, y)
    -- dump("integrateNewbornCastleRewardCell onTouchBegan")
    if self.touchItem then
        self.touchFunc(false)
        self.touchItem = false
    end
end

function integrateNewbornCastleRewardCell:onOkBtnClick()
    if self.itemData.level >= self.itemData.curRewardLevel then
        self.m_okBtn:setEnabled(false)
        self.itemData._callBack(self.itemData)
    end
end

-- 获取引导结点
function integrateNewbornCastleRewardCell:getGuideNode(key)
    if key == "okBtn" then
        return self.m_okBtn
    end
end

return integrateNewbornCastleRewardCell