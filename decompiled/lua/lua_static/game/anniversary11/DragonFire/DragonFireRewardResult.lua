local Utils = Drequire('game.formationTrain.utils.Utils')
local iconCellWidth = 120
local col = 4
local MultipleNodeTag = 10001
local BigRewardIconTag = 10002

local DragonFireRewardResult = class("DragonFireRewardResult", function()
    return PopupBaseView:create()
end)

function DragonFireRewardResult:create(params)
    local view = DragonFireRewardResult.new()
    Drequire("game.anniversary11.DragonFire.DragonFireRewardResult_ui"):create(view, 5)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function DragonFireRewardResult:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "AllianceBoxReward_face")
    self.ctrl = require("game.anniversary11.DragonFire.DragonFireController").getInstance()
end

function DragonFireRewardResult:onEnter()
end

function DragonFireRewardResult:onExit()
end

function DragonFireRewardResult:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    return true
end

function DragonFireRewardResult:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        return
    end

    if isTouchInside(self.ui.m_nodeTouch, x, y) then
        return
    end
    self:onCloseBtnClick()
end

function DragonFireRewardResult:initView(params)
    self:call("setModelLayerOpacity", 0)

    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

    self.ui.m_lblRwdTitle:setString(getLang("102139"))
    self.ui.m_lblClickTips:setString(getLang("53142828"))
    self.ui.m_lblClickTips:setPositionY(150)


    self.m_arrReward = params or {}

    local spine1 = self:createAnimation("sk_AllianceBoxReward_ani1.atlas", "AllianceBoxReward_ani1.json")
    if spine1 then
        self.ui.m_nodeAni1:addChild(spine1)
        spine1:setAnimation(0, "animation", true)
    end

    local spine2 = self:createAnimation("sk_AllianceBoxReward_ani2.atlas", "AllianceBoxReward_ani2.json")
    if spine2 then
        self.ui.m_nodeAni2:addChild(spine2)
        spine2:setAnimation(0, "animation", true)
        self.ui.m_sprHeadBg:setVisible(false)
    else
        self.ui.m_sprHeadBg:setVisible(true)
    end

    local colNum = col
    if #self.m_arrReward > 0 and #self.m_arrReward < col then
        colNum = #self.m_arrReward
    end
    self.ui.m_nodeList:setContentSize(cc.size((iconCellWidth + 5) * colNum, self.ui.m_nodeList:getContentSize().height))

    self.m_gridView = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})
    self.m_gridView:reloadData()

    return true
end

function DragonFireRewardResult:gridAtIndex(tab, idx)
    local dataIdx = idx + 1
    if dataIdx > #self.m_arrReward then
        return
    end

    local cell = tab:dequeueGrid()
    if not cell then
        cell = self:createItemNode(self.m_arrReward[dataIdx])
    else
        self:refreshItemNode(cell, self.m_arrReward[dataIdx])
    end
    return cell
end

function DragonFireRewardResult:numberOfCellsInTableView(tab)
    return math.ceil(#self.m_arrReward / col)
end

function DragonFireRewardResult:numberOfGridsInCell(tab)
    return col
end

function DragonFireRewardResult:gridSizeForTable(tab, idx)
    return iconCellWidth + 5, iconCellWidth + 5
end

function DragonFireRewardResult:createAnimation(atlasName, jsonName)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. atlasName
    local json = rootPath .. "skinparticle/" .. jsonName

    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then
            return animationObj
        end
    end
    return nil
end

function DragonFireRewardResult:createItemNode(reward)
    local baseNode = cc.Node:create()
    local nodeSize = cc.size(iconCellWidth, iconCellWidth)
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    itemkuang:setPosition(cc.p(nodeSize.width / 2, nodeSize.height / 2))
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth - 10, true)

    local iconNode = cc.Node:create()
    iconNode:setPosition(cc.p(nodeSize.width / 2, nodeSize.height / 2))
    iconNode:setTag(2)
    baseNode:addChild(iconNode)

    local bg = CCLoadSprite:call("createScale9Sprite", "frame_03.png")
    bg:setAnchorPoint(cc.p(0, 0))
    bg:setContentSize(cc.size(176, 22))
    local scale = iconCellWidth / bg:getContentSize().width
    bg:setScaleX(-scale)
    bg:setPosition(cc.p(nodeSize.width - 12, 12))
    baseNode:addChild(bg)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0, 0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(nodeSize.width - 15, 12))
    numLabel:setAnchorPoint(cc.p(1, 0))
    numLabel:setTag(4)
    baseNode:addChild(numLabel)

    self:refreshItemNode(baseNode, reward)

    return baseNode
end

function DragonFireRewardResult:refreshItemNode(node, reward)
    local iconNode = node:getChildByTag(2)
    local numLabel = node:getChildByTag(4)
    node:removeChildByTag(MultipleNodeTag)
    node:removeChildByTag(BigRewardIconTag)

    local displayReward = self:getDisplayReward(reward)
    LibaoCommonFunc.createRewardItemInfo(displayReward, iconNode, iconCellWidth * 0.80, nil, numLabel, nil, true)
    self:addBigRewardIcon(node, reward)
    self:addMultipleNode(node, reward)
end

function DragonFireRewardResult:getDisplayReward(reward)
    local displayReward = {
        type = reward.type,
        value = {},
    }

    for k, v in pairs(reward.value or {}) do
        displayReward.value[k] = v
    end

    local multiple = tonumber(displayReward.value.multiple) or 1
    local addNum = tonumber(displayReward.value.rewardAdd or displayReward.value.num or displayReward.value.count) or 0
    if multiple > 1 then
        displayReward.value.num = tostring(math.floor(addNum / multiple))
        displayReward.value.count = displayReward.value.num
        displayReward.value.rewardAdd = nil
    end

    return displayReward
end

function DragonFireRewardResult:addMultipleNode(node, reward)
    local multiple = tonumber(reward and reward.value and reward.value.multiple) or 1
    if multiple <= 1 then
        return
    end

    local multipleNode = self.ctrl:createMultipleNode(multiple, "right")
    if not multipleNode then
        return
    end

    multipleNode:setTag(MultipleNodeTag)
    multipleNode:setScale(0.26)
    multipleNode:setPosition(cc.p(iconCellWidth, iconCellWidth - 12))
    node:addChild(multipleNode, 10)
end

function DragonFireRewardResult:addBigRewardIcon(node, reward)
    local special = tostring(reward and reward.value and reward.value.special or "") == "1"
    if not special then
        return
    end

    local bigRewardIcon = CCLoadSprite:createSprite("DragonFire_bigReward.png")
    if not bigRewardIcon then
        return
    end

    bigRewardIcon:setTag(BigRewardIconTag)
    bigRewardIcon:setAnchorPoint(cc.p(0.5, 0.5))
    bigRewardIcon:setScale(0.7)
    bigRewardIcon:setPosition(cc.p(iconCellWidth-20, iconCellWidth - 15))
    node:addChild(bigRewardIcon, 10)
end

function DragonFireRewardResult:onCloseBtnClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call("closeSelf")
end

return DragonFireRewardResult
