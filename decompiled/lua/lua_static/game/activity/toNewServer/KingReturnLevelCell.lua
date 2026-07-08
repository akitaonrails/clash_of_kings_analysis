
local KingReturnLevelCell = class("KingReturnLevelCell",
    function ()
        return cc.Layer:create()
    end
)
KingReturnLevelCell.__index = KingReturnLevelCell
local cellWidth = 640
local cellHeight = 150
local iconCellWidth = 80
local lineNums = 5
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
function KingReturnLevelCell:create (idx)
    local ret = KingReturnLevelCell.new()
    Drequire("game.activity.toNewServer.KingReturnLevelCell_ui"):create(ret)
    ret:initOffset()
    return ret
end

function KingReturnLevelCell:ctor ()
    self.ctl = ToNewServerController.getInstance()
    self.levelCtl = self.ctl.levelCtl
    -- self.returnGold = self.ctl.returnGold
    -- self.returnExp = self.ctl.returnExp
    -- self.returnVipPoint = self.ctl.returnVipPoint
end

function KingReturnLevelCell:onEnter ()
    local function onRewardReturn (ref)
        if not ref then
            MyPrint("reward is nil")
            return
        end
        local rwdId = ref:getCString()
        if rwdId == "" then
            MyPrint("reward id is lost ")
            return
        end

        if rwdId ~= self.rewardId then return end
        
        local rwd = GlobalData:call("getCachedRewardData", rwdId)
        local m_rwdData = arrayToLuaTable(rwd)
        dump(m_rwdData, "KingReturnLevelCell:onRewardDetailBack")
        self:refreshRewardList(m_rwdData)
        -- dump(self.rewardDict,"self.rewardDict")

        CCSafeNotificationCenter:postNotification('ToNewServerController:refreshFromData')
    end
    local handler = self:registerHandler(onRewardReturn)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, 'MSG_GET_REWARD_DETAIL_BACK')

    local function onClaimed (ref)
        local tbl = dictToLuaTable(ref)
        if tbl.dailyChanged.dayNum == self.info.dayNum then
            self.info.state = tbl.dailyChanged.state
            self:refreshButton()
        end
        if tbl.rewardArray then 
            dump(tbl.rewardArray ,"hxq tbl.rewardArray  is")
            GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.rewardArray), true)
        end
    end
    local handler1 = self:registerHandler(onClaimed)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'got_login_bonus')
end

function KingReturnLevelCell:onExit ()
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'MSG_GET_REWARD_DETAIL_BACK')
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'got_login_bonus')
end

function KingReturnLevelCell:refreshCell (info, idx)
    dump(info, 'KingReturnLevelCell:refreshCell ' .. idx)
    self.info = info
    self.rewardId = info.reward
    self.returnGold = tonumber(info.extraGold)
    self.returnExp = tonumber(info.extraExp)
    self.returnVipPoint = tonumber(info.extraVIPScore)
    local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
    rwdData = arrayToLuaTable(rwd)
    self:refreshRewardList(rwdData)

    local rewardNum = #rwdData + 3
    local offset = 0
    if rewardNum > 0 then
        offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth
    end

    self.ui.m_bg1:setContentSize(cc.size(self.bg1Size.width, self.bg1Size.height + offset))
    self.ui.m_labelTitle:setPositionY(self.namePosY + offset)

    -- if self.returnGold==0 then
        -- self.ui.m_labelTitle:setString(_lang_1('176191', tostring(self.info.target_num)))
    -- else
    --     self.ui.m_labelTitle:setString(_lang_1('176191', tostring(self.info.target_num)).."      ".._lang_1('176192', tostring(self.returnGold))) -- 等级达到{0}级
    -- end
    local dialog = getLang("106036", self.info.dayNum)
    self.ui.m_labelTitle:setString(dialog)
    
    
    self:refreshButton()
end

function KingReturnLevelCell:refreshButton ()
    self.ui.m_getButton:setEnabled(false)
    

    if self.info.state == "2" then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang('164236')) --已领取
    elseif self.info.state == "1" then
        self.ui.m_getButton:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang('164234')) --领取
    elseif self.info.state == "0" then 
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("115306")) --未完成
    end
end

function KingReturnLevelCell:refreshRewardList (rwdData)
    dump(rwdData, 'KingReturnLevelCell:refreshRewardList ' .. self.rewardId)
    -- if not rwdData then return end

    local rewardNum = #rwdData + 3
    local offset = 0
    if rewardNum > 0 then
        offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth
    end
    
    -- 奖励物品
    self.ui.m_iconNode:removeAllChildren()
    local cellOffset = 0

    local speCount = 0
    if tonumber(self.returnGold) > 0 then 
        local itemNode = self:createItemNode("",1)
        local x = iconCellWidth * 0.5 + (speCount) % lineNums * (iconCellWidth + cellOffset)
        local y = self.itemNodeSize.height * 0.5 + offset - math.floor(speCount/lineNums) * (iconCellWidth + cellOffset)
        itemNode:setPosition(cc.p(x, y))
        self.ui.m_iconNode:addChild(itemNode)
        speCount = speCount + 1 
    end
    if tonumber(self.returnExp) > 0 then 
        local itemNode = self:createItemNode("",2)
        local x = iconCellWidth * 0.5 + (speCount) % lineNums * (iconCellWidth + cellOffset)
        local y = self.itemNodeSize.height * 0.5 + offset - math.floor(speCount/lineNums) * (iconCellWidth + cellOffset)
        itemNode:setPosition(cc.p(x, y))
        self.ui.m_iconNode:addChild(itemNode)
        speCount = speCount + 1 
    end
    if tonumber(self.returnVipPoint) > 0 then 
        local itemNode = self:createItemNode("",3)
        local x = iconCellWidth * 0.5 + (speCount) % lineNums * (iconCellWidth + cellOffset)
        local y = self.itemNodeSize.height * 0.5 + offset - math.floor(speCount/lineNums) * (iconCellWidth + cellOffset)
        itemNode:setPosition(cc.p(x, y))
        self.ui.m_iconNode:addChild(itemNode)
        speCount = speCount + 1 
    end

    for i, reward in pairs(rwdData) do
        local itemNode = self:createItemNode(reward,0)
        local x = iconCellWidth * 0.5 + (i-1+speCount) % lineNums * (iconCellWidth + cellOffset)
        local y = self.itemNodeSize.height * 0.5 + offset - math.floor((i - 1 + speCount)/lineNums) * (iconCellWidth + cellOffset)
        itemNode:setPosition(cc.p(x, y))
        self.ui.m_iconNode:addChild(itemNode)
    end
end
--type=0:普通 type=1:金币 type=2:领主经验 type=3:vip点数
function KingReturnLevelCell:createItemNode (reward, type)
    local baseNode = cc.Node:create()

    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)

    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)

    local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
    bg:setContentSize(cc.size(100, 24))
    bg:setPositionY(14-iconCellWidth*0.5)
    baseNode:addChild(bg)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(iconCellWidth*0.5 - 5, 14 - iconCellWidth*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)
    if type == 0 then 
        LibaoCommonFunc.createRewardItemTouchNode({
            reward = reward,
            iconNode = iconNode,
            iconSize = iconCellWidth - 10,
            numLabel = numLabel,
            -- beTouch = true,   默认可以触摸
            touchParentNode = self.info.parent,
            })
    elseif type == 1 then 
        local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 4))
        CCCommonUtilsForLua:setSpriteMaxSize(iconBg, iconCellWidth - 10, true)
        iconNode:addChild(iconBg)
        local icon = CCLoadSprite:call("createSprite", "item406.png", CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, iconCellWidth - 10-4, true)
        iconNode:addChild(icon)
        numLabel:setString(CC_ITOA_K(self.returnGold))

    elseif type == 2 then 
        local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 4))
        CCCommonUtilsForLua:setSpriteMaxSize(iconBg, iconCellWidth - 10, true)
        iconNode:addChild(iconBg)
        local icon = CCLoadSprite:call("createSprite", "item505.png", CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, iconCellWidth - 10-4, true)
        iconNode:addChild(icon)
        numLabel:setString(CC_ITOA_K(self.returnExp))
    elseif type == 3 then 
        local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 4))
        CCCommonUtilsForLua:setSpriteMaxSize(iconBg, iconCellWidth - 10, true)
        iconNode:addChild(iconBg)
        local icon = CCLoadSprite:call("createSprite", "item405.png", CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, iconCellWidth - 10-4, true)
        iconNode:addChild(icon)
        numLabel:setString(CC_ITOA_K(self.returnVipPoint))
    end
    return baseNode
end

function KingReturnLevelCell:initOffset ()
    self.bg1Size = self.ui.m_bg1:getContentSize()
    self.namePosY = self.ui.m_labelTitle:getPositionY()
    self.itemNodeSize = self.ui.m_iconNode:getContentSize()
end

function KingReturnLevelCell:onGetButtonClick ()
    self.ui.m_getButton:setEnabled(false)
    if self.info.state == "1" then
        self.info.state = "2"
        self.levelCtl.tipsNum = self.levelCtl.tipsNum - 1
        CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")
    end
    ToNewServerController.getInstance():getDailyBonus(self.info.dayNum)
    -- self.ctl:claimReward(self.info.task_id)
end

return KingReturnLevelCell

