local integrateGrowthFundRewardCellNew = class("integrateGrowthFundRewardCellNew", function()
    return CCTableViewCell:new()
end)
local integrateGrowthFundRewardCellNewSize = CCSize(610, 100)
local itemCellSize = cc.size(610, 74)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
function integrateGrowthFundRewardCellNew.getCellSize(rewardItemNum, beReward)
    local height = 50 + rewardItemNum*(itemCellSize.height) + 10
    if height < integrateGrowthFundRewardCellNewSize.height then
        height = integrateGrowthFundRewardCellNewSize.height
    end

    if beReward then
        height = height + 80
    end

    return cc.size(integrateGrowthFundRewardCellNewSize.width, height)
end

function integrateGrowthFundRewardCellNew:create(param)
    -- dump(" integrateGrowthFundRewardCellNew:create(param) ~~~~~~~~")
    --初始化界面
    local  proxy = cc.CCBProxy:create()

    local ccbiURL = ""
    CCLoadSprite:call("loadDynamicResourceByName", "manual")
    ccbiURL = "ccbi/integrateGrowthFundRewardCellNew.ccbi"
    self.m_bIsPad = m_bIsPad
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        print("integrateGrowthFundRewardCellNew loadccb error")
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
    if self.mainCityLv >= 30 then
		self.mainCityLv = self.mainCityLv + FunBuildController:call("getMainCityHonorLv")
	end
    self:refresh(param)
    
    CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("105036"))
    return self
end

function integrateGrowthFundRewardCellNew:refresh(param)
    self.itemData = param.itemData
    self.isBuy = GrowthFundController:getIsBuy()

    self.m_lvLabel:setString(getLang("9401188", self.itemData.lv))
    local nums = #self.itemData.reward
    self.m_infoListNode:removeAllChildren()

    for i, rewardData in pairs(self.itemData.reward) do
        local baseNode = self:createItemInfo(rewardData)
        self.m_infoListNode:addChild(baseNode)
        baseNode:setTag(i)
        baseNode:setPositionY(0 - i * (itemCellSize.height))
    end
    local allHeight = nums * (itemCellSize.height) + 60

    self.m_okBtn:setVisible(false)
    self.m_layerStatus:setVisible(false)
    if self.isBuy then
        allHeight = allHeight + 80
        self.m_layerStatus:setVisible(true)
        if self.mainCityLv >= tonumber(self.itemData.lv) then
            self.m_lblStatus:setString(getLang("140238"))
            self.m_lblStatus:setColor(cc.c3b(147,147,147))
        else
            self.m_lblStatus:setString(getLang("133088"))
            self.m_lblStatus:setColor(cc.c3b(150,58,58))
        end
    else
        self.m_layerStatus:setVisible(false)
    end

    self.m_okBtn:setPositionY(-allHeight+50)
    self.m_layerStatus:setPositionY(-allHeight+50)
    self.m_sprBG:setContentSize(cc.size(integrateGrowthFundRewardCellNewSize.width, allHeight))
    self.nodeccb:setPositionY(allHeight)
end

function integrateGrowthFundRewardCellNew:createItemInfo(itemData, baseNode)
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
    numLabel:setPosition(cc.p(itemCellSize.width - startX - 30, halfHeight))
    numLabel:setAnchorPoint(cc.p(0.5, 0.5))
    numLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    baseNode:addChild(numLabel)

    -- LibaoCommonFunc.createItemInfoShow(itemData, iconNode, kuangSize - 10, nameLabel, numLabel)
    LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, kuangSize - 10, nameLabel, numLabel, false)
    return baseNode
end


function integrateGrowthFundRewardCellNew:onTouchBegan(x, y)
    -- dump("integrateGrowthFundRewardCellNew onTouchBegan")
    self.touchItem = nil

    if touchInside(self.parent, x, y) then
        for i =1, #self.itemData.reward do
            local baseNode = self.m_infoListNode:getChildByTag(i)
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
    end
    return false
end

function integrateGrowthFundRewardCellNew:onTouchMoved(x, y)
    -- dump("integrateGrowthFundRewardCellNew onTouchBegan")
    if self.touchItem then
        if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
            self.touchFunc(false)
            self.touchItem = false
        end
    end
end
function integrateGrowthFundRewardCellNew:onTouchEnded(x, y)
    -- dump("integrateGrowthFundRewardCellNew onTouchBegan")
    if self.touchItem then
        self.touchFunc(false)
        self.touchItem = false
    end
end

function integrateGrowthFundRewardCellNew:onOkBtnClick()
    
end

return integrateGrowthFundRewardCellNew