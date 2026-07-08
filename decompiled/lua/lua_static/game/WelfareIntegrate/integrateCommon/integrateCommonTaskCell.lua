local integrateCommonTaskCell = class("integrateCommonTaskCell",function (  )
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

function integrateCommonTaskCell:create()
    local cell = integrateCommonTaskCell.new()
    Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskCell_ui"):create(cell)
    return cell
end

--[[
"hxq cell info is " = {
    "process"      = 10
    "id"              = "32270106"
    "index"           = "7"
    "rewardId"        = "253519"
    "rewardNum"       = 8
    "targetNum"       = 100
    "target_num"      = "7"
    "task_dialog"     = "9700383"
    "task_dialog_num" = "7"
    "state"           = 0
    "task_go"         = "0"
    "task_go_type"    = "0"
    "themeid"         = "32270001"
    "btn_show"        = "0":没有前往功能 /"1":有前往
}
]]

function integrateCommonTaskCell:initSize(num)
    self.ui.m_bgPic:setScaleY(1)
    self.ui.m_iconNodeUp:removeAllChildren()
    self.ui.m_iconNodeDown:removeAllChildren()
    self.ui.m_titleNode:removeAllChildren()
    self.ui.m_btnNode:setPositionY(42)
    self.ui.m_countLabel:setPositionY(125)
    self.ui.m_titleNode:setPositionY(125)
    self.ui.m_titleBG:setPositionY(115)
    if num > 5 then
        self.ui.m_bgPic:setScaleY(1.8)
        self.ui.m_titleBG:setPositionY(218)
        self.ui.m_countLabel:setPositionY(230)
        self.ui.m_titleNode:setPositionY(230)
        self.ui.m_btnNode:setPositionY(100)
    end
end

function integrateCommonTaskCell:refreshCell(info,idx)    
    -- dump(info,"hxq cell info is ")
    local rewardNum = info.rewardNum
    self:initSize(rewardNum)
    local taskTime = tonumber(info.task_time) or 1
    local txt = info.task_dialog
    -- local txt = getLang(name,param)
    if info.task_dialog_num then
        local param
        if tonumber(info.task_dialog_num) then
            param = math.floor(tonumber(info.task_dialog_num) / taskTime) -- task_time代表时间单位,可能数值单位不同,此处进行转换
        else
            param = ColorDialog(info.task_dialog_num)
        end
        
        local arr = {param}
        for i = 1, 10 do
            local words = info["task_dialog_num" .. i]
            if words then
                words = ColorDialog(words)
                table.insert(arr, words)
            else
                break;
            end
        end
        txt = getLang(txt, unpack(arr))
    else
        txt = getLang(txt)
    end
    txt = "<s18>"..txt
    local contentLabel = IFHyperlinkText:call("create",txt,cc.size(400,0), false, false)
    contentLabel:setAnchorPoint(ccp(0,1.0))
    contentLabel:setPosition(ccp(-10,0))
    self.ui.m_titleNode:addChild(contentLabel)
    self.rewardId = info.rewardId
    self:setRewardIcon()
    
    self.rewardAddRate = info.rewardAddRate
    self.parent = info.parent
    self.taskId = info.id
    self.jump_type = tonumber(info.task_go_type)
    self.jumpTarget = tostring(info.task_go)
    local process = math.floor(tonumber(info.process) / taskTime)
    local targetNum = math.floor(tonumber(info.targetNum) / taskTime)
    self.ui.m_countLabel:setString(getLang("176035",tostring(process),tostring(targetNum)))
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
                self.ui.m_btnLabel:setString(getLang("176037")) --176037=前往
            else
                self.ui.m_getButton:setEnabled(false)
                self.ui.m_btnLabel:setString(getLang("176036")) --176036=领取奖励
            end
        end
    else
        self.ui.m_getButton:setEnabled(false)
        self.ui.m_btnLabel:setString(getLang("176038"))         --176038=已领取
    end
end

function integrateCommonTaskCell:setRewardIcon()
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

        local showAddRate = CCCommonUtilsForLua:isFunOpenByKey("show_reward_add_rate")
        if showAddRate and self.rewardAddRate and self.rewardAddRate[itemId] then
            local rateSpr = CCLoadSprite:createSprite("manual_new.png")   
            rateSpr:setPosition(ccp(-20, 20))
            rateSpr:setScaleX(0.5)
            rateSpr:setScaleY(0.5)
            node:addChild(rateSpr)

            local rateLabel = CCLabelIF:call("create","")
            rateLabel:call("setString", "100%")
            rateLabel:call("setFontSize",12)
            rateLabel:setPosition(ccp(-25, 25))
            rateLabel:setRotation(-45)
            node:addChild(rateLabel)
        end
        return node
    end

    -- dump(rwdData,"hxq rwdData is ")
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

function integrateCommonTaskCell:refreshData(ref)
    if not ref then
        return
    end
    local rwdId = ref:getCString()
    if rwdId == "" then
        return
    end

    if rwdId ~= self.rewardId then return end

    self.ui.m_iconNodeUp:removeAllChildren()
    self.ui.m_iconNodeDown:removeAllChildren()
    self:setRewardIcon()
end

function integrateCommonTaskCell:onEnter()
    -- dump("integrateCommonTaskCell:onEnter ~")
    -- 获取数据
    registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)

end

function integrateCommonTaskCell:onExit()
    -- dump("integrateCommonTaskCell:onExit ~")
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

-- 点击前往
function integrateCommonTaskCell:onClickBtnGo()
    self:onGetButtonClick()
end

--点击按钮
function integrateCommonTaskCell:onGetButtonClick()
    if self.state == 1 then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if self.canGetRwd then
        self.parent:sendFinishTask(self.taskId)

        self.ui.m_getButton:setEnabled(false)
        self.ui.m_btnLabel:setString(getLang("176038"))         --176038=已领取
    else
        PopupViewController:call("removeLastPopupView")
        CCCommonUtilsForLua.jumpToTarget(self.jump_type, self.jumpTarget)
    end
end


return integrateCommonTaskCell