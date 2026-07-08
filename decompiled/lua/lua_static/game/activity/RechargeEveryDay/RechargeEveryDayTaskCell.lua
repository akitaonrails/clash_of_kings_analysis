local RechargeEveryDayTaskCell = class("RechargeEveryDayTaskCell", function ()
    return CCTableViewCell:new()
end)

-- 119043=白色
-- 119044=绿色
-- 119045=蓝色
-- 119046=紫色
-- 119047=橙色
-- 119048=金色
-- 119049=红色
local function ColorDialog (words)
    local config = {
        white = 119043,
        green = 119044,
        blue = 119045,
        purple = 119046,
        orange = 119047,
        gold = 119048,
        red = 119049
    }
    return config[words] and getLang(config[words]) or words, config[words] ~= nil
end

function RechargeEveryDayTaskCell:create()
    local cell = RechargeEveryDayTaskCell.new()
    Drequire("game.activity.RechargeEveryDay.RechargeEveryDayTaskCell_ui"):create(cell)
    return cell
end

function RechargeEveryDayTaskCell:initSize(num)
    self.ui.m_bgPic:setScaleY(1)
    self.ui.m_iconNodeUp:removeAllChildren()
    self.ui.m_iconNodeDown:removeAllChildren()
    self.ui.m_titleNode:removeAllChildren()
    self.ui.m_btnNode:setPositionY(50)
    self.ui.m_countLabel:setPositionY(120)
    self.ui.m_titleNode:setPositionY(120)
    if num > 5 then
        self.ui.m_bgPic:setScaleY(1.8)
        self.ui.m_countLabel:setPositionY(230)
        self.ui.m_titleNode:setPositionY(230)
        self.ui.m_btnNode:setPositionY(100)
    end
end

function RechargeEveryDayTaskCell:refreshCell(info,idx)    
    local rewardNum = info.rewardNum
    self:initSize(rewardNum)
    local taskTime = tonumber(info.task_time) or 1
    local txtId = info.task_dialog and info.task_dialog or "176953"
    self.rewardId = info.rewardId
    self:setRewardIcon()
    
    self.parent = info.parent
    self.taskId = info.id
    self.jump_type = tonumber(info.task_go_type)
    self.jumpTarget = tostring(info.task_go)
    local process = math.floor(tonumber(info.process) / taskTime)
    local targetNum = math.floor(tonumber(info.targetNum) / taskTime)
    self.ui.m_countLabel:setString(getLang(info.task_dialog,tostring(process),tostring(targetNum)))
    self.state = info.state
    self.btn_show = info.btn_show or "1" --默认配置了跳转
    self.ui.m_getButton:setVisible(true)
    self.ui.m_btnGo:setVisible(false)
    if self.state == 0 then
        self.ui.m_getButton:setEnabled(true)
        if process >= targetNum then            
            self.canGetRwd = true
            self.ui.m_btnLabel:setString(getLang("176036"))     --176036=领取奖励
        else
            self.canGetRwd = false
            if self.btn_show == "1" then
                self.ui.m_getButton:setVisible(false)
                self.ui.m_btnGo:setVisible(true)
                self.ui.m_btnLabel:setString(getLang("152827")) --152827=前往购买
            else
                self.ui.m_getButton:setEnabled(false)
                self.ui.m_btnLabel:setString(getLang("176036")) --176036=领取奖励
            end
        end
    else
        self.ui.m_getButton:setEnabled(false)
        self.ui.m_btnLabel:setString(getLang("9200713"))         --9200713=已发放
    end
end


function RechargeEveryDayTaskCell:setRewardIcon()
    local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
    local rwdData = arrayToLuaTable(rwd)
    
    local function createGoodsIcon(itemId,num,type)        
        local node = cc.Node:create()
        local spr_bg = CCLoadSprite:createSprite("BG_zhuangbeikuang_bai.png")
        CCCommonUtilsForLua:setSpriteMaxSize(spr_bg, 75, false)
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
        LibaoCommonFunc.createItemInfoShow(itemData, goodsNode, 70, nil, nil, num, true)
            
        local label_spr = CCLoadSprite:createSprite("frame_03.png")
        label_spr:setFlipX(true)   
        label_spr:setAnchorPoint(ccp(1,0))
        label_spr:setPosition(ccp(35,-40))
        label_spr:setScaleX(0.5)
        label_spr:setScaleY(0.8)
        node:addChild(label_spr)

        local label1 = CCLabelIF:call("create","")
        label1:call("setString",tostring(num))
        label1:call("setFontSize",20)
        label1:setAnchorPoint(ccp(1,0))
        label1:setPosition(ccp(30,-40))
        node:addChild(label1)
        return node
    end

    local dis_x = 0
    local dis_y = 0
    local total = #rwdData
    for k,v in pairs(rwdData or {}) do
        local itemId = v.value.id
        local num = v.value.num
        local type = v.type
        local node = createGoodsIcon(itemId,num,type)        
        if total > 5 then --两行处理
            if k <= 5 then
                self.ui.m_iconNodeUp:addChild(node)
                node:setPositionX(dis_x)
                dis_x = dis_x + 110
            else                
                self.ui.m_iconNodeDown:addChild(node)
                node:setPositionX(dis_y)
                dis_y = dis_y + 110
            end
        else
            self.ui.m_iconNodeDown:addChild(node)
            node:setPositionX(dis_x)
            dis_x = dis_x + 110
        end        
    end
end

-- 点击前往
function RechargeEveryDayTaskCell:onClickBtnGo()
    self:onGetButtonClick()
end

--点击按钮
function RechargeEveryDayTaskCell:onGetButtonClick()
    if self.state == 1 then
        return
    end
    if self.canGetRwd then
        self.parent:sendFinishTask(self.taskId)

        self.ui.m_getButton:setEnabled(false)
        self.ui.m_btnLabel:setString(getLang("176038"))         --176038=已领取
    else
        PopupViewController:call("removeAllPopupView")
        CCCommonUtilsForLua.jumpToTarget(self.jump_type, self.jumpTarget)
    end
end

return RechargeEveryDayTaskCell