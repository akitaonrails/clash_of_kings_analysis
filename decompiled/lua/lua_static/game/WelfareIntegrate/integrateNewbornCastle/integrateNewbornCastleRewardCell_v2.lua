local integrateNewbornCastleRewardCell_v2 = class("integrateNewbornCastleRewardCell_v2", function()
    return CCTableViewCell:new()
end)
local integrateNewbornCastleRewardCellSize = CCSize(620, 100)
local itemCellSize = cc.size(620, 74)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local colCount = 4 --每行图标数


function integrateNewbornCastleRewardCell_v2.getCellSize(rewardItemNum, beReward)
    local height = 50 + (math.ceil(rewardItemNum/colCount))*(itemCellSize.height) + 60
    if height < integrateNewbornCastleRewardCellSize.height then
        height = integrateNewbornCastleRewardCellSize.height
    end

    return cc.size(integrateNewbornCastleRewardCellSize.width, height)
end

function integrateNewbornCastleRewardCell_v2:create(param)
    -- dump(" integrateNewbornCastleRewardCell_v2:create(param) ~~~~~~~~")
    --初始化界面
    local  proxy = cc.CCBProxy:create()

    
    local ccbiURL = ""
    CCLoadSprite:call("loadDynamicResourceByName", "manual")
    ccbiURL = "ccbi/integrateNewbornCastleRewardCell_v2.ccbi"
    self.m_bIsPad = m_bIsPad
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        print("integrateNewbornCastleRewardCell_v2 loadccb error")
        return false
    end
    self:addChild(nodeccb)
    self.nodeccb = nodeccb
    self.touchFunc = param.touchFunc
    self.parent = param.parent

    self.mainCityLv = FunBuildController:call("getMainCityLv")
    self:refresh(param)
    
    CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("105036")) --105036=领取奖励
    return self
end

function integrateNewbornCastleRewardCell_v2:refresh(param)
    self.itemData = param.itemData
    --9401201=城堡等级达到{0}后可获得
    self.m_lvLabel:setString(getLang("9401201", self.itemData.level))
    local nums = #self.itemData.reward
    self.m_infoListNode:removeAllChildren()

    for i, rewardData in pairs(self.itemData.reward) do
        local baseNode = self:createItemInfo(rewardData)
        self.m_infoListNode:addChild(baseNode)
        baseNode:setTag(i)
        baseNode:setPositionX(((i-1)%colCount) * 90)
        baseNode:setPositionY(0 - math.ceil(i/colCount) * (itemCellSize.height+10))
    end
    local allHeight = math.ceil(nums/colCount) * (itemCellSize.height) + 100
    self.m_okBtn:setPositionY(-allHeight/2)
    self.m_progressLabel:setString(getLang("663510", string.format("%d/%d", self.itemData.curRewardLevel, self.itemData.level))) --663510=进度:{0}
    if self.itemData.level >= self.itemData.curRewardLevel then
        CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("105036")) --105036=领取奖励
        self.m_okBtn:setVisible(true)
        if self.itemData.level > self.itemData.mainCityLv then
            self.m_okBtn:setEnabled(false)
        else
            self.m_okBtn:setEnabled(true)
        end
    else
        CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("101312")) --101312=已领取
        self.m_okBtn:setEnabled(false)
        self.m_okBtn:setVisible(true)
    end

    self.m_sprBG:setContentSize(cc.size(integrateNewbornCastleRewardCellSize.width, allHeight))
    self.nodeccb:setPositionY(allHeight)
end

function integrateNewbornCastleRewardCell_v2:createItemInfo(itemData, baseNode)
    local baseNode = cc.Node:create()
    baseNode:setContentSize(itemCellSize)
    local startX = 50
    local halfItemSizeWidth = 30
    local halfHeight = itemCellSize.height*0.5

    local kuangSize = 80
    -- 物品框
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    itemkuang:setPosition(cc.p(startX, halfHeight))
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, kuangSize, true)
    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    iconNode:setPosition(cc.p(startX, halfHeight))

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(245, 206, 158))
    numLabel:setPosition(cc.p(kuangSize+5, 10))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    numLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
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

    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, kuangSize - 10, nil, numLabel, nil, true, itemkuang, itemkuang)

    return baseNode
end

function integrateNewbornCastleRewardCell_v2:onOkBtnClick()
    if self.itemData.level >= self.itemData.curRewardLevel then
        self.m_okBtn:setEnabled(false)
        self.itemData._callBack(self.itemData)
    end
end

-- 获取引导结点
function integrateNewbornCastleRewardCell_v2:getGuideNode(key)
    if key == "okBtn" then
        return self.m_okBtn
    end
end

return integrateNewbornCastleRewardCell_v2