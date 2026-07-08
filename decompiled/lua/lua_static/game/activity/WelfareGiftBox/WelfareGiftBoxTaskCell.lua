-- 福利礼盒 任务页面Cell

local WelfareGiftBoxTaskCell = class("WelfareGiftBoxTaskCell", function()
    return cc.Layer:create()
end)

function WelfareGiftBoxTaskCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"WelfareGiftBoxTaskCell.ccbi",0,nil,true,
    {"onClickGetTask", "onClickGetReward"})
end

function WelfareGiftBoxTaskCell:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.WelfareGiftBox.WelfareGiftBoxMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function WelfareGiftBoxTaskCell:refreshCell( info, idx )
    self.info = info
    self.idx = idx
    self.taskId = info.id
    self.rewardId = info.task_reward
    self.ui.m_title:setString(getLang(info.task_name, info.target_num or ""))
    self.ui.m_taskDes:setString(string.format("%s/%s", info.cur or "0", info.target or "0"))
    self.ui.m_lblTaskFinish:setString(getLang("9461630"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetTask, getLang("9461628")) 
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("9461629"))  
    self.ui.m_btnGetTask:setVisible(atoi(info.cur) < atoi(info.target))
    self.ui.m_btnGetReward:setVisible(atoi(info.cur) >= atoi(info.target) and info.status == "0")
    self.ui.m_lblTaskFinish:setVisible(atoi(info.cur) >= atoi(info.target) and info.status == "1")
    self:setRewardIcon()
end

function WelfareGiftBoxTaskCell:onClickGetTask()
    local tp = self.info.task_go_type
    local tid = self.info.task_go
    if tid == "" or tid == nil then
        tid ="0"
    end
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(tp,tid)
end

function WelfareGiftBoxTaskCell:onClickGetReward()
    self:getMgrIns():reqTaskReward(self.taskId)
end

function WelfareGiftBoxTaskCell:setRewardIcon()
    local rewardData = {}
    local function doRefresh() 
        self.ui.m_listNode:removeAllChildren()
        local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
        local rwdData = arrayToLuaTable(rwd)
        local count = #rwdData
        if count == 0 then
            GlobalData:call("checkAndRequestRewardData", self.rewardId)
        end
        
        local function createGoodsIcon(itemId,num,type)        
            local node = cc.Node:create()
            local spr_bg = CCLoadSprite:createSprite("BG_zhuangbeikuang_bai.png")
            node:addChild(spr_bg)
            local goodsNode = cc.Node:create()
            node:addChild(goodsNode)
            local itemData = {}
            if tonumber(type) == RewardTypeConfig.R_EQUIP then
                itemData.type = 1 --装备
            elseif tonumber(type) == RewardTypeConfig.R_DRAGON_SKILL_ID then
                itemData.type = 2 --龙技能
            else
                itemData.type = 0 --道具
            end
            itemData.itemId = itemId
            itemData.desScale = 1
            itemData.num = num
            LibaoCommonFunc.createItemInfoShow(itemData, goodsNode, 92, nil, nil, num, true)
                
            local label_spr = CCLoadSprite:createSprite("frame_03.png")
            label_spr:setFlipX(true)   
            label_spr:setAnchorPoint(ccp(1,0))
            label_spr:setPosition(ccp(45,-45))
            CCCommonUtilsForLua:setSpriteMaxSize(label_spr, 110, false)
            node:addChild(label_spr)
    
            local label1 = CCLabelIF:call("create","")
            label1:call("setString",tostring(num))
            label1:call("setFontSize",20)
            label1:setAnchorPoint(ccp(1,0))
            label1:setPosition(ccp(43,-45))
            node:addChild(label1)
            return node
        end
    
        local scrollView = cc.ScrollView:create()
        local viewSize = self.ui.m_listNode:getContentSize()
        viewSize = CCSize(viewSize.width, viewSize.height)
        scrollView:setViewSize(viewSize)
        scrollView:setPosition(CCPoint(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        self.ui.m_listNode:addChild(scrollView)
    
        local dis_x = 30
        local dis_y = 30
        for k,v in pairs(rewardData or {}) do
            local itemId = v.value.id
            local num = v.value.num
            local type = v.type
            local node = createGoodsIcon(itemId,num,type)        
            scrollView:addChild(node)
            node:setPositionX(dis_x)
            node:setScale(0.6)
            node:setPositionY(dis_y)
            dis_x = dis_x + 65   
        end
    
        scrollView:setContentSize(cc.size(dis_x, viewSize.height))
        scrollView:setContentOffset(cc.p(0, 0))
    end

    XEvtTimer:getRewardById(self.rewardId, function(rwdData)
        rewardData = rwdData
        doRefresh()
    end)
end

return WelfareGiftBoxTaskCell